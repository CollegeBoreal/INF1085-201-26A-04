
# Introduction au stockage sous Linux et Proxmox VE

**Étudiant :** Laala Hamdaoui  
**Numéro étudiant :** 300157334  
**Cours :** INF1085 – Administration Linux  
**Date :** 3 décembre 2026  

---

## 1. Introduction et objectifs

L'objectif de ce laboratoire est de comprendre la gestion du stockage sous Linux et Proxmox VE, notamment l'utilisation des disques NVMe et de la technologie LVM-Thin.

La première partie du laboratoire concerne la préparation et la vérification du stockage NVMe en groupe.

La deuxième partie consiste à déplacer le disque de ma machine virtuelle Debian (VM 100) depuis le stockage local-lvm vers le stockage nvme-storage.

J'ai réalisé les opérations à distance à l'aide de Windows PowerShell et du protocole SSH.

## 2. Notions de base

| Élément | Description |
|---|---|
| Partition | Division d'un disque physique en plusieurs espaces de stockage. |
| Système de fichiers | Permet d'organiser les fichiers et les dossiers. |
| PV | Physical Volume : volume physique utilisé par LVM. |
| VG | Volume Group : groupe de volumes physiques. |
| LV | Logical Volume : volume logique créé dans un VG. |
| LVM-Thin | Technologie permettant d'allouer dynamiquement l'espace de stockage. |
| NVMe | Technologie de stockage rapide utilisant PCI Express. |

L'organisation du stockage est la suivante :

NVMe → Partition → PV → VG → LVM-Thin → Disques virtuels.

---

# Partie A – Travail en groupe

## 3. Connexion au serveur Proxmox

Pour effectuer le laboratoire, j'ai utilisé Windows PowerShell afin de me connecter au serveur Proxmox par SSH.

```bash
ssh root@10.7.236.240
```

Après l'authentification, j'ai accédé au serveur server1 avec les droits administrateur.

## 4. Identification des disques

Pour afficher les disques physiques et les partitions disponibles sur le serveur, j'ai utilisé la commande suivante :

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL
```

Cette commande permet d'identifier les disques physiques, les partitions et les volumes logiques.

## 5. Préparation du stockage NVMe

Le stockage NVMe avait déjà été préparé dans le cadre du travail collectif.

Les étapes de préparation d'un disque NVMe avec LVM-Thin sont les suivantes :

- Identification du disque physique.
- Création d'une table de partitions GPT.
- Création d'une partition.
- Initialisation du volume physique PV.
- Création du groupe de volumes VG.
- Création du pool LVM-Thin.
- Ajout du stockage dans Proxmox.

Les commandes suivantes présentent la procédure de préparation utilisée dans ce type de configuration.

```bash
fdisk /dev/nvme0n1
```

Création du volume physique :

```bash
pvcreate /dev/nvme0n1p1
```

Création du groupe de volumes :

```bash
vgcreate nvme-vg /dev/nvme0n1p1
```

Création du pool LVM-Thin :

```bash
lvcreate -l 100%FREE -T nvme-vg/data
```

Ajout du stockage dans Proxmox :

```bash
pvesm add lvmthin nvme-storage --vgname nvme-vg --thinpool data --content images,rootdir
```

Je n'ai pas exécuté de nouveau ces commandes de création, car le stockage NVMe était déjà configuré et utilisé par plusieurs machines virtuelles.

## 6. Vérification des volumes LVM

Pour vérifier la configuration du stockage, j'ai utilisé les commandes suivantes :

```bash
pvs
vgs
lvs
pvesm status
```

Les résultats confirment la présence des trois stockages suivants :

| Stockage | Type | État | Occupation initiale |
|---|---|---|---|
| local | Directory | Actif | 6,39 % |
| local-lvm | LVM-Thin | Actif | 22,56 % |
| nvme-storage | LVM-Thin | Actif | 9,82 % |

![Vérification du stockage avant la migration](images/01-stockage-avant.png)

*<img width="358" height="215" alt="Capture d’écran 2026-12-03 131429" src="https://github.com/user-attachments/assets/ecfe8884-0807-425e-8bcf-2a7cfdc00305" />
*

Le stockage nvme-storage est actif et disponible pour accueillir les disques des machines virtuelles.

---

# Partie B – Travail individuel

## 7. Identification de ma machine virtuelle

Pour afficher la liste des machines virtuelles présentes sur le serveur, j'ai utilisé la commande suivante :

```bash
qm list
```

J'ai identifié ma machine virtuelle avec les caractéristiques suivantes :

| Caractéristique | Valeur |
|---|---|
| Nom | laala |
| Identifiant | 100 |
| Système d'exploitation | Debian |
| Mémoire RAM | 2048 Mo |
| Disque virtuel | 32 Gio |
| État initial | Running |
| Serveur | server1 |

Pour afficher la configuration de ma machine virtuelle :

```bash
qm config 100
```

Le disque principal de ma machine virtuelle était situé dans le stockage local-lvm.

## 8. Arrêt de la machine virtuelle

Avant de déplacer le disque, j'ai arrêté ma machine virtuelle avec la commande suivante :

```bash
qm shutdown 100
```

Pour vérifier son état :

```bash
qm status 100
```

L'arrêt de la machine virtuelle permet d'effectuer le transfert du disque sans activité du système Debian.

## 9. Migration du disque vers le stockage NVMe

Pour déplacer le disque principal de ma machine virtuelle, j'ai utilisé la commande suivante :

```bash
qm move_disk 100 scsi0 nvme-storage --delete 0
```

Cette commande permet de transférer le disque scsi0 de la VM 100 vers le stockage nvme-storage.

L'option --delete 0 permet de conserver le disque original après le transfert.

Le transfert des 32 Gio a atteint 100 %.

![Migration du disque vers le NVMe](images/02-migration.png)

*<img width="677" height="534" alt="Capture d’écran 2026-12-03 131519" src="https://github.com/user-attachments/assets/72882438-b8ec-41f4-8a1f-235252628c64" />
.*



## 10. Vérification de la configuration après la migration

Après le transfert, j'ai exécuté :

```bash
qm config 100
```

Le résultat indique :

```text
scsi0: nvme-storage:vm-100-disk-0,iothread=1,size=32G

