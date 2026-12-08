# Gestion d'un parc informatique avec GLPI

**Étudiant :** Nassim Idir  
**Numéro étudiant :** 300151504  
**Cours :** INF1085 — Linux  
**Établissement :** Collège Boréal  
**Date :** 7–8 décembre 2026

---

## 1. Présentation du projet

Mon projet consiste à mettre en place une plateforme de gestion de parc informatique sur une machine virtuelle Debian hébergée dans Proxmox.

GLPI (Gestionnaire Libre de Parc Informatique) permet de centraliser la gestion des équipements informatiques, des utilisateurs et des demandes d'assistance.

J'ai choisi ce projet pour mettre en pratique mes connaissances en administration Linux, en configuration réseau, en installation de services web et en gestion de bases de données.

## 2. Architecture et environnement

| Élément | Configuration |
|---|---|
| Hyperviseur | Proxmox VE |
| Serveur | server238 |
| Machine virtuelle | 100 (Nassimidir) |
| Système d'exploitation | Debian 13.7 (trixie) |
| Interface réseau | ens18 |
| Adresse IPv4 | 10.7.236.210/23 |
| Masque de sous-réseau | 255.255.254.0 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |
| Serveur web | Apache2 |
| Base de données | MariaDB 11.8.9 |
| Langage | PHP 8.4.28 |
| Application | GLPI |

### Architecture du projet

```mermaid
flowchart TD
    A[Navigateur Windows] -->|HTTP| C
    subgraph B[VM Debian - 10.7.236.210]
        C[Apache2] --> D[GLPI / PHP]
        D --> E[(MariaDB)]
    end
```

## 3. Configuration réseau et résolution du conflit IP

Ma machine virtuelle est hébergée sur le serveur Proxmox server238. L'adresse IP attribuée par le professeur est 10.7.236.210.

![Adresse IP attribuée](images/15-ip-attribuee.png)

![Machine virtuelle Proxmox](images/16-vm-proxmox.png)

### 3.1. Configuration de l'adresse IP statique

J'ai utilisé NetworkManager pour configurer manuellement l'adresse IP de ma machine virtuelle.

Les premières tentatives ont échoué à cause d'erreurs de syntaxe.

![Erreur de syntaxe](images/17-erreur-syntaxe.png)

J'ai corrigé les commandes de configuration réseau.

