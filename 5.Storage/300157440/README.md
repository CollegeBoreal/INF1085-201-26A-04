# Introduction au stockage sous Linux et Proxmox VE

**Cours :** INF1085 — 5.Storage  
**Matricule :** 300157440  
**Date :** 2 décembre 2026  
**Serveur :** server1 (10.7.236.240)  
**VM :** 106 — debian-300157440

## 1. Objectif

Comprendre l'organisation du stockage Linux et LVM, puis déplacer le disque de ma machine virtuelle vers le stockage NVMe et vérifier son fonctionnement.

## Partie A — Vérification du stockage partagé

### 2. Identification des disques

Depuis PowerShell, je me suis connecté au serveur avec mon compte personnel.

```powershell
ssh -i "$HOME\.ssh\id_ed25519_boreal" -o IdentitiesOnly=yes B300157440@10.7.236.240
```

```bash
whoami
hostname
lsblk
lsblk -f
```

| Élément | Valeur observée |
|---|---|
| Disque principal | sda — 273,4 Gio |
| Partition LVM principale | sda3 — 272,4 Gio |
| Volume système | pve-root — 78,1 Gio, ext4 |
| Disque NVMe | nvme0n1 — 953,9 Gio |
| Partition NVMe | nvme0n1p1 — 953,9 Gio, LVM2 |
| Groupe de volumes NVMe | nvme-vg |
| Thin pool | data — 953,6 Gio |

![Identification des disques](images/01-disques.png)

![Volumes et systèmes de fichiers](images/02-volumes.png)

### 3. Organisation LVM et limites de la session

Le stockage NVMe était déjà préparé sur le serveur partagé. Il contenait des disques de plusieurs VM. Je n'ai donc pas recréé les partitions, ni exécuté de commande de formatage.

La préparation théorique suit l'ordre suivant : partition, volume physique (PV), groupe de volumes (VG), pool LVM-Thin, puis ajout du stockage dans Proxmox.

Les commandes `pvs`, `vgs`, `lvs`, `pvesm status`, `qm` et `sudo` n'étaient pas disponibles dans ma session Linux (`command not found`). J'ai utilisé les informations de `lsblk` et l'interface Web Proxmox pour poursuivre le laboratoire. Je ne présente pas la création du stockage partagé comme une opération réalisée individuellement aujourd'hui.

![Limites de la session](images/03-commandes.png)

## Partie B — Déplacement individuel de la VM 106

### 4. Configuration initiale

Dans Proxmox, j'ai sélectionné la VM 106, puis Hardware. Le disque `scsi0` était sur `local-lvm:vm-106-disk-0` et avait une taille de 32 Gio.

![Disque avant déplacement](images/04-avant.png)

### 5. Déplacement du disque

Dans Hardware, j'ai sélectionné Hard Disk (scsi0), puis Disk Action → Move Storage. J'ai choisi `nvme-storage` et laissé Delete source décoché pour conserver l'ancien disque.

Le stockage NVMe affichait 957,81 GB disponibles avant le transfert.

![Sélection du stockage](images/05-stockage.png)

Le journal indique un transfert de 32 Gio sur 32 Gio (100 %) en 1 minute et 15 secondes, puis `Completed successfully` et `TASK OK`.

![Transfert réussi](images/06-transfert.png)

### 6. Vérification après déplacement

| Paramètre | Avant | Après |
|---|---|---|
| Disque actif | scsi0 | scsi0 |
| Stockage | local-lvm | nvme-storage |
| Taille | 32 Gio | 32 Gio |
| Ancien disque | Actif | Conservé comme unused0 |

La configuration Hardware confirme que le disque actif est `nvme-storage:vm-106-disk-0`. L'ancien disque est conservé et n'est plus attaché comme disque actif.

![Configuration après déplacement](images/07-apres.png)

### 7. Vérification de Debian

```powershell
ssh b300157440@10.7.236.230
```

```bash
hostname
lsblk
df -h
ip a
```

| Vérification | Résultat |
|---|---|
| Nom du système | debian |
| Disque virtuel | sda — 32 Gio |
| Partition principale | /dev/sda1 — montée sur / |
| Espace utilisé | 5,1 Gio (19 %) |
| Espace disponible | 24 Gio |
| Adresse IPv4 | 10.7.236.230/23 |
| Connexion SSH | Réussie |

Le disque reste visible sous le nom sda dans Debian, car il s'agit d'un disque virtuel SCSI. Le stockage physique est géré par Proxmox.

![Vérification Debian](images/08-debian.png)

## 8. Questions de réflexion

**1. Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?**

Un HDD utilise des plateaux mécaniques. Un SSD SATA utilise de la mémoire flash et l'interface SATA. Un SSD NVMe utilise généralement PCI Express, avec une latence plus faible et un débit plus élevé.

**2. Quel est le rôle d'une partition ?**

Une partition divise un disque en zones logiques pour organiser les données ou accueillir un système de fichiers, du swap ou un volume LVM.

**3. À quoi sert un système de fichiers ?**

Il organise les fichiers et les répertoires sur un espace de stockage. Exemples : ext4, XFS et FAT32.

**4. Que signifient les acronymes PV, VG et LV ?**

PV : Physical Volume (volume physique). VG : Volume Group (groupe de volumes). LV : Logical Volume (volume logique).

**5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?**

LVM-Thin alloue l'espace physique au fur et à mesure de l'écriture des données et permet notamment les snapshots. Il faut surveiller l'espace disponible du pool.

**6. Quelle commande permet d'afficher les stockages configurés dans Proxmox ?**

```bash
pvesm status
```

Cette commande n'était pas accessible dans ma session. J'ai vérifié le stockage depuis l'interface Web.

**7. Quel est l'avantage d'utiliser un NVMe pour les machines virtuelles ?**

Il peut accélérer les lectures et écritures, réduire la latence et améliorer la réactivité des VM. Aucun benchmark n'a été réalisé dans ce laboratoire.

## 9. Conclusion

Le disque de ma VM 106 a été déplacé de local-lvm vers nvme-storage avec succès. La configuration Proxmox et la connexion SSH à Debian confirment que la VM fonctionne après le transfert. L'ancien disque a été conservé par sécurité. Le stockage partagé n'a pas été reformaté ni recréé.
