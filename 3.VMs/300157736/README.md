# 🖥️ Laboratoire — Installation de Debian 13 sur Proxmox VE

## 👩‍🎓 Informations de l’étudiante

| Information | Description |
|---|---|
| Nom et prénom | Souhila Azzouz |
| Numéro étudiant | 300157736 |
| Établissement | Collège Boréal – Toronto |
| Programme | Techniques des systèmes informatiques |
| Cours | INF1085 — Administration Linux |
| Groupe | Groupe 4 |


## 🎯 1. Objectif du laboratoire

L’objectif de ce laboratoire est de créer et de configurer une machine virtuelle Debian 13 avec une interface graphique sur un serveur physique utilisant Proxmox VE.

Les principaux objectifs sont les suivants :

- Accéder au serveur Proxmox du groupe.
- Créer une machine virtuelle Linux.
- Configurer les ressources matérielles de la VM.
- Installer Debian 13 avec une interface graphique.
- Configurer une adresse IP statique.
- Vérifier la communication réseau.
- Établir une connexion SSH depuis Windows.
- Déplacer le disque virtuel vers un stockage NVMe.
- Préparer l’accès SSH du professeur.

---

## ⚙️ 2. Environnement observé

| Élément | Configuration |
|---|---|
| Hyperviseur | Proxmox VE 9.2.2 |
| Adresse Web Proxmox | https://10.7.236.240:8006 |
| Nœud | server1 |
| Compte Proxmox | B300157736@pam |
| Machine virtuelle | 110 — souhila-desktop |
| Système d’exploitation | Debian GNU/Linux 13 |
| Architecture | 64 bits |
| Image ISO | debian-13.7.0-amd64-netinst.iso |
| Processeur virtuel | 2 cœurs |
| Mémoire RAM | 4096 Mio (4 Gio) |
| Disque virtuel | 32 Gio |
| Stockage initial | local-lvm |
| Stockage de destination | nvme-storage |
| Contrôleur de disque | VirtIO SCSI |
| Interface réseau virtuelle | VirtIO |
| Pont réseau | vmbr0 |
| Nom de machine Debian | souhila |
| Compte utilisateur Debian | souhila |
| Interface réseau | ens18 |
| Adresse IPv4 | 10.7.236.231/23 |
| Masque réseau | 255.255.254.0 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |

### Accès au serveur Proxmox

J’ai commencé par accéder au serveur Proxmox de mon groupe à partir de son interface Web.

Adresse utilisée :

```text
https://10.7.236.240:8006
```

J’ai utilisé mon compte étudiant pour ouvrir une session sur le serveur.

![Connexion au serveur Proxmox](images/01-proxmox.png)

*Figure 1 — Ouverture de session sur le serveur server1 avec mon compte étudiant B300157736.*

---

## 🚀 3. Création et démarrage de la machine virtuelle

J’ai créé ma machine virtuelle depuis le terminal du serveur Proxmox en utilisant un script Python qui communique avec l’API de Proxmox VE.

Pendant cette étape, j’ai sélectionné les paramètres nécessaires à son fonctionnement.

| Paramètre | Valeur |
|---|---|
| VM ID | 110 |
| Nom | souhila-desktop |
| CPU | 2 cœurs |
| RAM | 4096 Mio |
| Disque | 32 Gio |
| Stockage | local-lvm |
| Bridge | vmbr0 |
| ISO | Debian 13.7.0 |

Après avoir vérifié les paramètres, j’ai confirmé la création de la machine virtuelle en saisissant `yes`.

Le terminal a affiché le résultat suivant :

```text
Creating VM 110...
VM 110 was created. Starting it...

VM 110 (souhila-desktop): running
```

Ce résultat confirme que la machine virtuelle a été créée et démarrée avec succès.

![Création et démarrage de la VM 110](images/02-creation.png)

*Figure 2 — Configuration des ressources, création et démarrage de ma machine virtuelle Debian 13.*

---

## 💿 4. Installation graphique de Debian 13

Après le démarrage de la machine virtuelle, j’ai accédé à sa console depuis l’interface Proxmox.

J’ai sélectionné l’installation graphique de Debian afin de faciliter la configuration du système.

