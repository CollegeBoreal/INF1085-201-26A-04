# 💾 Laboratoire 5 — Gestion du stockage sous Linux et Proxmox VE

1. Informations générales

| Information | Valeur |
|---|---|
| Établissement | Collège Boréal |
| Programme | Techniques des systèmes informatiques |
| Cours | INF1085 — Administration Linux |
| Étudiante | Fairouz Sadoun  |
| Identifiant étudiant | 300155881 |
| Groupe | 04 |
| Date | 2 décembre 2026 |
| Serveur Proxmox | server239 |
| Adresse IP du serveur | 10.7.236.239 |
| Version Proxmox VE | 9.2.2 |
| Machine virtuelle | ubuntu-300155881 |
| VMID | 300155881 |
| Système d'exploitation | Ubuntu Server |
| Adresse IP de la VM | 10.7.236.224/23 |

2. Introduction et objectifs

Dans ce laboratoire, j'ai étudié la gestion du stockage sous Linux et Proxmox VE. Mon objectif était de comprendre l'organisation des disques, des partitions et des volumes logiques LVM, puis de migrer le disque de ma machine virtuelle vers le stockage NVMe.

J'ai réalisé deux parties : la vérification du stockage collectif déjà configuré sur notre serveur, puis la migration individuelle de mon disque virtuel. Je n'ai pas recréé les partitions ou les volumes du NVMe, car des machines virtuelles du groupe utilisaient déjà ce stockage.

 3. Environnement de travail

| Composant | Caractéristiques |
|---|---|
| Disque physique principal | sda — 273,4 Gio |
| SSD NVMe | nvme0n1 — 953,9 Gio |
| Partition NVMe | /dev/nvme0n1p1 |
| Processeurs de ma VM | 2 cœurs |
| Mémoire de ma VM | 2048 Mio |
| Disque de ma VM | 20 Gio |
| Stockage de départ | local-lvm |
| Stockage de destination | nvme-storage |

 4. Partie collective — Vérification de la configuration du NVMe

4.1. Identification des disques et des partitions

Je me suis connectée au Shell du serveur server239 avec mon compte personnel B300155881. J'ai exécuté :

```bash
lsblk
```

J'ai identifié deux disques physiques. Le disque sda de 273,4 Gio contient le système Proxmox et le stockage local. Le disque nvme0n1 de 953,9 Gio contient une partition nvme0n1p1 et les volumes LVM du stockage NVMe.

J'ai repéré mon volume pve-vm--300155881--disk--0 de 20 Gio sur le stockage initial.

![Identification de mon volume et de la partition NVMe](images/01-lsblk.png)

### 4.2. Vérification des volumes physiques, groupes et volumes logiques

J'ai d'abord essayé la commande pvs avec mon compte personnel. Elle n'était pas dans mon chemin de recherche. En utilisant /usr/sbin/pvs, j'ai obtenu une erreur de permissions, car les droits Administrator de Proxmox ne donnent pas automatiquement les privilèges root sous Linux.

Je me suis donc connectée au compte root autorisé pour consulter le stockage et réaliser la migration. J'ai exécuté :

```bash
pvs
vgs
lvs
pvesm status
```

Les résultats de pvs et vgs m'ont permis d'identifier les groupes suivants :

| Volume physique (PV) | Groupe de volumes (VG) | Taille | Espace libre dans le VG |
|---|---|---|---|
| /dev/sda3 | pve | <272,40 Gio | 16 Gio |
| /dev/nvme0n1p1 | nvme-vg | <953,87 Gio | 0 |

Avec lvs, j'ai vérifié que le groupe nvme-vg possède un Thin Pool nommé data de 953,63 Gio. Son taux d'utilisation initial était de 18,48 % et celui de ses métadonnées était de 15,49 %.

Même si le VG nvme-vg n'a plus d'espace libre non alloué, le Thin Pool possède encore de l'espace disponible pour les disques virtuels.

 4.3. Vérification des stockages Proxmox

La commande pvesm status m'a confirmé que les trois stockages étaient actifs :

| Stockage | Type | Utilisation initiale |
|---|---|---|
| local | Directory (dir) | 17,84 % |
| local-lvm | LVM-Thin | 12,19 % |
| nvme-storage | LVM-Thin | 18,48 % |

Le stockage nvme-storage disposait de 815164522 Kio d'espace disponible avant la migration. J'ai donc confirmé qu'il pouvait accueillir mon disque virtuel de 20 Gio.

![Vérification de mon volume initial et des stockages Proxmox](images/02-stockages-proxmox.png)

 4.4. Compréhension de l'architecture LVM-Thin

La création du stockage collectif repose sur les étapes présentées dans le cours : préparation d'une partition, création d'un PV, d'un VG, d'un Thin Pool, puis enregistrement du stockage dans Proxmox.

