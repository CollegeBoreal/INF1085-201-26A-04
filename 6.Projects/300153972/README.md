# Projet - Mon Google Drive avec Nextcloud et MariaDB

| Champ | Valeur |
|-------|--------|
| Nom | Mohamed Karim Bamba |
| Numéro étudiant | 300153972 |
| Groupe | 3 |
| Machine virtuelle | VM 300153972 - Ubuntu 24.04 sur `server239` |
| Adresse du projet | **https://10.7.236.221** |
| Date | 2 décembre 2026 | 

## Objectif

Dans notre groupe, chaque membre recrée un service connu avec une base de données. Les autres ont fait Wikipedia (MediaWiki) et GitHub (Gitea). Moi, j'ai recréé **Google Drive** avec **Nextcloud** et **MariaDB**.

Avec mon Nextcloud, un utilisateur peut se connecter, déposer des fichiers, les télécharger et les partager avec un autre utilisateur, comme sur Google Drive.

## Mes choix

- **Ma VM existante** plutôt qu'un conteneur LXC : elle marchait déjà depuis le lab 3.VMs, elle a assez de ressources (2 CPU, 4 Go de RAM, 28 Go libres) et son disque est sur `nvme-storage`.
- **Ubuntu 24.04** : déjà installé, et son PHP 8.3 marche avec Nextcloud sans ajouter de dépôt.
- **Apache** : c'est le serveur web utilisé dans la documentation officielle de Nextcloud, et le fichier `.htaccess` de Nextcloud marche sans configuration en plus.
- **Certificat self-signed** pour le HTTPS : la VM a une IP privée de l'école, donc Let's Encrypt n'est pas possible.

## Architecture

```text
 Navigateur ──HTTPS:443──► Apache + PHP 8.3 ──► Nextcloud (/var/www/nextcloud)
                                                   │
                         fichiers des usagers ◄────┤  /var/www/nextcloud-data
                                                   │
                         MariaDB (127.0.0.1) ◄─────┘  base "nextcloud"
```

---

## 1. Préparation

Avant de toucher à la VM, j'ai fait un snapshot dans Proxmox. Comme ça, je peux revenir en arrière si quelque chose casse.

```bash
qm snapshot 300153972 avant-nextcloud
```

Sur ma VM, Pi-hole utilisait déjà les ports 80 et 443. Je l'ai gardé, mais j'ai déplacé son interface web sur les ports 8080 et 8443 pour laisser la place à Nextcloud :

```bash
sudo pihole-FTL --config webserver.port '8080o,8443os,[::]:8080o,[::]:8443os'
sudo systemctl restart pihole-FTL
```

## 2. Installer Apache, PHP et MariaDB

```bash
sudo apt-get update
sudo apt-get install -y apache2 mariadb-server libapache2-mod-php \
  php-gd php-mysql php-curl php-mbstring php-intl php-gmp php-bcmath \
  php-xml php-zip php-imagick php-apcu php-bz2 unzip bzip2
```

J'ai obtenu Apache 2.4.58, PHP 8.3.6 et MariaDB 10.11.14. Les deux services sont `active`.

J'ai aussi mis les réglages PHP recommandés par Nextcloud dans `/etc/php/8.3/apache2/conf.d/90-nextcloud.ini` (mémoire 512M, fichiers jusqu'à 2 Go, cache APCu).

## 3. Sécuriser MariaDB et créer la base

J'ai fait la même chose que `mysql_secure_installation` : enlever les comptes anonymes, la base `test` et l'accès root à distance. Ensuite, j'ai créé la base et l'utilisateur de Nextcloud :

```sql
CREATE DATABASE nextcloud CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER 'nextcloud'@'localhost' IDENTIFIED BY '********';
GRANT ALL PRIVILEGES ON nextcloud.* TO 'nextcloud'@'localhost';
FLUSH PRIVILEGES;
```

MariaDB écoute seulement en local (`bind-address = 127.0.0.1`), donc personne ne peut s'y connecter depuis le réseau. Les mots de passe sont gardés sur la VM dans un fichier lisible seulement par root.

J'ai aussi ajouté les réglages MariaDB conseillés par Nextcloud (`READ-COMMITTED`, `binlog_format = ROW`, buffer de 512M) dans `/etc/mysql/mariadb.conf.d/60-nextcloud.cnf`.

## 4. Installer Nextcloud

J'ai téléchargé la dernière version et j'ai vérifié son empreinte SHA-256 avant de l'extraire :