### 4.1 Configuration du système

Les principales étapes de l’installation sont les suivantes :

1. Sélection de l’installation graphique.
2. Configuration de la langue.
3. Sélection du pays.
4. Configuration du clavier.
5. Configuration du nom de la machine.
6. Création du compte utilisateur.
7. Configuration du mot de passe.
8. Partitionnement du disque.
9. Installation du système de base.
10. Installation des logiciels et du bureau graphique.
11. Configuration du programme de démarrage.
12. Redémarrage de Debian.

### 4.2 Configuration du compte utilisateur

| Paramètre | Valeur |
|---|---|
| Nom complet | Souhila Azzouz |
| Nom d’utilisateur | souhila |
| Nom de la machine | souhila |
| Système | Debian 13 |

### 4.3 Partitionnement du disque

Pour le partitionnement, j’ai sélectionné l’option suivante :

```text
Guided - use entire disk
```

Cette méthode permet à Debian de créer automatiquement les partitions nécessaires sur le disque virtuel de 32 Gio.

Après l’installation, j’ai vérifié les disques et les partitions avec la commande suivante :

```bash
lsblk
```

Les périphériques observés sont les suivants :

| Périphérique | Utilisation |
|---|---|
| sda | Disque principal |
| sda1 | Partition racine / |
| sda2 | Partition étendue |
| sda5 | Mémoire d’échange SWAP |
| sr0 | Lecteur CD/DVD virtuel |

### 4.4 Installation des logiciels

L’installation de Debian comprend les composants nécessaires à l’utilisation du système, notamment :

- Le système de base Debian.
- L’environnement de bureau graphique.
- Les utilitaires usuels du système.
- Les outils de gestion du réseau.
- Le service SSH pour l’administration à distance.

### 4.5 Programme de démarrage GRUB

GRUB permet de charger le système d’exploitation Debian lors du démarrage de la machine virtuelle.

L’ordre de démarrage configuré donne la priorité au disque système, puis au lecteur contenant l’image ISO.

```text
scsi0 → ide2
```

---

## 🖥️ 5. Ouverture de session et gestion du stockage

Après l’installation, j’ai ouvert une session sur le bureau graphique Debian avec mon compte utilisateur `souhila`.

L’ouverture du terminal dans Debian affiche l’invite suivante :

```text
souhila@souhila:~$
```

Cette invite permet d’identifier mon compte utilisateur et le nom de ma machine Debian.

### 5.1 Vérification du disque virtuel

J’ai vérifié la configuration du disque de ma machine virtuelle depuis le serveur Proxmox.

```bash
qm config 110 | grep scsi0
```

Le disque `scsi0` était initialement enregistré sur le stockage `local-lvm`.

### 5.2 Déplacement du disque vers NVMe

Afin d’utiliser le stockage NVMe disponible sur le serveur, j’ai effectué le déplacement du disque virtuel vers `nvme-storage`.

Commande utilisée :

```bash
qm move_disk 110 scsi0 nvme-storage
```

![Déplacement du disque vers NVMe](images/03-deplacement.png)

*Figure 3 — Identification du disque scsi0 de la VM 110 et lancement de son déplacement vers nvme-storage.*

### 5.3 Vérification du transfert

Le transfert du disque virtuel a atteint 100 % après environ 1 minute et 12 secondes.

Résultat obtenu :

```text
mirror-scsi0: transferred 32.0 GiB of 32.0 GiB (100.00%)
mirror-scsi0: Completed successfully.
mirror-scsi0: mirror-job finished
```

![Transfert terminé avec succès](images/04-transfert.png)

*Figure 4 — Confirmation de la réussite du transfert des 32 Gio vers le stockage NVMe.*

Proxmox a conservé une référence au volume source sous le nom `unused0` dans la configuration de la VM 110.

---

## 🌐 6. Vérification du compte et configuration réseau

### 6.1 Vérification de l’identité de la machine

Les commandes suivantes permettent de vérifier le compte utilisateur et le nom de la machine.

```bash
whoami
hostname
```

Informations observées dans la session Debian :

```text
Utilisateur : souhila
Machine : souhila
```