Les éléments observés sur le serveur correspondent à cette organisation :

```text
Disque physique NVMe : nvme0n1
             |
             v
Partition : /dev/nvme0n1p1
             |
             v
Physical Volume (PV)
             |
             v
Volume Group : nvme-vg
             |
             v
Thin Pool : data
             |
             v
Stockage Proxmox : nvme-storage
             |
             v
Disques des machines virtuelles
```

Je n'ai pas répété les commandes de création ou de formatage sur le disque partagé. J'ai vérifié la configuration existante à l'aide des commandes de consultation.

 5. Partie individuelle — Migration du disque de ma VM

5.1. Identification de ma machine virtuelle

J'ai affiché la liste des machines virtuelles avec :

```bash
qm list
```

J'ai identifié ma VM grâce à son identifiant 300155881.

| Paramètre | Résultat |
|---|---|
| VMID | 300155881 |
| Nom | ubuntu-300155881 |
| État initial | running |
| RAM | 2048 Mio |
| Disque virtuel | 20 Gio |

![Identification de ma machine virtuelle](images/03-qm-list.png)

5.2. Vérification du stockage initial

J'ai consulté les paramètres de ma VM :

```bash
qm config 300155881
```

La ligne suivante m'a confirmé que mon disque principal était hébergé sur local-lvm :

```text
scsi0: local-lvm:vm-300155881-disk-0,iothread=1,size=20G
```

![Configuration initiale de ma VM](images/04-stockage-initial.png)

5.3. Arrêt propre de ma machine virtuelle

Avant de déplacer le disque, j'ai arrêté uniquement ma VM afin d'éviter les écritures sur son disque pendant la copie.

```bash
qm shutdown 300155881
qm status 300155881
```

Résultat obtenu :

```text
status: stopped
```

![Arrêt propre de la VM](images/05-arret-vm.png)

 5.4. Migration vers le stockage NVMe

J'ai lancé la migration avec la commande :

```bash
qm move_disk 300155881 scsi0 nvme-storage
```

| Élément | Signification |
|---|---|
| qm | Gestionnaire des machines virtuelles QEMU |
| move_disk | Déplacement d'un disque virtuel |
| 300155881 | Identifiant de ma VM |
| scsi0 | Disque virtuel principal |
| nvme-storage | Stockage de destination |

Proxmox a créé le volume de destination nvme-storage:vm-300155881-disk-0 et copié les 20 Gio du disque. Le transfert a atteint 100 % sans erreur apparente.

À la fin, Proxmox a conservé le disque source local-lvm:vm-300155881-disk-0 sous le nom unused0.

![Migration du disque terminée à 100 %](images/06-migration-nvme.png)

5.5. Vérification de la nouvelle configuration

J'ai exécuté de nouveau :

```bash
qm config 300155881
```

Résultat obtenu :

```text
scsi0: nvme-storage:vm-300155881-disk-0,iothread=1,size=20G
unused0: local-lvm:vm-300155881-disk-0
```

J'ai constaté que le disque principal scsi0 est maintenant sur nvme-storage et que l'ancien disque est inutilisé.

![Configuration après migration](images/07-configuration-apres-migration.png)

 5.6. Vérification du volume sur le NVMe

J'ai utilisé la commande suivante pour afficher uniquement le volume de ma VM :

```bash
pvesm list nvme-storage --vmid 300155881
```

| Paramètre | Résultat |
|---|---|
| Volume | nvme-storage:vm-300155881-disk-0 |
| Format | raw |
| Type | images |
| Taille | 21474836480 octets (20 Gio) |
| VMID | 300155881 |

![Présence de mon disque sur nvme-storage](images/08-verification-nvme.png)

 5.7. Redémarrage et vérification d'Ubuntu

J'ai redémarré ma machine virtuelle avec :

```bash
qm start 300155881
qm status 300155881
```

Le résultat status: running m'a confirmé que la VM était démarrée.

La connexion par la console a d'abord échoué avec le message Login incorrect. J'ai ensuite vérifié le fonctionnement d'Ubuntu depuis PowerShell en réutilisant ma clé SSH du laboratoire précédent, sans réinitialiser le mot de passe.

```powershell
ssh -i "$env:USERPROFILE\.ssh\inf1085_300155881" ubuntu@10.7.236.224
```

Une fois connectée, j'ai exécuté :

```bash
whoami
hostname
ip -br a
lsblk
```

J'ai obtenu les résultats suivants :

| Vérification | Résultat |
|---|---|
| Utilisateur | ubuntu |
| Nom du système | ubuntu-300155881 |
| Interface ens18 | UP |
| Adresse IPv4 | 10.7.236.224/23 |
| Disque virtuel sda | 20 Gio |
| Volume logique racine | 10 Gio, monté sur / |

