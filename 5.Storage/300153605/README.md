# Gestion du stockage et déplacement d'une VM vers le NVMe

**Nom et prénom :** Siham Ighmouracene  
**ID étudiant :** 300153605  
**Cours :** INF1085 – Administration Linux  
**Serveur :** server239  
**Adresse IP :** 10.7.236.239  
**Version :** Proxmox VE 9.2.2  
**Machine virtuelle :** 100 – SihamIghmouracene  

## 1. Introduction

Dans ce laboratoire, nous avons étudié la gestion du stockage sous Proxmox.

L'objectif est de comprendre l'organisation des disques, de vérifier les volumes LVM et de déplacer le disque d'une machine virtuelle vers un stockage NVMe afin d'améliorer ses performances.

## 2. Identification des disques

Je me suis connectée au serveur Proxmox et j'ai utilisé la commande suivante :

    lsblk

J'ai identifié deux disques :

- `sda` : disque principal de 273,4 Go.
- `nvme0n1` : disque NVMe de 953,9 Go.

Le disque NVMe possède déjà une partition appelée `nvme0n1p1`.

![Identification des disques](images/01-disques.png)

*Figure 1 : Identification des disques physiques.*

## 3. Vérification du stockage LVM

J'ai utilisé les commandes suivantes pour vérifier les volumes et les stockages disponibles :

    pvs
    vgs
    lvs
    pvesm status

Les résultats obtenus sont :

| Élément | Résultat |
|---|---|
| Physical Volume (PV) | /dev/nvme0n1p1 |
| Volume Group (VG) | nvme-vg |
| Thin Pool | data |
| Capacité du Thin Pool | 953,63 Go |
| Stockage Proxmox | nvme-storage |
| Type | LVM-Thin |
| État | Actif |

Le stockage NVMe était déjà configuré sur le serveur partagé.

Je l'ai donc vérifié sans recréer les partitions ni les volumes existants afin de protéger les données des autres utilisateurs.

![Vérification LVM](images/02-lvm.png)

*Figure 2 : Vérification des volumes LVM et du stockage.*

## 4. Identification de la machine virtuelle

J'ai utilisé la commande suivante :

    qm list

J'ai identifié ma machine virtuelle 100, nommée SihamIghmouracene.

Cette machine était déjà en cours d'exécution.

![Liste des machines virtuelles](images/03-liste-vm.png)

*Figure 3 : Identification de la machine virtuelle 100.*

## 5. Vérification du stockage avant le déplacement

Pour connaître la configuration de ma machine virtuelle, j'ai exécuté :

    qm config 100

La configuration initiale du disque était :

    scsi0: local-lvm:vm-100-disk-2,size=20G

Le disque principal de 20 Go était donc situé sur le stockage local-lvm.

![Configuration initiale](images/04-vm100-avant.png)

*Figure 4 : Configuration du disque avant le déplacement.*

## 6. Déplacement du disque vers le NVMe

Pour déplacer le disque de ma machine virtuelle vers le stockage NVMe, j'ai exécuté :

    qm move_disk 100 scsi0 nvme-storage

Le transfert du disque de 20 Go a été effectué à 100 % en 1 minute et 40 secondes.

Le message **Completed successfully** confirme que le déplacement a réussi.

La machine virtuelle est restée en marche pendant le transfert.

L'ancien disque a été conservé sous le nom `unused2`.

![Transfert du disque](images/05-vm100-transfert.png)

*Figure 5 : Déplacement du disque vers le stockage NVMe.*

## 7. Vérification après le déplacement

J'ai exécuté les commandes suivantes :

    qm config 100
    qm status 100
    pvesm list nvme-storage

La nouvelle configuration du disque est :

    scsi0: nvme-storage:vm-100-disk-0,size=20G

La commande `qm status 100` affiche :

    status: running

Le disque apparaît également dans la liste du stockage NVMe.

Ces résultats confirment que le déplacement a réussi et que la machine virtuelle est toujours en marche.

![Vérification du transfert](images/06-vm100-verification.png)

*Figure 6 : Vérification du stockage après le déplacement.*

## 8. Vérification du fonctionnement de Debian

Je me suis connectée à la console de ma machine virtuelle Debian et j'ai exécuté :

    lsblk
    df -h

Le système reconnaît correctement le disque de 20 Go.

La partition principale est accessible et possède environ 17 Go d'espace disponible.

Debian fonctionne normalement après le déplacement du disque.

![Vérification Debian](images/07-debian.png)

*Figure 7 : Vérification du disque et du fonctionnement de Debian.*

## 9. Questions de réflexion

### Question 1 : Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?

Le HDD utilise des composants mécaniques et il est plus lent.

Le SSD SATA utilise une mémoire flash et il est plus rapide.

Le SSD NVMe utilise une connexion PCI Express qui permet d'obtenir de meilleures performances.

### Question 2 : Quel est le rôle d'une partition ?

Une partition permet de diviser un disque en plusieurs espaces afin de mieux organiser les données.

### Question 3 : À quoi sert un système de fichiers ?

Un système de fichiers permet d'organiser, d'enregistrer et de retrouver les fichiers sur un disque.

### Question 4 : Que signifient les acronymes PV, VG et LV ?

- PV : Physical Volume (volume physique).
- VG : Volume Group (groupe de volumes).
- LV : Logical Volume (volume logique).

### Question 5 : Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?

LVM-Thin permet d'utiliser l'espace disque progressivement selon les besoins réels des machines virtuelles.

Il permet ainsi de mieux gérer la capacité du stockage.

### Question 6 : Quelle commande permet d'afficher les stockages configurés dans Proxmox ?

    pvesm status

### Question 7 : Quel est l'avantage d'utiliser un NVMe pour les machines virtuelles ?

Le NVMe offre une meilleure vitesse de lecture et d'écriture ainsi qu'un temps d'accès plus rapide.

Il permet donc d'améliorer les performances des machines virtuelles.

## 10. Résultats obtenus

- [x] Disques physiques identifiés.
- [x] Partition NVMe identifiée.
- [x] PV, VG et LV vérifiés.
- [x] Stockage LVM-Thin vérifié.
- [x] Machine virtuelle 100 identifiée.
- [x] Disque déplacé vers nvme-storage.
- [x] Configuration mise à jour.
- [x] Machine virtuelle opérationnelle.

## 11. Conclusion

Ce laboratoire m'a permis de comprendre le fonctionnement du stockage sous Proxmox et les différents éléments de LVM.

J'ai réussi à déplacer le disque de ma machine virtuelle vers le stockage NVMe sans arrêter la machine.

Les vérifications finales confirment que Debian fonctionne correctement après le transfert.
