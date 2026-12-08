# 💾 Laboratoire 5 – Gestion du stockage et migration vers le NVMe

## 1. Informations générales

| Information | Description |
|---|---|
| Nom et prénom | Siham Ighmouracene |
| Numéro étudiant | 300153605 |
| Cours | INF1085 – Administration Linux |
| Serveur | server239 |
| Adresse IP du serveur | 10.7.236.239 |
| Version | Proxmox VE 9.2.2 |
| Machine virtuelle principale | 100 – SihamIghmouracene |
| Système d'exploitation | Debian 13 |

## 2. Objectifs du laboratoire

- Identifier les disques physiques du serveur.
- Comprendre le fonctionnement des partitions et de LVM.
- Vérifier la configuration du stockage NVMe.
- Déplacer le disque de ma machine virtuelle vers le NVMe.
- Libérer l'ancien espace occupé sur local-lvm.
- Vérifier le fonctionnement de la machine virtuelle après la migration.

## 3. Identification des disques physiques

Je me suis connectée au serveur Proxmox et j'ai exécuté la commande suivante :

```bash
lsblk
```

Les disques identifiés sont :

| Disque | Capacité | Utilisation |
|---|---|---|
| sda | 273,4 Gio | Système Proxmox et stockage local |
| nvme0n1 | 953,9 Gio | Stockage NVMe des machines virtuelles |

Le disque NVMe possède une partition appelée `/dev/nvme0n1p1`.

![Identification des disques](images/01-disques.png)

## 4. Vérification du stockage LVM

J'ai utilisé les commandes suivantes :

```bash
pvs
vgs
lvs
pvesm status
```

| Commande | Utilité |
|---|---|
| pvs | Afficher les volumes physiques |
| vgs | Afficher les groupes de volumes |
| lvs | Afficher les volumes logiques |
| pvesm status | Afficher les stockages Proxmox |

### Résultats obtenus

| Élément | Résultat |
|---|---|
| Physical Volume (PV) | /dev/nvme0n1p1 |
| Volume Group (VG) | nvme-vg |
| Thin Pool | data |
| Capacité du Thin Pool | 953,63 Gio |
| Stockage Proxmox | nvme-storage |
| Type | LVM-Thin |
| État | Actif |

Le stockage NVMe avait déjà été configuré sur notre serveur partagé.

Je n'ai donc pas recréé les partitions ni les volumes existants afin de protéger les données des autres étudiants.

![Vérification LVM](images/02-lvm.png)

### Architecture du stockage NVMe

```text
Disque physique : nvme0n1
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
Stockage : nvme-storage
          |
          v
Disques des machines virtuelles
```

## 5. Identification de ma machine virtuelle

J'ai exécuté la commande suivante :

```bash
qm list
```

Cette commande permet d'afficher les machines virtuelles présentes sur le serveur.

| Information | Valeur |
|---|---|
| Identifiant de la VM | 100 |
| Nom | SihamIghmouracene |
| Système | Debian 13 |
| RAM | 2 Gio |
| Disque | 20 Gio |
| État | Running |

![Liste des machines virtuelles](images/03-liste-vm.png)

## 6. Vérification du stockage avant la migration

Pour connaître la configuration initiale de ma machine virtuelle, j'ai exécuté :

```bash
qm config 100
```

Résultat :

```text
scsi0: local-lvm:vm-100-disk-2,size=20G
```

Cette configuration indique que le disque principal de ma machine virtuelle était hébergé sur le stockage local-lvm.

![Configuration initiale](images/04-vm100-avant.png)

## 7. Migration du disque vers le NVMe

Pour déplacer le disque de ma machine virtuelle, j'ai exécuté :

```bash
qm move_disk 100 scsi0 nvme-storage
```

| Élément | Signification |
|---|---|
| qm | Gestionnaire des machines virtuelles |
| move_disk | Déplacement d'un disque virtuel |
| 100 | Identifiant de ma machine virtuelle |
| scsi0 | Disque principal |
| nvme-storage | Stockage de destination |

Le transfert du disque de 20 Gio a atteint 100 % en 1 minute et 40 secondes.

Le message `Completed successfully` confirme que la migration a réussi.

La machine virtuelle est restée en fonctionnement pendant le transfert.

Proxmox a conservé l'ancien disque sous le nom `unused2`. Cette ancienne copie devait ensuite être supprimée pour libérer l'espace sur local-lvm.

