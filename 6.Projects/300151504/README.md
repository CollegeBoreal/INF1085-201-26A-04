# Projet Linux — Gestion d'un parc informatique avec GLPI

| Informations | Détails |
|---|---|
| Étudiant | Nassim Idir |
| Numéro étudiant | 300151504 |
| Cours | INF1085 — Linux |
| Établissement | Collège Boréal |
| Session | Automne 2026 |
| Date de réalisation | 8 décembre 2026 |

---

## 1. Présentation du projet

Ce projet consiste à déployer une solution de gestion de parc informatique avec **GLPI** sur un serveur Debian virtualisé dans Proxmox.

GLPI est une application web open source permettant de centraliser la gestion des ressources informatiques d'une entreprise, d'administrer les utilisateurs et d'assurer le suivi des demandes d'assistance technique.

### Objectifs

- Déployer une application web sur un serveur Linux.
- Configurer les services Apache2, MariaDB et PHP.
- Administrer les utilisateurs d'une entreprise.
- Centraliser l'inventaire des équipements informatiques.
- Gérer les incidents et les interventions techniques.

---

## 2. Environnement technique

### Infrastructure

| Ressource | Configuration |
|---|---|
| Hyperviseur | Proxmox VE |
| Serveur physique | server238 |
| Machine virtuelle | VM 100 |
| Système d'exploitation | Debian 13 |
| Adresse IP | 10.7.236.210 |
| Serveur web | Apache2 |
| Base de données | MariaDB |
| Langage | PHP |
| Application | GLPI |

### Technologies utilisées

- **Proxmox VE :** hébergement de la machine virtuelle.
- **Debian :** système d'exploitation du serveur.
- **Apache2 :** hébergement de l'application web.
- **MariaDB :** stockage des données.
- **PHP :** exécution de l'application GLPI.

### Architecture

```mermaid
flowchart TD
    A[Utilisateur - Navigateur Web] -->|HTTP| B[Serveur Debian]
    subgraph Proxmox
        B --> C[Apache2]
        C --> D[GLPI - PHP]
        D --> E[(MariaDB)]
    end
```

---

## 3. Préparation du serveur

Avant de commencer l'installation de GLPI, j'ai vérifié le système d'exploitation et mis à jour les dépôts de Debian.

```bash
cat /etc/os-release
sudo apt update
```

### Figure 1 — Vérification du système Debian

![Système Debian](images/24-version-debian.png)

### Adresse IP du serveur

```bash
ip a
```

L'adresse IP utilisée pour accéder à l'application GLPI est :

```
10.7.236.210
```

### Figure 2 — Adresse IP du serveur Debian

![Adresse IP](images/02-adresse-ip.png)

---

## 4. Installation des services

### 4.1. Installation d'Apache2

Apache2 permet d'héberger l'interface web de GLPI et de la rendre accessible depuis un navigateur.

```bash
sudo apt install apache2 -y
sudo systemctl start apache2
sudo systemctl enable apache2
sudo systemctl status apache2
```

### Figure 3 — Vérification du service Apache2

![Service Apache2](images/25-apache-actif.png)

### Figure 4 — Page web du serveur Apache2

![Page Apache2](images/26-page-apache.png)

Le service Apache2 est opérationnel et accessible depuis le navigateur web.

### 4.2. Installation de MariaDB

MariaDB permet de stocker les informations relatives aux utilisateurs, aux équipements et aux billets d'assistance.

```bash
sudo apt install mariadb-server -y
sudo systemctl start mariadb
sudo systemctl enable mariadb
sudo systemctl status mariadb
```

### Figure 5 — Vérification du service MariaDB

![Service MariaDB](images/27-mariadb-actif.png)

Connexion à la console MariaDB :

```bash
sudo mariadb
```

### Figure 6 — Connexion à MariaDB

![Console MariaDB](images/28-console-mariadb.png)

### 4.3. Installation de PHP

GLPI nécessite PHP ainsi que plusieurs extensions pour assurer son fonctionnement.

```bash
sudo apt install php libapache2-mod-php -y
sudo apt install php-mysql php-curl -y
sudo apt install php-gd php-intl -y
sudo apt install php-xml php-mbstring -y
sudo apt install php-zip php-bz2 -y
sudo apt install php-ldap php-apcu -y
sudo apt install php-bcmath -y
```

Vérification de la version installée :

```bash
php -v
```

### Figure 7 — Vérification de la version PHP

![Version PHP](images/29-version-php.png)

Vérification des extensions :

```bash
php -m
```

### Figure 8 — Extensions PHP installées

![Extensions PHP](images/30-modules-php.png)

---

## 5. Configuration de la base de données

J'ai créé une base de données ainsi qu'un utilisateur dédié à l'application GLPI.

### Création de la base

```bash
sudo mariadb
```

```sql
CREATE DATABASE glpi;
```

