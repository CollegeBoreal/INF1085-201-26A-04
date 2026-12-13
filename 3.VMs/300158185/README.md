# 🖥️ Laboratoire — Installation de Debian 13 sur Proxmox VE

**Nom et prénom : Souhila Azzouz**  
**Numéro étudiant : 300157736**  
**Cours : INF1085 — Administration Linux / Proxmox**  
**Établissement : Collège Boréal — Campus de Toronto**  
**Programme : Techniques des systèmes informatiques**  
**Groupe : 4**  
**Dates des captures : 8, 9 et 13 décembre 2026**

---

## 🎯 1. Objectif du laboratoire

L’objectif de ce laboratoire est d’installer et de configurer une machine virtuelle Debian 13 avec un environnement graphique GNOME sur un serveur Proxmox VE.

Dans le cadre de ce travail, j’ai créé ma propre machine virtuelle, configuré ses ressources matérielles et ses paramètres réseau, puis vérifié son accessibilité à distance depuis mon ordinateur Windows.

Les principaux objectifs de ce laboratoire sont les suivants :

- Créer une machine virtuelle sur le serveur Proxmox du groupe.
- Installer le système d’exploitation Debian 13.
- Configurer une interface graphique GNOME.
- Attribuer une adresse IP statique.
- Vérifier les paramètres réseau.
- Installer et activer le service OpenSSH.
- Établir une connexion SSH depuis Windows.
- Configurer l’authentification par clé SSH.
- Effectuer une migration du disque virtuel vers un stockage NVMe.
- Déployer une application Web utilisant une base de données.

---

## ⚙️ 2. Environnement observé

| Élément | Configuration |
|---|---|
| Hyperviseur | Proxmox VE 9.2.2 |
| Adresse Web Proxmox | https://10.7.236.240:8006 |
| Nœud | server1 |
| Compte Proxmox | B300157736@pam |
| Identifiant de la VM | 110 |
| Nom de la VM | souhila-desktop |
| Système invité | Debian GNU/Linux 13 |
| Architecture | 64 bits |
| Image ISO | debian-13.7.0-amd64-netinst.iso |
| Processeur virtuel | 2 vCPU |
| Mémoire vive | 4096 Mio (4 Gio) |
| Disque virtuel | 32 Gio (environ 34,4 Go) |
| Contrôleur de disque | VirtIO SCSI |
| Disque système | scsi0 |
| Stockage initial | local-lvm |
| Stockage de destination | nvme-storage |
| Carte réseau | VirtIO |
| Pont réseau | vmbr0 |
| Nom de machine Debian | souhila |
| Compte utilisateur Debian | souhila |
| Interface réseau | ens18 — UP |
| Adresse IPv4 | 10.7.236.231/23 |
| Service SSH | Actif — Port 22 |

L’interface Web du serveur Proxmox est accessible à l’adresse suivante :

```text
https://10.7.236.240:8006
```

L’adresse IP attribuée à ma machine virtuelle Debian est :

```text
10.7.236.231
```

Lors de ma vérification du 13 décembre 2026, la machine virtuelle était en cours d’exécution depuis plus de quatre jours.

Les ressources observées dans l’onglet Summary de Proxmox étaient les suivantes :

| Ressource | Valeur observée |
|---|---|
| Status | Running |
| Node | server1 |
| CPU usage | 0,29 % de 2 CPU |
| Memory usage | 55,50 % |
| Mémoire utilisée | 2,22 Gio sur 4 Gio |
| Bootdisk size | 32 Gio |
| Uptime | 4 jours, 2 heures et 23 minutes |

---

## 🚀 3. Création et démarrage de la machine virtuelle

J’ai commencé par accéder au serveur Proxmox de mon groupe en utilisant mon compte étudiant.

Depuis Windows PowerShell, j’ai établi une connexion SSH vers le serveur physique.

```powershell
ssh B300157736@10.7.236.240
```

Une fois connectée au serveur, j’ai utilisé un script Python communiquant avec l’API Proxmox afin de créer ma machine virtuelle.

