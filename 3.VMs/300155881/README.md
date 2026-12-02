COLLÈGE BORÉAL

 INF1085 – Administration Linux

Rapport de laboratoire : création et configuration d’une VM Ubuntu Server sur Proxmox VE

Nom de l’étudiante :** Fairouz Sadoun   
Numéro étudiant :** 300155881  
Section : 04  

> État du laboratoire :** préparation en cours. Depuis mon domicile, la connexion à l’interface Proxmox a échoué avec un délai d’attente dépassé. La création de ma VM personnelle, les tests et les captures restent à réaliser sur le serveur du collège ou via un accès distant autorisé.

1. Introduction

L’objectif de ce laboratoire est de créer ma propre machine virtuelle Ubuntu Server sur le serveur Proxmox de mon groupe. Je dois installer le système, configurer le réseau, vérifier la connectivité et préparer l’accès à distance avec SSH, notamment en ajoutant la clé publique du professeur.

2. Environnement de travail
Voici la configuration que je prévois d’utiliser, sous réserve des ressources et des adresses disponibles sur le serveur :

| Élément | Configuration prévue |
|---|---|
| Serveur Proxmox | server239 (à confirmer avec le groupe) |
| Adresse du serveur | 10.7.236.239 |
| Identifiant de ma VM | 300155881 |
| Nom de ma VM | ubuntu-300155881 |
| Système d’exploitation | Ubuntu Server 24.04 LTS |
| Processeur | 1 socket, 2 cœurs |
| Type de CPU | x86-64-v2 |
| Mémoire vive | 2048 Mo |
| Disque virtuel | 20 Go |
| Carte réseau | VirtIO |
| Pont réseau | vmbr0 |
| Interface Ubuntu | À vérifier |
| Adresse IPv4 de ma VM | À obtenir auprès du groupe ou du professeur |
| Sous-réseau | 10.7.236.0/23 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |
| Utilisateur | ubuntu |

 3. Création de la machine virtuelle

Pour créer ma VM, je vais accéder à l’interface Web de Proxmox à l’adresse :

`https://10.7.236.239:8006/`

Je vais sélectionner mon nœud, cliquer sur **Create VM**, puis renseigner mon identifiant et le nom de ma machine. Je vais choisir l’image ISO Ubuntu Server 24.04 LTS disponible sur le serveur, configurer le disque, la mémoire, le processeur et le réseau selon le tableau précédent, puis vérifier le résumé avant de confirmer.

**Capture à ajouter :** écran récapitulatif de ma VM.
<!-- ![Résumé de ma VM](images/01-resume-vm.png) -->

## 4. Compatibilité du processeur

Les serveurs du laboratoire utilisent des processeurs anciens. Un problème de compatibilité avec l’instruction AES a été signalé dans les travaux de mes collègues lorsque le type de CPU virtuel était x86-64-v2-AES.

Je prévois d’utiliser le type x86-64-v2 pour éviter ce problème. Si la VM ne démarre pas, je vérifierai le message d’erreur et les paramètres du processeur dans l’onglet Hardware.

**Capture à ajouter :** paramètres du processeur de ma VM.
<!-- ![Configuration CPU](images/02-cpu.png) -->

## 5. Installation d’Ubuntu Server

Après la création de la VM, je vais démarrer celle-ci et ouvrir sa console pour accéder à l’installateur Ubuntu Server.

### 5.1 Configuration réseau

Je vais choisir la configuration IPv4 manuelle dans l’installateur et utiliser les paramètres du réseau du laboratoire :

- Sous-réseau : 10.7.236.0/23
- Adresse IP : adresse libre et attribuée à ma VM, à confirmer
- Passerelle : 10.7.237.1
- DNS : 8.8.8.8

Je ne vais pas réutiliser l’adresse IP d’un autre étudiant.

**Capture à ajouter :** configuration réseau de ma VM.
<!-- ![Configuration réseau](images/03-reseau.png) -->

### 5.2 Stockage et compte utilisateur

Je vais sélectionner le disque virtuel de ma VM, vérifier les partitions proposées par l’installateur et créer mon compte utilisateur.

- Nom du serveur : ubuntu-300155881
- Nom d’utilisateur : ubuntu
- Mot de passe : défini personnellement et non publié

Je vais également sélectionner l’installation d’OpenSSH Server si cette option est proposée.

**Captures à ajouter :** stockage et création du compte (sans mot de passe visible).
<!-- ![Stockage](images/04-stockage.png) -->
<!-- ![Compte utilisateur](images/05-utilisateur.png) -->

### 5.3 Fin de l’installation

Une fois l’installation terminée, je vais redémarrer la VM, retirer le support ISO virtuel si nécessaire et me connecter à Ubuntu depuis la console.

**Capture à ajouter :** fin de l’installation et connexion à ma VM.
<!-- ![Installation terminée](images/06-installation.png) -->

## 6. Vérification des informations système

Après la première connexion, je vais utiliser les commandes suivantes :

```bash
hostnamectl
ip -br a
lsb_release -a
ip r
```

Ces commandes permettent de vérifier le nom du serveur, la version d’Ubuntu, les interfaces réseau et la route par défaut.

**Résultats :** à relever après exécution sur ma VM.

<!-- ![Vérification du système](images/07-systeme.png) -->

## 7. Tests de connectivité réseau

Je vais tester la communication avec la passerelle :

```bash
ping -c 4 10.7.237.1
```

