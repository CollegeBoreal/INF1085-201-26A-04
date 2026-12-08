Gestion d'un parc informatique avec GLPI
Étudiant : Nassim Idir — 300151504
Cours : INF1085 — Linux
Établissement : Collège Boréal
Date : 7–8 décembre 2026

1. Présentation du projet
Mon projet consiste à mettre en place une plateforme de gestion de parc informatique sur une machine virtuelle Debian hébergée dans Proxmox. GLPI permet de centraliser les équipements, les utilisateurs et les demandes d'assistance. J'ai choisi ce projet pour pratiquer l'administration Linux, la configuration réseau, l'installation d'un serveur web et la gestion d'une base de données.

2. Architecture et environnement
Élément	Configuration
Hyperviseur	Proxmox VE — server238
Machine virtuelle	100 (Nassimidir)
Système	Debian 13.7 (trixie)
Interface	ens18
Adresse IPv4	10.7.236.210/23
Passerelle	10.7.237.1
DNS configuré	8.8.8.8
Serveur web	Apache2
Base de données	MariaDB 11.8.9
Langage	PHP 8.4.28
Application	GLPI
Architecture : Navigateur Windows → Apache2 (VM Debian) → GLPI / PHP → MariaDB.

3. Préparation réseau de la machine virtuelle
Configuration IPv4 utilisée :

sudo nmcli con mod "Wired connection 1" ipv4.method manual
sudo nmcli con mod "Wired connection 1" ipv4.addresses 10.7.236.210/23
sudo nmcli con mod "Wired connection 1" ipv4.gateway 10.7.237.1
sudo nmcli con mod "Wired connection 1" ipv4.dns 8.8.8.8
sudo nmcli con up "Wired connection 1"
ip a
Figure 1 — Adresse IP de Debian

Adresse IP de Debian

Tests de connectivité
ping -c 4 10.7.237.1
ping -c 4 8.8.8.8
ping -c 4 google.com
Les trois tests ont réussi avec 0 % de perte de paquets.

Figure 2 — Test de la passerelle

Test de la passerelle

Figure 3 — Test Internet

Test Internet

Figure 4 — Test DNS

Test DNS

4. Installation des services Linux
Les commandes ci-dessous reprennent la procédure suivie. Les captures attestent notamment des versions et de l’état des services.

cat /etc/os-release
Figure 5 — Version Debian 13.7

Version Debian 13.7

Mise à jour et installation d'Apache
sudo apt update
sudo apt install apache2 -y
sudo systemctl enable --now apache2
sudo systemctl status apache2
Figure 6 — Service Apache2 actif

Service Apache2 actif

Figure 7 — Page web Apache2

Page web Apache2

Installation de MariaDB
sudo apt install mariadb-server -y
sudo systemctl enable --now mariadb
sudo systemctl status mariadb
Figure 8 — Service MariaDB actif

Service MariaDB actif

Figure 9 — Console MariaDB

Console MariaDB

Installation de PHP et des extensions
sudo apt install php libapache2-mod-php -y
sudo apt install php-mysql php-curl php-gd php-intl php-xml php-mbstring -y
sudo apt install php-zip php-bz2 php-ldap php-apcu php-bcmath -y
sudo a2enmod rewrite
sudo systemctl restart apache2
php -v
php -m
Figure 10 — Version PHP 8.4.28

Version PHP 8.4.28

Figure 11 — Extensions PHP

Extensions PHP

5. Création de la base de données
Connexion à MariaDB :

sudo mariadb
Création de la base et du compte technique :

CREATE DATABASE glpi;
CREATE USER 'glpi'@'localhost' IDENTIFIED BY 'REMPLACER_PAR_UN_MOT_DE_PASSE_FORT';
GRANT ALL PRIVILEGES ON glpi.* TO 'glpi'@'localhost';
FLUSH PRIVILEGES;
SHOW DATABASES;
EXIT;
Test du compte :

mariadb -u glpi -p glpi
Le mot de passe réel n’est pas publié pour des raisons de sécurité. Il est également masqué dans la capture ci-dessous.

Figure 12 — Création de la base GLPI

Création de la base GLPI

6. Installation et configuration de GLPI
La capture confirme le téléchargement et l’extraction de GLPI 11.0.14 ; la version en cours d’exécution peut être vérifiée dans l’interface.

sudo apt install wget tar -y
cd /var/www
sudo wget https://github.com/glpi-project/glpi/releases/download/11.0.14/glpi-11.0.14.tgz
sudo tar -xzf glpi-11.0.14.tgz
sudo chown -R www-data:www-data /var/www/glpi
Création du fichier de configuration Apache :

sudo nano /etc/apache2/sites-available/glpi.conf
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
Activation du site :

