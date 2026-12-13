
# 💾 Introduction au stockage sous Linux et Proxmox VE

**Nom : Souhila Azzouz**  
**Numéro étudiant : 300157736**  
**Cours : INF1085 — Administration Linux**  
**Groupe : 4**  
**Établissement : Collège Boréal — Toronto**  


---

## 1. Introduction et objectifs

Ce laboratoire a pour objectif de comprendre le fonctionnement du stockage sous Linux et Proxmox VE, ainsi que l’utilisation des technologies LVM et LVM-Thin.

La première partie du laboratoire porte sur la préparation et la configuration d’un disque NVMe dans un environnement de virtualisation.

La deuxième partie consiste à déplacer le disque de ma machine virtuelle Debian 13 vers le stockage NVMe afin de bénéficier de meilleures performances de lecture et d’écriture.

Les principaux objectifs sont les suivants.

- Identifier les disques présents dans un système Linux.
- Comprendre le fonctionnement des partitions.
- Comprendre les concepts PV, VG et LV.
- Comprendre le fonctionnement de LVM-Thin.
- Vérifier les stockages disponibles dans Proxmox.
- Déplacer le disque d’une machine virtuelle vers un stockage NVMe.
- Vérifier le fonctionnement de la machine virtuelle après la migration.

### Environnement du laboratoire

| Élément | Valeur |
|---|---|
| Hyperviseur | Proxmox VE 9.2.2 |
| Serveur | server1 |
| Adresse IP du serveur | 10.7.236.240 |
| Compte Proxmox | B300157736@pam |
| Identifiant de la VM | 110 |
| Nom de la VM | souhila-desktop |
| Système d’exploitation | Debian 13 |
| Adresse IP de la VM | 10.7.236.231 |
| Processeur | 2 vCPU |
| Mémoire vive | 4 Gio |
| Disque virtuel | 32 Gio |
| Disque système | scsi0 |
| Stockage initial | local-lvm |
| Stockage de destination | nvme-storage |

---

## 2. Notions de base

### 2.1 Les différents types de disques

| Technologie | Description | Performance |
|---|---|---|
| HDD | Disque dur mécanique utilisant des plateaux magnétiques | Faible |
| SSD SATA | Disque utilisant de la mémoire flash avec une interface SATA | Élevée |
| SSD NVMe | Disque utilisant de la mémoire flash et généralement une interface PCIe | Très élevée |

Le stockage NVMe est particulièrement intéressant dans un environnement de virtualisation, car plusieurs machines virtuelles peuvent effectuer simultanément des opérations de lecture et d’écriture.

### 2.2 Gestion du stockage avec LVM

LVM signifie **Logical Volume Manager**. Cette technologie permet de gérer les espaces de stockage de manière flexible sous Linux.

| Abréviation | Signification | Fonction |
|---|---|---|
| PV | Physical Volume | Volume physique utilisé par LVM |
| VG | Volume Group | Groupe regroupant plusieurs volumes physiques |
| LV | Logical Volume | Volume logique créé dans un groupe de volumes |
| LVM-Thin | Thin Provisioning | Allocation dynamique de l’espace de stockage |

---

# Partie A — Travail en groupe : préparation du stockage NVMe

## 3. Identification des disques

La première étape consiste à identifier les différents disques disponibles sur le serveur Proxmox.

La commande suivante permet d’afficher les périphériques de stockage.

```bash
lsblk
```

