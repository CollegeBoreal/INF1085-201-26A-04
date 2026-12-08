AFFICHE LE ICI
Gestion d'un parc informatique avec GLPI
Étudiant : Nassim Idir
Numéro étudiant : 300151504
Cours : INF1085 — Linux
Établissement : Collège Boréal
Date : 8 décembre 2026

1. Présentation du projet
Dans le cadre du cours INF1085, j'ai réalisé un projet de gestion de parc informatique avec GLPI sur une machine virtuelle Debian hébergée dans Proxmox.

GLPI (Gestionnaire Libre de Parc Informatique) est une application web open source permettant de centraliser la gestion des équipements informatiques, des utilisateurs et des demandes d'assistance technique.

Objectifs du projet
Installer et configurer un serveur Linux.

Installer Apache2, MariaDB et PHP.

Déployer l'application GLPI.

Créer et gérer des utilisateurs.

Gérer un inventaire informatique.

Créer et traiter des billets d'assistance.

2. Architecture et environnement de travail
Élément

Configuration

Hyperviseur

Proxmox VE

Serveur physique

server238

Machine virtuelle

VM 100 — Nassimidir

Système d'exploitation

Debian 13.7 (trixie)

Interface réseau

ens18

Adresse IP

10.7.236.210/23

Passerelle

10.7.237.1

DNS

8.8.8.8

Serveur web

Apache2

Base de données

MariaDB 11.8.9

PHP

8.4.28

Version GLPI téléchargée

11.0.14

Architecture du projet

3. Préparation de la machine virtuelle
3.1. Configuration de l'adresse IP statique
sudo nmcli con mod "Wired connection 1" ipv4.method manual
sudo nmcli con mod "Wired connection 1" ipv4.addresses 10.7.236.210/23
sudo nmcli con mod "Wired connection 1" ipv4.gateway 10.7.237.1
sudo nmcli con mod "Wired connection 1" ipv4.dns 8.8.8.8
sudo nmcli con up "Wired connection 1"
ip a

Figure 1 — Vérification de l'adresse IP de Debian

Adresse IP
3.2. Vérification de la passerelle
ping -c 4 10.7.237.1

Figure 2 — Test de communication avec la passerelle

Passerelle
3.3. Vérification de la connexion Internet
ping -c 4 8.8.8.8

Figure 3 — Test de la connexion Internet

Internet
3.4. Vérification du DNS
ping -c 4 google.com

Figure 4 — Test de la résolution DNS

DNS
Les tests de connectivité ont été réalisés avec succès et sans perte de paquets.

4. Installation des services Linux
4.1. Vérification de la version Debian
cat /etc/os-release

Figure 5 — Version du système d'exploitation Debian 13.7

Debian
4.2. Mise à jour des paquets
sudo apt update

Cette commande permet d'actualiser la liste des paquets disponibles dans les dépôts Debian.

4.3. Installation du serveur web Apache2
Apache2 est le serveur web utilisé pour héberger l'application GLPI.

sudo apt install apache2 -y
sudo systemctl start apache2
sudo systemctl enable apache2
sudo systemctl status apache2

Figure 6 — Vérification du service Apache2 actif

Apache2
4.4. Test du serveur web
J'ai ouvert mon navigateur et saisi l'adresse suivante :

http://10.7.236.210
Figure 7 — Page d'accueil du serveur Apache2

Page Apache
L'affichage de la page par défaut confirme que le serveur web est opérationnel.

4.5. Installation de MariaDB
MariaDB permet de stocker les utilisateurs, les équipements et les billets d'assistance de GLPI.

sudo apt install mariadb-server -y
sudo systemctl start mariadb
sudo systemctl enable mariadb
sudo systemctl status mariadb

Figure 8 — Vérification du service MariaDB

MariaDB
4.6. Connexion à MariaDB
sudo mariadb

Figure 9 — Connexion à la console MariaDB 11.8.9

Console MariaDB
4.7. Installation de PHP et de ses extensions
PHP est nécessaire pour assurer le fonctionnement dynamique de l'application GLPI.

sudo apt install php libapache2-mod-php -y
sudo apt install php-mysql php-curl -y
sudo apt install php-gd php-intl -y
sudo apt install php-xml php-mbstring -y
sudo apt install php-zip php-bz2 -y
sudo apt install php-ldap php-apcu -y
sudo apt install php-bcmath -y

Activation du module Rewrite :

sudo a2enmod rewrite
sudo systemctl restart apache2

Vérification de la version PHP :

php -v

Figure 10 — Installation et vérification de PHP 8.4.28

PHP
Vérification des extensions installées :

php -m

Figure 11 — Liste des extensions PHP installées

