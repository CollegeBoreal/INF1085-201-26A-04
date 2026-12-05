
# Rapport de laboratoire — Debian 13 sur Proxmox

**Étudiant** · Noureddine Kheloufi (300151753)  
**Cours** · INF1085-201-26A-04 — Administration Linux  
**Dates** · 3 et 4 décembre 2026

## 1. Objectif et configuration

Le but du laboratoire était d’installer Debian 13 sur une machine virtuelle Proxmox, de vérifier l’accès SSH depuis Windows et d’ajouter la clé publique du professeur.

| Élément | Configuration |
| --- | --- |
| Serveur Proxmox | `server238` — `10.7.236.235` |
| Machine virtuelle | `106 (NoureddineKheloufi)` |
| Ressources | 1 CPU, 2 Gio de RAM et un disque virtuel de 32 Gio |
| Système | Debian 13 (Trixie) avec GNOME |
| Compte Debian | `noureddine` |

![Figure 1 — Résumé de ma VM 106 dans Proxmox](captures/01-vm.png)

## 2. Installation de Debian 13

J’ai choisi le partitionnement guidé sur le disque virtuel `/dev/sda`. L’installateur a créé une partition principale en ext4 et une partition d’échange.

![Figure 2 — Confirmation du partitionnement du disque virtuel](captures/02-partitionnement.png)

Dans le menu des logiciels, j’ai sélectionné le bureau GNOME, le serveur SSH et les utilitaires standard.

![Figure 3 — Menu de sélection des logiciels de Debian](captures/03-logiciels.png)

L’installation de GRUB a d’abord échoué. J’ai relancé cette étape et choisi `/dev/sda` pour y installer le programme de démarrage.

![Figure 4 — Choix de /dev/sda pour installer GRUB](captures/04-grub.png)

Après le redémarrage, Debian 13 a affiché mon compte sur l’écran de connexion. J’ai saisi mon mot de passe et ouvert le bureau GNOME.

![Figure 5 — Premier démarrage du bureau Debian 13 avec GNOME](captures/05-debian.png)

![Figure 6 — Écran de connexion Debian avec mon compte](captures/06-compte.png)

## 3. Compte personnel Proxmox

J’ai ajouté mon compte Linux existant `B300151753` dans Proxmox avec le royaume Linux PAM. La commande `pveum user list` a confirmé que `B300151753@pam` était enregistré.

Le tableau des permissions indique que mon compte a le rôle `PVEAdmin` sur `/vms/106`. J’ai vérifié cet accès en me connectant avec mon compte personnel et en ouvrant la console de la VM 106.

![Figure 7 — Permission de mon compte sur la VM 106](captures/07-permission.png)

![Figure 8 — Console ouverte avec mon compte personnel Proxmox](captures/08-console.png)

## 4. Adresse IP et test SSH

La VM a obtenu l’adresse **`10.7.236.160/23`** par DHCP sur l’interface `ens18`, avec la passerelle `10.7.237.1`. Dans Debian, `hostname -I` a affiché l’adresse et `systemctl is-active ssh` a retourné `active`.

![Figure 9 — Adresse IP et service SSH actif dans Debian](captures/09-ip-ssh.png)

Depuis Windows PowerShell, j’ai exécuté `ssh noureddine@10.7.236.160`. Après l’authentification, l’invite `noureddine@debian:~$` a confirmé que la connexion à la VM avait réussi.

![Figure 10 — Connexion SSH réussie depuis Windows](captures/10-ssh-windows.png)

## 5. Clé publique du professeur

J’ai ajouté la clé publique du professeur dans `~/.ssh/authorized_keys`. J’ai vérifié que le dossier `.ssh` a les permissions `700` et que le fichier `authorized_keys` a les permissions `600`.

La commande `ssh-keygen -lf ~/.ssh/authorized_keys` a affiché l’empreinte d’une seule clé RSA, avec le commentaire `b300098957@ramena`.

![Figure 11 — Permissions et empreinte de la clé publique du professeur](captures/11-cle-prof.png)

## Bilan

| Objectif | Résultat |
| --- | --- |
| Installer et démarrer Debian 13 avec GNOME | Réussi sur la VM 106 |
| Accéder à la VM avec mon compte Proxmox | Console ouverte avec `B300151753@pam` |
| Obtenir une adresse IP | `10.7.236.160/23` via DHCP |
| Tester SSH depuis Windows | Connexion réussie avec `noureddine` |
| Ajouter la clé publique du professeur | Clé installée, empreinte et permissions vérifiées |
| Vérifier la connexion du professeur avec sa clé | En attente du test par le professeur |