Pour obtenir davantage d’informations sur les partitions et les systèmes de fichiers, les commandes suivantes peuvent être utilisées.

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
```

```bash
fdisk -l
```

```bash
blkid
```

Le périphérique NVMe concerné par le laboratoire est le suivant.

```text
/dev/nvme0n1
```

| Commande | Fonction |
|---|---|
| `lsblk` | Afficher les disques et les partitions |
| `fdisk -l` | Afficher les informations de partitionnement |
| `blkid` | Identifier les systèmes de fichiers et les UUID |
| `df -h` | Afficher l’espace utilisé et disponible des systèmes de fichiers montés |

---

## 4. Vérification des signatures existantes

Lors de la préparation du stockage, j’ai rencontré des difficultés liées à l’utilisation du disque NVMe.

Les messages suivants sont apparus dans le terminal.

```text
Device or resource busy
```

```text
Volume group "pve-OLD-810787F6" not found
```

Ces messages indiquent que le périphérique était occupé et que l’ancien groupe de volumes recherché était introuvable.

![Diagnostic du disque NVMe](images/01-diagnostic.png)

*Figure 1 — Vérification du périphérique NVMe et identification des erreurs rencontrées pendant la préparation du stockage.*

Cette étape m’a permis de comprendre l’importance de vérifier l’état d’un disque avant de modifier ses partitions ou sa configuration LVM.

Les commandes suivantes permettent de consulter les informations existantes sans modifier les données.

```bash
lsblk -f
```

```bash
wipefs -n /dev/nvme0n1
```

```bash
pvs
vgs
lvs
```

---

## 5. Création de la partition GPT

Dans la procédure du laboratoire, le disque NVMe doit être préparé avec une table de partitions GPT.

GPT signifie **GUID Partition Table**.

Cette technologie permet notamment de gérer les disques de grande capacité et de créer plusieurs partitions.

Les principales étapes de préparation étudiées dans le cours sont les suivantes.

1. Identifier le disque NVMe disponible.
2. Vérifier les partitions existantes.
3. Créer une table de partitions GPT sur un disque disponible.
4. Créer une partition destinée à LVM.
5. Vérifier la nouvelle organisation du disque.

La partition prévue dans la procédure du cours est la suivante.

```text
/dev/nvme0n1p1
```

Dans mon environnement, le stockage NVMe était déjà déclaré dans Proxmox. J’ai donc utilisé le stockage existant pour réaliser ma migration individuelle.

---

## 6. Création du PV, du VG et du pool LVM-Thin

### 6.1 Physical Volume — PV

Le volume physique permet de mettre une partition ou un disque à la disposition de LVM.

La commande permettant de vérifier les volumes physiques est la suivante.

```bash
pvs
```

### 6.2 Volume Group — VG

Le groupe de volumes permet de regrouper les capacités de stockage disponibles.

Le groupe de volumes utilisé pour le stockage NVMe dans le laboratoire est le suivant.

```text
nvme-vg
```

La commande de vérification est la suivante.

```bash
vgs
```

### 6.3 Logical Volume — LV

Un volume logique représente un espace de stockage créé à l’intérieur d’un groupe de volumes.

Pour afficher les volumes logiques, on utilise la commande suivante.

```bash
lvs
```

### 6.4 Fonctionnement de LVM-Thin

LVM-Thin permet d’allouer progressivement l’espace physique en fonction des données réellement écrites dans les volumes virtuels.

Cette technologie présente plusieurs avantages.

- Optimisation de l’espace disque.
- Allocation dynamique du stockage.
- Gestion simplifiée des disques virtuels.
- Création d’instantanés (snapshots).
- Création de clones de machines virtuelles.

### Organisation du stockage étudiée

| Composant | Valeur |
|---|---|
| Disque physique | /dev/nvme0n1 |
| Partition prévue dans le cours | /dev/nvme0n1p1 |
| Volume Group | nvme-vg |
| Thin Pool prévu | data |
| Stockage Proxmox | nvme-storage |
| Volume de ma VM | vm-110-disk-0 |

---

## 7. Ajout du stockage dans Proxmox

Le stockage NVMe doit être enregistré dans Proxmox afin de pouvoir accueillir les disques des machines virtuelles et les systèmes de fichiers des conteneurs.

Lors de ma tentative d’ajout du stockage, le serveur a retourné le message suivant.

```text
create storage failed: storage ID 'nvme-storage' already defined
```

Ce message indique que le stockage `nvme-storage` était déjà configuré dans Proxmox.

J’ai donc poursuivi le laboratoire en utilisant le stockage existant pour déplacer le disque de ma machine virtuelle.

| Paramètre | Valeur |
|---|---|
| Storage ID | nvme-storage |
| Type | LVM-Thin |
| Volume Group | nvme-vg |
| Thin Pool prévu | data |
| Contenu prévu | images, rootdir |

---

## 8. Vérification du stockage

La commande suivante permet d’afficher les stockages configurés dans Proxmox VE.

```bash
pvesm status
```

Elle permet de consulter plusieurs informations.

- Le nom du stockage.
- Le type de stockage.
- Son état.
- Sa capacité totale.
- L’espace utilisé.
- L’espace disponible.

Pour afficher les volumes présents dans le stockage NVMe, on peut également utiliser la commande suivante.

```bash
pvesm list nvme-storage
```

La disponibilité du stockage a ensuite été confirmée pendant la création du volume de destination de ma machine virtuelle.

---

# Partie B — Travail individuel : déplacement du disque de ma VM 110

## 9. Identification de la machine virtuelle et du disque

Ma machine virtuelle possède les caractéristiques suivantes.

| Élément | Valeur |
|---|---|
| VMID | 110 |
| Nom | souhila-desktop |
| Système | Debian 13 |
| Adresse IP | 10.7.236.231 |
| Disque | scsi0 |
| Taille | 32 Gio |
| Stockage initial | local-lvm |
| Stockage cible | nvme-storage |

Pour afficher les machines virtuelles présentes dans Proxmox, la commande suivante peut être utilisée.

```bash
qm list
```

Avant de procéder à la migration, j’ai vérifié la configuration du disque de ma machine virtuelle avec la commande suivante.

```bash
qm config 110 | grep scsi0
```

### Résultat obtenu

```text
boot: order=scsi0;ide2
scsi0: local-lvm:vm-110-disk-0,size=32G
```

Ce résultat confirme que mon disque système était initialement installé sur le stockage `local-lvm`.

Le disque virtuel possède une capacité de 32 Gio et utilise le périphérique `scsi0`.

---

## 10. Déplacement du disque vers le stockage NVMe

Après avoir identifié le disque de ma machine virtuelle, j’ai exécuté la commande suivante depuis le terminal du serveur Proxmox.

```bash
qm move_disk 110 scsi0 nvme-storage
```

### Explication de la commande

| Paramètre | Signification |
|---|---|
| `qm` | Outil de gestion des machines virtuelles QEMU/KVM |
| `move_disk` | Déplacer un disque virtuel |
| `110` | Identifiant de ma machine virtuelle |
| `scsi0` | Disque système à déplacer |
| `nvme-storage` | Stockage de destination |

Proxmox a commencé la création du nouveau volume logique et la copie des données.

```text
copying volume 'local-lvm:vm-110-disk-0'
from current storage 'local-lvm'
to target storage 'nvme-storage'

