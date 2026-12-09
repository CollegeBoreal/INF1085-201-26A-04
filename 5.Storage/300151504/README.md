# INF1085 — Atelier 5.Storage

### Migration de disque virtuel vers NVMe sous Proxmox VE


**Nassim Idir — 300151504**  
Collège Boréal · INF1085-201-26A-04 · Nœud `server238`  
**Travaux réalisés : 18 novembre et 2 décembre 2026**



---

> [!IMPORTANT]
> Ce laboratoire porte sur **ma VM 100 (Nassimidir)**. Le stockage NVMe était déjà configuré sur ce serveur partagé au début de l’intervention. Aucun nettoyage destructif du NVMe ni recréation du groupe `nvme-vg` n’a été effectué : il héberge aussi la VM 103.

## Objectif

Vérifier les stockages disponibles dans Proxmox VE, identifier le disque d'une machine virtuelle et, si nécessaire, le déplacer vers `nvme-storage` en conservant les preuves des opérations.

## Partie A — Préparation du stockage NVMe (documentation du groupe)

Le stockage NVMe du serveur `server238` était déjà opérationnel au début de mon intervention. La procédure ci-dessous décrit sa préparation initiale d’après le [rapport du collègue 300151834](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/5.Storage/300151834/README.md). Je ne l’ai pas réexécutée.

> [!WARNING]
> Les commandes de nettoyage et de création ci-dessous ne doivent être utilisées que sur un disque vierge dédié, après validation de l’administrateur. Ne pas les exécuter sur le NVMe actuellement en service.

### A.1 Identification du disque

```bash
lsblk
wipefs --no-act /dev/nvme0n1
```

Le disque NVMe a une capacité de 953,9 Gio.

### A.2 Nettoyage et partitionnement (procédure de référence)

```bash
wipefs -a /dev/nvme0n1
fdisk /dev/nvme0n1
```

Dans `fdisk`, `g` prépare une table GPT, `n` crée la partition, `p` permet de vérifier et `w` enregistre les modifications. La partition obtenue est `/dev/nvme0n1p1`.

### A.3 Création de LVM-Thin

```bash
pvcreate /dev/nvme0n1p1
vgcreate nvme-vg /dev/nvme0n1p1
lvcreate -l 100%FREE -T nvme-vg/data
```

### A.4 Déclaration dans Proxmox

```bash
pvesm add lvmthin nvme-storage --vgname nvme-vg --thinpool data --content images,rootdir
```

Les sept captures historiques de cette préparation sont consultables dans le [rapport du collègue](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/5.Storage/300151834/README.md). Elles n’ont pas pu être téléchargées dans cette archive. Les figures 1 à 19 ci-dessous proviennent de mon propre rapport et documentent le stockage existant et ma migration individuelle.

---

## Partie B — Migration individuelle de la VM 100

## 1. Vérification des stockages existants

Commande exécutée dans le Shell du nœud Proxmox :

```bash
pvesm status
```

Le résultat confirme que les stockages `local`, `local-lvm` et `nvme-storage` sont **actifs**. `nvme-storage` est de type `lvmthin` et son utilisation était d'environ **0,82 %** lors de la capture.
**Figure 1 — Sortie de `pvesm status` sur `server238`.**

![Capture du laboratoire](images/01-stockages.png)

## 2. Identification de la VM

La commande suivante a permis de lister les machines virtuelles du nœud :

```bash
qm list
```

La VM personnelle **100 — Nassimidir** est en état `running`, avec **2048 Mo de RAM** et un disque de démarrage annoncé de **32 Go**. La liste montre également d’autres VM présentes sur le nœud partagé ; aucune d’elles ne doit être modifiée pour cet atelier.

**Figure 2 — Liste des VM sur `server238` avec la VM 100 en cours d’exécution.**

![Capture du laboratoire](images/02-liste-vm.png)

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

**Figure 3 — `qm config 100` : disque `scsi0` situé sur `local-lvm` avant migration.**

![Capture du laboratoire](images/03-configuration-initiale.png)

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
**Figure 4 — Vérification de l’absence de snapshots nommés avant la migration du disque.**

![Capture du laboratoire](images/04-snapshots.png)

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
**Figure 5 — Arrêt propre de la VM 100 et confirmation de l’état `stopped`.**

![Capture du laboratoire](images/05-arret-vm.png)

## 6. Vérification des sauvegardes

Commande exécutée :

```bash
pvesm list local --content backup
```

La sortie affiche uniquement les en-têtes, sans entrée de sauvegarde : **aucune sauvegarde n’est listée sur le stockage `local`**. Cela ne permet pas d’exclure une sauvegarde sur un autre emplacement.

**Figure 6 — Aucune sauvegarde présente dans la liste retournée pour `local`.**

![Capture du laboratoire](images/06-sauvegardes-existantes.png)

**Précaution avant migration :** vérifier les espaces et possibilités de sauvegarde sur le serveur partagé avant toute modification du disque.

## 7. Espace disponible pour une sauvegarde

Commande exécutée :

```bash
df -h /var/lib/vz
```

