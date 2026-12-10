# 5.Storage — Déplacer le disque d’une VM vers le stockage NVMe

**Chouaib Ait Chouaib — 300155045**  
INF1085 — Administration Linux, section 04, groupe 3  
Serveur Proxmox `server239` (`10.7.236.239`) · VM `300155045`

## Objectif

Déplacer le disque de ma VM Ubuntu de `local-lvm` vers `nvme-storage` et vérifier que la VM reste accessible en SSH.

## 1. Identifier le stockage du serveur

Depuis le Shell de `server239`, j’ai exécuté `lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS`. La sortie affiche le SSD `nvme0n1` et sa partition `nvme0n1p1`, marquée `LVM2_member`. Le groupe de volumes `nvme-vg` et son thin pool `data` existaient déjà sur ce serveur partagé. La commande `pvesm status` a renvoyé `command not found` dans mon Shell, alors j’ai continué les vérifications dans l’interface Web.

<img width="1912" height="1135" alt="apres-migration" src="https://github.com/user-attachments/assets/6ba51068-46fc-4c89-bea0-cc95bdc96adf" />

## 2. Vérifier le disque avant le déplacement

Dans **VM 300155045 → Hardware**, la ligne **Hard Disk (scsi0)** affichait `local-lvm:vm-300155045-disk-0` avec une taille de **32 Gio**.

<img width="1917" height="1150" alt="avant-migration" src="https://github.com/user-attachments/assets/0c70114a-983c-4c7a-9d84-510b2ef13934" />

## 3. Déplacer le disque

J’ai sélectionné **Hard Disk (scsi0)**, puis **Disk Action → Move Storage**. J’ai choisi `nvme-storage` comme destination et laissé **Delete source** décoché pour conserver le volume d’origine. Le journal montre que les **32 Gio** ont été copiés en **2 min 15 s** et que la tâche s’est terminée avec **TASK OK**.

<img width="1917" height="1142" alt="migration-task-ok" src="https://github.com/user-attachments/assets/b82199c6-cd62-40a3-a759-9957c2056d18" />

## 4. Vérifier la configuration après le déplacement

Dans **Hardware**, `scsi0` pointe maintenant vers `nvme-storage:vm-300155045-disk-0`. L’ancien volume sur `local-lvm` apparaît comme **Unused Disk 0**.

<img width="942" height="1138" alt="ssh-apres-migration" src="https://github.com/user-attachments/assets/9db7ae79-3ebf-4fd4-98ed-6ba9faa3f56f" />

## 5. Vérifier le volume sur le NVMe

Dans **nvme-storage → VM Disks**, le volume `vm-300155045-disk-0` apparaît au format `raw`, avec une taille de **32 Gio**.

<img width="1262" height="1075" alt="stockage-linux" src="https://github.com/user-attachments/assets/46563921-794d-4694-b10f-c21435b2371e" />

## 6. Tester l’accès à la VM

Depuis PowerShell, j’ai ouvert une nouvelle connexion avec `ssh ubuntu@10.7.236.223`. L’invite `ubuntu@ubuntu300155045:~$` confirme que la VM Ubuntu répond toujours après le déplacement.

<img width="1917" height="1145" alt="volume-nvme" src="https://github.com/user-attachments/assets/1d460eb9-0844-459c-84f9-1548d2d61ba1" />

## Questions de réflexion

1. **Quelle est la différence entre un HDD, un SSD SATA et un SSD NVMe ?** Le HDD utilise des plateaux mécaniques. Le SSD SATA utilise de la mémoire flash et une interface SATA. Un SSD NVMe utilise de la mémoire flash et communique généralement sur PCIe, avec un débit plus élevé et une latence plus faible.
2. **Quel est le rôle d’une partition ?** Elle délimite une portion du disque qui peut servir à un système de fichiers ou à LVM.
3. **À quoi sert un système de fichiers ?** Il organise les fichiers et les répertoires et permet de les lire et de les modifier.
4. **Que signifient PV, VG et LV ?** PV signifie *Physical Volume* (volume physique), VG *Volume Group* (groupe de volumes) et LV *Logical Volume* (volume logique).
5. **Pourquoi utiliser LVM-Thin ?** Le stockage physique est alloué au fur et à mesure des écritures sur les disques virtuels, ce qui permet de partager plus efficacement l’espace du pool.
6. **Quelle commande affiche les stockages Proxmox ?** `pvesm status`.
7. **Quel est l’avantage du NVMe pour les VM ?** Sa faible latence et son débit élevé réduisent le temps d’attente des opérations disque, surtout quand plusieurs VM accèdent au stockage en même temps.