Logical volume "vm-110-disk-0" created.

allocated target volume
'nvme-storage:vm-110-disk-0'
```

![Déplacement du disque vers le NVMe](images/02-migration.png)

*Figure 2 — Vérification du disque initial de la VM 110 et lancement de la migration vers nvme-storage.*

### 10.1 Progression du transfert

Pendant la migration, j’ai suivi la progression de la copie des données dans le terminal.

| Temps écoulé | Données transférées | Progression |
|---|---|---|
| 13 secondes | 3,1 Gio | 9,79 % |
| 55 secondes | 20,8 Gio | 65,14 % |
| 1 minute | 24,1 Gio | 75,42 % |
| 1 min 5 s | 27,4 Gio | 85,70 % |
| 1 min 10 s | 30,7 Gio | 96,07 % |
| 1 min 12 s | 32 Gio | 100 % |

### 10.2 Fin du transfert

Le terminal a affiché les messages suivants à la fin de la migration.

```text
mirror-scsi0: transferred 32.0 GiB of 32.0 GiB
(100.00%) in 1m 12s, ready

all 'mirror' jobs are ready

mirror-scsi0: Completing block job...

mirror-scsi0: Completed successfully.

mirror-scsi0: mirror-job finished
```

![Migration terminée](images/03-resultat.png)

*Figure 3 — Fin du transfert de 32 Gio vers le stockage NVMe avec une progression de 100 %.*

Le déplacement du disque de ma machine virtuelle a été réalisé avec succès en 1 minute et 12 secondes.

Proxmox a également ajouté l’ancien volume de ma VM dans sa configuration sous le nom `unused0`.

```text
adding source volume 'local-lvm:vm-110-disk-0'
as 'unused0' to config
```

### 10.3 Incident rencontré après la migration

Après la migration, une commande de suppression a ciblé la VM 100 au lieu de la VM 110.

Le terminal confirme la suppression du volume logique `vm-100-disk-0`.

L’impact de cette opération doit être vérifié avec le responsable du serveur. L’état de l’ancien volume de ma VM 110 reste également à contrôler.

Cet incident souligne l’importance de vérifier l’identifiant de la machine virtuelle et le nom du volume avant toute opération de suppression.

---

## 11. Vérification du disque et du fonctionnement de Debian

### 11.1 Vérification de la configuration

La commande suivante permet de vérifier la configuration de ma machine virtuelle après la migration.

```bash
qm config 110
```

La configuration attendue pour le disque système est la suivante.

```text
scsi0: nvme-storage:vm-110-disk-0,size=32G
```

Pour vérifier la présence du volume dans le stockage NVMe, on peut utiliser la commande suivante.

```bash
pvesm list nvme-storage --vmid 110
```

### 11.2 Vérification du fonctionnement de la machine virtuelle

Le 13 décembre 2026, j’ai vérifié le fonctionnement de ma machine virtuelle depuis l’interface Web de Proxmox VE.

L’onglet **Summary** affichait les informations suivantes.

| Élément | Résultat |
|---|---|
| Machine virtuelle | souhila-desktop |
| VMID | 110 |
| Status | running |
| Nœud | server1 |
| Processeur | 2 vCPU |
| Mémoire totale | 4 Gio |
| Mémoire utilisée | 2,22 Gio |
| Utilisation mémoire | 55,50 % |
| Disque de démarrage | 32 Gio |

![État de la VM après migration](images/04-etat.png)

*Figure 4 — Vérification du fonctionnement de la VM 110 après le déplacement de son disque vers le stockage NVMe.*

La machine virtuelle est toujours en cours d’exécution et conserve les ressources matérielles qui lui ont été attribuées.

### 11.3 Vérification dans le tableau de contrôle du professeur

Le tableau de vérification du cours daté du 12 décembre 2026 confirme la présence de ma machine virtuelle sur le stockage NVMe.

| Numéro étudiant | Serveur Proxmox | VMID | Stockage NVMe |
|---|---|---|---|
| 300157736 | 10.7.236.240 | 110 | 🚄 Confirmé |

[Consulter le tableau de vérification du stockage NVMe](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/5.Storage/.scripts/Check.md)

---

## 12. Bilan des résultats

| Vérification | Résultat |
|---|---|
| Identification du disque NVMe | ✅ Confirmée |
| Identification du stockage nvme-storage | ✅ Confirmée |
| Identification de la VM 110 | ✅ Réalisée |
| Vérification du disque scsi0 | ✅ Réalisée |
| Identification du stockage initial local-lvm | ✅ Confirmée |
| Création du volume de destination | ✅ Réussie |
| Migration du disque de 32 Gio | ✅ Réussie |
| Progression du transfert | ✅ 100 % |
| Durée du transfert | ✅ 1 min 12 s |
| Présence de la VM sur le NVMe | ✅ Confirmée |
| Fonctionnement de la VM après migration | ✅ Confirmé |
| Vérification de l’ancien volume inutilisé | ⏳ À vérifier |

---

## 13. Questions de réflexion

### 1. Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?

Un HDD utilise des plateaux mécaniques pour stocker les données. Un SSD SATA utilise de la mémoire flash avec une interface SATA. Un SSD NVMe utilise généralement une interface PCIe qui permet des transferts plus rapides et une latence plus faible.

### 2. Quel est le rôle d’une partition ?

Une partition permet de diviser un disque physique en plusieurs espaces logiques afin d’organiser le stockage ou de réserver une partie du disque à une utilisation particulière.

### 3. À quoi sert un système de fichiers ?

Un système de fichiers permet d’organiser, de stocker et de retrouver les fichiers et les répertoires. Il permet également de gérer les permissions et les métadonnées.

Exemples de systèmes de fichiers sous Linux.

- EXT4
- XFS
- Btrfs

### 4. Que signifient les acronymes PV, VG et LV ?

| Acronyme | Signification | Description |
|---|---|---|
| PV | Physical Volume | Volume physique |
| VG | Volume Group | Groupe de volumes |
| LV | Logical Volume | Volume logique |

Ces trois composants permettent de gérer le stockage de manière flexible avec LVM.

### 5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?

Proxmox utilise LVM-Thin afin d’optimiser l’utilisation de l’espace disque.

L’espace physique est alloué progressivement selon les besoins réels des machines virtuelles.

Cette technologie facilite également la création des snapshots et des clones.

Il est important de surveiller l’utilisation du pool pour éviter sa saturation.

### 6. Quelle commande permet d’afficher les stockages configurés dans Proxmox ?

```bash
pvesm status
```

Cette commande affiche les stockages disponibles, leur type, leur état ainsi que leur capacité totale et leur espace disponible.

### 7. Quel est l’avantage d’utiliser un NVMe pour les machines virtuelles ?

Le stockage NVMe offre généralement une vitesse de lecture et d’écriture plus élevée ainsi qu’une latence plus faible.

Il peut améliorer les performances des machines virtuelles, notamment lorsque plusieurs systèmes effectuent simultanément des opérations sur le disque.

---

## 14. Conclusion

Ce laboratoire m’a permis de mieux comprendre la gestion du stockage sous Linux et dans un environnement de virtualisation Proxmox VE.

J’ai approfondi mes connaissances sur les partitions GPT, les volumes physiques, les groupes de volumes, les volumes logiques et le fonctionnement de LVM-Thin.

Dans la partie individuelle du laboratoire, j’ai identifié le disque système de ma machine virtuelle Debian 13 portant l’identifiant 110.

J’ai ensuite effectué la migration de son disque virtuel de 32 Gio depuis le stockage `local-lvm` vers le stockage `nvme-storage`.

Le transfert s’est terminé avec succès en 1 minute et 12 secondes, avec une progression de 100 %.

Les vérifications effectuées après la migration ainsi que le tableau de contrôle du cours confirment que ma machine virtuelle est opérationnelle et que son disque est présent sur le stockage NVMe.

Cette expérience m’a également permis de comprendre l’importance de vérifier les identifiants des machines virtuelles avant toute opération de modification ou de suppression des volumes.

---

## 📚 Références

- [Collège Boréal — INF1085 — 5.Storage](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/5.Storage)
- [Vérification du stockage NVMe](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/5.Storage/.scripts/Check.md)
- [Participation — Groupe 4](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/5.Storage/.scripts/Participation-group4.md)
- [Documentation officielle Proxmox VE](https://pve.proxmox.com/pve-docs/pve-admin-guide.pdf)
- [Documentation de la commande qm](https://pve.proxmox.com/pve-docs/qm.1.html)

---

**Réalisé par Souhila Azzouz**  
**Numéro étudiant : 300157736**  
**INF1085 — Administration Linux**  
**Collège Boréal — Automne 2026**