### 6.2 Configuration de l’adresse IP statique

J’ai utilisé NetworkManager pour configurer l’adresse IP attribuée à ma machine virtuelle.

Commande d’accès à la configuration réseau :

```bash
nmtui
```

J’ai sélectionné les options suivantes :

1. Edit a connection.
2. Sélection de la connexion Ethernet.
3. Modification de la configuration IPv4.
4. Sélection du mode Manual.
5. Configuration de l’adresse IP.
6. Configuration de la passerelle.
7. Configuration du serveur DNS.
8. Enregistrement des modifications.
9. Réactivation de la connexion réseau.

### Paramètres réseau

| Paramètre | Valeur |
|---|---|
| Interface | ens18 |
| Adresse IPv4 | 10.7.236.231 |
| Préfixe | /23 |
| Masque | 255.255.254.0 |
| Adresse réseau | 10.7.236.0 |
| Adresse de diffusion | 10.7.237.255 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |

### 6.3 Vérification de l’adresse IP

```bash
ip -br -4 address
```

L’interface réseau `ens18` était active et possédait l’adresse IP attribuée.

```text
ens18    UP    10.7.236.231/23
```

### 6.4 Vérification du routage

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

### 6.5 Test de communication réseau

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

Ce résultat indique que la machine virtuelle n’a pas réussi à obtenir l’adresse MAC de la passerelle pendant ce test.

Les tests effectués par la suite ont confirmé que ma machine virtuelle était accessible depuis mon ordinateur Windows par SSH.

---

## 🔐 7. Vérification du service SSH

Le service OpenSSH permet d’administrer la machine virtuelle à distance depuis un autre ordinateur.

Les commandes suivantes permettent de vérifier son fonctionnement dans Debian.

### Vérification de l’état du service

```bash
sudo systemctl status ssh --no-pager
```

### Vérification de son activité

```bash
systemctl is-active ssh
```

Résultat attendu :

```text
active
```

### Vérification du démarrage automatique

```bash
systemctl is-enabled ssh
```

Résultat attendu :

```text
enabled
```

La réussite de ma connexion depuis Windows confirme que le service SSH était fonctionnel au moment du test.

Le démarrage automatique du service reste à confirmer avec la commande `systemctl is-enabled ssh`.

---

## 💻 8. Test de connexion SSH depuis Windows

Depuis Windows PowerShell, j’ai effectué une connexion SSH vers ma machine virtuelle Debian.

Commande utilisée :

```powershell
ssh souhila@10.7.236.231
```

Après la saisie de mon mot de passe, la connexion a été établie avec succès.

Le terminal a affiché les informations suivantes :

```text
Linux souhila 6.12.121+deb13-amd64

Debian GNU/Linux

souhila@souhila:~$
```

![Connexion SSH réussie vers Debian](images/05-ssh-debian.png)

*Figure 5 — Connexion SSH réussie depuis Windows PowerShell vers ma machine virtuelle Debian 13.*

Cette vérification confirme que :

- La machine virtuelle est démarrée.
- L’adresse IP est accessible depuis Windows.
- Le service SSH répond.
- Mon compte utilisateur fonctionne.
- L’authentification par mot de passe a réussi.

---

## 🔑 9. Configuration de la clé publique du professeur

L’objectif de cette étape est de permettre au professeur d’accéder à ma machine virtuelle à l’aide de sa clé SSH.

La clé publique du professeur a été ajoutée pendant une session ouverte sur le serveur Proxmox avec mon compte étudiant `B300157736`.

Pour finaliser cette configuration sur ma machine virtuelle Debian, la présence de la clé doit également être vérifiée dans le compte `souhila`.

### 9.1 Création du répertoire SSH

Dans la machine virtuelle Debian :

```bash
mkdir -p ~/.ssh
```

### 9.2 Configuration des permissions

```bash
chmod 700 ~/.ssh
```

### 9.3 Configuration du fichier authorized_keys

```bash
nano ~/.ssh/authorized_keys
```

Ajouter la clé publique fournie par le professeur sur une nouvelle ligne si elle est absente.

Enregistrer les modifications avec :

- Ctrl + O
- Entrée
- Ctrl + X