![Transfert du disque](images/05-vm100-transfert.png)

## 8. Vérification après la migration

J'ai exécuté les commandes suivantes :

```bash
qm config 100
qm status 100
pvesm list nvme-storage
```

La nouvelle configuration du disque est :

```text
scsi0: nvme-storage:vm-100-disk-0,size=20G
```

État de la machine virtuelle :

```text
status: running
```

Ces résultats confirment que le disque principal utilise maintenant le stockage NVMe et que la machine virtuelle est toujours en fonctionnement.

![Vérification du transfert](images/06-vm100-verification.png)

### Vérification de Debian

Dans la console de ma machine virtuelle, j'ai exécuté :

```bash
lsblk
df -h
```

Le système reconnaît correctement le disque de 20 Gio et la partition principale dispose d'environ 17 Gio d'espace disponible.

![Vérification Debian](images/07-debian.png)

## 9. Libération de l'ancien stockage local-lvm

### 9.1. Identification des anciens disques

Le 8 décembre 2026, j'ai vérifié la configuration matérielle de ma machine virtuelle dans l'interface Proxmox.

J'ai constaté que trois anciens disques inutilisés étaient encore présents sur local-lvm.

| Disque | Stockage | Action |
|---|---|---|
| scsi0 | nvme-storage:vm-100-disk-0 | Conserver |
| unused0 | local-lvm:vm-100-disk-0 | Supprimer |
| unused1 | local-lvm:vm-100-disk-1 | Supprimer |
| unused2 | local-lvm:vm-100-disk-2 | Supprimer |

![Avant suppression](images/08-avant-suppression.png)

### 9.2. Suppression des anciens disques

Depuis l'interface graphique de Proxmox, j'ai réalisé les opérations suivantes :

1. Sélection de la machine virtuelle 100.
2. Ouverture de l'onglet Matériel.
3. Sélection des disques inutilisés.
4. Suppression des anciens disques.
5. Vérification de la configuration matérielle.

Les trois anciens disques ont été supprimés.

Le disque principal `scsi0` de 20 Gio a été conservé sur nvme-storage.

![Après suppression](images/09-apres-suppression.png)

### 9.3. Vérification de la deuxième machine virtuelle

J'ai également vérifié ma deuxième machine virtuelle, portant l'identifiant 101.

Son disque principal de 32 Gio était déjà hébergé sur nvme-storage.

Cependant, un ancien disque inutilisé occupait encore de l'espace sur local-lvm :

```text
local-lvm:vm-101-disk-0
```

J'ai supprimé uniquement cet ancien disque inutilisé.

Le disque principal de la VM 101 a été conservé sur le NVMe.

Cette machine virtuelle reste arrêtée, car je ne l'utilise pas actuellement. Son fonctionnement après la suppression n'a pas été testé.

### 9.4. Vérification de la libération de local-lvm

Pour vérifier la suppression des anciens volumes, j'ai utilisé l'interface suivante :

```text
server239
    → local-lvm
        → Disques de machine virtuelle
```

La liste des disques confirme qu'aucun volume appartenant à mes machines virtuelles 100 et 101 ne reste sur local-lvm.

Les disques appartenant aux autres étudiants ont été conservés.

![Local LVM libéré](images/10-local-lvm-libere.png)

**Résultat : le stockage local-lvm est libéré pour mes deux machines virtuelles.**

### 9.5. Vérification du stockage NVMe

J'ai ensuite consulté :

```text
server239
    → nvme-storage
        → Disques de machine virtuelle
```

Les deux disques principaux sont toujours présents sur le stockage NVMe.

| Machine virtuelle | Volume | Taille |
|---|---|---|
| VM 100 | vm-100-disk-0 | 20 Gio |
| VM 101 | vm-101-disk-0 | 32 Gio |

![Stockage NVMe](images/11-nvme-storage.png)

## 10. Vérification finale du fonctionnement de Debian

Après la suppression des anciens disques, je me suis connectée à la console de ma machine virtuelle 100.

J'ai exécuté la commande suivante :

```bash
df -h
```

### Résultat obtenu

| Élément | Résultat |
|---|---|
| Partition principale | /dev/sda1 |
| Taille | 19 Gio |
| Espace utilisé | 1,3 Gio |
| Espace disponible | 17 Gio |
| Pourcentage utilisé | 8 % |
| Point de montage | / |

