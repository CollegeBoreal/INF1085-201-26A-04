# 🖥️ Projet final – GLPI : Gestion du parc informatique

## 👩‍🎓 Informations personnelles

- **Étudiante :** Siham Ighmouracene
- **Matricule :** 300153605
- **Cours :** INF1085 – Administration Linux
- **Établissement :** Collège Boréal
- **Serveur :** server239
- **VM :** 100
- **Système :** Debian 13
- **Adresse IP :** 10.7.236.219

## 🌐 Accès au projet

[Accéder à mon application GLPI](https://10.7.236.219)

## 🎯 1. Objectif du projet

Mon projet consiste à installer et configurer GLPI sur une machine virtuelle Debian afin de gérer les utilisateurs, les équipements informatiques et les tickets d'incidents.

## 🛠️ 2. Technologies utilisées

- Proxmox VE 9.2.2
- Debian 13
- Apache2
- PHP 8.4
- MariaDB
- GLPI 11.0.14
- SSH
- OpenSSL

## 💻 3. Préparation de la machine virtuelle

Je me suis connectée à ma VM depuis PowerShell avec SSH.

```bash
ssh sihamighmouracene@10.7.236.219
```

J'ai vérifié les ressources disponibles.

```bash
cat /etc/os-release
free -h
df -h /
sudo ss -tulpn
```

Ma VM dispose de 1,9 Gio de RAM et de 16 Gio d'espace disponible.

![Machine virtuelle](images/01-verification-vm.png)

## ⚙️ 4. Installation des extensions PHP

Apache, PHP et MariaDB étaient déjà installés. J'ai ajouté les extensions PHP manquantes.

```bash
sudo apt update
sudo apt install -y php-xml php-mbstring php-bcmath php-zip php-bz2 php-ldap
sudo a2enmod rewrite
sudo systemctl restart apache2
```

![Extensions PHP](images/03-installation-extensions-php.png)

## 🗄️ 5. Création de la base de données

```bash
sudo mariadb
```

```sql
CREATE DATABASE glpi CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'glpi'@'localhost' IDENTIFIED BY '********';
GRANT ALL PRIVILEGES ON glpi.* TO 'glpi'@'localhost';
SHOW DATABASES;
EXIT;
```

J'ai créé une base de données et un utilisateur dédié à GLPI. Le mot de passe est masqué pour des raisons de sécurité.

![Base de données](images/04-creation-base-glpi.png)

## 📥 6. Installation de GLPI

```bash
cd /tmp
wget https://github.com/glpi-project/glpi/releases/download/11.0.14/glpi-11.0.14.tgz
sudo tar -xzf glpi-11.0.14.tgz -C /var/www/
```

J'ai configuré Apache dans le fichier `/etc/apache2/sites-available/glpi.conf` en utilisant `/var/www/glpi/public` comme racine du site.

```bash
sudo a2ensite glpi.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

![Configuration Apache](images/07-configuration-apache.png)

J'ai terminé l'installation depuis le navigateur et connecté GLPI à MariaDB.

![Installation terminée](images/12-installation-glpi-terminee.png)

## 👥 7. Création des utilisateurs

J'ai créé deux utilisateurs avec des profils différents.

| Utilisateur | Identifiant | Profil |
|---|---|---|
| Siham Ighmouracene | siham.ighmouracene | Self-Service |
| Noureddine Kheloufi | noureddine.it | Technician |

![Création utilisateur](images/14-creation-utilisateur.png)

![Profil technicien](images/15-profil-technicien.png)

## 🖥️ 8. Gestion du parc informatique

J'ai ajouté un ordinateur de test dans GLPI.

| Information | Valeur |
|---|---|
| Nom | PC-SIHAM-01 |
| Numéro de série | DEMO-SIHAM-001 |
| Inventaire | INV-001 |
| Utilisateur | Siham Ighmouracene |
| Technicien | Noureddine Kheloufi |

![Ordinateur](images/16-creation-ordinateur.png)

## 🎫 9. Gestion des tickets

J'ai créé un ticket pour simuler un problème de connexion Internet sur l'ordinateur PC-SIHAM-01.

Le ticket a été attribué au technicien Noureddine Kheloufi.

![Création du ticket](images/17-creation-ticket.png)

Depuis le compte administrateur, j'ai simulé une intervention, ajouté un suivi et validé la résolution.

Le ticket est passé par les statuts suivants :

**Nouveau → En cours → Résolu → Clos**

![Ticket clôturé](images/18-ticket-cloture.png)

## 🔎 10. Vérification SQL

J'ai vérifié que les utilisateurs, l'ordinateur et le ticket étaient enregistrés dans MariaDB.

```sql
USE glpi;

SELECT id, name, firstname, realname FROM glpi_users;

SELECT id, name, serial, otherserial FROM glpi_computers;

SELECT id, name, status, date, solvedate, closedate FROM glpi_tickets;
```

![Vérification utilisateurs](images/19-verification-sql-utilisateurs.png)

![Vérification ordinateur](images/20-verification-sql-ordinateur.png)

![Vérification ticket](images/21-verification-sql-ticket.png)

## 💾 11. Sauvegarde de la base de données

```bash
mkdir -m 700 ~/glpi-backups
(umask 077; sudo mariadb-dump --single-transaction glpi > ~/glpi-backups/glpi.sql)
ls -lh ~/glpi-backups/
sha256sum ~/glpi-backups/glpi.sql
```

J'ai obtenu une sauvegarde SQL de 1,1 Mo et calculé son empreinte SHA-256.

![Sauvegarde](images/22-sauvegarde-glpi.png)

## 🔐 12. Sécurisation HTTPS

J'ai créé un certificat autosigné avec OpenSSL et configuré Apache pour utiliser HTTPS sur le port 443.

J'ai également configuré la redirection HTTP vers HTTPS et sécurisé les cookies PHP.

```ini
session.cookie_secure = On
session.cookie_httponly = On
session.cookie_samesite = Lax
```

Tests effectués :

```bash
curl -I http://10.7.236.219
curl --cacert /etc/ssl/certs/glpi.crt -I https://10.7.236.219
```

Résultats :

- HTTP : 301 Moved Permanently
- HTTPS : 200 OK

![Vérification HTTPS](images/23-verification-https.png)

## ✅ 13. Tests finaux

```bash
sudo systemctl is-active apache2 mariadb ssh
sudo systemctl is-enabled apache2 mariadb ssh
```

| Test | Résultat |
|---|---|
| Connexion SSH | ✅ |
| Installation GLPI | ✅ |
| Connexion MariaDB | ✅ |
| Création des utilisateurs | ✅ |
| Gestion des équipements | ✅ |
| Clôture du ticket | ✅ |
| Sauvegarde SQL | ✅ |
| HTTPS | ✅ |
| Services actifs et activés | ✅ |

![Tests finaux](images/24-verification-services.png)

## ⚠️ 14. Difficultés rencontrées

- Déconnexion SSH : reconnexion depuis PowerShell.
- Erreur MariaDB : vérification des identifiants.
- Erreur de sauvegarde : utilisation de sudo.
- Commande curl introuvable : installation du paquet.
- Avertissement PHP : sécurisation des cookies.

Les mots de passe par défaut restent à modifier. Le certificat est autosigné et la restauration de la sauvegarde n'a pas encore été testée.

## 📝 15. Conclusion

Ce projet m'a permis d'apprendre à déployer une application web sur Linux, à gérer une base de données MariaDB et à configurer HTTPS.

J'ai réussi à installer GLPI, créer des utilisateurs, enregistrer un ordinateur et simuler le traitement complet d'un incident informatique.

Mon application est fonctionnelle et les tests réalisés sont réussis.

## 📚 Références

- https://glpi-install.readthedocs.io/
- https://github.com/glpi-project/glpi
- https://www.debian.org/doc/

---

**Siham Ighmouracene – Collège Boréal – 2026**