### 3.1 Configuration des ressources

J’ai sélectionné les paramètres suivants :

- Identifiant de la VM : 110
- Nom : souhila-desktop
- Image ISO : Debian 13.7.0
- Mémoire RAM : 4096 Mio
- Processeur : 2 cœurs
- Disque virtuel : 32 Gio
- Stockage : local-lvm
- Interface réseau : VirtIO
- Bridge : vmbr0

Après avoir vérifié les paramètres, j’ai confirmé la création de la machine virtuelle en saisissant `yes`.

### 3.2 Résultat obtenu

```text
Creating VM 110...
VM 110 was created. Starting it...

VM 110 (souhila-desktop): running
```

La machine virtuelle a été créée et démarrée avec succès.

![Création et démarrage de la VM 110](images/02-creation.png)

*Figure 1 — Configuration des ressources matérielles, création et démarrage de ma machine virtuelle souhila-desktop.*

### 3.3 Vérification de la configuration

Les commandes Proxmox suivantes permettent de vérifier les paramètres de ma machine virtuelle depuis le nœud avec les droits appropriés.

```bash
qm list
```

```bash
qm config 110
```

```bash
qm status 110
```

Résultat attendu :

```text
status: running
```

---

## 💿 4. Installation graphique de Debian 13

Après la création de la machine virtuelle, j’ai accédé à sa console depuis l’interface Web de Proxmox.

J’ai sélectionné l’option **Graphical install** afin de procéder à l’installation graphique du système Debian.

### 4.1 Étapes de l’installation

1. Démarrage de la machine virtuelle.
2. Chargement de l’image ISO Debian 13.
3. Sélection de l’installation graphique.
4. Configuration de la langue et du clavier.
5. Configuration du réseau.
6. Définition du nom de la machine.
7. Création du compte utilisateur.
8. Configuration du mot de passe.
9. Partitionnement du disque virtuel.
10. Installation du système de base.
11. Installation des logiciels.
12. Installation du programme de démarrage.
13. Redémarrage de la machine virtuelle.

### 4.2 Configuration du compte utilisateur

| Paramètre | Valeur |
|---|---|
| Nom complet | Souhila Azzouz |
| Nom d’utilisateur | souhila |
| Nom de la machine | souhila |
| Système d’exploitation | Debian 13 |

### 4.3 Partitionnement du disque

Lors de l’installation de Debian, j’ai sélectionné la méthode de partitionnement assisté suivante :

```text
Guided - use entire disk
```

Cette méthode permet à l’installateur de préparer automatiquement les partitions nécessaires au fonctionnement du système Linux.

Après l’installation, j’ai vérifié l’organisation du disque avec la commande suivante :

```bash
lsblk
```

Les périphériques observés sont les suivants :

| Périphérique | Fonction | Point de montage |
|---|---|---|
| sda | Disque virtuel principal | — |
| sda1 | Partition principale | / |
| sda2 | Partition étendue | — |
| sda5 | Mémoire d’échange | SWAP |
| sr0 | Lecteur CD/DVD virtuel | Variable |

### 4.4 Installation des logiciels

L’environnement installé comprend notamment :

- Debian GNU/Linux 13.
- L’environnement graphique GNOME.
- Les utilitaires usuels du système.
- Les outils de gestion du réseau.
- Le service OpenSSH.

### 4.5 Programme de démarrage GRUB

GRUB permet de charger le système d’exploitation Debian au démarrage de la machine virtuelle.

L’ordre de démarrage configuré donne la priorité au disque système.

```text
scsi0 → ide2
```

Le disque `scsi0` contient le système Debian installé et le lecteur `ide2` permet d’utiliser l’image ISO.

### 4.6 Migration du disque virtuel vers NVMe

Après l’installation de Debian, j’ai effectué le déplacement du disque virtuel vers le stockage NVMe disponible sur le serveur Proxmox.

J’ai commencé par vérifier l’emplacement du disque virtuel.

```bash
qm config 110 | grep scsi0
```