### Création de l'utilisateur

```sql
CREATE USER 'glpi'@'localhost'
IDENTIFIED BY 'MOT_DE_PASSE_CONFIDENTIEL';
```

### Attribution des permissions

```sql
GRANT ALL PRIVILEGES ON glpi.*
TO 'glpi'@'localhost';

FLUSH PRIVILEGES;
```

### Vérification

```sql
SHOW DATABASES;
EXIT;
```

### Figure 9 — Création de la base de données GLPI

![Base de données GLPI](images/31-base-glpi.png)

### Paramètres de connexion

| Paramètre | Valeur |
|---|---|
| Serveur SQL | localhost |
| Base de données | glpi |
| Utilisateur | glpi |
| Mot de passe | Confidentiel |

---

## 6. Déploiement de GLPI

### 6.1. Téléchargement de l'application

J'ai utilisé le dépôt GitHub officiel de GLPI pour télécharger l'application.

```bash
sudo apt install wget tar -y
cd /var/www
```

```bash
sudo wget https://github.com/glpi-project/glpi/releases/download/11.0.14/glpi-11.0.14.tgz
```

### 6.2. Extraction des fichiers

```bash
sudo tar -xzf glpi-11.0.14.tgz
```

### 6.3. Configuration des permissions

```bash
sudo chown -R www-data:www-data /var/www/glpi
```

### 6.4. Configuration du VirtualHost Apache

```bash
sudo nano /etc/apache2/sites-available/glpi.conf
```

Contenu du fichier `glpi.conf` :

```apache
<VirtualHost *:80>
    ServerName 10.7.236.210
    DocumentRoot /var/www/glpi/public

    <Directory /var/www/glpi/public>
        Require all granted
        RewriteEngine On
        RewriteCond %{REQUEST_FILENAME} !-f
        RewriteRule ^(.*)$ index.php [QSA,L]
    </Directory>
</VirtualHost>
```

### 6.5. Activation du site web

```bash
sudo a2ensite glpi.conf
sudo a2dissite 000-default.conf
sudo a2enmod rewrite
sudo apache2ctl configtest
sudo systemctl restart apache2
```

### Figure 10 — Configuration du serveur web GLPI

![Configuration Apache](images/32-configuration-apache.png)

---

## 7. Configuration de l'application GLPI

Après avoir terminé la configuration du serveur, j'ai accédé à l'assistant d'installation depuis mon navigateur.

**Adresse de l'application :**

http://10.7.236.210

### 7.1. Assistant d'installation

### Figure 11 — Interface d'installation de GLPI

![Installation GLPI](images/33-assistant-glpi.png)

### 7.2. Sélection de la langue

J'ai sélectionné le français comme langue principale de l'application.

### Figure 12 — Choix de la langue

![Langue GLPI](images/34-choix-langue.png)

### 7.3. Connexion à MariaDB

J'ai renseigné les paramètres de connexion à la base de données créée précédemment.

### Figure 13 — Configuration de la connexion SQL

![Connexion SQL](images/36-parametres-sql.png)

### Figure 14 — Validation de la connexion SQL

![Connexion réussie](images/37-connexion-sql-reussie.png)

### 7.4. Initialisation de la base de données

J'ai sélectionné la base de données `glpi` afin de permettre à l'application de créer les tables nécessaires.

### Figure 15 — Sélection de la base de données

![Sélection GLPI](images/38-base-existante.png)

### 7.5. Authentification

Une fois l'installation terminée, j'ai accédé à l'interface de connexion de GLPI.

### Figure 16 — Page de connexion

![Connexion GLPI](images/39-page-connexion.png)

### 7.6. Interface d'administration

Le tableau de bord constitue l'interface principale de gestion de l'application.

### Figure 17 — Tableau de bord GLPI

![Tableau de bord](images/40-tableau-de-bord.png)

---

## 8. Administration des utilisateurs

Pour simuler le fonctionnement d'une entreprise, j'ai créé plusieurs comptes utilisateurs.

**Menu :** Administration → Utilisateurs

| Identifiant | Fonction prévue |
|---|---|
| nassimidir | Administrateur |
| employe01 | Employé |
| employe02 | Employé |
| tech | Technicien |

### Figure 18 — Administration du compte utilisateur

![Administration](images/06-compte-admin.png)

### Figure 19 — Liste des utilisateurs de l'entreprise

![Utilisateurs GLPI](images/08-utilisateurs.png)

Cette fonctionnalité permet de centraliser les comptes et de définir les droits d'accès selon les responsabilités de chaque utilisateur.

---

## 9. Gestion du parc informatique

L'une des principales fonctionnalités de GLPI est la gestion centralisée des équipements informatiques.

Dans cette partie, j'ai constitué un inventaire représentant le parc informatique d'une entreprise fictive.

### 9.1. Gestion des ordinateurs

**Menu :** Actifs → Ordinateurs

