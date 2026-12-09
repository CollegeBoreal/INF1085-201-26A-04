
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

## Accès à l'application GLPI

🌐 **[Accéder directement à mon projet GLPI](http://10.7.236.210)**

- **Serveur :** server238
- **Machine virtuelle :** VM 100
- **Adresse IP :** `10.7.236.210`
- **Port :** 80 (HTTP)

> **Important :** Pour accéder à l'application, il est nécessaire d'être connecté au réseau du Collège Boréal ou au VPN FortiClient.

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

<img width="507" height="333" alt="image" src="https://github.com/user-attachments/assets/c82b3b41-7a95-479a-a1a1-86b4bb1a2d96" />


### Adresse IP du serveur

```bash
ip a
```

L'adresse IP utilisée pour accéder à l'application GLPI est :

```
10.7.236.210
```

### Figure 2 — Adresse IP du serveur Debian

<img width="556" height="190" alt="image" src="https://github.com/user-attachments/assets/4e2ac5e0-4d0c-4df5-b125-20efa32e09ea" />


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
<img width="516" height="337" alt="image" src="https://github.com/user-attachments/assets/8da8b902-81d0-4906-9064-5073563bc4b6" />


### Figure 4 — Page web du serveur Apache2
<img width="1587" height="1021" alt="image" src="https://github.com/user-attachments/assets/a636fb71-b267-4fbf-8210-1a4a9a00a374" />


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

<img width="510" height="331" alt="image" src="https://github.com/user-attachments/assets/d32bde3d-c0d0-48eb-9527-bd75853ddbcf" />


Connexion à la console MariaDB :

```bash
sudo mariadb
```

### Figure 6 — Connexion à MariaDB

<img width="515" height="337" alt="image" src="https://github.com/user-attachments/assets/4aec3ee4-ad22-4db1-bac4-38e7cbdcf6a3" />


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

<img width="993" height="652" alt="image" src="https://github.com/user-attachments/assets/0ed6e953-7f61-4148-a341-df343357d06a" />

Vérification des extensions :

```bash
php -m
```

### Figure 8 — Extensions PHP installées

<img width="1005" height="648" alt="image" src="https://github.com/user-attachments/assets/4f2ccf38-51e6-4818-b80c-9d1d5035ef8c" />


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

<img width="988" height="653" alt="image" src="https://github.com/user-attachments/assets/f7953b8f-c935-424e-a579-8e8971eb26f5" />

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

<img width="993" height="647" alt="image" src="https://github.com/user-attachments/assets/c62e9827-b107-4ba2-8433-ebb5d4cffb79" />


---

## 7. Configuration de l'application GLPI

Après avoir terminé la configuration du serveur, j'ai accédé à l'assistant d'installation depuis mon navigateur.

**Adresse de l'application :**

http://10.7.236.210

### 7.1. Assistant d'installation

### Figure 11 — Interface d'installation de GLPI
<img width="1266" height="957" alt="image" src="https://github.com/user-attachments/assets/52871ebf-971d-48ae-8135-87c552f0f195" />


### 7.2. Sélection de la langue

J'ai sélectionné le français comme langue principale de l'application.

### Figure 12 — Choix de la langue
<img width="1447" height="457" alt="image" src="https://github.com/user-attachments/assets/73603f27-bc2a-4ca3-a18f-2e57d8ca65ed" />


### 7.3. Connexion à MariaDB

J'ai renseigné les paramètres de connexion à la base de données créée précédemment.

### Figure 13 — Configuration de la connexion SQL
<img width="1567" height="902" alt="image" src="https://github.com/user-attachments/assets/ebb4d4a6-9f19-4caa-80aa-43551452ef50" />


### Figure 14 — Validation de la connexion SQL
<img width="1067" height="833" alt="image" src="https://github.com/user-attachments/assets/73395e00-97cf-4231-b52c-1f424a0135e5" />


### 7.4. Initialisation de la base de données

J'ai sélectionné la base de données `glpi` afin de permettre à l'application de créer les tables nécessaires.

### Figure 15 — Sélection de la base de données
<img width="1168" height="806" alt="image" src="https://github.com/user-attachments/assets/e66561d0-c4f1-45bb-88ed-d77fed8891d3" />

### 7.5. Authentification

Une fois l'installation terminée, j'ai accédé à l'interface de connexion de GLPI.

### Figure 16 — Page de connexion
<img width="1487" height="930" alt="image" src="https://github.com/user-attachments/assets/be5996ca-c060-4b98-bd3d-6f58d222cb19" />


### 7.6. Interface d'administration

Le tableau de bord constitue l'interface principale de gestion de l'application.

### Figure 17 — Tableau de bord GLPI
<img width="1915" height="1017" alt="image" src="https://github.com/user-attachments/assets/d0eed3b1-fc85-417e-8550-1e07c6b0d3f5" />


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
<img width="1583" height="903" alt="image" src="https://github.com/user-attachments/assets/72c7119b-fc95-4e74-bf48-201f443a8797" />

### Figure 19 — Liste des utilisateurs de l'entreprise
<img width="1887" height="1013" alt="image" src="https://github.com/user-attachments/assets/01abe0c9-c865-4708-961d-042e7d15d687" />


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
<img width="1912" height="543" alt="image" src="https://github.com/user-attachments/assets/5df1edc9-ee83-4b11-8e60-c8ee9ad60971" />

### 9.2. Gestion des équipements réseau

**Menu :** Actifs → Dispositifs réseau

| Nom | Fabricant | Type |
|---|---|---|
| R-CISCO-01 | Cisco | Routeur |
| SW-CISCO-01 | Cisco | Switch |

### Figure 21 — Inventaire des équipements réseau
<img width="1910" height="417" alt="image" src="https://github.com/user-attachments/assets/a3454c9a-aaa8-48a1-ad6c-864e045e9daa" />

### 9.3. Gestion des imprimantes

**Menu :** Actifs → Imprimantes

J'ai également enregistré une imprimante dans l'inventaire informatique.

| Nom | Catégorie |
|---|---|
| IMP-HP-01 | Imprimante |

### Figure 22 — Inventaire des imprimantes
<img width="1918" height="337" alt="image" src="https://github.com/user-attachments/assets/65e95576-c3d4-4a34-a240-6905fe0d4ed1" />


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
<img width="1917" height="731" alt="image" src="https://github.com/user-attachments/assets/ebf59b49-3958-495a-a811-c30fbb011290" />


### 10.2. Suivi de l'intervention

J'ai enregistré une réponse technique dans le billet afin de documenter l'intervention et le suivi de la demande.

### Figure 24 — Suivi du billet d'assistance

<img width="1161" height="922" alt="image" src="https://github.com/user-attachments/assets/019cce84-1466-47b3-a08d-f356564f64fa" />

### 10.3. Résolution d'un incident

J'ai également testé l'enregistrement et l'approbation d'une solution sur un billet d'assistance.

### Figure 25 — Validation de la solution
<img width="1150" height="772" alt="image" src="https://github.com/user-attachments/assets/6d8d68f5-6934-43a2-8d63-b5b63d97770e" />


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

<img width="507" height="333" alt="image" src="https://github.com/user-attachments/assets/c82b3b41-7a95-479a-a1a1-86b4bb1a2d96" />


### Adresse IP du serveur

```bash
ip a
```

L'adresse IP utilisée pour accéder à l'application GLPI est :

```
10.7.236.210
```

### Figure 2 — Adresse IP du serveur Debian

<img width="556" height="190" alt="image" src="https://github.com/user-attachments/assets/4e2ac5e0-4d0c-4df5-b125-20efa32e09ea" />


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
<img width="516" height="337" alt="image" src="https://github.com/user-attachments/assets/8da8b902-81d0-4906-9064-5073563bc4b6" />


### Figure 4 — Page web du serveur Apache2
<img width="1587" height="1021" alt="image" src="https://github.com/user-attachments/assets/a636fb71-b267-4fbf-8210-1a4a9a00a374" />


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

<img width="510" height="331" alt="image" src="https://github.com/user-attachments/assets/d32bde3d-c0d0-48eb-9527-bd75853ddbcf" />


Connexion à la console MariaDB :

```bash
sudo mariadb
```

### Figure 6 — Connexion à MariaDB

<img width="515" height="337" alt="image" src="https://github.com/user-attachments/assets/4aec3ee4-ad22-4db1-bac4-38e7cbdcf6a3" />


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

<img width="993" height="652" alt="image" src="https://github.com/user-attachments/assets/0ed6e953-7f61-4148-a341-df343357d06a" />

Vérification des extensions :

```bash
php -m
```

### Figure 8 — Extensions PHP installées

<img width="1005" height="648" alt="image" src="https://github.com/user-attachments/assets/4f2ccf38-51e6-4818-b80c-9d1d5035ef8c" />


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

<img width="988" height="653" alt="image" src="https://github.com/user-attachments/assets/f7953b8f-c935-424e-a579-8e8971eb26f5" />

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

<img width="993" height="647" alt="image" src="https://github.com/user-attachments/assets/c62e9827-b107-4ba2-8433-ebb5d4cffb79" />


---

## 7. Configuration de l'application GLPI

Après avoir terminé la configuration du serveur, j'ai accédé à l'assistant d'installation depuis mon navigateur.

**Adresse de l'application :**

http://10.7.236.210

### 7.1. Assistant d'installation

### Figure 11 — Interface d'installation de GLPI
<img width="1266" height="957" alt="image" src="https://github.com/user-attachments/assets/52871ebf-971d-48ae-8135-87c552f0f195" />


### 7.2. Sélection de la langue

J'ai sélectionné le français comme langue principale de l'application.

### Figure 12 — Choix de la langue
<img width="1447" height="457" alt="image" src="https://github.com/user-attachments/assets/73603f27-bc2a-4ca3-a18f-2e57d8ca65ed" />


### 7.3. Connexion à MariaDB

J'ai renseigné les paramètres de connexion à la base de données créée précédemment.

### Figure 13 — Configuration de la connexion SQL
<img width="1567" height="902" alt="image" src="https://github.com/user-attachments/assets/ebb4d4a6-9f19-4caa-80aa-43551452ef50" />


### Figure 14 — Validation de la connexion SQL
<img width="1067" height="833" alt="image" src="https://github.com/user-attachments/assets/73395e00-97cf-4231-b52c-1f424a0135e5" />


### 7.4. Initialisation de la base de données

J'ai sélectionné la base de données `glpi` afin de permettre à l'application de créer les tables nécessaires.

### Figure 15 — Sélection de la base de données
<img width="1168" height="806" alt="image" src="https://github.com/user-attachments/assets/e66561d0-c4f1-45bb-88ed-d77fed8891d3" />

### 7.5. Authentification

Une fois l'installation terminée, j'ai accédé à l'interface de connexion de GLPI.

### Figure 16 — Page de connexion
<img width="1487" height="930" alt="image" src="https://github.com/user-attachments/assets/be5996ca-c060-4b98-bd3d-6f58d222cb19" />


### 7.6. Interface d'administration

Le tableau de bord constitue l'interface principale de gestion de l'application.

### Figure 17 — Tableau de bord GLPI
<img width="1915" height="1017" alt="image" src="https://github.com/user-attachments/assets/d0eed3b1-fc85-417e-8550-1e07c6b0d3f5" />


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
<img width="1583" height="903" alt="image" src="https://github.com/user-attachments/assets/72c7119b-fc95-4e74-bf48-201f443a8797" />

### Figure 19 — Liste des utilisateurs de l'entreprise
<img width="1887" height="1013" alt="image" src="https://github.com/user-attachments/assets/01abe0c9-c865-4708-961d-042e7d15d687" />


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
<img width="1912" height="543" alt="image" src="https://github.com/user-attachments/assets/5df1edc9-ee83-4b11-8e60-c8ee9ad60971" />

### 9.2. Gestion des équipements réseau

**Menu :** Actifs → Dispositifs réseau

| Nom | Fabricant | Type |
|---|---|---|
| R-CISCO-01 | Cisco | Routeur |
| SW-CISCO-01 | Cisco | Switch |

### Figure 21 — Inventaire des équipements réseau
<img width="1910" height="417" alt="image" src="https://github.com/user-attachments/assets/a3454c9a-aaa8-48a1-ad6c-864e045e9daa" />

### 9.3. Gestion des imprimantes

**Menu :** Actifs → Imprimantes

J'ai également enregistré une imprimante dans l'inventaire informatique.

| Nom | Catégorie |
|---|---|
| IMP-HP-01 | Imprimante |

### Figure 22 — Inventaire des imprimantes
<img width="1918" height="337" alt="image" src="https://github.com/user-attachments/assets/65e95576-c3d4-4a34-a240-6905fe0d4ed1" />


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
<img width="1917" height="731" alt="image" src="https://github.com/user-attachments/assets/ebf59b49-3958-495a-a811-c30fbb011290" />


### 10.2. Suivi de l'intervention

J'ai enregistré une réponse technique dans le billet afin de documenter l'intervention et le suivi de la demande.

### Figure 24 — Suivi du billet d'assistance

<img width="1161" height="922" alt="image" src="https://github.com/user-attachments/assets/019cce84-1466-47b3-a08d-f356564f64fa" />

### 10.3. Résolution d'un incident

J'ai également testé l'enregistrement et l'approbation d'une solution sur un billet d'assistance.

### Figure 25 — Validation de la solution
<img width="1150" height="772" alt="image" src="https://github.com/user-attachments/assets/6d8d68f5-6934-43a2-8d63-b5b63d97770e" />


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