Le disque était initialement enregistré sur le stockage `local-lvm`.

J’ai ensuite exécuté la commande suivante :

```bash
qm move_disk 110 scsi0 nvme-storage
```

![Déplacement du disque vers NVMe](images/03-deplacement.png)

*Figure 2 — Vérification du disque scsi0 de la VM 110 et lancement de sa migration vers nvme-storage.*

Le transfert du disque de 32 Gio a progressé jusqu’à 100 %.

```text
mirror-scsi0: transferred 32.0 GiB of 32.0 GiB (100.00%)
mirror-scsi0: Completed successfully.
mirror-scsi0: mirror-job finished
```

![Migration NVMe terminée](images/04-transfert.png)

*Figure 3 — Confirmation de la réussite du transfert du disque virtuel après environ 1 minute et 12 secondes.*

| Paramètre | Résultat |
|---|---|
| Machine virtuelle | 110 |
| Disque | scsi0 |
| Stockage source | local-lvm |
| Stockage de destination | nvme-storage |
| Taille transférée | 32 Gio |
| Progression | 100 % |
| État | ✅ Réussi |

---

## 🖥️ 5. Ouverture de la session GNOME

Après l’installation et le redémarrage de Debian, j’ai accédé à l’environnement graphique de ma machine virtuelle à partir de la console noVNC de Proxmox.

L’écran de connexion affiche mon nom complet, Souhila Azzouz.

![Écran de connexion Debian](images/07-session-debian.webp)

*Figure 4 — Écran de connexion graphique Debian 13 associé à mon compte utilisateur Souhila Azzouz.*

Après avoir saisi mon mot de passe, j’ai ouvert une session sur le bureau GNOME.

J’ai ensuite lancé le terminal afin de vérifier les paramètres du système et du réseau.

```text
souhila@souhila:~$
```

Cette invite permet d’identifier mon compte utilisateur ainsi que le nom de ma machine.

![Console graphique Debian](images/08-console-debian.webp)

*Figure 5 — Terminal Debian accessible depuis la console noVNC de ma VM 110.*

La capture du 13 décembre confirme que ma machine virtuelle est accessible et que son environnement graphique fonctionne.

---

## 🌐 6. Vérification du compte et configuration réseau

### 6.1 Vérification du compte utilisateur

Les commandes suivantes permettent d’identifier l’utilisateur connecté et le nom de la machine.

```bash
whoami
```

```bash
hostname
```

Informations observées dans ma session :

```text
Utilisateur : souhila
Machine     : souhila
```

### 6.2 Problème rencontré avec le compte utilisateur

Pendant la configuration, j’ai essayé d’utiliser mon identifiant étudiant directement dans Debian.

```bash
sudo passwd B300157736
```

Le système a retourné le message suivant :

```text
passwd: user 'B300157736' does not exist
```

Cette erreur m’a permis de comprendre la différence entre le compte du serveur Proxmox et celui de ma machine virtuelle.

| Environnement | Compte utilisateur |
|---|---|
| Serveur Proxmox | B300157736 |
| Machine virtuelle Debian | souhila |

J’ai donc utilisé le compte `souhila` pour administrer ma machine virtuelle.

### 6.3 Configuration de l’adresse IP statique

J’ai utilisé NetworkManager afin de configurer l’adresse IP attribuée à ma machine virtuelle.

```bash
nmtui
```

Les étapes de configuration sont les suivantes :

1. Sélectionner **Edit a connection**.
2. Sélectionner la connexion Ethernet.
3. Modifier la configuration IPv4.
4. Sélectionner le mode **Manual**.
5. Saisir l’adresse IP statique.
6. Configurer la passerelle.
7. Configurer le serveur DNS.
8. Enregistrer les modifications.
9. Réactiver la connexion réseau.

### 6.4 Paramètres réseau

