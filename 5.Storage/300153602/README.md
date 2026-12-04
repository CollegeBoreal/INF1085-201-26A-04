# Stockage Linux et migration d’un disque de VM

## Questions de réflexion

1. Un HDD utilise des plateaux mécaniques. Un SSD SATA utilise de la mémoire flash via SATA. Un SSD NVMe utilise la mémoire flash avec un protocole adapté à PCIe.
2. Une partition définit une zone du disque qu’on peut gérer séparément.
3. Un système de fichiers organise les dossiers, les fichiers et leurs métadonnées.
4. PV signifie volume physique, VG groupe de volumes et LV volume logique. Un VG rassemble un ou plusieurs PV pour allouer de l’espace aux LV.
5. LVM-Thin alloue l’espace physique au fur et à mesure des écritures et permet les instantanés.
6. `pvesm status` affiche les stockages déclarés dans Proxmox.
7. Un NVMe réduit généralement la latence et augmente le débit lorsque plusieurs VM accèdent au stockage.

## Vérification du stockage sur server238

Le 3 décembre 2026, j’ai consulté le résumé de `nvme-storage` dans Proxmox.

| Élément | Valeur observée |
| --- | --- |
| Nœud | `server238` |
| Stockage | `nvme-storage` |
| Type | LVM-Thin |
| État | Activé et actif |
| Contenu autorisé | Images disque et conteneurs |
| Utilisation | 52,53 Go sur 1,02 To (5,13 %) |

## Migration du disque de la VM 107

Dans **Hardware** sur `server238`, j’ai sélectionné le disque `scsi0` de la VM 107, puis **Disk Action → Move Storage**. La destination était `nvme-storage`. L’option **Delete source** est restée décochée.

| Vérification | Résultat observé |
| --- | --- |
| Disque actif avant migration | `scsi0: local-lvm:vm-107-disk-0` (32 Gio) |
| Tâche Proxmox | `VM 107 - Move disk`, état `OK` |
| Disque actif après migration | `scsi0: nvme-storage:vm-107-disk-0` (32 Gio) |
| Volume source conservé | `Unused Disk 0: local-lvm:vm-107-disk-0` |
| État de la VM après migration | `running`, temps de fonctionnement affiché de 3 h 29 min |

![Disque actif sur nvme-storage et volume source conservé](5.Storage-VM107-NVMe.png)

![VM 107 en cours d’exécution après la migration](5.Storage-VM107-running.png)

[Consignes du TP](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/5.Storage)
