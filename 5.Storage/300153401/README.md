# TP5 — Stockage Linux et migration d'un disque de VM

**Étudiant :** 300153401 — Younes  
**Serveur :** server238  
**Date des vérifications :** 8 décembre 2026

## Questions de réflexion

1. **HDD, SSD SATA et NVMe :** le HDD utilise des plateaux mécaniques. Le SSD SATA utilise de la mémoire flash et une interface SATA. Un SSD NVMe communique généralement via PCIe et offre une latence plus faible.
2. **Partition :** elle délimite une partie d'un disque afin de pouvoir l'utiliser séparément.
3. **Système de fichiers :** il organise les fichiers et répertoires et permet leur stockage et leur accès.
4. **PV, VG et LV :** Physical Volume (volume physique), Volume Group (groupe de volumes) et Logical Volume (volume logique).
5. **LVM-Thin :** il permet d'allouer l'espace physique selon les écritures réelles et de gérer des instantanés.
6. **Commande de consultation des stockages :** `pvesm status`.
7. **Avantage du NVMe :** une latence réduite et un débit généralement supérieur, utiles lorsque plusieurs machines virtuelles accèdent au stockage.

## Identification de la VM

La VM 102 (YOUNES) est hébergée sur server238. Elle était arrêtée au début des vérifications.

![Identification de la VM et historique des tâches](images/01-liste-vm.png)

## Vérification du stockage

| Élément | Valeur observée |
| --- | --- |
| Stockage | nvme-storage |
| Type | LVM-Thin |
| État | Activé et actif |
| Capacité totale | 1,02 To |
| Utilisation | 127,89 Go (12,49 %) |

![Résumé du stockage](images/06-resume-nvme.png)

## Migration du disque

L'historique Proxmox montre que le compte `root@pam` a effectué la tâche `VM 102 - Move disk` le 8 décembre 2026, de 14:57:45 à 14:58:27, avec le statut OK. Le déplacement n'a pas été répété pendant les vérifications.

| Élément | Résultat observé |
| --- | --- |
| Disque actif | scsi0 |
| Destination | nvme-storage:vm-102-disk-0 |
| Taille | 32 Gio |
| Ancien volume conservé | local-lvm:vm-102-disk-0 (Unused Disk 0) |

![Configuration du disque après migration](images/02-configuration-disque.png)

![Présence du disque dans le stockage NVMe](images/03-stockage-nvme.png)

Les commandes administratives du professeur, notamment `qm config 102` et `pvesm list nvme-storage`, correspondent aux vérifications de configuration et de stockage. Les vérifications présentées ici ont été réalisées dans l'interface graphique, car `qm list` a été refusée dans le Shell du compte étudiant. L'ancien volume n'a pas été supprimé.

## Vérification du fonctionnement de Debian

La VM a été démarrée et la connexion à Debian GNU/Linux 13 a réussi.

![Connexion à Debian](images/04-demarrage-vm.png)

Les commandes suivantes ont été exécutées dans la VM :

```bash
lsblk
df -h
```

| Élément | Résultat |
| --- | --- |
| Disque sda | 32 Gio |
| Partition sda1 | 30,3 Gio, montée sur / |
| Partition swap | 1,7 Gio |
| Espace utilisé sur / | 1,2 Gio |
| Espace disponible sur / | 27 Gio |
| Taux d'utilisation | 5 % |

![Résultats de lsblk et df -h](images/05-verification-stockage.png)

## Conclusion

Le disque actif de la VM 102 est sur nvme-storage. Debian démarre et son système de fichiers est accessible. Le volume source reste conservé sur local-lvm. La migration est attestée par l'historique administrateur et les vérifications par les captures de Proxmox et de Debian.

[Consignes du TP](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/5.Storage)