| Paramètre | Configuration |
|---|---|
| Interface réseau | ens18 |
| Adresse IPv4 | 10.7.236.231 |
| Préfixe | /23 |
| Masque réseau | 255.255.254.0 |
| Adresse réseau | 10.7.236.0 |
| Adresse de diffusion | 10.7.237.255 |
| Passerelle | 10.7.237.1 |
| Serveur DNS | 8.8.8.8 |
| État de l’interface | UP |

### 6.5 Vérification de l’adresse IP

J’ai exécuté la commande suivante dans le terminal Debian :

```bash
ip a
```

Résultat observé :

```text
2: ens18: <BROADCAST,MULTICAST,UP,LOWER_UP>

inet 10.7.236.231/23
brd 10.7.237.255
```

![Configuration IPv4 Debian](images/09-ipv4.webp)

*Figure 6 — Vérification de l’interface ens18 et de l’adresse IPv4 10.7.236.231/23.*

L’interface réseau est active et possède l’adresse IP attribuée.

La vérification effectuée le 13 décembre 2026 confirme également la présence de cette même adresse IP.

### 6.6 Vérification de la table de routage

```bash
ip route
```

```bash
ip route get 10.7.237.1
```

Résultat observé :

```text
10.7.237.1 dev ens18 src 10.7.236.231 uid 1000
```

### 6.7 Test de communication réseau

J’ai effectué un test de communication vers la passerelle.

```bash
ping -c 4 10.7.237.1
```

Lors du premier test, le message suivant est apparu :

```text
Destination Host Unreachable
```

J’ai ensuite vérifié la table des voisins réseau.

```bash
ip neigh show 10.7.237.1
```

Résultat obtenu :

```text
10.7.237.1 dev ens18 FAILED
```

Ce problème indiquait que la machine virtuelle n’avait pas réussi à obtenir l’adresse MAC de la passerelle pendant ce test.

Les vérifications effectuées par la suite ont confirmé l’accessibilité de ma machine virtuelle depuis Windows grâce aux services SSH et HTTP.

---

## 🔐 7. Vérification du service SSH

Le service OpenSSH permet d’administrer ma machine virtuelle Debian à distance depuis un autre ordinateur.

### 7.1 Installation du serveur SSH

Les commandes permettant d’installer le serveur OpenSSH sont les suivantes :

```bash
sudo apt update
```

```bash
sudo apt install openssh-server -y
```

### 7.2 Activation du service SSH

```bash
sudo systemctl enable ssh
```

```bash
sudo systemctl start ssh
```

### 7.3 Vérification de l’état du service

Le 9 décembre 2026, j’ai exécuté la commande suivante dans le terminal Debian :

```bash
systemctl status ssh
```

Résultat obtenu :

```text
ssh.service - OpenBSD Secure Shell server

Loaded: loaded (/usr/lib/systemd/system/ssh.service; enabled)
Active: active (running)

Server listening on 0.0.0.0 port 22.
Server listening on :: port 22.
```

![État du service OpenSSH](images/10-service-ssh.webp)

*Figure 7 — Vérification du service OpenSSH actif et configuré pour démarrer automatiquement dans Debian.*

### 7.4 Interprétation des résultats

| Information | Signification |
|---|---|
| active (running) | Le service SSH fonctionne |
| enabled | Le service démarre automatiquement |
| Port 22 | Port utilisé par SSH |
| 0.0.0.0 | Écoute sur les interfaces IPv4 |
| :: | Écoute sur les interfaces IPv6 |

Le service OpenSSH est actif et configuré pour démarrer automatiquement avec le système.

---

## 💻 8. Test depuis Windows

### 8.1 Connexion SSH à la machine virtuelle

Depuis Windows PowerShell, j’ai exécuté la commande suivante :

```powershell
ssh souhila@10.7.236.231
```

Après avoir saisi mon mot de passe, la connexion SSH a été établie avec succès.

Le terminal a affiché les informations suivantes :

```text
Linux souhila 6.12.121+deb13-amd64

Debian GNU/Linux

souhila@souhila:~$
```

![Connexion SSH réussie](images/05-ssh-debian.png)

