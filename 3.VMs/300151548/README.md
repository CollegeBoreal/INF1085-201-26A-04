# Travail 3 — Machine virtuelle Kali Linux

**Étudiant** — Yanis Saaoui (300151548)  
**Groupe** — 2

## Machine virtuelle

| Élément | Valeur observée |
| --- | --- |
| Nom dans Proxmox | Yanis |
| VMID | 108 |
| Nœud Proxmox | server238 |
| Système | Kali Linux |
| Nom d’hôte | kali-yanis |
| Utilisateur | yanis |

## Configuration initiale dans Proxmox

![Sélection de l’ISO Kali Linux 2026.2 amd64 dans le stockage local.](images/01-iso.png)

*Sélection de l’ISO Kali Linux 2026.2 amd64 dans le stockage local.*

![Disque virtuel SCSI de 32 GiB sur `local-lvm` avec le contrôleur VirtIO SCSI single.](images/02-disque.png)

*Disque virtuel SCSI de 32 GiB sur `local-lvm` avec le contrôleur VirtIO SCSI single.*

![Configuration du processeur avec un socket et un cœur.](images/03-processeur.png)

*Configuration du processeur avec un socket et un cœur.*

![Allocation de 2 048 MiB de mémoire.](images/04-memoire.png)

*Allocation de 2 048 MiB de mémoire.*

![Carte réseau VirtIO reliée au pont `vmbr0`, sans VLAN configuré et avec l’option de pare-feu cochée.](images/05-reseau.png)

*Carte réseau VirtIO reliée au pont `vmbr0`, sans VLAN configuré et avec l’option de pare-feu cochée.*

![Récapitulatif de l’assistant Proxmox sur `server238`. Cet écran affiche le VMID 107. La console du bureau Kali et la vérification réseau montrent la VM 108.](images/06-recapitulatif.png)

*Récapitulatif de l’assistant Proxmox sur `server238`. Cet écran affiche le VMID 107. La console du bureau Kali et la vérification réseau montrent la VM 108.*

## Installation et démarrage de Kali

![Le partitionnement guidé propose une partition racine ext4 de 32,6 Go et une partition swap de 1,8 Go.](images/07-partitionnement.png)

*Le partitionnement guidé propose une partition racine ext4 de 32,6 Go et une partition swap de 1,8 Go.*

![Après l’écriture des partitions et l’installation du système de base, l’installateur affiche la sélection des logiciels avec Xfce coché.](images/08-logiciels.png)

*Après l’écriture des partitions et l’installation du système de base, l’installateur affiche la sélection des logiciels avec Xfce coché.*

![L’installateur confirme la fin de l’installation et invite à redémarrer.](images/09-fin-installation.png)

*L’installateur confirme la fin de l’installation et invite à redémarrer.*

![Le bureau Kali est accessible dans la console noVNC de la VM 108.](images/10-bureau-kali.png)

*Le bureau Kali est accessible dans la console noVNC de la VM 108.*

## Vérifications

La VM a démarré et la session graphique Kali est accessible depuis la console noVNC. La commande `ip addr` indique que l’interface `eth0` est active avec l’adresse IPv4 dynamique `10.7.236.192/23` au moment de la vérification.

Le 3 décembre 2026, la première vérification a affiché `inactive`. Après l’exécution de `sudo systemctl enable --now ssh`, la commande `systemctl is-active ssh` a affiché `active`.

![Vérification initiale de l’adresse réseau et de SSH](images/vm-108-verifications.jpg)

![Service SSH actif après activation](images/ssh-actif.png)

### Connexion SSH depuis Windows

Dans l’invite de commandes Windows, la commande `ssh yanis@10.7.236.192` a atteint la VM. L’empreinte ED25519 affichée dans Windows correspondait à celle relevée dans Kali via la console Proxmox. La première tentative s’est fermée après l’enregistrement de la clé d’hôte. À la deuxième tentative, l’authentification a réussi et l’invite distante `yanis@kali-yanis` est apparue dans CMD.

![Connexion SSH réussie depuis l’invite de commandes Windows](images/ssh-windows.png)