![Ubuntu opérationnel après migration](images/09-ubuntu-apres-migration.png)

La connexion SSH fonctionne et mon adresse IP est restée identique. J'ai ainsi confirmé que le système Ubuntu est accessible après la migration.

6. Conservation de l'ancien disque

J'ai choisi de conserver l'ancien disque unused0 sur local-lvm par sécurité. Il n'est plus utilisé comme disque principal de ma VM.

Je n'ai pas supprimé de volume et je n'ai pas libéré l'espace qu'occupe cette ancienne copie. Cette suppression n'est pas explicitement exigée dans les consignes du laboratoire.

 7. Vérification finale et bilan

J'ai exécuté les commandes suivantes sur le serveur Proxmox :

```bash
qm status 300155881
qm config 300155881
pvesm status
pvesm list nvme-storage --vmid 300155881
```

Les résultats finaux ont confirmé :

- La VM est en fonctionnement (status: running).
- Le disque principal scsi0 se trouve sur nvme-storage.
- Le stockage nvme-storage est actif, avec 18,90 % d'utilisation au moment de ma vérification.
- Mon volume de 20 Gio est présent sur le NVMe.
- L'ancien disque unused0 est conservé sur local-lvm.

### Architecture avant et après

```text
AVANT                          APRÈS
sda                            nvme0n1
 |                              |
 VG pve                         VG nvme-vg
 |                              |
 local-lvm                      nvme-storage
 |                              |
 VM 300155881 (scsi0)           VM 300155881 (scsi0)

Ancien disque local-lvm conservé comme unused0.
```

Bilan

| Tâche | Résultat |
|---|---|
| Identifier les disques physiques et partitions | ✅ Réussi |
| Vérifier les PV, VG et LV | ✅ Réussi |
| Vérifier le stockage NVMe collectif | ✅ Réussi |
| Identifier ma VM | ✅ Réussi |
| Vérifier son disque d'origine | ✅ Réussi |
| Arrêter proprement ma VM | ✅ Réussi |
| Migrer le disque vers nvme-storage | ✅ Réussi |
| Vérifier le volume de destination | ✅ Réussi |
| Redémarrer la VM et vérifier Ubuntu par SSH | ✅ Réussi |
| Conserver l'ancien disque inutilisé | ✅ Conservé |

 8. Questions de réflexion

 1. Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?

Un HDD utilise des plateaux mécaniques pour stocker les données. Il offre généralement un coût plus faible par unité de stockage, mais un accès plus lent. Un SSD SATA utilise de la mémoire flash et l'interface SATA. Un SSD NVMe utilise généralement l'interface PCI Express, ce qui permet des débits plus élevés et une latence plus faible.

 2. Quel est le rôle d'une partition ?

Une partition permet de diviser un disque physique en espaces distincts, par exemple pour le système d'exploitation, les données ou LVM.

3. À quoi sert un système de fichiers ?

Il permet d'organiser, d'enregistrer et de retrouver des fichiers et des répertoires sur un support de stockage.

 4. Que signifient les acronymes PV, VG et LV ?

- PV : Physical Volume, ou volume physique.
- VG : Volume Group, ou groupe de volumes.
- LV : Logical Volume, ou volume logique.

Un PV fournit de l'espace physique à un VG, à partir duquel on peut créer des LV.

 5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?

LVM-Thin permet d'allouer progressivement l'espace physique selon les données réellement écrites dans les disques virtuels. Cela facilite la gestion du stockage, mais il faut surveiller l'espace disponible dans le Thin Pool.

6. Quelle commande permet d'afficher les stockages configurés dans Proxmox ?

```bash
pvesm status
```

 7. Quel est l'avantage d'utiliser un NVMe pour les machines virtuelles ?

Un NVMe offre généralement une meilleure vitesse de lecture et d'écriture ainsi qu'une latence réduite. Les machines virtuelles peuvent bénéficier de meilleures performances pour les opérations de stockage. Je n'ai pas effectué de test de performance chiffré dans ce laboratoire.

 9. Conclusion

Ce laboratoire m'a permis de comprendre la gestion du stockage sous Linux et Proxmox VE, notamment les partitions, les volumes physiques, les groupes de volumes et les volumes logiques. J'ai vérifié que le stockage collectif NVMe était déjà disponible sur server239.

J'ai ensuite déplacé avec succès le disque de 20 Gio de ma machine virtuelle ubuntu-300155881 vers nvme-storage. Après la migration, j'ai redémarré ma VM et vérifié son fonctionnement par SSH. Son adresse IP est restée la même. J'ai conservé l'ancien disque inutilisé par sécurité, sans modifier les volumes des autres étudiants.

Les objectifs du laboratoire de migration ont été atteints.

*Les captures sont issues de mes manipulations. Certaines ont été recadrées ou masquées pour éviter d'afficher les informations des autres étudiants.*