Je vais ensuite vérifier l’accès à Internet et la résolution DNS :

```bash
ping -c 4 8.8.8.8
ping -c 4 google.com
```

Résultats :à relever après les tests (réponses et pertes de paquets).

<!-- ![Tests réseau](images/08-ping.png) -->

 8. Installation et activation de SSH

Si OpenSSH Server n’est pas déjà installé, je vais l’installer :

```bash
sudo apt update
sudo apt install openssh-server
```

Je vais ensuite activer le service et vérifier son état :

```bash
sudo systemctl enable --now ssh
systemctl status ssh
```

Le résultat attendu est `active (running)`.

<!-- ![État du service SSH](images/09-ssh.png) -->

9. Connexion SSH depuis Windows

Depuis PowerShell, lorsque ma VM sera joignable, je vais exécuter :

```powershell
$ipVM = Read-Host "Adresse IP de ma VM"
ssh "ubuntu@$ipVM"
```

Lors de la première connexion, je vais vérifier l’empreinte du serveur avant d’accepter sa clé d’hôte.

Résultat : à confirmer après connexion.

<!-- ![Connexion SSH](images/10-connexion-ssh.png) -->

 10. Génération et utilisation de ma clé SSH

Je peux préparer une paire de clés sur mon ordinateur Windows dès maintenant, sans connexion au collège :

```powershell
ssh-keygen -t ed25519 -C "ubuntu-300155881" -f "$env:USERPROFILE\.ssh\inf1085_300155881"
```

Je vais choisir une phrase secrète et conserver ma clé privée sur mon ordinateur. Si le fichier existe déjà, je ne vais pas l’écraser.

Une fois ma VM accessible, je vais transférer uniquement la clé publique vers mon compte :

```powershell
$ipVM = Read-Host "Adresse IP de ma VM"
Get-Content "$env:USERPROFILE\.ssh\inf1085_300155881.pub" | ssh "ubuntu@$ipVM" "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys; chmod 700 ~/.ssh; chmod 600 ~/.ssh/authorized_keys"
```

Je vais tester l’authentification avec ma clé :

```powershell
ssh -i "$env:USERPROFILE\.ssh\inf1085_300155881" -o PreferredAuthentications=publickey -o PasswordAuthentication=no "ubuntu@$ipVM"
```

Résultat :à confirmer après le test.

<!-- ![Authentification par clé](images/11-cle-personnelle.png) -->

 11. Ajout de la clé publique du professeur

Pour permettre au professeur d’accéder à ma machine, je vais me connecter avec mon utilisateur Ubuntu et préparer le fichier des clés autorisées :

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
touch ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
nano ~/.ssh/authorized_keys
```

Je vais ajouter la clé publique suivante, fournie par le professeur dans les consignes, sur une seule nouvelle ligne, en conservant ma clé personnelle :

```text
ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQD2pLhMqFGKffSdYvNCMAyM7598oBY+m/3q5AMXmb7IE6vq42+yGzqEUzZu9WrFckFD4Hq52rIU5DeOvi83DCF3uroXjNTEtCKdi+tY7cV18bHmsDsBHMqTnpuvroofgFWA0Pi++b2kGW2I5eyy1Qjv5rOp7y11Xe6XeZFEz7qQO1/xNiBMJEruG9Xldgooe4hkaOF39qnbqD4ui3LxYaTUTEulstw4wN70dSB8Zu9YQP7A7KU2zIEwJ1aw8whfO1CAM/AVvoDyqMtV8VXoaZSHOBgluMtinQfyyt473S2ZZeJlnmhK0F1gdOhO4SVZNRMj96m30ryYkYBFWvvLRP5N b300098957@ramena
```

Je vais vérifier les empreintes et les permissions sans publier les clés complètes dans une capture :

```bash
ssh-keygen -lf ~/.ssh/authorized_keys
ls -ld ~/.ssh
ls -l ~/.ssh/authorized_keys
```

Je vais également vérifier que ma connexion SSH personnelle fonctionne toujours. Seul le professeur pourra confirmer l’accès avec sa propre clé privée.

<!-- ![Vérification des clés SSH](images/12-cles-autorisees.png) -->

 12. Difficulté rencontrée

Depuis mon domicile, j’ai essayé d’accéder à Proxmox à l’adresse 10.7.236.239:8006. Le navigateur a affiché ERR_CONNECTION_TIMED_OUT.

Cette tentative ne m’a pas permis de joindre le serveur. Je dois reprendre le laboratoire depuis le réseau du collège ou utiliser un accès distant autorisé, s’il existe.

13. Vérification finale

- [ ] Créer ma propre VM 300155881 sur le serveur de mon groupe.
- [ ] Installer Ubuntu Server.
- [ ] Configurer une adresse IP autorisée.
- [ ] Vérifier la connectivité.
- [ ] Vérifier le fonctionnement de SSH.
- [ ] Tester ma clé personnelle.
- [ ] Ajouter la clé publique du professeur.
- [ ] Ajouter les captures et les résultats personnels au rapport.

 14. Conclusion provisoire

J’ai préparé les étapes nécessaires pour réaliser mon laboratoire, en m’appuyant sur les consignes du professeur et les méthodes utilisées par mes collègues. La connexion au serveur depuis mon domicile n’ayant pas abouti, la création effective de ma VM et les vérifications restent à réaliser. Je compléterai ce rapport avec mes résultats et mes propres captures lorsque j’aurai accès au serveur.


