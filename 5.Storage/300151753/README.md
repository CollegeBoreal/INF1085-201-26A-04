# Lab 5 — Déplacer le disque d’une VM vers le stockage NVMe

| Information | Valeur |
| --- | --- |
| Étudiant | Noureddine Kheloufi |
| Numéro étudiant | 300151753 |
| Serveur | Rack 2, S35 |
| Hôte Proxmox | [`10.7.236.235`](https://10.7.236.235:8006/), nœud `server238` |
| Machine virtuelle | VM  (`NoureddineKheloufi`), Debian |

## Objectif

Déplacer le disque système de 32 Gio de la VM 106 de `local-lvm` vers `nvme-storage`, vérifier que Debian fonctionne après le déplacement, puis supprimer l’ancienne copie pour libérer le stockage de départ.

## 1. Vérifier le stockage et le disque de départ

Sur `server238`, le stockage `nvme-storage` était déjà configuré et actif. Son type est **LVM-Thin** et il peut accueillir les disques des machines virtuelles.

Dans **VM 106 → Matériel**, j’ai identifié le disque système `scsi0`. Sa taille était de **32 Gio** et il était stocké sur `local-lvm:vm-106-disk-0`.

![Disque scsi0 sur local-lvm avant le déplacement](images/avant.png)

*Figure 1. Le disque `scsi0` se trouve sur `local-lvm` avant le déplacement.*

## 2. Déplacer le disque vers le NVMe

Dans l’onglet **Matériel**, j’ai sélectionné **Disque dur (scsi0)**, puis **Action disque → Déplacer le stockage**. J’ai choisi `nvme-storage` comme cible et laissé **Supprimer la source** décoché pour conserver l’ancien volume pendant la vérification.

La VM est restée allumée pendant le déplacement. Le journal indique que les **32 Gio** ont été transférés en **1 min 23 s** et que la tâche s’est terminée avec **`TASK OK`**.

![Journal du déplacement de scsi0 avec le résultat TASK OK](images/tache-ok.png)

*Figure 2. Proxmox confirme la réussite du déplacement.*

## 3. Vérifier le résultat dans Proxmox

Après le déplacement, l’onglet **Matériel** indiquait que le disque actif `scsi0` pointait vers `nvme-storage:vm-106-disk-0`. À cette étape, l’ancien volume était encore sur `local-lvm` et apparaissait comme **Disque inutilisé 0** (`unused0`).

![Disque scsi0 sur nvme-storage et ancien disque inutilisé sur local-lvm](images/apres.png)

*Figure 3. Le disque actif est sur le NVMe et l’ancienne copie apparaît encore sur `local-lvm`.*

Dans **nvme-storage → Disques de machine virtuelle**, j’ai retrouvé le volume `vm-106-disk-0` au format `raw`, avec une taille de **32 Gio**.

![Volume vm-106-disk-0 dans la liste des disques du stockage NVMe](images/nvme.png)

*Figure 4. Le disque de la VM 106 apparaît sur `nvme-storage`.*

## 4. Vérifier le fonctionnement de Debian

J’ai ouvert la console de la VM, déverrouillé ma session Debian et exécuté les commandes suivantes dans le terminal de la VM.

```bash
uptime
df -h /
```

La commande `uptime` a confirmé que Debian tournait. La commande `df -h /` a affiché le système de fichiers racine `/` sur `/dev/sda1`, avec **24 Gio disponibles**.

![Résultats des commandes uptime et df dans Debian](images/debian.png)

*Figure 5. Debian répond et le système de fichiers racine est accessible après le déplacement.*

## 5. Vérifier la configuration LVM sur l’hôte

Dans le **Shell du nœud `server238`**, j’ai consulté la configuration LVM existante.

```bash
pvs
lvs nvme-vg
```

| Élément | Valeur observée |
| --- | --- |
| Volume physique (PV) | `/dev/nvme0n1p1` |
| Groupe de volumes (VG) | `nvme-vg` |
| Thin pool | `data`, 953,63 Gio |
| Utilisation du pool (`Data%`) | 11,84 % |
| Volume de la VM | `vm-106-disk-0`, 32 Gio, dans le pool `data` |

La colonne `PFree` affiche zéro pour `/dev/nvme0n1p1`. Cela signifie que l’espace du volume physique est déjà attribué à LVM. Le taux d’utilisation de **11,84 %** indique que le pool `data` dispose encore d’espace pour les écritures des VM.

![Sortie de pvs et lvs montrant la partition NVMe, le pool data et le disque de la VM 106](images/lvm.png)

*Figure 6. La partition NVMe appartient à `nvme-vg` et le pool `data` contient le disque de la VM 106.*

## 6. Libérer le stockage local-lvm

Le 9 décembre 2026, j’ai corrigé le point signalé lors de l’évaluation (« Local LVM Storage NON libéré »). Dans **VM 106 → Matériel**, j’ai vérifié que le disque actif `scsi0` pointait vers `nvme-storage:vm-106-disk-0`. J’ai ensuite sélectionné **Disque inutilisé 0**, qui correspondait à l’ancienne copie `local-lvm:vm-106-disk-0`, puis j’ai cliqué sur **Supprimer**.

Dans **Historique des tâches**, j’ai ouvert la tâche **VM 106 - Configurer**. Le journal a confirmé la suppression du volume logique sur `local-lvm`.

```text
update VM 106: -delete unused0
Logical volume "vm-106-disk-0" successfully removed.
TASK OK
```

![Journal Proxmox confirmant la suppression de unused0 avec TASK OK](images/suppression-unused0.png)

*Figure 7. Le journal confirme la suppression de l’ancien volume logique.*

Après la suppression, j’ai vérifié l’onglet **Matériel**. La ligne **Disque inutilisé 0** avait disparu et `scsi0` pointait toujours vers `nvme-storage:vm-106-disk-0`.

![Configuration finale de la VM 106 avec scsi0 sur le NVMe et sans disque inutilisé](images/materiel-final.png)

*Figure 8. Le disque actif de la VM 106 est toujours sur le NVMe et l’ancienne copie a été retirée.*

## 7. Questions de réflexion

1. **Quelle est la différence entre un HDD, un SSD SATA et un SSD NVMe ?**  
   Un HDD stocke les données sur des plateaux mécaniques. Un SSD SATA utilise de la mémoire flash et communique via SATA. Un SSD NVMe utilise aussi de la mémoire flash et communique généralement via PCIe. Il offre une latence plus faible et peut traiter davantage d’opérations en parallèle.

2. **Quel est le rôle d’une partition ?**  
   Une partition délimite une portion d’un disque physique qu’on peut affecter au démarrage, aux données ou à LVM.

3. **À quoi sert un système de fichiers ?**  
   Il organise les données en fichiers et en répertoires. Il gère aussi leurs métadonnées, comme les noms, les permissions et les dates. Ext4 est un exemple de système de fichiers.

4. **Que signifient PV, VG et LV ?**  
   Un **PV** (*Physical Volume*) est un disque ou une partition initialisée pour LVM. Un **VG** (*Volume Group*) regroupe l’espace d’un ou plusieurs PV. Un **LV** (*Logical Volume*) est un volume logique créé à partir de cet espace.

5. **Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?**  
   LVM-Thin permet d’allouer l’espace physique à mesure que les VM écrivent des données. Un disque virtuel de 32 Gio peut donc occuper moins d’espace physique selon son utilisation. LVM-Thin permet aussi de créer des instantanés.

6. **Quelle commande affiche les stockages configurés dans Proxmox ?**  
   La commande `pvesm status`, exécutée sur l’hôte Proxmox, affiche les stockages, leur type, leur état et leur utilisation.

7. **Quel est l’avantage du NVMe pour les machines virtuelles ?**  
   Sa faible latence et sa capacité à traiter beaucoup d’opérations en parallèle peuvent améliorer la réactivité des VM, surtout quand plusieurs d’entre elles accèdent au stockage en même temps.