sudo a2ensite glpi.conf
sudo a2dissite 000-default.conf
sudo a2enmod rewrite
sudo apache2ctl configtest
sudo systemctl restart apache2
Figure 13 — Installation GLPI et validation Apache

Installation GLPI et validation Apache

La commande apache2ctl configtest retourne Syntax OK malgré un avertissement concernant le nom de domaine du serveur.

Figure 14 — Assistant d’installation GLPI

Assistant d’installation GLPI

Dans le navigateur, j'accède à http://10.7.236.210. L'assistant GLPI utilise la base glpi, le serveur SQL localhost et le compte technique glpi. L'interface permet ensuite de gérer le parc informatique.

Installation graphique
Figure 15 — Choix de la langue

Choix de la langue

Figure 16 — Formulaire de connexion SQL

Formulaire de connexion SQL

Figure 17 — Paramètres de connexion SQL

Paramètres de connexion SQL

Figure 18 — Connexion à MariaDB réussie

Connexion à MariaDB réussie

Figure 19 — Sélection de la base existante

Sélection de la base existante

Figure 20 — Page de connexion GLPI

Page de connexion GLPI

Figure 21 — Tableau de bord en mode démonstration

Tableau de bord en mode démonstration

Le tableau de bord initial affiche des données de démonstration : ces chiffres ne représentent pas mon inventaire réel. Le bouton Disable demonstration permet de quitter ce mode. L’avertissement relatif aux mots de passe par défaut doit être traité.

7. Administration et utilisateurs
Dans Administration → Utilisateurs, j'ai créé mon compte personnel et deux comptes employés. Le compte tech existant sert à l'attribution des billets.

Identifiant	Utilisation
nassimidir	Compte personnel
employe01	Employé de simulation
employe02	Employé de simulation
tech	Compte technicien utilisé pour le billet 1
Figure 22 — Compte administrateur

Compte administrateur

Figure 23 — Paramètres de sécurité

Paramètres de sécurité

Figure 24 — Liste des utilisateurs — coordonnées masquées

Liste des utilisateurs — coordonnées masquées

Les profils effectifs des nouveaux utilisateurs et la modification des mots de passe par défaut restent à vérifier. L'onglet Sécurité présente les réglages 2FA ; la capture ne démontre pas son activation.

8. Gestion du parc informatique
J'ai créé six équipements de simulation dans le menu Actifs.

Équipement	Catégorie
PC-ADMIN-01	Ordinateur
PC-EMP-01	Ordinateur
PC-EMP-02	Ordinateur
R-CISCO-01	Routeur Cisco
SW-CISCO-01	Switch Cisco
IMP-HP-01	Imprimante
Ordinateurs
Figure 25 — Liste des trois ordinateurs

Liste des trois ordinateurs

Équipements réseau
Figure 26 — Routeur et switch

Routeur et switch

Imprimante
Figure 27 — Imprimante enregistrée

Imprimante enregistrée

Les équipements sont des éléments d'inventaire simulés, et non des appareils détectés automatiquement. Certaines informations (modèle du switch, état du routeur, fabricant de l'imprimante) restent à compléter ou corriger.

9. Gestion des billets d'assistance
J'ai simulé un incident de connexion Internet sur PC-EMP-01. Le premier billet a été créé avec une priorité haute et attribué au compte tech.

Figure 28 — Billet 1 attribué

Billet 1 attribué

Une réponse a été ajoutée au billet 1 pour documenter l'intervention simulée.

Figure 29 — Suivi du billet 1

Suivi du billet 1

Sur le billet 2, j'ai enregistré une solution officielle décrivant la résolution de l'incident simulé. La solution a ensuite été acceptée et approuvée dans GLPI.

Figure 30 — Solution approuvée du billet 2

Solution approuvée du billet 2

L'état final du billet 1 reste à vérifier.

10. Résultats et améliorations
Connexion réseau Debian : validée par les tests ICMP et DNS.
Interface GLPI : accessible depuis un navigateur.
Inventaire : trois ordinateurs, deux équipements réseau et une imprimante.
Assistance : création d'un billet, attribution, suivi et approbation d'une solution sur un second billet.
Améliorations : vérifier les droits et mots de passe des comptes, utiliser HTTPS, configurer les sauvegardes MariaDB et compléter l'inventaire.
11. Conclusion
Ce projet m'a permis de mettre en pratique l'administration d'une machine Linux dans Proxmox, de configurer les services nécessaires et de déployer une application de gestion informatique. J'ai également appris à enregistrer des équipements et à suivre le traitement d'un incident dans GLPI. La plateforme constitue une base fonctionnelle pour simuler le service informatique d'une entreprise.

12. Ressources
Documentation GLPI
Dépôt officiel GLPI
Documentation Proxmox VE
