# 💾 Laboratoire – Gestion du stockage et migration VM vers NVMe sous Proxmox VE

## 🖥️ Caractéristiques matérielles de l'hôte (`server239`)

| Paramètre | Valeur |
| :--- | :--- |
| **Serveur / Nœud** | `server239` (CPYTR 2️⃣ - 32 - 🅰️ G7️⃣ - S26) |
| **Numéro de série** | `MXQ1170T6R` |
| **Adresse IP** | `10.7.236.239` |
| **Mémoire RAM** | `64 GB` |
| **Processeurs (CPU)** | `16 cœurs` |
| **Disque système / LVM** | `273.4 GB` (`sda` — `local` / `local-lvm`) |
| **Disque haute performance** | `1 TB NVMe` (`nvme0n1` — `nvme-storage`) |
| **Machine Virtuelle (VMID)** | `300156533` (`Abderraouf`) |

---

## 🎯 Objectif du laboratoire

- Identifier les disques présents dans un système Linux (`lsblk`, `fdisk -l`).
- Comprendre le partitionnement GPT, les systèmes de fichiers et l'architecture **LVM / LVM-Thin** (`PV`, `VG`, `LV`).
- Configurer et vérifier les espaces de stockage dans **Proxmox VE** (`pvesm`).
- Déplacer le disque virtuel d'une machine virtuelle (`300156533`) de `local-lvm` vers `nvme-storage` afin d'améliorer ses performances d'entrées/sorties (I/O).

---

## 🧪 Réponses aux questions de réflexion

1. **Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?**
   - **HDD (Disque dur mécanique) :** Utilise des plateaux magnétiques rotatifs. Offre une grande capacité à faible coût, mais des débits lents et une latence élevée.
   - **SSD SATA :** Utilise de la mémoire flash sans pièces mécaniques. Beaucoup plus rapide et résistant qu'un HDD, mais limité par l'interface SATA (~550 Mo/s max).
   - **SSD NVMe :** Utilise de la mémoire flash connectée directement au bus **PCI Express (PCIe)**. Offre des débits très élevés (plusieurs Go/s) et une latence minimale, idéal pour héberger des machines virtuelles.

![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/5.Storage/300156533/images/1.png?raw=true)

2. **Comment identifier les disques et leurs partitions sous Linux ?**
   - Avec `lsblk` pour afficher l'arborescence des périphériques blocs et leur taille, et `fdisk -l` pour obtenir les détails complets des tables de partitions.

3. **Quel est le rôle d'une partition ?**
   - Une partition permet de diviser logiquement un disque physique en sections distinctes afin d'organiser l'espace de stockage, d'isoler le système d'exploitation des données ou d'attribuer des volumes dédiés à différents usages.

  ![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/5.Storage/300156533/images/2.png?raw=true)

4. **À quoi sert un système de fichiers ?**
   - Un système de fichiers (`ext4`, `xfs`, `ntfs`, `fat32`) structure la manière dont les données sont enregistrées, indexées, lues et organisées sur une partition ou un volume logique.
  
  ![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/5.Storage/300156533/images/3.png?raw=true)

5. **Que signifient les acronymes PV, VG et LV ?**
   - **PV (*Physical Volume*) :** Volume physique représentant un disque ou une partition initialisée pour LVM (ex. `/dev/nvme0n1p1`).
   - **VG (*Volume Group*) :** Groupe de volumes réunissant un ou plusieurs PV dans un pool d'espace commun (ex. `nvme-vg`).
   - **LV (*Logical Volume*) :** Volume logique découpé à l'intérieur d'un VG pour stocker des données ou servir de pool (ex. `data`).

6. **Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?**
   - **LVM-Thin** (*Thin Provisioning*) alloue l'espace disque dynamiquement à la demande plutôt que de réserver immédiatement la totalité de la taille configurée pour chaque VM. Cela optimise l'utilisation de l'espace physique et permet la création rapide de **snapshots** (instantanés).

7. **Quelle commande permet d'afficher les stockages configurés dans Proxmox ?**
   - La commande `pvesm status` permet d'afficher l'état, le type, la capacité totale et l'espace disponible de tous les stockages Proxmox (`local`, `local-lvm`, `nvme-storage`).

  ![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/5.Storage/300156533/images/4.png?raw=true)

8. **Quel est l'avantage d'utiliser un NVMe pour les machines virtuelles ?**
   - Le NVMe réduit considérablement la latence et augmente le nombre d'opérations par seconde (IOPS), ce qui accélère le démarrage des VM, l'installation des systèmes d'exploitation et les accès concurrents de plusieurs machines virtuelles sur le même hôte.

![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/5.Storage/300156533/images/5.png?raw=true)

---

## 🛠️ Procédure de configuration et migration de la VM `300156533`

### Étape 1 : Vérification de l'état initial (avant migration)

Avant de déplacer le disque, on vérifie les stockages actifs sur `server239` ainsi que la configuration actuelle de la VM `300156533` :

```bash
pvesm status
qm config 300156533
