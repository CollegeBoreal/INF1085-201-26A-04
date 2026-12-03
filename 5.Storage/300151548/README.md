# 5.Storage — Migration du disque de ma VM vers le NVMe

Yanis Saaoui · 300151548 · Groupe 2

Sur le nœud `server238`, le disque `scsi0` de la VM 108 (Yanis) faisait 32 GiB et se trouvait sur `local-lvm`.

![Disque scsi0 sur local-lvm avant la migration](avant-migration.jpg)

Dans Proxmox, j’ai utilisé **Hardware → Disk Action → Move Storage** avec le stockage LVM-Thin `nvme-storage` comme destination. L’option de suppression du disque source est restée décochée.

![Tâche de migration terminée avec TASK OK](migration-terminee.jpg)

Après la migration, Proxmox affichait `scsi0` sur `nvme-storage:vm-108-disk-0` et la VM était toujours en marche. L’ancien volume sur `local-lvm` est listé comme disque inutilisé.

![Disque actif sur nvme-storage après la migration](apres-migration.jpg)