Extensions PHP
5. Création de la base de données GLPI
5.1. Connexion à MariaDB
sudo mariadb

5.2. Création de la base de données
CREATE DATABASE glpi;

5.3. Création de l'utilisateur SQL
CREATE USER 'glpi'@'localhost'
IDENTIFIED BY 'MOT_DE_PASSE_CONFIDENTIEL';

5.4. Attribution des permissions
GRANT ALL PRIVILEGES ON glpi.*
TO 'glpi'@'localhost';

FLUSH PRIVILEGES;

5.5. Vérification de la base de données
SHOW DATABASES;

Figure 12 — Création de la base de données et attribution des permissions

Base GLPI
5.6. Test de connexion à la base de données
EXIT;

mariadb -u glpi -p glpi

Paramètre

Valeur

Serveur SQL

localhost

Base de données

glpi

Utilisateur SQL

glpi

Mot de passe

Confidentiel

Le mot de passe est volontairement masqué pour des raisons de sécurité.

6. Installation de GLPI
6.1. Installation des outils nécessaires
sudo apt install wget tar -y

6.2. Téléchargement de GLPI 11.0.14
cd /var/www

sudo wget https://github.com/glpi-project/glpi/releases/download/11.0.14/glpi-11.0.14.tgz

6.3. Extraction de l'archive
sudo tar -xzf glpi-11.0.14.tgz

6.4. Configuration des permissions
sudo chown -R www-data:www-data /var/www/glpi

6.5. Configuration du serveur Apache
sudo nano /etc/apache2/sites-available/glpi.conf

Contenu du fichier de configuration :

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
6.6. Activation du site GLPI
sudo a2ensite glpi.conf
sudo a2dissite 000-default.conf
sudo a2enmod rewrite
sudo apache2ctl configtest
sudo systemctl restart apache2

Figure 13 — Installation de GLPI et configuration du serveur Apache

Configuration Apache
Le résultat Syntax OK confirme que la syntaxe de la configuration Apache est correcte.

7. Installation graphique de GLPI
7.1. Accès à l'assistant d'installation
J'ai accédé à GLPI depuis mon navigateur web à l'adresse http://10.7.236.210.

Figure 14 — Page d'accueil de l'assistant d'installation GLPI

Assistant GLPI
7.2. Sélection de la langue
J'ai sélectionné la langue française pour faciliter l'utilisation et l'administration de la plateforme.

Figure 15 — Sélection de la langue d'installation

Langue
7.3. Configuration de la connexion SQL
Figure 16 — Formulaire de connexion à la base de données

Formulaire SQL
J'ai renseigné les informations de connexion à MariaDB.

Figure 17 — Saisie des paramètres de connexion SQL

Paramètres SQL
7.4. Vérification de la connexion
Figure 18 — Connexion à la base de données réussie

Connexion SQL
7.5. Sélection de la base de données
J'ai sélectionné la base de données glpi créée précédemment.

Figure 19 — Sélection de la base de données existante

Base GLPI
7.6. Connexion à l'application
Après avoir terminé l'installation, j'ai accédé à la page d'authentification de GLPI.

Figure 20 — Interface de connexion GLPI

Connexion GLPI
7.7. Tableau de bord
Le tableau de bord centralise les différentes fonctionnalités de gestion du parc informatique.

Figure 21 — Tableau de bord principal de GLPI

Tableau de bord
Les statistiques affichées initialement correspondent aux données de démonstration de GLPI.

8. Administration des utilisateurs
8.1. Gestion du compte administrateur
J'ai accédé au menu Administration → Utilisateurs pour consulter et configurer les comptes.

Figure 22 — Configuration du compte administrateur GLPI

Administrateur
8.2. Paramètres de sécurité
GLPI propose une fonctionnalité d'authentification à deux facteurs permettant de renforcer la sécurité des utilisateurs.

Figure 23 — Paramètres d'authentification à deux facteurs

Sécurité
8.3. Création des employés
J'ai créé plusieurs comptes pour simuler le fonctionnement d'une entreprise.

Identifiant

Fonction prévue

nassimidir

Administrateur

employe01

Employé

employe02

Employé

tech

Technicien existant

Figure 24 — Liste des utilisateurs enregistrés dans GLPI

Utilisateurs
Les utilisateurs peuvent disposer de différents profils selon leurs responsabilités dans l'entreprise. Les autorisations effectives des nouveaux comptes et la modification des mots de passe par défaut restent à vérifier.

9. Gestion du parc informatique
9.1. Création des ordinateurs
Dans le menu Actifs → Ordinateurs → Ajouter, j'ai enregistré trois ordinateurs.

Nom