![Correction de l'adresse IP](images/18-correction-adresse.png)

Malgré la correction, la connexion ne pouvait toujours pas être activée.

![Échec de l'activation](images/19-echec-activation.png)

### 3.2. Diagnostic du problème

J'ai vérifié l'état de la carte réseau avec les commandes suivantes :

```bash
nmcli device status
```

![État de l'interface réseau](images/20-etat-interface.png)

```bash
ip link show ens18
```

![Vérification de la carte réseau](images/21-lien-reseau.png)

L'interface réseau était bien détectée, mais la connexion était inactive.

J'ai ensuite consulté les journaux de NetworkManager.

```bash
sudo journalctl -u NetworkManager -n 20
```

![Journaux NetworkManager](images/22-journal-initial.png)

```bash
sudo journalctl -u NetworkManager -p warning -n 10 --no-pager
```

![Avertissements réseau](images/23-avertissements.png)

### 3.3. Identification du conflit d'adresses IP

Les journaux de NetworkManager ont montré que mon adresse IP était déjà utilisée par une autre machine virtuelle.

![Conflit d'adresse IP](images/01-conflit-ip.png)

J'ai utilisé les commandes suivantes depuis le serveur Proxmox pour identifier l'origine du conflit.

```bash
ping -c 3 10.7.236.210
ip neigh | grep 10.7.236.210
bridge fdb show
```

La recherche de l'adresse MAC dans les configurations Proxmox a permis de localiser l'autre machine virtuelle.

Après la libération de mon adresse IP, ma machine Debian a récupéré sa connexion réseau. La méthode exacte de libération de l'adresse n'est pas documentée ici.

### 3.4. Configuration IPv4

```bash
sudo nmcli con mod "Wired connection 1" ipv4.method manual
sudo nmcli con mod "Wired connection 1" ipv4.addresses 10.7.236.210/23
sudo nmcli con mod "Wired connection 1" ipv4.gateway 10.7.237.1
sudo nmcli con mod "Wired connection 1" ipv4.dns 8.8.8.8
sudo nmcli con up "Wired connection 1"
```

Vérification de l'adresse IP :

```bash
ip a
```

![Adresse IP de Debian](images/02-adresse-ip.png)

### 3.5. Test de la passerelle

```bash
ping -c 4 10.7.237.1
```

Le test a réussi avec quatre paquets reçus et 0 % de perte.

![Test de la passerelle](images/03-passerelle.png)

### 3.6. Test de la connexion Internet

```bash
ping -c 4 8.8.8.8
```

Le test confirme que la connexion Internet fonctionne correctement.

![Test Internet](images/04-internet.png)

### 3.7. Vérification du DNS

```bash
ping -c 4 google.com
```

La résolution DNS fonctionne correctement. Les quatre paquets ont été reçus avec succès.

![Test DNS](images/05-dns.png)

---

## 4. Installation des services Linux

### 4.1. Vérification de la version Debian

```bash
cat /etc/os-release
```

Le système d'exploitation installé est Debian 13.7 (trixie).

![Version Debian](images/24-version-debian.png)

### 4.2. Mise à jour du système

```bash
sudo apt update
```

### 4.3. Installation du serveur Apache2

Apache2 permet d'héberger l'application web GLPI.

```bash
sudo apt install apache2 -y
sudo systemctl start apache2
sudo systemctl enable apache2
sudo systemctl status apache2
```

Le service Apache2 est actif et fonctionne correctement.

![Service Apache actif](images/25-apache-actif.png)

J'ai ensuite testé le serveur web depuis mon navigateur en utilisant l'adresse suivante :

http://10.7.236.210

![Page Apache](images/26-page-apache.png)

L'affichage de la page par défaut confirme que le serveur Apache est opérationnel.

### 4.4. Installation de MariaDB

MariaDB est utilisé pour stocker les informations de GLPI, notamment les utilisateurs, les équipements et les billets d'assistance.

```bash
sudo apt install mariadb-server -y
sudo systemctl start mariadb
sudo systemctl enable mariadb
sudo systemctl status mariadb
```

![Service MariaDB actif](images/27-mariadb-actif.png)

Connexion à MariaDB :

```bash
sudo mariadb
```

![Console MariaDB](images/28-console-mariadb.png)

La version de MariaDB installée est 11.8.9.

### 4.5. Installation de PHP et de ses extensions

PHP permet d'exécuter l'application GLPI.

```bash
sudo apt install php libapache2-mod-php -y
sudo apt install php-mysql php-curl -y
sudo apt install php-gd php-intl -y
sudo apt install php-xml php-mbstring -y
sudo apt install php-zip php-bz2 -y
sudo apt install php-ldap php-apcu -y
sudo apt install php-bcmath -y
```

Activation du module Rewrite :

```bash
sudo a2enmod rewrite
sudo systemctl restart apache2
```

Vérification de la version PHP :

```bash
php -v
```

La version installée est PHP 8.4.28.

![Version PHP](images/29-version-php.png)

Vérification des extensions installées :

```bash
php -m
```

![Extensions PHP](images/30-modules-php.png)

---

## 5. Création de la base de données GLPI

### 5.1. Connexion à MariaDB

```bash
sudo mariadb
```

### 5.2. Création de la base de données et de l'utilisateur

```sql
CREATE DATABASE glpi;

CREATE USER 'glpi'@'localhost'
IDENTIFIED BY 'REMPLACER_PAR_UN_MOT_DE_PASSE_FORT';

GRANT ALL PRIVILEGES ON glpi.*
TO 'glpi'@'localhost';

FLUSH PRIVILEGES;

SHOW DATABASES;

EXIT;
```

### 5.3. Test de connexion

```bash
mariadb -u glpi -p glpi
```

Le mot de passe réel est masqué pour des raisons de sécurité.

![Création de la base de données GLPI](images/31-base-glpi.png)

---

## 6. Installation et configuration de GLPI

### 6.1. Installation des outils nécessaires

```bash
sudo apt install wget tar -y
```

### 6.2. Téléchargement de GLPI

J'ai téléchargé la version GLPI 11.0.14 depuis le dépôt officiel GitHub.

```bash
cd /var/www
sudo wget https://github.com/glpi-project/glpi/releases/download/11.0.14/glpi-11.0.14.tgz
```

### 6.3. Décompression des fichiers

```bash
sudo tar -xzf glpi-11.0.14.tgz
```

### 6.4. Configuration des permissions

```bash
sudo chown -R www-data:www-data /var/www/glpi
```

### 6.5. Configuration du serveur Apache

Création du fichier de configuration :

```bash
sudo nano /etc/apache2/sites-available/glpi.conf
```

Contenu du fichier :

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

### 6.6. Activation du site GLPI

```bash
sudo a2ensite glpi.conf
sudo a2dissite 000-default.conf
sudo a2enmod rewrite
sudo apache2ctl configtest
sudo systemctl restart apache2
```

La commande de vérification retourne `Syntax OK`, malgré un avertissement concernant le nom de domaine du serveur.

![Configuration Apache](images/32-configuration-apache.png)

### 6.7. Accès à GLPI

J'ai ouvert mon navigateur et accédé à l'adresse suivante :

http://10.7.236.210

![Assistant d'installation GLPI](images/33-assistant-glpi.png)

### 6.8. Sélection de la langue

J'ai sélectionné la langue française pour l'installation.

![Choix de la langue](images/34-choix-langue.png)

### 6.9. Configuration de la connexion SQL

![Formulaire SQL](images/35-formulaire-sql.png)

J'ai renseigné les informations de connexion à MariaDB.

| Paramètre | Valeur |
|---|---|
| Serveur SQL | localhost |
| Utilisateur SQL | glpi |
| Base de données | glpi |
| Mot de passe | Confidentiel |

![Paramètres SQL](images/36-parametres-sql.png)

### 6.10. Test de connexion à la base de données

La connexion à MariaDB a réussi.

![Connexion SQL réussie](images/37-connexion-sql-reussie.png)

J'ai ensuite sélectionné la base de données glpi déjà créée.

![Sélection de la base GLPI](images/38-base-existante.png)

### 6.11. Connexion à l'application

Après avoir terminé l'installation, j'ai accédé à la page de connexion de GLPI.

![Page de connexion GLPI](images/39-page-connexion.png)

### 6.12. Tableau de bord

![Tableau de bord GLPI](images/40-tableau-de-bord.png)

Le tableau de bord permet d'accéder aux différentes fonctionnalités de GLPI et de consulter les statistiques du parc informatique.

Les statistiques affichées initialement correspondent à des données de démonstration, et non aux équipements réels de mon projet.

---

## 7. Administration et création des utilisateurs

### 7.1. Gestion du compte administrateur

J'ai accédé au menu **Administration → Utilisateurs** pour consulter les informations du compte administrateur.

![Compte administrateur](images/06-compte-admin.png)

### 7.2. Paramètres de sécurité

GLPI propose une fonctionnalité d'authentification à deux facteurs pour renforcer la sécurité des utilisateurs.

![Paramètres de sécurité](images/07-securite.png)

L'activation de cette fonctionnalité reste à vérifier.

### 7.3. Création des utilisateurs

J'ai créé mon compte personnel et deux comptes employés pour simuler le fonctionnement d'une entreprise.

| Identifiant | Utilisation |
|---|---|
| nassimidir | Compte personnel |
| employe01 | Employé |
| employe02 | Employé |
| tech | Technicien existant |

![Liste des utilisateurs](images/08-utilisateurs.png)

Les coordonnées personnelles sont masquées dans la capture.

Les profils des nouveaux utilisateurs et la modification des mots de passe par défaut restent à vérifier.

---

## 8. Gestion du parc informatique

J'ai créé plusieurs équipements informatiques dans GLPI afin de simuler le parc informatique d'une entreprise.

### 8.1. Ajout des ordinateurs

Dans le menu **Actifs → Ordinateurs**, j'ai ajouté trois ordinateurs.

| Nom | Type |
|---|---|
| PC-ADMIN-01 | Ordinateur |
| PC-EMP-01 | Ordinateur |
| PC-EMP-02 | Ordinateur |

![Liste des ordinateurs](images/09-ordinateurs.png)

### 8.2. Ajout des équipements réseau

Dans le menu **Actifs → Dispositifs réseau**, j'ai ajouté un routeur et un switch Cisco.

| Nom | Type | Fabricant |
|---|---|---|
| R-CISCO-01 | Routeur | Cisco |
| SW-CISCO-01 | Switch | Cisco |

![Équipements réseau](images/10-reseau.png)

### 8.3. Ajout d'une imprimante

Dans le menu **Actifs → Imprimantes**, j'ai ajouté une imprimante.

| Nom | Type |
|---|---|
| IMP-HP-01 | Imprimante |

![Liste des imprimantes](images/11-imprimante.png)

### 8.4. Bilan du parc informatique

| Équipement | Quantité |
|---|---:|
| Ordinateurs | 3 |
| Routeurs | 1 |
| Switches | 1 |
| Imprimantes | 1 |
| **Total** | **6** |

Ces équipements constituent un inventaire de simulation. Certaines caractéristiques, comme le modèle du switch et le fabricant de l'imprimante, restent à compléter ou à corriger.

---

## 9. Gestion des billets d'assistance

GLPI permet de gérer les incidents informatiques signalés par les utilisateurs et de suivre les interventions des techniciens.

### 9.1. Création d'un billet

Dans le menu **Assistance → Billets**, j'ai créé un billet concernant un problème de connexion Internet.

| Champ | Valeur |
|---|---|
| Numéro du billet | 1 |
| Titre | Problème de connexion Internet |
| Priorité | Haute |
| Demandeur | Nassim Idir |
| Technicien | tech |
| Statut initial | En cours (attribué) |

![Création du billet](images/12-billet.png)

### Description du problème

L'employé ne parvient plus à accéder à Internet depuis son ordinateur PC-EMP-01. Une intervention technique est nécessaire pour vérifier la configuration réseau et rétablir la connexion.

### 9.2. Intervention technique

Après vérification de la configuration réseau de l'ordinateur, un conflit d'adresses IP a été identifié dans le scénario simulé.

L'adresse IP a été libérée et la connexion réseau a été réactivée.

Les tests de connectivité vers la passerelle, Internet et le serveur DNS ont été effectués avec succès.

![Suivi du billet](images/13-suivi.png)

### 9.3. Résolution et approbation de la solution

Sur le billet numéro 2, j'ai ajouté une solution officielle, puis approuvé cette solution dans GLPI.

![Solution approuvée](images/14-solution.png)

Cette simulation m'a permis de comprendre le processus de traitement d'un incident informatique.

Le scénario est inspiré du conflit d'adresses IP réellement rencontré pendant la configuration de ma machine Debian.

L'état final du billet numéro 1 reste à vérifier.

---

## 10. Résultats et améliorations

### 10.1. Résultats obtenus

| Fonctionnalité | Résultat |
|---|---|
| Configuration réseau | Réussie |
| Résolution du conflit IP | Réussie |
| Connexion Internet | Fonctionnelle |
| Résolution DNS | Fonctionnelle |
| Serveur Apache2 | Fonctionnel |
| Base de données MariaDB | Fonctionnelle |
| Installation de PHP | Réussie |
| Installation de GLPI | Réussie |
| Création des utilisateurs | Réussie |
| Gestion des ordinateurs | Réussie |
| Gestion des équipements réseau | Réussie |
| Gestion des imprimantes | Réussie |
| Création des billets | Réussie |
| Approbation d'une solution | Réussie |

### 10.2. Améliorations possibles

Pour améliorer mon projet, je pourrais :

- Sécuriser l'accès à GLPI avec HTTPS.
- Configurer des sauvegardes automatiques.
- Vérifier les permissions des utilisateurs.
- Sécuriser les comptes par défaut.
- Installer GLPI Agent pour automatiser l'inventaire.
- Configurer les notifications par courriel.
- Compléter les informations des équipements.

---

## 11. Conclusion

Ce projet m'a permis de mettre en pratique les connaissances acquises durant mon cours Linux.

J'ai réussi à configurer une machine virtuelle Debian sur Proxmox, à identifier et diagnostiquer un conflit d'adresses IP, puis à vérifier le fonctionnement de la connexion réseau.

J'ai également installé et configuré les services Apache2, MariaDB et PHP nécessaires au fonctionnement de GLPI.

Grâce à cette plateforme, j'ai pu créer des utilisateurs, enregistrer des équipements informatiques et simuler la gestion des incidents techniques dans une entreprise.

Ce projet m'a permis de développer mes compétences en administration système, en réseautique, en gestion de bases de données et en assistance informatique.

---

## 12. Références

- [Site officiel GLPI](https://glpi-project.org/)
- [Documentation GLPI](https://glpi-install.readthedocs.io/)
- [Dépôt GitHub officiel GLPI](https://github.com/glpi-project/glpi)
- [Documentation Proxmox VE](https://pve.proxmox.com/pve-docs/)
- [Site officiel Debian](https://www.debian.org/)

---

**Réalisé par Nassim Idir**

**300151504 — Collège Boréal — INF1085**
