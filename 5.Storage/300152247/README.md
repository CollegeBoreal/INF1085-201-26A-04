# LAB — MIGRATION D’UNE VM VERS UN STOCKAGE NVMe

**Auteur** · Aniss  
**Identifiant** · `B300152247`  
**Environnement** · Proxmox VE 9.2.2

| Élément | Configuration du laboratoire |
|---|---|
| Nœud Proxmox | `server238` |
| Interface Proxmox | `https://10.7.236.235:8006` |
| Machine virtuelle | `101 (AnissCh)` |
| Système invité | Debian 13 |
| Adresse IP de la VM | `10.7.236.216/23` |
| Stockage de destination | `nvme-storage` — LVM-Thin |

## 🎯 1. OBJECTIF

Déplacer le disque de la VM `101` vers le stockage NVMe `nvme-storage`. Après la migration, vérifier que Proxmox indique le nouvel emplacement du disque et que la VM reste opérationnelle.

## 💽 2. ORGANISATION DU STOCKAGE

Un **HDD** utilise des plateaux mécaniques. Un **SSD SATA** utilise de la mémoire flash avec une interface SATA. Un **SSD NVMe** utilise de la mémoire flash et communique via PCI Express, ce qui permet généralement une latence plus faible et un débit plus élevé.

Une **partition** délimite une partie d’un disque. Un **système de fichiers**, comme ext4, organise les fichiers dans un espace de stockage. Avec **LVM**, on peut utiliser une partition comme volume physique, puis gérer l’espace sous forme de volumes logiques.

| Terme | Rôle |
|---|---|
| **PV** — Physical Volume | Disque ou partition mis à la disposition de LVM |
| **VG** — Volume Group | Groupe qui rassemble l’espace d’un ou plusieurs PV |
| **LV** — Logical Volume | Volume logique créé dans un VG |
| **Thin Pool** | Espace partagé qui alloue des blocs aux disques virtuels à mesure qu’ils sont écrits |

Dans Proxmox, `local` est généralement un stockage de type **Directory** pour les ISO, les sauvegardes et les modèles. `local-lvm` et `nvme-storage` sont des stockages **LVM-Thin** destinés aux disques de VM et aux volumes de conteneurs dans ce laboratoire.

## 🛠️ 3. PROCÉDURE ET PREUVES

### 3.1. Identifier le NVMe et vérifier le stockage

Exécuter les commandes dans le **Shell du nœud Proxmox `server238`**.

```bash
lsblk
fdisk -l
blkid
pvs
vgs
lvs
pvesm status
```

`lsblk` et `fdisk -l` permettent de repérer le NVMe et ses partitions. Les commandes `pvs`, `vgs` et `lvs` montrent la configuration LVM. `pvesm status` permet de vérifier que `nvme-storage` est disponible avant la migration.

> Si `nvme-storage` est déjà actif, l’utiliser directement. Si le stockage est absent, sa création nécessite un disque ou une partition NVMe disponible et autorisé par le professeur. Les noms `/dev/nvme0n1p1` et `nvme-vg` proviennent de l’exemple de cours et doivent être confirmés sur le nœud.

### 3.2. Identifier la VM et son disque actuel

```bash
qm list
qm config 101
```

Repérer la VM **101 (AnissCh)**, puis relever l’identifiant du disque et son stockage. Le cours utilise `scsi0` comme exemple.

**Preuve à ajouter** · Capture de `qm config 101` montrant le disque avant le déplacement.

![Configuration du disque avant la migration](images/01-avant-migration.png)

### 3.3. Déplacer le disque vers le NVMe

Si `qm config 101` confirme que le disque à déplacer est `scsi0`, exécuter cette commande. Si le disque porte un autre identifiant, utiliser celui affiché dans la configuration.

```bash
qm move_disk 101 scsi0 nvme-storage
```

Attendre la fin de la tâche et vérifier qu’elle se termine avec le statut **OK**.

**Preuve à ajouter** · Capture de la tâche terminée dans Proxmox.

![Résultat de la tâche de migration](images/02-migration.png)

### 3.4. Vérifier le nouvel emplacement et le fonctionnement de la VM

```bash
qm config 101
pvesm list nvme-storage
qm status 101
```

La ligne du disque dans `qm config 101` doit commencer par `scsi0: nvme-storage:` si le disque déplacé est `scsi0`. Le volume de la VM `101` doit également apparaître dans `pvesm list nvme-storage`.

Pour vérifier que le service hébergé répond toujours, ouvrir [AnissPedia](http://10.7.236.216/mediawiki/) depuis le réseau du laboratoire.

**Preuve à ajouter** · Capture montrant le disque de la VM `101` sur `nvme-storage`.

![Configuration du disque après la migration](images/03-apres-migration.png)

## ✅ 4. RÉSULTATS À VALIDER

<img width="726" height="827" alt="image" src="https://github.com/user-attachments/assets/9121b27d-4bfd-4b5a-9e3a-1f86a14a74ae" />


- [ ] La VM `101 (AnissCh)` et son disque ont été identifiés.
- [ ] `nvme-storage` est actif dans Proxmox.
- [ ] La tâche de migration s’est terminée avec le statut **OK**.
- [ ] La configuration de la VM et la liste du stockage confirment le nouvel emplacement.
- [ ] La VM fonctionne et AnissPedia répond depuis le navigateur.
