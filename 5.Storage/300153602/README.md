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

### Libération de l’ancien volume sur local-lvm

Après avoir vérifié que le disque actif `scsi0` était sur `nvme-storage`, j’ai supprimé l’ancien volume de la VM 107, affiché comme `Unused Disk 0` sur `local-lvm`. La ligne a disparu de la configuration matérielle et `scsi0` est resté sur le NVMe. Le site de la VM répondait encore avec le statut HTTP 200 après la suppression.

![VM 107 après suppression de l’ancien volume local-lvm](5.Storage-VM107-local-lvm-libere.png)

### Journal de la migration

Le journal Proxmox du 3 décembre 2026 identifie le disque source sur `local-lvm` et le volume cible sur `nvme-storage`. L’historique indique un début à 19 h 22 min 54 s, une fin à 19 h 24 min 55 s et l’état `OK`.

![Journal de copie de scsi0 depuis local-lvm vers nvme-storage](5.Storage-VM107-journal-copie.png)

![Historique Proxmox de la VM 107 avec la tâche Move disk au statut OK](5.Storage-VM107-tache-ok.png)

[Consignes du TP](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/5.Storage)
