# Rapport de laboratoire — Debian 13 sur Proxmox

**Étudiant** · Noureddine Kheloufi (300151753)  
**Cours** · INF1085-201-26A-04 — Administration Linux  

**Accès SSH à la VM** · `ssh noureddine@10.7.236.214`

## 1. Objectif et configuration

Le but du laboratoire était d’installer Debian 13 sur une machine virtuelle Proxmox, de vérifier l’accès SSH depuis Windows et d’ajouter la clé publique du professeur.

| Élément | Configuration |
| --- | --- |
| Serveur Proxmox | `server238` — `10.7.236.235` |
| Machine virtuelle | `106 (NoureddineKheloufi)` |
| Ressources | 1 CPU, 2 Gio de RAM et un disque virtuel de 32 Gio |
| Système | Debian 13 (Trixie) avec GNOME |
| Compte Debian | `noureddine` |

![Figure 1 — Résumé de ma VM 106 dans Proxmox](images/01-vm.png)

## 2. Installation de Debian 13

J’ai choisi le partitionnement guidé sur le disque virtuel `/dev/sda`. L’installateur a créé une partition principale en ext4 et une partition d’échange.

![Figure 2 — Confirmation du partitionnement du disque virtuel](images/02-partitionnement.png)

Dans le menu des logiciels, j’ai sélectionné le bureau GNOME, le serveur SSH et les utilitaires standard.

![Figure 3 — Menu de sélection des logiciels de Debian](images/03-logiciels.png)

L’installation de GRUB a d’abord échoué. J’ai relancé cette étape et choisi `/dev/sda` pour y installer le programme de démarrage.

![Figure 4 — Choix de /dev/sda pour installer GRUB](images/04-grub.png)

Après le redémarrage, Debian 13 a affiché mon compte sur l’écran de connexion. J’ai saisi mon mot de passe et ouvert le bureau GNOME.

![Figure 5 — Premier démarrage du bureau Debian 13 avec GNOME](images/05-debian.png)

![Figure 6 — Écran de connexion Debian avec mon compte](images/06-connexion-debian.png)

## 3. Compte personnel Proxmox

J’ai ajouté mon compte Linux existant `B300151753` dans Proxmox avec le royaume Linux PAM. La commande `pveum user list` a confirmé que `B300151753@pam` était enregistré.

Le tableau des permissions indique que mon compte a le rôle `PVEAdmin` sur `/vms/106`. J’ai vérifié cet accès en me connectant avec mon compte personnel et en ouvrant la console de la VM 106.

![Figure 7 — Permission de mon compte sur la VM 106](images/07-permission.png)

![Figure 8 — Console ouverte avec mon compte personnel Proxmox](images/08-console.png)

## 4. Adresse IP et test SSH initiaux

La VM a obtenu son adresse initiale `10.7.236.160/23` par DHCP sur `ens18`. Les captures suivantes montrent la vérification du service SSH et le test depuis Windows à cette adresse.

![Figure 9 — Adresse initiale et service SSH actif](images/09-ip-ssh.png)

![Figure 10 — Test SSH initial depuis Windows](images/10-ssh-windows.png)

## 5. Clé publique du professeur

J’ai ajouté la clé publique du professeur dans `~/.ssh/authorized_keys`. J’ai vérifié que le dossier `.ssh` a les permissions `700` et que le fichier `authorized_keys` a les permissions `600`.

La commande `ssh-keygen -lf ~/.ssh/authorized_keys` a affiché l’empreinte d’une seule clé RSA, avec le commentaire `b300098957@ramena`.

![Figure 11 — Permissions et empreinte de la clé publique du professeur](images/11-cle-prof.png)

## 6. Adresse IP statique et nouveau test SSH

J’ai utilisé NetworkManager (`nmcli`) pour configurer l’adresse statique **`10.7.236.214/23`** sur l’interface `ens18`, avec la passerelle `10.7.237.1`.

La commande `ip -4 -br addr show ens18` a confirmé la nouvelle adresse. La commande `systemctl is-active ssh` a retourné `active`.

![Figure 12 — Adresse IP statique et service SSH actif](images/12-ip-statique.png)

Depuis Windows PowerShell, j’ai exécuté `ssh noureddine@10.7.236.214`. Après l’authentification, l’invite `noureddine@debian:~$` a confirmé que la connexion avait réussi.

![Figure 13 — Connexion SSH à la nouvelle adresse](images/13-ssh-nouvelle-ip.png)

## Bilan

| Objectif | Résultat |
| --- | --- |
| Installer et démarrer Debian 13 avec GNOME | Réussi sur la VM 106 |
| Accéder à la VM avec mon compte Proxmox | Console ouverte avec `B300151753@pam` |
| Configurer l’adresse IP de la VM | `10.7.236.214/23` en statique sur `ens18` |
| Tester SSH depuis Windows | Connexion réussie avec `noureddine@10.7.236.214` |
| Ajouter la clé publique du professeur | Clé installée, empreinte et permissions vérifiées |
| Vérifier la connexion du professeur avec sa clé | En attente du test par le professeur |