### 9.4 Protection du fichier

```bash
chmod 600 ~/.ssh/authorized_keys
```

### 9.5 Vérification des clés autorisées

```bash
ssh-keygen -lf ~/.ssh/authorized_keys
```

Cette commande permet d’afficher les empreintes des clés publiques autorisées.

### 9.6 Test de connexion du professeur

Le professeur pourra tester la connexion avec sa clé privée correspondant à la clé publique autorisée.

```bash
ssh souhila@10.7.236.231
```

**État :** la présence de la clé dans la VM Debian et la connexion du professeur restent à confirmer.

---

## 🖧 10. Accès au nœud Proxmox

J’ai également configuré mon accès SSH au serveur physique Proxmox depuis Windows PowerShell.

### 10.1 Génération d’une paire de clés SSH

```powershell
ssh-keygen -t ed25519
```

Cette commande a permis de générer une paire de clés SSH.

| Fichier | Fonction |
|---|---|
| id_ed25519 | Clé privée personnelle |
| id_ed25519.pub | Clé publique |

### 10.2 Transfert de la clé publique

J’ai copié ma clé publique vers mon compte étudiant sur le serveur Proxmox.

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh B300157736@10.7.236.240 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

### 10.3 Connexion au serveur Proxmox

```powershell
ssh B300157736@10.7.236.240
```

Résultat obtenu :

```text
B300157736@server1:~$
```

![Connexion SSH au serveur Proxmox](images/06-ssh-proxmox.webp)

*Figure 6 — Génération de la clé SSH et connexion au serveur Proxmox avec mon compte étudiant.*

### Comparaison des deux connexions

| Élément | Serveur Proxmox | Machine virtuelle Debian |
|---|---|---|
| Nom | server1 | souhila |
| Adresse IP | 10.7.236.240 | 10.7.236.231 |
| Utilisateur | B300157736 | souhila |
| Accès SSH | Réussi | Réussi |

---

## 📊 11. Bilan du laboratoire

| Vérification | Résultat |
|---|---|
| 🥉 Création de la VM | ✅ Réussie |
| 🥈 Adresse IP assignée | ✅ 10.7.236.231/23 |
| Installation de Debian 13 | ✅ Réussie |
| Interface graphique | ✅ Fonctionnelle |
| Configuration de la RAM | ✅ 4 Gio |
| Configuration du processeur | ✅ 2 cœurs |
| Configuration du disque | ✅ 32 Gio |
| Migration vers NVMe | ✅ Réussie |
| Interface réseau ens18 | ✅ Active |
| Connexion SSH depuis Windows | ✅ Réussie |
| Authentification personnelle | ✅ Réussie |
| Accès au serveur Proxmox | ✅ Réussi |
| Test initial de la passerelle | ⚠️ Échec initial |
| Démarrage automatique SSH | ⏳ À vérifier |
| 🥇 Accès à la VM par la clé du professeur | ⏳ À valider |

---

## 🎓 12. Conclusion

Ce laboratoire m’a permis de développer mes compétences en administration Linux, en virtualisation et en configuration réseau.

J’ai réussi à créer ma machine virtuelle Debian 13 sur le serveur Proxmox VE du Collège Boréal, à configurer ses ressources matérielles et à installer une interface graphique.

J’ai également configuré une adresse IP statique, établi une connexion SSH depuis mon ordinateur Windows et effectué la migration du disque virtuel vers un stockage NVMe.

Les difficultés rencontrées pendant les vérifications réseau m’ont permis de mieux comprendre le fonctionnement des interfaces réseau, du routage et des connexions à distance.

Cette expérience constitue une base pour l’administration de serveurs Linux, la gestion des machines virtuelles et le déploiement de services informatiques.

---

## 📚 Références du cours

- [Collège Boréal — INF1085 — 3.VMs](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/3.VMs)
- [Configuration des clés SSH — X.Linux/3.keys](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/X.Linux/3.keys)

---

<div align="center">

### 🖥️ Debian 13 — Proxmox Virtual Environment

**Réalisé par Souhila Azzouz — 300157736**

🎓 Collège Boréal — Campus de Toronto

INF1085 — Administration Linux

</div>
