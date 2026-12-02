
<div align="center">

# 💾 INF1085 — Atelier 5.Storage

### Migration de disque virtuel vers NVMe sous Proxmox VE

![Proxmox](https://img.shields.io/badge/Proxmox_VE-9.2.2-E57000?style=for-the-badge&logo=proxmox&logoColor=white)
![Stockage](https://img.shields.io/badge/Stockage-LVM--Thin-176B87?style=for-the-badge)
![Migration](https://img.shields.io/badge/Migration-Valid%C3%A9e-2da44e?style=for-the-badge)
![VM](https://img.shields.io/badge/VM-100-354a5f?style=for-the-badge)

**Nassim Idir — 300151504**  
Collège Boréal · INF1085-201-26A-04 · Nœud `server238`  
**Travaux réalisés : 18 novembre et 2 décembre 2026**

</div>

---

> [!IMPORTANT]
> Ce laboratoire porte sur **ma VM 100 (Nassimidir)**. Le stockage NVMe était déjà configuré sur ce serveur partagé au début de l’intervention. Aucun nettoyage destructif du NVMe ni recréation du groupe `nvme-vg` n’a été effectué : il héberge aussi la VM 103.

## 📑 Navigation

- [Objectifs et environnement](#-objectif)
- [Vérification des stockages](#1-vérification-des-stockages-existants)
- [Identification et configuration initiale](#2-identification-de-la-vm)
- [Sauvegarde et préparation](#8-sauvegarde-préalable-de-la-vm-100)
- [Migration vers NVMe](#9-déplacement-du-disque-vers-nvme-storage)
- [Libération de local-lvm](#11-libération-de-lancien-disque-local-lvm)
- [Architecture NVMe et LVM-Thin](#12-analyse-de-larchitecture-nvme-et-lvm-thin)
- [Bilan et conclusion](#-bilan-final)

## 🎯 Objectif

Vérifier les stockages disponibles dans Proxmox VE, identifier le disque d'une machine virtuelle et, si nécessaire, le déplacer vers `nvme-storage` en conservant les preuves des opérations.

## 1. Vérification des stockages existants

Commande exécutée dans le Shell du nœud Proxmox :

```bash
pvesm status
```

Le résultat confirme que les stockages `local`, `local-lvm` et `nvme-storage` sont **actifs**. `nvme-storage` est de type `lvmthin` et son utilisation était d'environ **0,82 %** lors de la capture.
<img width="1020" height="347" alt="image" src="https://github.com/user-attachments/assets/d87492cf-5387-463e-b672-b4d6ecd42b9a" />


*Figure 1 — Sortie de `pvesm status` sur `server238`.*

## 2. Identification de la VM

La commande suivante a permis de lister les machines virtuelles du nœud :

```bash
qm list
```

La VM personnelle **100 — Nassimidir** est en état `running`, avec **2048 Mo de RAM** et un disque de démarrage annoncé de **32 Go**. La liste montre également d’autres VM présentes sur le nœud partagé ; aucune d’elles ne doit être modifiée pour cet atelier.

<img width="1020" height="401" alt="image" src="https://github.com/user-attachments/assets/026bf1f2-aa9e-48e3-bf92-850684dcd4ae" />


*Figure 2 — Liste des VM sur `server238` avec la VM 100 en cours d’exécution.*

## 3. Vérification du disque avant déplacement

Commande exécutée :

```bash
qm config 100
```

La VM **100 — Nassimidir** utilise un disque système `scsi0` de **32 Go** sur **`local-lvm`** :

```text
scsi0: local-lvm:vm-100-disk-0,iothread=1,size=32G
```

Son disque doit être déplacé vers `nvme-storage` pour accomplir l’objectif du laboratoire. La VM était **en cours d’exécution** au moment de ce contrôle initial. La migration est détaillée ci-dessous.

<img width="1020" height="397" alt="image" src="https://github.com/user-attachments/assets/b00bd59d-52de-4dd4-81d9-7d83efec0fb8" />

*Figure 3 — `qm config 100` : disque `scsi0` situé sur `local-lvm` avant migration.*

## 4. Vérification des snapshots

Commande exécutée :

```bash
qm listsnapshot 100
```

Résultat affiché :

```text
`-> current    You are here!
```

Seul l’état actuel apparaît : aucun snapshot nommé n’est présent. Ce contrôle a été effectué avant le déplacement.
<img width="1020" height="407" alt="image" src="https://github.com/user-attachments/assets/3cd06c19-dbf3-4e1f-90c6-f303652569bd" />


*Figure 4 — Vérification de l’absence de snapshots nommés avant la migration du disque.*

## 5. Arrêt contrôlé de la VM avant migration

Après fermeture des applications dans Debian, les commandes suivantes ont été exécutées :

```bash
qm shutdown 100
qm status 100
```

La sortie de `qm status 100` indique :

```text
status: stopped
```
<img width="1020" height="401" alt="image" src="https://github.com/user-attachments/assets/9db83d9a-f452-4af8-9f8a-7c4c8eff6ecc" />

*Figure 5 — Arrêt propre de la VM 100 et confirmation de l’état `stopped`.*

## 6. Vérification des sauvegardes

Commande exécutée :

```bash
pvesm list local --content backup
```

La sortie affiche uniquement les en-têtes, sans entrée de sauvegarde : **aucune sauvegarde n’est listée sur le stockage `local`**. Cela ne permet pas d’exclure une sauvegarde sur un autre emplacement.

<img width="1020" height="399" alt="image" src="https://github.com/user-attachments/assets/96ed5a23-082d-46d1-aede-141950557190" />


*Figure 6 — Aucune sauvegarde présente dans la liste retournée pour `local`.*

**Précaution avant migration :** vérifier les espaces et possibilités de sauvegarde sur le serveur partagé avant toute modification du disque.

## 7. Espace disponible pour une sauvegarde

Commande exécutée :

```bash
df -h /var/lib/vz
```

Résultat constaté : le système de fichiers `/dev/mapper/pve-root` présente **77 Go** au total, **9,5 Go** utilisés et **63 Go** disponibles (14 % d'utilisation). Cette vérification indique une capacité potentiellement suffisante pour sauvegarder le disque virtuel de 32 Go, sous réserve de l'espace nécessaire au système, des autres utilisateurs et de l'autorisation de l'administrateur.
<img width="1020" height="405" alt="image" src="https://github.com/user-attachments/assets/38154b6b-4000-4d6b-af69-5c954837155a" />


*Figure 7 — Vérification de l'espace disponible sur `/var/lib/vz` avant migration.*

## 8. Sauvegarde préalable de la VM 100

La VM étant arrêtée, une sauvegarde compressée a été réalisée sur le stockage `local` :

```bash
vzdump 100 --storage local --mode stop --compress zstd
```

Le journal confirme **`Backup job finished successfully`**. Le disque source est de **32 Gio** ; l'archive compressée est d'environ **3,64 Gio**.
<img width="1020" height="562" alt="image" src="https://github.com/user-attachments/assets/6f05876c-95dd-4fd1-b730-f4aed8a75dfe" />


*Figure 8 — Sauvegarde `vzdump` terminée sans erreur.*

La présence de l'archive est ensuite confirmée par :

```bash
pvesm list local --content backup
```

L'archive `vzdump-qemu-100-2026_11_18-12_12_25.vma.zst` apparaît pour la VM **100**.

<img width="1020" height="529" alt="image" src="https://github.com/user-attachments/assets/9256dbfc-2b66-49c1-a565-21f4858795ce" />


*Figure 9 — Vérification de la présence du fichier de sauvegarde dans `local`.*

## 9. Déplacement du disque vers `nvme-storage`

Après la sauvegarde et l'arrêt de la VM 100, le disque `scsi0` de **32 Gio** a été copié de `local-lvm` vers `nvme-storage`.

```bash
qm move_disk 100 scsi0 nvme-storage
qm config 100
```

Le transfert s'est terminé à **100 %** et la configuration de la VM indique désormais :

```text
scsi0: nvme-storage:vm-100-disk-0,iothread=1,size=32G
unused0: local-lvm:vm-100-disk-0
```

Le disque NVMe est désormais utilisé pour `scsi0`. L'ancien disque reste référencé sous `unused0` : il a été conservé provisoirement, puis supprimé après les vérifications de bon fonctionnement (section 11).

<img width="1020" height="404" alt="image" src="https://github.com/user-attachments/assets/b0aa8f5f-6c57-4e82-a2c6-db98acf3d1ca" />

*Figure 10 — Transfert à 100 % et nouvelle configuration de `scsi0` sur NVMe.*

## 10. Vérifications après déplacement

### 10.1 Redémarrage de la VM 100

```bash
qm start 100
qm status 100
```

La commande `qm status 100` retourne **`status: running`**, confirmant que la VM s'est relancée après la migration.
<img width="1020" height="401" alt="image" src="https://github.com/user-attachments/assets/30abad7d-a628-4be1-9709-3c91bfbad9d5" />


*Figure 11 — Démarrage et état `running` après le déplacement du disque.*

### 10.2 Contrôle du disque depuis Debian

Dans le terminal de Debian :

```bash
lsblk
```

Le système invité identifie un disque `sda` de **32 Gio**, contenant notamment une partition racine et une partition de swap. Cela confirme que le système invité reconnaît son disque ; la commande `lsblk` ne permet pas, à elle seule, de déterminer le stockage physique Proxmox sous-jacent.
<img width="840" height="570" alt="image" src="https://github.com/user-attachments/assets/2fa696cc-26cf-4373-b8fe-e9a679f2bf11" />


*Figure 12 — Structure du disque virtuel de 32 Gio depuis la VM Debian.*

### 10.3 Vérification des volumes du stockage NVMe

Dans le Shell Proxmox :

```bash
pvesm list nvme-storage
```

Le résultat liste le volume **`nvme-storage:vm-100-disk-0`**, de taille **34 359 738 368 octets (32 Gio)** pour la VM 100. Un autre volume apparaît pour la VM 103, qui n'est pas concernée par cet atelier.

<img width="1020" height="400" alt="image" src="https://github.com/user-attachments/assets/cf3bd203-d611-4095-8bb7-e859c41a7d53" />


*Figure 13 — Confirmation de la présence du disque de la VM 100 sur `nvme-storage`.*

## 11. Libération de l'ancien disque `local-lvm`

Après le déplacement, Proxmox avait conservé l'ancien volume sous `unused0`. Cela empêchait de considérer le stockage source comme libéré pour la VM 100.

### 11.1 Avant correction

La page **VM 100 → Hardware** montrait simultanément :

```text
Hard Disk (scsi0) : nvme-storage:vm-100-disk-0
Unused Disk 0    : local-lvm:vm-100-disk-0
```

<img width="1020" height="407" alt="image" src="https://github.com/user-attachments/assets/2eeeb9c3-d6b6-42e6-9821-e792d74f75c5" />


*Figure 14 — Disque de démarrage sur NVMe et ancien disque `unused0` toujours référencé dans `local-lvm`.*

### 11.2 Suppression de l'ancien volume inutilisé

Après contrôle du démarrage Debian et de la sauvegarde, j'ai sélectionné **Unused Disk 0** dans l'interface Proxmox et utilisé l'action de suppression. Le disque système `scsi0` sur NVMe n'a pas été touché.

<img width="1020" height="409" alt="image" src="https://github.com/user-attachments/assets/4bd1afd2-7c87-459f-bc93-ff265e66d62c" />


*Figure 15 — Après correction, la ligne `Unused Disk 0` a disparu ; le disque principal reste sur `nvme-storage`.*

### 11.3 Vérification réelle avec `qm config` et `lvs`

```bash
qm config 100
lvs
```

La configuration de la VM indique uniquement le disque principal :

```text
scsi0: nvme-storage:vm-100-disk-0,iothread=1,size=32G
```

La liste des volumes logiques montre `vm-100-disk-0` dans **`nvme-vg`**, mais **plus dans `pve`**. Les volumes des autres VM (101 à 106) restent sur `pve` ; la VM 103 possède également un disque sur NVMe.

<img width="1020" height="401" alt="image" src="https://github.com/user-attachments/assets/2d6f0507-e875-4de8-89d7-d208b32988cf" />


*Figure 16 — Preuve de la libération : aucun `vm-100-disk-0` n'est présent dans le VG `pve`, tandis que celui du VG `nvme-vg` est présent.*

> [!NOTE]
> La disparition de `unused0` dans l'interface ne prouve pas, à elle seule, que le volume physique est effacé. La vérification **`lvs`** confirme ici que l'ancien volume de la VM 100 a bien été supprimé du groupe source.

## 12. Analyse de l'architecture NVMe et LVM-Thin

### 12.1 Disques et partitions du serveur

Commande exécutée sur le **nœud Proxmox** :

```bash
lsblk -o NAME,SIZE,FSTYPE,TYPE,MOUNTPOINTS
```

Le système montre :

- `sda` : disque système d'environ **273,4 Gio**, avec le groupe LVM `pve` ;
- `nvme0n1` : disque NVMe d'environ **953,9 Gio** ;
- `nvme0n1p1` : partition NVMe de type **`LVM2_member`** ;
- le thin pool NVMe hébergeant notamment les volumes de la **VM 100** et de la **VM 103**.

<img width="1020" height="406" alt="image" src="https://github.com/user-attachments/assets/53ecad6e-affc-4ca5-881d-ab55ad78b5ab" />


*Figure 17 — `lsblk` : disque NVMe, partition LVM et volumes des machines virtuelles.*

### 12.2 Volumes physiques (PV) et groupes de volumes (VG)

```bash
pvs
vgs
```

| Élément | Groupe | Valeur observée |
|---|---|---|
| PV NVMe | `nvme-vg` | `/dev/nvme0n1p1` (environ 953,87 Gio) |
| PV système | `pve` | `/dev/sda3` (environ 272,40 Gio) |
| Espace VG non alloué sur NVMe | `nvme-vg` | `VFree = 0` (réservé dans le thin pool) |

<img width="1020" height="400" alt="image" src="https://github.com/user-attachments/assets/ee870e3e-5a24-4ecb-8fee-6ce4d26167ee" />


*Figure 18 — `pvs` et `vgs` identifient les volumes physiques et les groupes `nvme-vg` et `pve`.*

### 12.3 Vérification du thin pool

```bash
lvs -a -o lv_name,vg_name,lv_size,pool_lv,data_percent,metadata_percent
```

| Propriété | Résultat |
|---|---|
| Thin pool NVMe | `nvme-vg/data` |
| Taille logique du pool | **953,63 Gio** |
| Données utilisées du pool | **1,77 %** lors de la capture |
| Métadonnées utilisées | **10,90 %** |
| Volume VM 100 | `vm-100-disk-0`, 32 Gio |
| Volume VM 103 | `vm-103-disk-0`, 32 Gio |

<img width="1020" height="403" alt="image" src="https://github.com/user-attachments/assets/34fdee47-946c-485c-8b1a-81b0384e10fc" />


*Figure 19 — `lvs -a` confirme le thin pool `data` et les disques des VM 100 et 103.*

**Architecture vérifiée :**

```text
/dev/nvme0n1 (953,9 Gio)
└── /dev/nvme0n1p1 (LVM2_member)
    └── PV : /dev/nvme0n1p1
        └── VG : nvme-vg
            └── Thin pool : data (953,63 Gio)
                ├── vm-100-disk-0 (32 Gio) ← ma VM
                └── vm-103-disk-0 (32 Gio) ← autre étudiant
```

> [!WARNING]
> **Ne pas exécuter** `wipefs`, `vgremove`, `pvcreate` ou `vgcreate` sur `/dev/nvme0n1` ou `/dev/nvme0n1p1` de `server238` : le NVMe contient des données de VM existantes. La préparation initiale d'un disque vierge n'a pas été exécutée dans cet atelier.

## ✅ Bilan final

| Contrôle | Commande / preuve | Résultat |
|---|---|---|
| Stockages actifs | `pvesm status` | ✅ |
| VM 100 identifiée | `qm list` | ✅ |
| Disque initial sur `local-lvm` | `qm config 100` (avant) | ✅ |
| Absence de snapshots nommés | `qm listsnapshot 100` | ✅ |
| Arrêt avant migration | `qm status 100` | ✅ |
| Sauvegarde de la VM | `vzdump` + liste des sauvegardes | ✅ |
| Copie du disque vers NVMe | `qm move_disk 100 scsi0 nvme-storage` | ✅ |
| VM fonctionnelle après transfert | `qm start`, `qm status` et Debian | ✅ |
| Volume présent sur NVMe | `pvesm list nvme-storage` | ✅ |
| Ancien disque supprimé | Interface Hardware + `qm config 100` | ✅ |
| Espace source libéré pour la VM 100 | `lvs` : volume absent de `pve` | ✅ |
| Structure LVM documentée | `lsblk`, `pvs`, `vgs`, `lvs -a` | ✅ |
| Nettoyage initial du disque NVMe | Non réalisé : stockage partagé déjà en service | Non applicable |
| Création initiale du thin pool | Non réalisée : déjà existant | Non applicable |

## 🧠 Conclusion personnelle

Cet atelier m'a permis de comprendre l'organisation du stockage sous Proxmox VE et de vérifier le fonctionnement de **LVM-Thin**. J'ai sauvegardé puis migré le disque `scsi0` de **ma VM 100 (Nassimidir)**, de **`local-lvm`** vers **`nvme-storage`**, en conservant la capacité de **32 Gio**. La VM Debian a redémarré après le transfert.

J'ai également corrigé le problème signalé par le professeur : **l'ancien disque `unused0` a été supprimé et l'absence du volume VM 100 dans le VG `pve` a été confirmée avec `lvs`**.

Enfin, les commandes `lsblk`, `pvs`, `vgs` et `lvs` m'ont permis d'analyser le disque NVMe et son thin pool existants, sans intervenir sur les volumes des autres étudiants.

---

<div align="center">

**INF1085 · 5.Storage · 300151504**  
*Documentation basée sur mes commandes et mes propres captures d'écran.*

</div>

