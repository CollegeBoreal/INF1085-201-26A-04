# Rapport de déploiement et configuration — VM Debian 13

**Nom et prénom :** Siham Ighmouracene  
**Numéro étudiant :** 300153605  
**Cours :** INF1085 – Administration Linux  
**Établissement :** Collège Boréal – Toronto  
**Groupe :** 3  

## 1. Fiche technique de la machine virtuelle

| Paramètre | Configuration |
|---|---|
| Plateforme | Proxmox VE 9.2.2 |
| Serveur Proxmox | server239 |
| Adresse du serveur | 10.7.236.239 |
| Identifiant de la VM | 100 |
| Nom de la VM | SihamIghmouracene |
| Nom d'hôte | debian |
| Système d'exploitation | Debian 13 |
| Compte utilisateur | sihamighmouracene |
| Adresse IPv4 | 10.7.237.149/23 |
| Passerelle | 10.7.237.1 |
| Port SSH | 22 |

## 2. Objectif du laboratoire

L'objectif de cet atelier est de créer une machine virtuelle
sur Proxmox, d'installer Debian 13, de configurer le réseau
et de préparer l'accès SSH du professeur avec sa clé publique.

## 3. Configuration matérielle

Pour créer ma machine virtuelle, j'ai utilisé les ressources suivantes :

| Ressource | Configuration |
|---|---|
| Processeur | 1 vCPU |
| Mémoire RAM | 2 Go |
| Disque dur | 20 Go |
| Carte réseau | VirtIO |
| Pont réseau | vmbr0 |
| Interface réseau | ens18 |
| Image ISO | debian-13.7.0-amd64-netinst.iso |

![Configuration matérielle](images/01-materiel.png)

*Figure 1 : Configuration matérielle de la machine virtuelle.*

## 4. Étapes de réalisation

### 4.1. Création et démarrage de la machine virtuelle

Je me suis connectée au serveur Proxmox de mon groupe.
J'ai créé ma machine virtuelle et sélectionné l'image ISO
de Debian 13 pour commencer l'installation.

![Installateur Debian](images/02-installateur.png)

*Figure 2 : Démarrage de l'installation de Debian.*

### 4.2. Configuration de la langue

Pendant l'installation, j'ai configuré les paramètres
de langue et du clavier.

![Configuration de la langue](images/03-langue.png)

*Figure 3 : Sélection de la langue.*

### 4.3. Partitionnement du disque

J'ai configuré le disque virtuel de 20 Go afin de préparer
l'espace nécessaire à l'installation de Debian.

![Partitionnement](images/04-partitionnement.png)

*Figure 4 : Partitionnement du disque.*

### 4.4. Démarrage de Debian

Après l'installation, j'ai accédé à mon système avec
mon compte utilisateur.

J'ai vérifié dans Proxmox que ma machine virtuelle
était bien en fonctionnement.

![Résumé de la VM](images/05-resume.png)

*Figure 5 : Résumé de la machine virtuelle dans Proxmox.*

### 4.5. Connexion à distance avec PowerShell

Pour accéder à ma machine virtuelle depuis mon ordinateur,
j'ai utilisé la commande suivante :

    ssh sihamighmouracene@10.7.237.149

La connexion a réussi et j'ai pu exécuter les commandes
Linux directement depuis PowerShell.

![Connexion SSH](images/06-connexion-ssh.png)

*Figure 6 : Connexion SSH réussie.*

## 5. Configuration réseau et service SSH

### 5.1. Vérification de l'adresse IP

J'ai utilisé les commandes suivantes pour vérifier
mon adresse IP et ma passerelle :

    ip a
    ip route

Mon adresse IP actuelle est 10.7.237.149/23.
Elle est attribuée automatiquement par DHCP.

![Configuration DHCP](images/07-dhcp.png)

*Figure 7 : Vérification de la configuration réseau.*

### 5.2. Installation de la clé publique du professeur

J'ai créé le compte ubuntu pour préparer l'accès
du professeur à ma machine virtuelle.

    sudo useradd -m -s /bin/bash ubuntu

J'ai créé le dossier SSH et configuré ses permissions :

    sudo install -d -m 700 -o ubuntu -g ubuntu /home/ubuntu/.ssh

J'ai ensuite copié la clé publique du professeur :

    sudo install -m 600 -o ubuntu -g ubuntu ~/.ssh/authorized_keys /home/ubuntu/.ssh/authorized_keys

J'ai vérifié la présence de la clé et les permissions
du fichier authorized_keys.

![Clé publique SSH](images/08-cle-ssh.png)

*Figure 8 : Configuration de la clé publique et des permissions SSH.*

### 5.3. Vérification du service SSH

J'ai utilisé les commandes suivantes :

    sudo systemctl is-active ssh
    sudo systemctl is-enabled ssh
    sudo ss -tlnp | grep :22

Les résultats obtenus sont :

- active : le service SSH fonctionne.
- enabled : le service démarre automatiquement.
- LISTEN : le serveur écoute sur le port 22.

## 6. Difficultés rencontrées et solutions

| Difficulté | Solution |
|---|---|
| Difficulté de connexion SSH | Nouvelle connexion depuis PowerShell |
| Difficulté à coller la clé publique | Utilisation de PowerShell |
| Compte ubuntu inexistant | Création du compte ubuntu |
| Permissions SSH | Attribution des permissions 700 et 600 |

## 7. Vérifications finales

Pour vérifier la connexion Internet de ma machine virtuelle,
j'ai exécuté la commande suivante :

    ping -c 4 google.com

Les quatre paquets ont été reçus sans aucune perte.

![Tests finaux](images/09-tests.png)

*Figure 9 : Vérification du réseau et des tests de connectivité.*

### Résultats obtenus

- ✅ Machine virtuelle créée sur server239.
- ✅ Debian 13 installé.
- ✅ Adresse IP attribuée par DHCP.
- ✅ Connexion Internet fonctionnelle.
- ✅ Connexion SSH réussie.
- ✅ Clé publique du professeur installée.
- ✅ Permissions SSH vérifiées.

L'accès réel du professeur avec sa clé privée reste à confirmer.

## 8. Conclusion

Cet atelier m'a permis d'apprendre à créer et configurer
une machine virtuelle sur Proxmox.

J'ai également appris à installer Debian 13, à configurer
le réseau et à utiliser SSH pour accéder à distance
à ma machine virtuelle.

Les tests réalisés ont confirmé le bon fonctionnement
de mon système.