Résultat constaté : le système de fichiers `/dev/mapper/pve-root` présente **77 Go** au total, **9,5 Go** utilisés et **63 Go** disponibles (14 % d'utilisation). Cette vérification indique une capacité potentiellement suffisante pour sauvegarder le disque virtuel de 32 Go, sous réserve de l'espace nécessaire au système, des autres utilisateurs et de l'autorisation de l'administrateur.
**Figure 7 — Vérification de l'espace disponible sur `/var/lib/vz` avant migration.**

![Capture du laboratoire](images/07-espace-disponible.png)

## 8. Sauvegarde préalable de la VM 100

La VM étant arrêtée, une sauvegarde compressée a été réalisée sur le stockage `local` :

```bash
vzdump 100 --storage local --mode stop --compress zstd
```

Le journal confirme **`Backup job finished successfully`**. Le disque source est de **32 Gio** ; l'archive compressée est d'environ **3,64 Gio**.
**Figure 8 — Sauvegarde `vzdump` terminée sans erreur.**

![Capture du laboratoire](images/08-sauvegarde.png)

La présence de l'archive est ensuite confirmée par :

```bash
pvesm list local --content backup
```

L'archive `vzdump-qemu-100-2026_11_18-12_12_25.vma.zst` apparaît pour la VM **100**.

**Figure 9 — Vérification de la présence du fichier de sauvegarde dans `local`.**

![Capture du laboratoire](images/09-archive-sauvegarde.png)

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

**Figure 10 — Transfert à 100 % et nouvelle configuration de `scsi0` sur NVMe.**

![Capture du laboratoire](images/10-migration.png)

## 10. Vérifications après déplacement

### 10.1 Redémarrage de la VM 100

```bash
qm start 100
qm status 100
```

La commande `qm status 100` retourne **`status: running`**, confirmant que la VM s'est relancée après la migration.
**Figure 11 — Démarrage et état `running` après le déplacement du disque.**

![Capture du laboratoire](images/11-redemarrage.png)

### 10.2 Contrôle du disque depuis Debian

Dans le terminal de Debian :

```bash
lsblk
```

Le système invité identifie un disque `sda` de **32 Gio**, contenant notamment une partition racine et une partition de swap. Cela confirme que le système invité reconnaît son disque ; la commande `lsblk` ne permet pas, à elle seule, de déterminer le stockage physique Proxmox sous-jacent.
**Figure 12 — Structure du disque virtuel de 32 Gio depuis la VM Debian.**

![Capture du laboratoire](images/12-debian.png)

### 10.3 Vérification des volumes du stockage NVMe

Dans le Shell Proxmox :

```bash
pvesm list nvme-storage
```

Le résultat liste le volume **`nvme-storage:vm-100-disk-0`**, de taille **34 359 738 368 octets (32 Gio)** pour la VM 100. Un autre volume apparaît pour la VM 103, qui n'est pas concernée par cet atelier.

**Figure 13 — Confirmation de la présence du disque de la VM 100 sur `nvme-storage`.**

![Capture du laboratoire](images/13-disque-nvme.png)

## 11. Libération de l'ancien disque `local-lvm`

Après le déplacement, Proxmox avait conservé l'ancien volume sous `unused0`. Cela empêchait de considérer le stockage source comme libéré pour la VM 100.

### 11.1 Avant correction

La page **VM 100 → Hardware** montrait simultanément :

```text
Hard Disk (scsi0) : nvme-storage:vm-100-disk-0
Unused Disk 0    : local-lvm:vm-100-disk-0
```

**Figure 14 — Disque de démarrage sur NVMe et ancien disque `unused0` toujours référencé dans `local-lvm`.**

![Capture du laboratoire](images/14-unused0-avant.png)

### 11.2 Suppression de l'ancien volume inutilisé

Après contrôle du démarrage Debian et de la sauvegarde, j'ai sélectionné **Unused Disk 0** dans l'interface Proxmox et utilisé l'action de suppression. Le disque système `scsi0` sur NVMe n'a pas été touché.

**Figure 15 — Après correction, la ligne `Unused Disk 0` a disparu ; le disque principal reste sur `nvme-storage`.**

![Capture du laboratoire](images/15-unused0-apres.png)

### 11.3 Vérification réelle avec `qm config` et `lvs`

```bash
qm config 100
lvs
```

La configuration de la VM indique uniquement le disque principal :

```text
scsi0: nvme-storage:vm-100-disk-0,iothread=1,size=32G
```

La liste des volumes logiques montre `vm-100-disk-0` dans **`nvme-vg`**, mais **plus dans `pve`**. Les volumes des autres VM ne sont pas concernés par cette suppression.

**Figure 16 — Preuve de la libération : aucun `vm-100-disk-0` n'est présent dans le VG `pve`, tandis que celui du VG `nvme-vg` est présent.**

![Capture du laboratoire](images/16-verification-lvs.png)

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

**Figure 17 — `lsblk` : disque NVMe, partition LVM et volumes des machines virtuelles.**

![Capture du laboratoire](images/17-disques-physiques.png)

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

**Figure 18 — `pvs` et `vgs` identifient les volumes physiques et les groupes `nvme-vg` et `pve`.**

![Capture du laboratoire](images/18-pv-vg.png)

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

**Figure 19 — `lvs -a` confirme le thin pool `data` et les disques des VM 100 et 103.**

![Capture du laboratoire](images/19-thin-pool.png)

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

## Bilan final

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

## Conclusion personnelle

Cet atelier m'a permis de comprendre l'organisation du stockage sous Proxmox VE et de vérifier le fonctionnement de **LVM-Thin**. J'ai sauvegardé puis migré le disque `scsi0` de **ma VM 100 (Nassimidir)**, de **`local-lvm`** vers **`nvme-storage`**, en conservant la capacité de **32 Gio**. La VM Debian a redémarré après le transfert.

J'ai également corrigé le problème signalé par le professeur : **l'ancien disque `unused0` a été supprimé et l'absence du volume VM 100 dans le VG `pve` a été confirmée avec `lvs`**.

Enfin, les commandes `lsblk`, `pvs`, `vgs` et `lvs` m'ont permis d'analyser le disque NVMe et son thin pool existants, sans intervenir sur les volumes des autres étudiants.

---

**INF1085 · 5.Storage · 300151504**  
*Documentation basée sur mes commandes et mes propres captures d'écran.*