*Figure 8 — Connexion SSH réussie depuis Windows PowerShell vers ma machine virtuelle Debian 13.*

Cette vérification confirme que :

- Ma machine virtuelle est démarrée.
- L’adresse IP est accessible depuis Windows.
- Le service SSH fonctionne correctement.
- Mon compte utilisateur est opérationnel.
- L’authentification par mot de passe a réussi.

### 8.2 Déploiement d’une application Web Open Source

Afin de vérifier le fonctionnement de ma machine virtuelle dans un environnement applicatif, j’ai installé MediaWiki.

MediaWiki est un logiciel libre permettant de créer et de gérer une plateforme collaborative de documentation, similaire à Wikipédia.

Mon projet porte le nom **WikiSouhila**.

### Installation des composants

```bash
sudo apt update
```

```bash
sudo apt install -y --no-install-recommends apache2 libapache2-mod-php php-sqlite3 mediawiki
```

### Création du répertoire de la base de données

```bash
sudo install -d -o www-data -g www-data -m 750 /var/lib/wikisouhila-db
```

### Activation de MediaWiki et du serveur Apache

```bash
sudo a2enconf mediawiki
```

```bash
sudo apache2ctl configtest
```

Résultat obtenu :

```text
Syntax OK
```

```bash
sudo systemctl enable --now apache2
```

```bash
sudo systemctl reload apache2
```

### 8.3 Configuration de MediaWiki

Après l’installation des composants, j’ai accédé à l’assistant de configuration depuis mon navigateur Windows.

```text
http://10.7.236.231/mediawiki/mw-config/
```

J’ai sélectionné SQLite comme système de gestion de base de données.

À la fin de l’installation, j’ai téléchargé le fichier `LocalSettings.php` et effectué son transfert vers ma machine virtuelle.

Commande exécutée depuis Windows PowerShell :

```powershell
scp ".\LocalSettings (1).php" souhila@10.7.236.231:LocalSettings.php
```

J’ai ensuite installé le fichier de configuration dans le répertoire de MediaWiki.

```bash
sudo install -o root -g www-data -m 640 /home/souhila/LocalSettings.php /etc/mediawiki/LocalSettings.php
```

### 8.4 Vérification de l’application Web

L’application est accessible depuis le réseau du laboratoire à l’adresse suivante :