![Vérification finale de Debian](images/12-debian-verification.png)

La machine virtuelle Debian fonctionne correctement après la migration et la suppression des anciens disques.

## 11. Comparaison avant et après

### Avant la migration

```text
Disque physique : sda
          |
          v
Stockage : local-lvm
          |
          v
VM 100 – 20 Gio
```

### Après la migration et la libération du stockage

```text
Disque physique : nvme0n1
          |
          v
Volume Group : nvme-vg
          |
          v
Stockage : nvme-storage
          |
          +-- VM 100 – 20 Gio
          |
          +-- VM 101 – 32 Gio
```

| Vérification | Avant | Après |
|---|---|---|
| Disque principal VM 100 | local-lvm | nvme-storage |
| Anciens disques VM 100 | Présents | Supprimés |
| Ancien disque VM 101 | Présent | Supprimé |
| Local-lvm pour mes VM | Occupé | Libéré |
| Fonctionnement VM 100 | Opérationnelle | Opérationnelle |

## 12. Questions de réflexion

### 1. Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?

Le HDD utilise des composants mécaniques pour enregistrer les données. Il est généralement moins rapide.

Le SSD SATA utilise une mémoire flash et ne possède pas de composants mécaniques. Il est plus rapide qu'un HDD.

Le SSD NVMe utilise une connexion PCI Express qui permet d'obtenir de meilleures performances et un accès plus rapide aux données.

### 2. Quel est le rôle d'une partition ?

Une partition permet de diviser un disque physique en plusieurs espaces afin de mieux organiser les données et les systèmes de fichiers.

### 3. À quoi sert un système de fichiers ?

Un système de fichiers permet d'organiser, d'enregistrer et de retrouver les fichiers et les dossiers sur un support de stockage.

Exemples : ext4, NTFS et XFS.

### 4. Que signifient les acronymes PV, VG et LV ?

- **PV (Physical Volume)** : volume physique utilisé par LVM.
- **VG (Volume Group)** : groupe qui rassemble les volumes physiques.
- **LV (Logical Volume)** : volume logique créé dans un groupe de volumes.

### 5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?

LVM-Thin permet d'utiliser progressivement l'espace de stockage selon les besoins réels des machines virtuelles.

Cette méthode permet une meilleure gestion de l'espace disponible et facilite la création des instantanés.

### 6. Quelle commande permet d'afficher les stockages configurés dans Proxmox ?

```bash
pvesm status
```

Cette commande affiche le type, l'état, la capacité et l'utilisation des différents stockages.

### 7. Quel est l'avantage d'utiliser un NVMe pour les machines virtuelles ?

Le NVMe offre une meilleure vitesse de lecture et d'écriture ainsi qu'un temps d'accès plus rapide.

Il permet d'améliorer les performances des machines virtuelles et de libérer de l'espace sur le stockage local.

## 13. Résultats obtenus

- [x] Identification des disques physiques.
- [x] Identification de la partition NVMe.
- [x] Vérification des volumes PV, VG et LV.
- [x] Vérification du stockage LVM-Thin.
- [x] Identification de la machine virtuelle.
- [x] Migration du disque vers nvme-storage.
- [x] Vérification de la configuration après migration.
- [x] Suppression des anciens disques inutilisés.
- [x] Libération de local-lvm pour les VM 100 et 101.
- [x] Conservation des disques principaux sur nvme-storage.
- [x] Conservation des disques des autres étudiants.
- [x] Vérification du fonctionnement de la VM 100 après suppression.

## 14. Conclusion

Ce laboratoire m'a permis de mieux comprendre la gestion du stockage sous Linux et Proxmox VE, notamment les partitions, les volumes physiques, les groupes de volumes et LVM-Thin.

J'ai réussi à déplacer le disque principal de ma machine virtuelle Debian vers le stockage NVMe sans arrêter la machine.

J'ai également supprimé les anciens disques inutilisés de mes machines virtuelles 100 et 101 afin de libérer l'espace occupé sur local-lvm.

Les vérifications finales confirment que mes deux disques principaux sont présents sur nvme-storage et que ma machine virtuelle 100 fonctionne correctement.

Les objectifs du laboratoire concernant la migration et la libération du stockage ont été atteints.
