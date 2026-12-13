
# 🌐 Projet 6 — Déploiement de MediaWiki sous Debian 13 avec SQLite

**Nom : Souhila Azzouz**  
**Numéro étudiant : 300157736**  
**Cours : INF1085 — Administration Linux**  
**Groupe : 4**  
**Établissement : Collège Boréal — Toronto**   
**Nom du projet : WikiSouhila**  
**Technologie : MediaWiki**

---

## 🔗 Accès à mon projet

| Ressource | Lien |
|---|---|
| 🌐 Mon projet WikiSouhila | [Accéder à WikiSouhila](http://10.7.236.231/mediawiki/index.php/Main_Page) |
| 🗄️ Vérification de la base de données | [Consulter les versions et SQLite](http://10.7.236.231/mediawiki/index.php/Special:Version) |
| 💻 Serveur Proxmox | [Accéder à Proxmox VE](https://10.7.236.240:8006) |
| 📚 Projet open source | [MediaWiki](https://www.mediawiki.org/wiki/MediaWiki/fr) |

> Le projet est hébergé sur ma machine virtuelle Debian 13. Son accès nécessite une connexion au réseau du laboratoire.

---

## 1. Introduction

Dans le cadre du cours INF1085 — Administration Linux, j’ai réalisé un projet individuel consistant à installer et à configurer une application Web open source sur ma machine virtuelle Debian 13 hébergée dans Proxmox VE.

Pour ce projet, j’ai choisi **MediaWiki**, un logiciel libre développé en PHP qui permet de créer et de gérer un site Web collaboratif de type Wikipédia.

J’ai nommé mon projet **WikiSouhila**.

Cette plateforme me permet de créer une encyclopédie personnelle, de publier des articles, de modifier des pages et de conserver l’historique des modifications.

Mon projet utilise un serveur Web Apache, le langage PHP et une base de données SQLite pour assurer le fonctionnement de l’application et le stockage des informations.

---

## 2. Objectifs du projet

Les principaux objectifs de ce projet sont les suivants.

- Utiliser ma machine virtuelle Debian 13.
- Installer une application Web open source.
- Installer et configurer un serveur Web Apache.
- Installer les dépendances PHP nécessaires.
- Configurer une base de données SQLite.
- Déployer et personnaliser MediaWiki.
- Administrer le serveur Linux à distance avec SSH.
- Transférer des fichiers entre Windows et Linux avec SCP.
- Vérifier le fonctionnement de l’application depuis un navigateur Web.
- Documenter les différentes étapes du projet sur GitHub.

---

## 3. Présentation de MediaWiki

MediaWiki est une application Web libre et open source utilisée pour créer des plateformes collaboratives de gestion et de partage des connaissances.

Il s’agit notamment du logiciel utilisé par Wikipédia.

### 3.1 Fonctionnalités principales

MediaWiki propose plusieurs fonctionnalités.

- Création et modification d’articles.
- Gestion des utilisateurs.
- Gestion des permissions.
- Recherche de contenu.
- Historique des modifications.
- Organisation des connaissances.
- Gestion des pages de discussion.
- Stockage des informations dans une base de données.

### 3.2 Justification du choix

J’ai choisi MediaWiki parce qu’il permet de mettre en pratique plusieurs notions étudiées dans le cours d’administration Linux.

Ce projet combine la virtualisation, l’administration d’un serveur Linux, la gestion des services Web, les permissions, les connexions à distance et les bases de données.

L’objectif de WikiSouhila est de pouvoir centraliser mes connaissances en informatique, notamment les commandes Linux, les configurations réseau et mes notes de laboratoire.

---

## 4. Environnement du projet

### 4.1 Configuration de la machine virtuelle

| Élément | Configuration |
|---|---|
| Hyperviseur | Proxmox VE 9.2.2 |
| Serveur physique | server1 |
| Adresse IP Proxmox | 10.7.236.240 |
| Compte Proxmox | B300157736@pam |
| Identifiant VM | 110 |
| Nom de la VM | souhila-desktop |
| Système d’exploitation | Debian GNU/Linux 13 |
| Interface graphique | GNOME |
| Processeur | 2 vCPU |
| Mémoire vive | 4 Gio |
| Disque virtuel | 32 Gio |
| Stockage | nvme-storage |
| Interface réseau | ens18 |
| Adresse IPv4 | 10.7.236.231/23 |
| Utilisateur Linux | souhila |
| Port SSH | 22 |
| Port HTTP | 80 |

![Configuration de ma machine virtuelle](images/01-vm.png)

*Figure 1 — Configuration et état de fonctionnement de ma machine virtuelle souhila-desktop dans Proxmox VE.*

### 4.2 Technologies utilisées

| Technologie | Version | Fonction |
|---|---|---|
| Proxmox VE | 9.2.2 | Virtualisation |
| Debian | 13 | Système d’exploitation |
| Apache | 2.4.71 | Serveur Web |
| PHP | 8.4.28 | Exécution de l’application |
| MediaWiki | 1.43.12 | Application Web |
| SQLite | 3.46.1 | Base de données |
| ICU | 76.1 | Gestion de l’internationalisation |
| OpenSSH | — | Administration à distance |
| SCP | — | Transfert de fichiers |

---

## 5. Architecture du projet

L’architecture de mon projet repose sur une machine virtuelle Linux qui héberge les différents composants nécessaires au fonctionnement de MediaWiki.

```mermaid
flowchart TD
    A[Ordinateur Windows]
    B[Navigateur Google Chrome]
    C[VM 110 - Debian 13]
    D[Apache - Port 80]
    E[PHP 8.4.28]
    F[WikiSouhila - MediaWiki]
    G[(SQLite 3.46.1)]
    H[Windows PowerShell]

    A --> B
    A --> H
    B -->|HTTP| D
    H -->|SSH - Port 22| C

    subgraph VM[Machine virtuelle 10.7.236.231]
        C
        D --> E
        E --> F
        F --> G
    end
```

### Fonctionnement de l’architecture

1. L’utilisateur ouvre le navigateur Web.
2. Le navigateur envoie une requête HTTP vers la machine virtuelle.
3. Le serveur Apache reçoit la requête.
4. PHP exécute les scripts de MediaWiki.
5. MediaWiki communique avec la base de données SQLite.
6. Les informations sont récupérées et affichées dans le navigateur.

L’administration du serveur peut également être effectuée à distance grâce au protocole SSH.

---

## 6. Connexion à la machine virtuelle

Avant de commencer l’installation, j’ai vérifié l’adresse IP de ma machine virtuelle Debian.

```bash
ip a
```

L’interface réseau `ens18` possède l’adresse suivante.

```text
10.7.236.231/23
```

Depuis Windows PowerShell, j’ai établi une connexion SSH vers ma machine virtuelle.

```powershell
ssh souhila@10.7.236.231
```

Après l’authentification, j’ai obtenu l’invite de commande suivante.

```text
souhila@souhila:~$
```

![Connexion SSH vers Debian](images/02-ssh.png)

*Figure 2 — Connexion SSH réussie depuis Windows PowerShell vers ma machine virtuelle Debian 13.*

Cette connexion m’a permis d’administrer ma machine virtuelle et d’effectuer les opérations nécessaires à l’installation de mon application Web.

---

## 7. Installation des paquets Linux

### 7.1 Mise à jour des paquets

La première étape de l’installation consiste à mettre à jour la liste des paquets disponibles dans les dépôts Debian.

```bash
sudo apt update
```

### 7.2 Installation du serveur Apache

Apache est le serveur Web utilisé pour héberger mon application MediaWiki.

```bash
sudo apt install apache2 -y
```

Les commandes suivantes permettent d’activer et de vérifier le service Apache.

```bash
sudo systemctl enable apache2
sudo systemctl start apache2
sudo systemctl status apache2
```

Apache permet de rendre mon application accessible depuis un navigateur Web sur le port 80.

### 7.3 Installation de PHP et de SQLite

MediaWiki étant développé en PHP, il nécessite l’installation du langage PHP et de ses extensions.

```bash
sudo apt install php libapache2-mod-php php-sqlite3 -y
```

La version de PHP peut être vérifiée avec la commande suivante.

```bash
php -v
```

La version utilisée par mon application est la suivante.

```text
PHP 8.4.28
```

### 7.4 Installation de MediaWiki

J’ai installé MediaWiki à l’aide du gestionnaire de paquets APT de Debian.

```bash
sudo apt install mediawiki -y
```

Les commandes précédentes présentent les étapes permettant de reproduire l’installation.

Mon journal d’installation confirme notamment la configuration des paquets suivants.

```text
Setting up php8.4-sqlite3 (8.4.28-1~deb13u1) ...
Setting up apache2 (2.4.71-1~deb13u1) ...
Setting up php-sqlite3 (2:8.4+96) ...
Setting up libapache2-mod-php8.4 (8.4.28-1~deb13u1) ...
Setting up mediawiki (1:1.43.12+dfsg-1~deb13u1) ...
```

### Résumé des composants installés

| Paquet | Fonction |
|---|---|
| apache2 | Hébergement du site Web |
| php | Exécution des scripts PHP |
| libapache2-mod-php | Intégration de PHP avec Apache |
| php-sqlite3 | Communication entre PHP et SQLite |
| mediawiki | Application de gestion du wiki |

---

## 8. Configuration de MediaWiki depuis le navigateur

Après l’installation des paquets nécessaires, j’ai ouvert Google Chrome depuis mon ordinateur Windows.

J’ai accédé à l’assistant de configuration de MediaWiki avec l’adresse suivante.

```text
http://10.7.236.231/mediawiki/mw-config/
```

L’assistant d’installation de MediaWiki s’est affiché correctement.

![Installation de MediaWiki](images/03-installation.webp)

*Figure 3 — Interface d’installation de MediaWiki 1.43.12 et vérification de l’environnement PHP.*

L’assistant a effectué plusieurs vérifications concernant la compatibilité de l’environnement.

- Vérification de la version de PHP.
- Vérification des extensions disponibles.
- Vérification de la prise en charge des bases de données.
- Vérification des conditions nécessaires à l’installation.

La page d’installation confirme la présence de PHP 8.4.28.

---

## 9. Configuration de la base de données SQLite

### 9.1 Choix de SQLite

Pour mon projet, j’ai choisi SQLite comme système de gestion de base de données.

SQLite est une base de données relationnelle légère qui permet de conserver les informations dans un fichier local.

Elle convient à mon projet personnel, car elle consomme peu de ressources et ne nécessite pas l’installation d’un serveur de base de données indépendant.

### 9.2 Paramètres de configuration

Dans l’assistant d’installation de MediaWiki, j’ai sélectionné SQLite.

Les paramètres affichés dans le formulaire de configuration étaient les suivants.

| Paramètre | Valeur |
|---|---|
| Database type | SQLite |
| SQLite data directory | /var/www/data |
| Database name | my_wiki |
| Application | MediaWiki |
| Nom du site | wikisouhila |

![Configuration de SQLite](images/04-sqlite.webp)

*Figure 4 — Sélection de SQLite et paramètres proposés pour la configuration de la base de données.*

### 9.3 Rôle de la base de données

La base de données SQLite permet à MediaWiki de conserver les informations nécessaires au fonctionnement du wiki.

Elle sert notamment à stocker les éléments suivants.

- Les comptes utilisateurs.
- Les informations relatives aux articles.
- Le contenu des pages.
- Les différentes versions des articles.
- L’historique des modifications.
- Les catégories.
- Les préférences des utilisateurs.

### 9.4 Vérification de la configuration SQLite

La commande suivante permet de consulter les paramètres de la base de données dans le fichier de configuration de MediaWiki.

```bash
sudo grep -E '^\$wg(DBtype|DBname|SQLiteDataDir)' /etc/mediawiki/LocalSettings.php
```

Cette commande permet de vérifier le moteur de base de données, son nom et son répertoire définitif sans afficher l’intégralité du fichier de configuration.

La vérification effectuée depuis l’interface Web est présentée dans la section 13.

---

## 10. Personnalisation de mon application

Pendant la configuration de MediaWiki, j’ai personnalisé mon site Web avec les paramètres suivants.

| Paramètre | Valeur |
|---|---|
| Nom du site | wikisouhila |
| Nom du compte utilisateur | Souhila |
| Application | MediaWiki |
| Base de données | SQLite |
| Adresse du serveur | 10.7.236.231 |
| Répertoire Web | /mediawiki |
| Interface | Anglais |

Après avoir terminé les étapes de configuration, MediaWiki a généré le fichier suivant.

```text
LocalSettings.php
```

Ce fichier contient les paramètres nécessaires au fonctionnement de mon application.

---

## 11. Transfert et installation du fichier LocalSettings.php

### 11.1 Problème rencontré

Après la configuration de MediaWiki, j’ai rencontré une difficulté lors du transfert du fichier `LocalSettings.php`.

La première tentative a retourné le message suivant.

```text
No such file or directory
```

Après vérification, j’ai constaté que le fichier avait été téléchargé sur mon ordinateur Windows sous le nom suivant.

```text
LocalSettings (1).php
```

Le fichier se trouvait dans le dossier Téléchargements de Windows.

### 11.2 Transfert du fichier avec SCP

Depuis Windows PowerShell, je me suis placée dans le répertoire contenant le fichier téléchargé.

```powershell
cd "$env:USERPROFILE\Downloads"
```

J’ai ensuite transféré le fichier vers ma machine virtuelle Debian.

```powershell
scp ".\LocalSettings (1).php" souhila@10.7.236.231:LocalSettings.php
```

Le transfert s’est terminé avec succès.

```text
LocalSettings (1).php    100%    5263    514.0KB/s    00:00
```

### 11.3 Installation du fichier sur Debian

Depuis PowerShell, j’ai exécuté la commande suivante pour installer le fichier dans le répertoire de configuration de MediaWiki.

```powershell
ssh -t souhila@10.7.236.231 "sudo install -o root -g www-data -m 640 /home/souhila/LocalSettings.php /etc/mediawiki/LocalSettings.php && echo OK"
```

Le terminal a retourné le résultat suivant.

```text
OK
Connection to 10.7.236.231 closed.
```

Cette confirmation indique que le fichier a été installé avec succès.

### 11.4 Configuration des permissions

| Paramètre | Valeur |
|---|---|
| Propriétaire | root |
| Groupe | www-data |
| Permissions | 640 |
| Emplacement | /etc/mediawiki/LocalSettings.php |

Les permissions permettent au propriétaire de lire et de modifier le fichier, au groupe du serveur Web de le lire et empêchent les autres utilisateurs d’y accéder.

Le fichier `LocalSettings.php` contient des informations sensibles et ne doit pas être publié sur GitHub.

---

## 12. Résultat final — WikiSouhila

Après avoir terminé l’installation et la configuration de MediaWiki, j’ai accédé à la page principale de mon application depuis Google Chrome.

### 🌐 [Cliquez ici pour accéder à mon projet WikiSouhila](http://10.7.236.231/mediawiki/index.php/Main_Page)

L’application a affiché le message suivant.

```text
MediaWiki has been installed.
```

Ce message confirme la réussite de l’installation de MediaWiki.

![Page principale de WikiSouhila](images/05-accueil.webp)

*Figure 5 — Page principale de mon projet WikiSouhila avec le compte Souhila connecté.*

L’interface Web affiche les fonctionnalités suivantes.

| Fonctionnalité | Description |
|---|---|
| Main Page | Page principale |
| Search | Recherche d’articles |
| Edit | Modification des pages |
| View history | Consultation de l’historique |
| Recent changes | Dernières modifications |
| Special pages | Pages spéciales |
| Discussion | Discussion autour des articles |
| Protect | Gestion de la protection des pages |

Mon application est accessible depuis mon ordinateur Windows à travers le réseau du laboratoire.

---

## 13. Vérification du fonctionnement de la base de données

Pour vérifier les technologies utilisées par mon application, j’ai accédé à la page spéciale `Special:Version` de MediaWiki.

### 🗄️ [Cliquez ici pour vérifier la base de données SQLite](http://10.7.236.231/mediawiki/index.php/Special:Version)

Cette page affiche les différentes versions des logiciels utilisés par mon installation.

![Vérification de SQLite et des versions installées](images/06-versions.webp)

*Figure 6 — Vérification des versions de MediaWiki, PHP, ICU et SQLite depuis l’interface Web.*

### Résultats obtenus

| Produit | Version |
|---|---|
| MediaWiki | 1.43.12 |
| PHP | 8.4.28 (apache2handler) |
| ICU | 76.1 |
| SQLite | 3.46.1 |

La présence de SQLite 3.46.1 dans cette page confirme que mon installation MediaWiki utilise le moteur de base de données SQLite.

La page principale et l’ouverture de ma session utilisateur démontrent également le fonctionnement de l’application Web.

---

## 14. Présentation de l’API MediaWiki

MediaWiki possède une interface de programmation appelée API qui permet d’interagir avec le wiki à partir de requêtes HTTP.

La page `Special:Version` de mon application indique les points d’entrée suivants.

| Point d’entrée | Chemin |
|---|---|
| Article path | /mediawiki/index.php/$1 |
| Script path | /mediawiki |
| index.php | /mediawiki/index.php |
| api.php | /mediawiki/api.php |
| rest.php | /mediawiki/rest.php |

### Accès à l’API de mon projet

[Accéder à l’API MediaWiki](http://10.7.236.231/mediawiki/api.php)

### Exemple de requête au format JSON

La requête suivante permet de demander les informations générales du wiki.

```text
http://10.7.236.231/mediawiki/api.php?action=query&meta=siteinfo&format=json
```

[Tester l’API de WikiSouhila au format JSON](http://10.7.236.231/mediawiki/api.php?action=query&meta=siteinfo&format=json)

Cette requête constitue une vérification complémentaire à réaliser pour démontrer l’accès aux informations de l’application par programmation.

---

## 15. Difficultés rencontrées et solutions

Pendant la réalisation de mon projet, j’ai rencontré plusieurs difficultés techniques.

| Problème rencontré | Solution apportée |
|---|---|
| Fichier LocalSettings.php introuvable | Vérification du dossier Téléchargements de Windows |
| Nom du fichier incorrect | Utilisation du nom LocalSettings (1).php |
| Commandes PowerShell exécutées dans Debian | Exécution des commandes dans le terminal approprié |
| Commande sudo exécutée directement sous Windows | Exécution de la commande Linux à distance avec SSH |
| Échec initial de l’authentification sudo | Nouvelle authentification avec le mot de passe du compte Debian |
| Installation du fichier de configuration | Transfert avec SCP et installation avec les permissions 640 |
| Vérification de la base de données | Consultation de la page Special:Version |

Ces difficultés m’ont permis de mieux comprendre la différence entre le système local Windows et le système distant Linux.

---

## 16. Sécurité du projet

Plusieurs mesures de sécurité ont été prises en compte pendant la réalisation de mon projet.

- Utilisation d’un compte Linux personnel.
- Administration à distance avec SSH.
- Transfert du fichier de configuration avec SCP.
- Attribution de permissions restrictives au fichier LocalSettings.php.
- Conservation des informations confidentielles en dehors du dépôt GitHub.

Le projet utilise actuellement le protocole HTTP sur le réseau du laboratoire.

L’activation de HTTPS, la vérification de la protection du répertoire SQLite et la mise en place de sauvegardes régulières constituent des améliorations à réaliser avant une éventuelle mise en production.

---

## 17. Tests et validation du projet

| Test effectué | Résultat |
|---|---|
| Démarrage de la machine virtuelle | ✅ Réussi |
| Connexion SSH depuis Windows | ✅ Réussie |
| Installation du serveur Apache | ✅ Réussie |
| Installation de PHP | ✅ Réussie |
| Installation de MediaWiki | ✅ Réussie |
| Installation de SQLite | ✅ Réussie |
| Configuration de MediaWiki | ✅ Réussie |
| Transfert du fichier LocalSettings.php | ✅ Réussi |
| Configuration des permissions | ✅ Réussie |
| Accès à la page principale | ✅ Réussi |
| Connexion au compte Souhila | ✅ Réussie |
| Vérification de SQLite 3.46.1 | ✅ Confirmée |
| Test d’une requête API JSON | ⏳ Vérification complémentaire |
| Test de création et de conservation d’un article | ⏳ Vérification complémentaire |

---

## 18. Respect des critères du projet

| Critère du cours | Réalisation | Preuve |
|---|---|---|
| 🥉 Utilisation de ma machine virtuelle | VM 110 sous Debian 13 | Figures 1 et 2 |
| 🥈 Installation de packages Linux | Apache, PHP, MediaWiki et SQLite | Journal d’installation et figure 3 |
| 🥇 Accès à une base de données | Utilisation de SQLite 3.46.1 | Figures 4 et 6 |
| 🌐 Application Web fonctionnelle | WikiSouhila accessible depuis Windows | Figure 5 |
| 📑 Documentation du projet | README.md avec commandes, explications et captures | Rapport complet |

---

## 19. Améliorations futures

Pour améliorer mon projet WikiSouhila, je souhaite ajouter les fonctionnalités suivantes.

- Personnaliser la page d’accueil.
- Ajouter un logo personnalisé.
- Créer des articles sur les commandes Linux.
- Créer une catégorie consacrée aux réseaux informatiques.
- Ajouter des utilisateurs avec différents niveaux de permissions.
- Tester les requêtes API au format JSON.
- Mettre en place une sauvegarde automatique de la base SQLite.
- Configurer un certificat HTTPS.
- Améliorer la sécurité de l’application.

---

## 20. Conclusion

La réalisation de ce projet m’a permis de mettre en pratique les connaissances acquises dans le cours INF1085 — Administration Linux.

J’ai réussi à déployer une application Web open source complète sur ma machine virtuelle Debian 13 hébergée dans Proxmox VE.

Mon projet WikiSouhila fonctionne avec le serveur Web Apache, le langage PHP et la base de données SQLite.

J’ai également utilisé les protocoles SSH et SCP pour administrer ma machine virtuelle à distance et transférer les fichiers nécessaires à la configuration de mon application.

La consultation de la page principale de MediaWiki ainsi que la vérification des versions installées confirment le fonctionnement de mon projet et l’utilisation de SQLite comme moteur de base de données.

Ce projet m’a permis de développer mes compétences en administration Linux, en virtualisation, en gestion des serveurs Web, en configuration des bases de données et en résolution de problèmes techniques.

Je souhaite poursuivre le développement de WikiSouhila afin d’en faire une plateforme personnelle de documentation et de partage de connaissances en informatique.

---

## 📚 Références

- [Collège Boréal — INF1085 — 6.Projects](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/6.Projects)
- [Critères de participation — Groupe 4](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/6.Projects/.scripts/Participation-group4.md)
- [Site officiel MediaWiki](https://www.mediawiki.org/wiki/MediaWiki/fr)
- [Documentation officielle Debian](https://www.debian.org/doc/)
- [Documentation Apache](https://httpd.apache.org/docs/)
- [Documentation PHP](https://www.php.net/docs.php)
- [Documentation SQLite](https://www.sqlite.org/docs.html)
- [Documentation Proxmox VE](https://pve.proxmox.com/pve-docs/)

---

## 🌐 Liens de mon projet

### [🏠 Accéder à WikiSouhila](http://10.7.236.231/mediawiki/index.php/Main_Page)

### [🗄️ Vérifier la base de données SQLite](http://10.7.236.231/mediawiki/index.php/Special:Version)

### [⚙️ Accéder à l’API MediaWiki](http://10.7.236.231/mediawiki/api.php)

---

**Projet réalisé par Souhila Azzouz**  
**Numéro étudiant : 300157736**  
**INF1085 — Administration Linux**  
**Collège Boréal — Campus de Toronto**  
**Automne 2026**