🌐 [Accéder à WikiSouhila](http://10.7.236.231/mediawiki/)

![Page principale de WikiSouhila](images/11-wiki.webp)

*Figure 9 — Page d’accueil de mon application MediaWiki installée sur Debian 13 et accessible depuis Windows avec mon compte Souhila.*

La page affiche le message suivant :

```text
MediaWiki has been installed.
```

Ce résultat confirme la réussite de l’installation de l’application Web.

### 8.5 Vérification de la base de données SQLite

J’ai accédé à la page spéciale des versions de MediaWiki afin de vérifier les composants installés.

🌐 [Vérification des versions de WikiSouhila](http://10.7.236.231/mediawiki/index.php/Special:Version)

Les informations observées sont les suivantes :

| Composant | Version |
|---|---|
| MediaWiki | 1.43.12 |
| PHP | 8.4.28 |
| ICU | 76.1 |
| SQLite | 3.46.1 |
| Serveur Web | Apache2 |

![Vérification de la base de données SQLite](images/12-versions.webp)

*Figure 10 — Vérification des versions de MediaWiki, PHP et SQLite utilisées par mon application.*

Cette vérification confirme que mon application utilise SQLite comme moteur de base de données.

---

## 🔑 9. Clé publique du professeur

L’objectif de cette étape est de permettre au professeur d’accéder à ma machine virtuelle Debian grâce à une authentification par clé SSH.

Les informations de connexion associées à ma machine virtuelle sont les suivantes :

| Paramètre | Valeur |
|---|---|
| Nom d’utilisateur | souhila |
| Adresse IP | 10.7.236.231 |
| Port SSH | 22 |
| Répertoire SSH | /home/souhila/.ssh |
| Fichier des clés autorisées | authorized_keys |

### 9.1 Configuration du répertoire SSH

La procédure de configuration des clés publiques dans le compte Debian est la suivante :

```bash
mkdir -p ~/.ssh
```

```bash
chmod 700 ~/.ssh
```

### 9.2 Configuration du fichier authorized_keys

```bash
nano ~/.ssh/authorized_keys
```

La clé publique fournie par le professeur doit être enregistrée sur une seule ligne dans ce fichier.

Pour enregistrer les modifications dans Nano :

- Ctrl + O
- Entrée
- Ctrl + X

### 9.3 Configuration des permissions

```bash
chmod 600 ~/.ssh/authorized_keys
```

### 9.4 Vérification des clés publiques

```bash
ssh-keygen -lf ~/.ssh/authorized_keys
```

Cette commande permet d’afficher les empreintes des clés SSH autorisées.

### 9.5 Validation de l’accès du professeur

La commande de connexion à ma machine virtuelle est la suivante :

```bash
ssh souhila@10.7.236.231
```

D’après le tableau de participation officiel du groupe 4, mon travail a obtenu la médaille d’or 🥇 correspondant au critère « Accessible par Clé du prof ».

🔗 [Consulter le tableau de participation du groupe 4](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/3.VMs/.scripts/Participation-group4.md)

---

## 🖧 10. Accès au nœud Proxmox

J’ai configuré et utilisé mon compte étudiant personnel pour accéder au serveur Proxmox de mon groupe.

### 10.1 Connexion au serveur

| Paramètre | Valeur |
|---|---|
| Serveur | server1 |
| Adresse IP | 10.7.236.240 |
| Compte Linux | B300157736 |
| Compte Proxmox | B300157736@pam |
| Authentification | Linux PAM |
| Port Web | 8006 |

![Accès au serveur Proxmox](images/01-proxmox.png)

*Figure 11 — Ouverture de session sur le serveur Proxmox server1 avec mon compte étudiant personnel.*

### 10.2 Génération d’une paire de clés SSH

Depuis Windows PowerShell, j’ai généré une paire de clés SSH de type Ed25519.

```powershell
ssh-keygen -t ed25519
```

Cette commande a permis de générer deux fichiers.

| Fichier | Fonction |
|---|---|
| id_ed25519 | Clé privée personnelle |
| id_ed25519.pub | Clé publique |

### 10.3 Transfert de la clé publique

J’ai transféré ma clé publique vers mon compte étudiant sur le serveur Proxmox.

```powershell
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub" | ssh B300157736@10.7.236.240 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

### 10.4 Test de connexion au serveur

```powershell
ssh B300157736@10.7.236.240
```

Résultat obtenu :

```text
B300157736@server1:~$
```

![Connexion SSH au serveur Proxmox](images/06-ssh-proxmox.webp)

*Figure 12 — Transfert de ma clé publique et connexion SSH au serveur Proxmox avec mon compte étudiant.*

### 10.5 Comparaison des environnements

| Élément | Serveur Proxmox | Machine virtuelle Debian |
|---|---|---|
| Nom | server1 | souhila |
| Adresse IP | 10.7.236.240 | 10.7.236.231 |
| Utilisateur | B300157736 | souhila |
| Système | Proxmox VE | Debian 13 |
| Port SSH | 22 | 22 |
| Connexion SSH | ✅ Réussie | ✅ Réussie |
| Interface Web | Proxmox VE | MediaWiki |

---

## 📊 11. Bilan du laboratoire

| Vérification | Résultat |
|---|---|
| 🥉 Création de la VM | ✅ Réussie |
| 🥈 Attribution de l’adresse IP | ✅ 10.7.236.231/23 |
| Installation de Debian 13 | ✅ Réussie |
| Environnement graphique GNOME | ✅ Fonctionnel |
| Configuration du processeur | ✅ 2 vCPU |
| Configuration de la mémoire RAM | ✅ 4 Gio |
| Configuration du disque virtuel | ✅ 32 Gio |
| Migration vers le stockage NVMe | ✅ Réussie |
| Interface réseau ens18 | ✅ Active |
| Configuration de l’adresse IP statique | ✅ Réussie |
| Installation du serveur SSH | ✅ Réussie |
| Activation automatique du service SSH | ✅ Enabled |
| État du service SSH | ✅ Active (running) |
| Connexion SSH depuis Windows | ✅ Réussie |
| Authentification personnelle | ✅ Réussie |
| Accès au nœud Proxmox | ✅ Réussi |
| Installation du serveur Apache | ✅ Réussie |
| Installation de MediaWiki | ✅ Réussie |
| Configuration de SQLite | ✅ Confirmée |
| Accès à WikiSouhila depuis Windows | ✅ Réussi |
| Premier test Ping vers la passerelle | ⚠️ Échec initial |
| 🥇 Accès par la clé du professeur | ✅ Validé selon le tableau du cours |

### Compétences acquises

Ce laboratoire m’a permis de développer plusieurs compétences techniques :

- Administration d’un environnement de virtualisation Proxmox VE.
- Création et configuration d’une machine virtuelle.
- Installation graphique d’un système Linux.
- Gestion des ressources CPU, RAM et stockage.
- Configuration d’une adresse IP statique.
- Diagnostic des problèmes réseau.
- Administration à distance avec SSH.
- Gestion des clés publiques et privées.
- Gestion des permissions Linux.
- Migration d’un disque virtuel vers un stockage NVMe.
- Installation et configuration d’un serveur Apache.
- Déploiement d’une application Web Open Source.
- Utilisation d’une base de données SQLite.

---

## 🎓 12. Conclusion

Ce laboratoire m’a permis de mettre en pratique les connaissances acquises dans le cours d’administration Linux et de mieux comprendre le fonctionnement de la virtualisation avec Proxmox VE.

J’ai réussi à créer et à configurer ma propre machine virtuelle Debian 13 avec une interface graphique GNOME sur le serveur physique du Collège Boréal.

J’ai configuré les ressources matérielles de ma machine virtuelle, attribué une adresse IP statique et vérifié son accessibilité depuis mon ordinateur Windows grâce au protocole SSH.

J’ai également effectué la migration de mon disque virtuel vers un stockage NVMe et vérifié le fonctionnement du service OpenSSH ainsi que son activation automatique au démarrage.

Pour approfondir mes connaissances, j’ai déployé une application Web Open Source appelée WikiSouhila en utilisant MediaWiki, Apache, PHP et SQLite. Cette réalisation m’a permis de transformer ma machine virtuelle en serveur Web fonctionnel et de vérifier son accessibilité depuis un autre ordinateur du réseau.

Les difficultés rencontrées pendant la configuration réseau et la gestion des comptes utilisateurs m’ont permis d’améliorer mes compétences en diagnostic et en résolution de problèmes informatiques.

Cette expérience constitue une base importante pour mes futurs projets en administration des systèmes Linux, en gestion des infrastructures réseau, en virtualisation et en déploiement de services informatiques.

---

## 📚 Références du cours

- [Collège Boréal — INF1085 — 3.VMs](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/3.VMs)

- [Collège Boréal — INF1085 — X.Linux/3.keys](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/X.Linux/3.keys)

- [Tableau de participation — Groupe 4](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/3.VMs/.scripts/Participation-group4.md)

- [Documentation officielle Proxmox VE](https://pve.proxmox.com/pve-docs/)

- [Documentation officielle Debian](https://www.debian.org/doc/)

- [Documentation officielle MediaWiki](https://www.mediawiki.org/wiki/MediaWiki)

---

<div align="center">

### 🖥️ Debian 13 — Proxmox Virtual Environment

**Réalisé par Souhila Azzouz**

**Numéro étudiant : 300157736**

**Machine virtuelle : 110 — souhila-desktop**

**Adresse IP : 10.7.236.231**

🎓 Collège Boréal — Campus de Toronto

INF1085 — Administration Linux

</div>
