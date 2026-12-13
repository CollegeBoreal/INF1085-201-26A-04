## Déplacement du disque de la VM 105

Le 7 décembre, le disque système `scsi0` de 32 Gio de ma VM 105 (`zizou`)
a été déplacé de `local-lvm` vers `nvme-storage`. Le journal confirme
que le transfert a atteint 100 % et s’est terminé avec `TASK OK`.

![Début du transfert du disque de la VM 105](images/vm105-transfert-debut.webp)
![Transfert terminé avec TASK OK](images/vm105-transfert-ok.webp)

Dans l’onglet Hardware, le disque actif `scsi0` est sur
`nvme-storage:vm-105-disk-0`. Le volume source est encore présent
sur `local-lvm` sous `Unused Disk 0`.

![Configuration du stockage de la VM 105](images/vm105-stockage.webp)

## Vérification après le déplacement

Depuis le shell du nœud Proxmox `server1`, j’ai exécuté les commandes suivantes.

```bash
qm list | awk 'NR == 1 || $1 == 105'
qm config 105 | grep '^scsi0:'
pvesm list nvme-storage --vmid 105
```

- `qm list` confirme que la VM 105 (`zizou`) est en cours d’exécution (`running`).
- `qm config 105` confirme que le disque système `scsi0` de 32 Gio est sur `nvme-storage:vm-105-disk-0`.
- `pvesm list` confirme que le volume est présent sur `nvme-storage` et associé à la VM 105.

![Vérification de la VM 105 et de son disque sur nvme-storage](images/vm105-verification.webp)