Type

PC-ADMIN-01

Ordinateur

PC-EMP-01

Ordinateur

PC-EMP-02

Ordinateur

Figure 25 — Inventaire des ordinateurs de l'entreprise

Ordinateurs
9.2. Création des équipements réseau
Dans le menu Actifs → Dispositifs réseau → Ajouter, j'ai enregistré un routeur et un switch Cisco.

Nom

Fabricant

Type

R-CISCO-01

Cisco

Routeur

SW-CISCO-01

Cisco

Switch

Figure 26 — Inventaire des équipements réseau Cisco

Équipements réseau
9.3. Création d'une imprimante
Dans le menu Actifs → Imprimantes → Ajouter, j'ai enregistré une imprimante.

Figure 27 — Enregistrement de l'imprimante IMP-HP-01

Imprimante
9.4. Bilan du parc informatique
3
Ordinateurs
2
Dispositifs réseau
1
Imprimante
Imprimante
Ordinateurs
Routeur
Switch
Ordinateurs: 3
Routeur: 1
Switch: 1
Imprimante: 1
Au total, six équipements ont été enregistrés dans le parc informatique fictif.

10. Gestion des billets d'assistance
GLPI permet de gérer les demandes d'assistance informatique et de suivre les interventions techniques.

10.1. Création d'un billet
Dans le menu Assistance → Billets → Ajouter, j'ai créé un billet pour simuler un incident informatique.

Champ

Valeur

Numéro du billet

1

Titre

Problème de connexion Internet

Priorité

Haute

Demandeur

Nassim Idir

Technicien

tech

Statut

En cours (attribué)

Description de l'incident :

L'employé ne parvient plus à accéder à Internet depuis son ordinateur PC-EMP-01. Une intervention technique est nécessaire pour vérifier la configuration réseau et rétablir la connexion.

Figure 28 — Création et attribution du billet d'assistance

Billet
10.2. Intervention technique
Dans le cadre de la simulation, j'ai enregistré une réponse pour documenter l'intervention technique.

Figure 29 — Suivi de l'intervention technique

Suivi
10.3. Résolution et approbation de la solution
Sur le billet numéro 2, j'ai enregistré une solution officielle, puis procédé à son approbation.

Figure 30 — Résolution et approbation de la solution

Solution approuvée
Cycle de traitement d'un billet
Création du billet

Attribution au technicien

Intervention technique

Proposition d'une solution

Approbation de la solution

Fermeture du billet

Cette simulation démontre les principales étapes de traitement d'un incident informatique. L'état final du billet numéro 1 reste à vérifier.

11. Résultats du projet
Fonctionnalité

Résultat

Machine virtuelle Debian

✅ Fonctionnelle

Configuration réseau

✅ Fonctionnelle

Serveur Apache2

✅ Fonctionnel

Serveur MariaDB

✅ Fonctionnel

Installation PHP

✅ Réussie

Création de la base de données

✅ Réussie

Installation GLPI

✅ Réussie

Accès depuis le navigateur

✅ Fonctionnel

Création des utilisateurs

✅ Réussie

Gestion des ordinateurs

✅ Réussie

Gestion des équipements réseau

✅ Réussie

Gestion des imprimantes

✅ Réussie

Création des billets

✅ Réussie

Approbation d'une solution

✅ Réussie

12. Améliorations possibles
Pour améliorer mon projet, je pourrais mettre en place les fonctionnalités suivantes :

Configuration d'une connexion sécurisée HTTPS.

Installation de GLPI Agent.

Inventaire automatique des équipements.

Sauvegarde automatique de la base de données.

Configuration des notifications par courriel.

Renforcement de la sécurité des comptes.

Gestion des licences logicielles.

Création des groupes et départements de l'entreprise.

13. Conclusion
Ce projet m'a permis de mettre en pratique mes connaissances en administration système Linux, en réseautique et en gestion de bases de données.

J'ai installé et configuré Apache2, MariaDB et PHP sur une machine virtuelle Debian hébergée dans Proxmox.

J'ai ensuite déployé GLPI afin de créer une plateforme de gestion de parc informatique accessible depuis un navigateur web.

Grâce à cette plateforme, j'ai pu créer des utilisateurs, enregistrer différents équipements informatiques et simuler le traitement des demandes d'assistance technique.

Ce projet m'a permis de mieux comprendre le fonctionnement d'un service informatique dans une entreprise et de développer mes compétences techniques.

14. Références
Site officiel GLPI

Documentation GLPI

GitHub GLPI

Documentation Proxmox

Documentation Debian

Documentation Apache

Réalisé par Nassim Idir

300151504 — Collège Boréal — INF1085