| Nom de l'équipement | Utilisation |
|---|---|
| PC-ADMIN-01 | Poste administratif |
| PC-EMP-01 | Poste employé |
| PC-EMP-02 | Poste employé |

### Figure 20 — Inventaire des ordinateurs

![Ordinateurs GLPI](images/09-ordinateurs.png)

### 9.2. Gestion des équipements réseau

**Menu :** Actifs → Dispositifs réseau

| Nom | Fabricant | Type |
|---|---|---|
| R-CISCO-01 | Cisco | Routeur |
| SW-CISCO-01 | Cisco | Switch |

### Figure 21 — Inventaire des équipements réseau

![Équipements réseau](images/10-reseau.png)

### 9.3. Gestion des imprimantes

**Menu :** Actifs → Imprimantes

J'ai également enregistré une imprimante dans l'inventaire informatique.

| Nom | Catégorie |
|---|---|
| IMP-HP-01 | Imprimante |

### Figure 22 — Inventaire des imprimantes

![Imprimantes GLPI](images/11-imprimante.png)

### 9.4. Inventaire final

| Catégorie | Quantité |
|---|---:|
| Ordinateurs | 3 |
| Routeurs | 1 |
| Switches | 1 |
| Imprimantes | 1 |
| **Total** | **6** |

```mermaid
pie title Répartition du parc informatique
    "Ordinateurs" : 3
    "Routeurs" : 1
    "Switches" : 1
    "Imprimantes" : 1
```

---

## 10. Gestion de l'assistance informatique

GLPI dispose d'un système de gestion des billets permettant aux utilisateurs de signaler des incidents et aux techniciens de traiter les demandes.

### 10.1. Création d'un billet

Pour tester cette fonctionnalité, j'ai simulé un incident concernant la connexion Internet d'un employé.

**Menu :** Assistance → Billets

| Paramètre | Information |
|---|---|
| Titre | Problème de connexion Internet |
| Type | Incident |
| Priorité | Haute |
| Demandeur | Nassim Idir |
| Technicien | tech |

### Figure 23 — Création et attribution du billet

![Billet GLPI](images/12-billet.png)

### 10.2. Suivi de l'intervention

J'ai enregistré une réponse technique dans le billet afin de documenter l'intervention et le suivi de la demande.

### Figure 24 — Suivi du billet d'assistance

![Suivi du billet](images/13-suivi.png)

### 10.3. Résolution d'un incident

J'ai également testé l'enregistrement et l'approbation d'une solution sur un billet d'assistance.

### Figure 25 — Validation de la solution

![Solution GLPI](images/14-solution.png)

### Processus de gestion d'un incident

```mermaid
flowchart LR
    A[Création] --> B[Attribution]
    B --> C[Intervention]
    C --> D[Solution]
    D --> E[Approbation]
    E --> F[Fermeture]
```

Cette simulation permet de démontrer le fonctionnement d'un service d'assistance informatique avec GLPI.

---

## 11. Validation du projet

| Fonctionnalité | Résultat |
|---|---|
| Installation d'Apache2 | ✅ Réussie |
| Installation de MariaDB | ✅ Réussie |
| Installation de PHP | ✅ Réussie |
| Configuration de la base de données | ✅ Réussie |
| Déploiement de GLPI | ✅ Réussi |
| Accès à l'interface web | ✅ Fonctionnel |
| Création des utilisateurs | ✅ Réussie |
| Inventaire des ordinateurs | ✅ Réussi |
| Inventaire des équipements réseau | ✅ Réussi |
| Inventaire des imprimantes | ✅ Réussi |
| Création des billets d'assistance | ✅ Réussie |
| Approbation d'une solution | ✅ Réussie |

---

## 12. Conclusion

La réalisation de ce projet m'a permis de déployer une solution complète de gestion de parc informatique sur un environnement Linux virtualisé.

J'ai installé et configuré les différents services nécessaires au fonctionnement de GLPI, notamment Apache2, MariaDB et PHP.

L'utilisation de GLPI m'a permis de centraliser la gestion des utilisateurs et des équipements informatiques, ainsi que de simuler le traitement des incidents techniques dans une entreprise.

Ce projet représente une application pratique des connaissances acquises durant ma formation en administration système, en réseautique et en soutien informatique.

---

## 13. Documentation officielle

- [GLPI Project](https://glpi-project.org/)
- [Documentation d'installation GLPI](https://glpi-install.readthedocs.io/)
- [Dépôt GitHub GLPI](https://github.com/glpi-project/glpi)
- [Debian](https://www.debian.org/)
- [Proxmox VE](https://pve.proxmox.com/pve-docs/)
- [Apache2](https://httpd.apache.org/docs/)
- [MariaDB](https://mariadb.com/docs/)

---

**Nassim Idir — 300151504**

**Techniques des systèmes informatiques — Collège Boréal**
