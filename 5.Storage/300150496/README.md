
# 💾 Gestion du stockage sous Proxmox VE (NVMe & LVM)

### Auteur : Medjras Aymen Mohamed Amine
### Numéro étudiant : B300150496
### Environnement : Serveur Proxmox VE (server237)
### Sujet : Configuration du stockage NVMe, création d'un stockage LVM-Thin et migration des machines virtuelles.

## 🎯 1. Objectifs du travail

L'objectif de ce laboratoire est de comprendre le fonctionnement et la gestion du stockage sous Linux et Proxmox VE.

Ce travail consiste à préparer un disque physique NVMe, à créer un espace de stockage LVM-Thin et à déplacer les disques des machines virtuelles du stockage local-lvm vers le nouveau stockage nvme-storage.

Cette configuration permet d'améliorer les performances de stockage des machines virtuelles.

> Les captures présentées dans ce rapport sont des illustrations de référence provenant du rapport initial et non des preuves d'exécution avec mon compte personnel.

## 🛠️ 2. Procédure

### 2.1. Nettoyage du disque NVMe

Le disque NVMe (nvme0n1) contenait une ancienne installation de Proxmox associée au groupe de volumes pve-OLD-810787F6.

Il est nécessaire de supprimer cette ancienne configuration afin de préparer le disque pour sa nouvelle utilisation.

#### Commandes de référence :

```bash
umount /dev/nvme0n1p3
wipefs -a /dev/nvme0n1
vgchange -an pve-OLD-810787F6
vgremove -f pve-OLD-810787F6
wipefs -a /dev/nvme0n1
```

#### Explication :

- umount : démonter la partition.
- vgchange -an : désactiver le groupe de volumes.
- vgremove -f : supprimer l'ancien groupe de volumes.
- wipefs -a : effacer les signatures du disque.

La première tentative de nettoyage échoue parce que le disque est encore utilisé. Après la suppression du groupe de volumes, le nettoyage peut être effectué.

Attention : ces commandes sont destructives. Il faut vérifier le disque concerné et sauvegarder les données avant leur exécution.

#### Illustrations :

<img width="851" height="525" alt="Nettoyage du disque NVMe" src="https://github.com/user-attachments/assets/3314a529-dfa4-42d1-91c4-ed305f3b0576" />

<img width="802" height="480" alt="Suppression de l'ancien volume" src="https://github.com/user-attachments/assets/3b80ecd9-60d7-404d-80b4-4b732db5a916" />

### 2.2. Création du stockage NVMe en LVM-Thin

Après le nettoyage du disque, il faut préparer un groupe de volumes LVM et un pool de stockage Thin.

Le nouveau stockage est nommé nvme-storage.

Une fois le groupe nvme-vg et le pool data créés, la commande suivante permet d'ajouter le stockage à Proxmox.

#### Commande :

```bash
pvesm add lvmthin nvme-storage --vgname nvme-vg --thinpool data --content images,rootdir
```

#### Vérification :

```bash
pvesm status
```

Cette commande permet de vérifier la disponibilité, le type et la capacité des espaces de stockage.

Le résultat attendu est un stockage nvme-storage actif, de type lvmthin, avec une capacité d'environ 953 Go selon le rapport de référence.

#### Illustration :

<img width="941" height="905" alt="Vérification du stockage NVMe" src="https://github.com/user-attachments/assets/7e72100d-a751-47aa-ac1c-cb167af365fd" />

### 2.3. Migration de la machine virtuelle 100

#### Étape 1 : Vérification avant la migration

Avant de déplacer le disque de la machine virtuelle, il faut vérifier son emplacement actuel.

```bash
qm config 100 | grep scsi0
```

Résultat attendu :

```text
scsi0: local-lvm:vm-100-disk-0,size=20G
```

Ce résultat indique que le disque de la machine virtuelle 100 se trouve sur le stockage local-lvm.

#### Étape 2 : Déplacement du disque vers le NVMe

```bash
qm move_disk 100 scsi0 nvme-storage
```

Cette commande permet de transférer le disque virtuel vers le nouveau stockage NVMe.

#### Illustrations :

<img width="825" height="275" alt="Migration du disque virtuel" src="https://github.com/user-attachments/assets/f88d19f3-3864-4c4d-84cf-1ac91d898f64" />

<img width="886" height="462" alt="Progression de la migration" src="https://github.com/user-attachments/assets/75e5fcb8-59c1-43cd-a525-0b18eedf54b6" />

#### Étape 3 : Vérification après la migration

```bash
qm config 100 | grep scsi0
```

Résultat attendu :

```text
scsi0: nvme-storage:vm-100-disk-0,size=20G
```

Ce résultat permet de confirmer que le disque virtuel utilise le nouveau stockage NVMe.

### 2.4. Suppression des anciens disques

Après la migration, Proxmox peut conserver l'ancien disque sous le nom unused0.

Après avoir vérifié le bon fonctionnement de la machine virtuelle et identifié l'ancien disque, il est possible de le supprimer afin de libérer de l'espace.

#### Commande :

```bash
qm set 100 --delete unused0
```

#### Vérification finale :

```bash
lsblk
pvesm status
qm config 100
```

Ces commandes permettent de vérifier les volumes disponibles, l'état du stockage et la configuration de la machine virtuelle.

#### Illustration :

<img width="765" height="857" alt="Vérification finale des volumes" src="https://github.com/user-attachments/assets/f271f35f-8e36-4542-b2a3-6e72c4e4447a" />

## 📊 3. Résultats attendus

- ✅ Nettoyage du disque physique NVMe.
- ✅ Configuration du stockage LVM-Thin.
- ✅ Activation du stockage nvme-storage dans Proxmox.
- ✅ Migration du disque de la machine virtuelle 100.
- ✅ Libération de l'espace sur local-lvm.
- ✅ Amélioration attendue des performances de stockage.

## 📝 4. Conclusion

Ce laboratoire permet de comprendre les différentes étapes de configuration du stockage sous Proxmox VE.

L'utilisation d'un disque NVMe associé à la technologie LVM-Thin permet d'optimiser la gestion de l'espace disque et d'améliorer les performances des machines virtuelles.

Cette procédure permet également de comprendre l'importance des vérifications avant et après une migration de données.

---

**Auteur : Medjras Aymen Mohamed Amine**

**Numéro étudiant : B300150496**

**Collège Boréal**