unused0: local-lvm:vm-100-disk-0
```

Cela confirme que le disque principal est maintenant situé sur le stockage NVMe.

L'ancien disque est conservé dans local-lvm sous le nom unused0.

| Élément | Avant la migration | Après la migration |
|---|---|---|
| Disque principal | local-lvm | nvme-storage |
| Capacité | 32 Gio | 32 Gio |
| Identifiant | scsi0 | scsi0 |

## 11. Redémarrage de la machine virtuelle

Après la migration, j'ai redémarré ma machine virtuelle avec la commande suivante :

```bash
qm start 100
```

Ensuite, je me suis connecté à Debian par SSH depuis PowerShell.

```bash
ssh laala2000@10.7.236.229
```

La connexion a réussi, ce qui confirme que Debian fonctionne après le déplacement du disque.

## 12. Vérification du système Debian

Pour vérifier le nom de la machine et les partitions disponibles, j'ai utilisé les commandes suivantes :

```bash
hostname
```

```bash
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS
```

![Vérification du démarrage de Debian](images/03-debian.png)

*<img width="685" height="650" alt="Capture d’écran 2026-12-03 131601" src="https://github.com/user-attachments/assets/2acc0dc1-7051-40be-b8d0-dfdbf6432faf" />
.*

Les résultats obtenus sont les suivants :

| Partition | Taille | Type | Point de montage |
|---|---|---|---|
| sda | 32 Gio | Disque virtuel | — |
| sda1 | 30,3 Gio | ext4 | / |
| sda2 | 1 Kio | Partition étendue | — |
| sda5 | 1,7 Gio | swap | SWAP |
| sr0 | 756 Mio | iso9660 | — |

La partition principale sda1 est correctement montée sur la racine du système.

## 13. Vérification de l'espace disque et de la mémoire

Pour afficher l'espace disque disponible, j'ai utilisé :

```bash
df -h
```

Pour vérifier la mémoire RAM et la mémoire swap :

```bash
free -h
```

![Vérification du disque et de la mémoire Debian](images/04-verification-debian.png)

*<img width="358" height="215" alt="Capture d’écran 2026-12-03 131429" src="https://github.com/user-attachments/assets/1524e98a-9e64-4442-8219-64c5cb8e9685" />
*

### Résultats obtenus

| Élément | Résultat |
|---|---|
| Taille de la partition système | 30 Gio |
| Espace utilisé | 5,9 Gio |
| Espace disponible | 23 Gio |
| Pourcentage utilisé | 21 % |
| Mémoire RAM totale | 1,9 Gio |
| Mémoire disponible | 1,2 Gio |
| Mémoire swap | 1,7 Gio |
| Système de fichiers | ext4 |

Ces résultats confirment que le système Debian fonctionne correctement après la migration.

## 14. Vérification finale du stockage Proxmox

Après avoir vérifié Debian, je suis retourné sur le serveur Proxmox pour contrôler le stockage NVMe.

```bash
pvesm status
```

```bash
lvs
```


Les résultats montrent que le disque vm-100-disk-0 est présent dans le groupe de volumes nvme-vg.

| Élément | Résultat |
|---|---|
| Nom du stockage | nvme-storage |
| Groupe de volumes | nvme-vg |
| Thin pool | data |
| Capacité du pool | 953,63 Gio |
| Disque de ma VM | vm-100-disk-0 |
| Taille du disque | 32 Gio |
| Occupation avant la migration | 9,82 % |
| Occupation après la migration | 10,84 % |
| État du stockage | Actif |

---

## 15. Bilan du laboratoire

| Objectif | Résultat |
|---|---|
| Connexion au serveur Proxmox par SSH | Réussi |
| Identification des stockages | Réussi |
| Vérification des volumes LVM | Réussi |
| Identification de la VM 100 | Réussi |
| Migration du disque vers le NVMe | Réussi |
| Conservation du disque original | Réussi |
| Redémarrage de Debian | Réussi |
| Vérification des partitions | Réussi |
| Vérification de la mémoire | Réussi |
| Vérification finale du stockage | Réussi |

---

## 16. Questions de réflexion

### Question 1 : Quelle est la différence entre un HDD, un SSD SATA et un SSD NVMe ?

Un HDD utilise des plateaux mécaniques pour stocker les données. Un SSD SATA utilise de la mémoire flash avec une interface SATA. Un SSD NVMe utilise également de la mémoire flash, mais communique généralement par PCI Express, ce qui permet une vitesse plus élevée et une latence plus faible.

### Question 2 : Quel est le rôle d'une partition ?

Une partition permet de diviser un disque physique en plusieurs espaces de stockage afin d'organiser les données ou d'installer différents systèmes.

### Question 3 : À quoi sert un système de fichiers ?

Un système de fichiers permet d'organiser, de stocker et de gérer les fichiers et les dossiers sur un support de stockage.

Dans ma machine Debian, le système de fichiers utilisé est ext4.

### Question 4 : Que signifient PV, VG et LV ?

- PV : Physical Volume, ou volume physique.
- VG : Volume Group, ou groupe de volumes.
- LV : Logical Volume, ou volume logique.

Ces éléments permettent de gérer le stockage avec LVM.

### Question 5 : Pourquoi Proxmox utilise-t-il LVM-Thin ?

LVM-Thin permet d'allouer progressivement l'espace physique selon les besoins des machines virtuelles. Il facilite également la création des instantanés et des clones.

### Question 6 : Quelle commande affiche les stockages configurés dans Proxmox ?

La commande suivante permet d'afficher les stockages :

```bash
pvesm status
```

Elle indique le nom, le type, l'état, la capacité et l'utilisation de chaque stockage.

### Question 7 : Quel est l'avantage d'un NVMe pour les machines virtuelles ?

Le NVMe offre généralement une vitesse de lecture et d'écriture élevée ainsi qu'une faible latence. Il permet d'améliorer les performances des machines virtuelles et de traiter plusieurs opérations simultanément.

---

## 17. Conclusion

Ce laboratoire m'a permis de comprendre le fonctionnement du stockage sous Linux et Proxmox VE, notamment la technologie LVM-Thin et l'utilisation des disques NVMe.

J'ai utilisé PowerShell et SSH pour administrer le serveur Proxmox à distance.

J'ai réussi à déplacer le disque de 32 Gio de ma machine virtuelle 100 depuis le stockage local-lvm vers le stockage nvme-storage, tout en conservant le disque original.

Après la migration, j'ai redémarré Debian et vérifié les partitions, l'espace disque et la mémoire RAM.

Les résultats obtenus confirment que la migration a été réalisée avec succès et que ma machine virtuelle fonctionne correctement.

## 18. Références

- [Documentation officielle de Proxmox VE](https://pve.proxmox.com/pve-docs/)
- [Documentation de la commande qm](https://pve.proxmox.com/pve-docs/qm.1.html)
- [Documentation Debian](https://www.debian.org/doc/)