```bash
wget https://download.nextcloud.com/server/releases/latest.tar.bz2
wget https://download.nextcloud.com/server/releases/latest.tar.bz2.sha256
sha256sum -c --ignore-missing latest.tar.bz2.sha256     # latest.tar.bz2: OK
sudo tar -xjf latest.tar.bz2 -C /var/www/
sudo mkdir /var/www/nextcloud-data
sudo chown -R www-data:www-data /var/www/nextcloud /var/www/nextcloud-data
```

J'ai mis les fichiers des usagers dans `/var/www/nextcloud-data`, en dehors du dossier web, pour qu'on ne puisse pas les ouvrir directement par une URL.

Ensuite, j'ai installé Nextcloud en ligne de commande avec `occ` :

```bash
cd /var/www/nextcloud
sudo -u www-data php occ maintenance:install \
  --database mysql --database-name nextcloud \
  --database-user nextcloud --database-pass '********' \
  --admin-user admin --admin-pass '********' \
  --data-dir /var/www/nextcloud-data
sudo -u www-data php occ config:system:set trusted_domains 1 --value=10.7.236.221
sudo -u www-data php occ background:cron
```

Résultat : `Nextcloud was successfully installed`, version **35.0.3**. Une tâche cron de `www-data` lance `cron.php` toutes les 5 minutes pour les tâches de fond.

## 5. HTTPS

J'ai créé un certificat self-signed valide un an pour l'IP de ma VM :

```bash
sudo openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /etc/ssl/private/nextcloud.key -out /etc/ssl/certs/nextcloud.crt \
  -subj "/C=CA/O=College Boreal/CN=10.7.236.221" \
  -addext "subjectAltName=IP:10.7.236.221"
sudo a2enmod ssl rewrite headers
```

Dans `/etc/apache2/sites-available/nextcloud.conf`, le port 80 redirige vers https et le port 443 sert Nextcloud avec le certificat. Le test donne `HTTP/1.1 301` sur http et `200` sur https.

Le navigateur affiche un avertissement parce que le certificat n'est pas signé par une autorité. C'est normal pour un certificat self-signed : il faut cliquer sur « Avancé » puis « Continuer ».

![Page de connexion de mon Nextcloud](images/01-page-connexion.png)

## 6. Tests

J'ai créé deux utilisateurs de test, `alice` et `bob` :

```bash
sudo -u www-data env OC_PASS='********' php occ user:add --password-from-env --display-name Alice alice
```

Ensuite, j'ai testé ce qu'on fait avec Google Drive :

| Test | Commande | Résultat |
|------|----------|----------|
| Alice dépose un fichier | `curl -T test-upload.txt .../remote.php/dav/files/alice/` | HTTP 201 (créé) |
| Alice partage le fichier avec Bob | API de partage `ocs/v2.php/apps/files_sharing/api/v1/shares` | HTTP 200 |
| Bob ouvre le fichier partagé | `curl .../remote.php/dav/files/bob/test-upload.txt` | Bob lit le texte d'Alice |

![Vérification sur ma VM](images/02-verification-terminal.png)

Ensuite, je me suis connecté en alice dans Chrome. Comme sur Google Drive, elle voit ses dossiers et ses fichiers dans la page Files :

![Page Files d'alice dans Nextcloud](images/03-fichiers-alice.png)

## 7. Sauvegarde

J'ai fait une sauvegarde complète de la VM avec `vzdump` sur `server239`, en mode snapshot, donc la VM est restée allumée :

```bash
vzdump 300153972 --storage local --mode snapshot --compress zstd
```

Le fichier `vzdump-qemu-300153972-2026_12_02-11_16_24.vma.zst` fait 2,9 Go. La sauvegarde a pris 1 min 50.

## Difficultés

- **Pi-hole prenait les ports 80 et 443.** Apache ne pouvait pas démarrer sur ces ports. J'ai déplacé l'interface web de Pi-hole sur 8080/8443 au lieu de le supprimer.
- **La vérification SHA-256 a échoué au début.** Le fichier `.sha256` liste aussi un fichier `latest.metadata` que je n'avais pas téléchargé. L'option `--ignore-missing` règle ça, et mon archive était bien `OK`.
- **`sudo` ne passait pas la variable `OC_PASS`** à la commande `occ user:add`. J'ai utilisé `sudo -u www-data env OC_PASS=...` pour la passer directement.

## Ce qui reste à améliorer

- Nextcloud 35 avertit que PHP 8.3 est déprécié. Il faudra PHP 8.4 avant Nextcloud 37.
- Avec un vrai nom de domaine, on pourrait remplacer le certificat self-signed par un certificat Let's Encrypt.
