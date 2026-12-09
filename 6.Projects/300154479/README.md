# 🩺 Projects - Nginx et GLPI : installer, provoquer des pannes, les détecter et les réparer

| Champ | Valeur |
|-------|--------|
| Prénom | Joris Dylane |
| Nom | Touossock Ngabou |
| Numéro étudiant | 300154479 |
| Serveur | `server239` - 10.7.236.239 |
| VM | `300154479` - `ubuntu-300154479` (Ubuntu 24.04.5 LTS) |
| Partie 1 : site Nginx | **http://10.7.236.222** |
| Partie 2 : GLPI (Nginx + PHP-FPM + MariaDB) | **http://10.7.236.222:8080** |
| Dates | 2 décembre 2026 (partie 1), 9 décembre 2026 (partie 2) |

**Partie 1** (sections 0 à 3) : diagnostic de pannes Nginx sur un site statique.  
**Partie 2** (sections 4 à 10) : application **GLPI** avec une **base de données MariaDB**, trois pannes et une alerte automatique sur mon portable.

## 🎯 Objectif

Mettre en ligne le mini-site du cours (`index.html`, titre **Laboratoire INF1085**) avec **Nginx** sur ma VM, puis travailler l'activité **Diagnostic** du tableau : *isoler une cause possible d'échec au démarrage*.

Je provoque volontairement deux pannes différentes, je montre comment les détecter avec les outils de Linux (`nginx -t`, `systemctl`, `journalctl`, `curl`, journaux de Nginx), puis je les répare et je revalide les critères du projet.

| Panne | Cause provoquée | Symptôme | Outil qui donne la cause |
|-------|-----------------|----------|--------------------------|
| 1 | Un `;` manquant dans la configuration | Nginx ne démarre plus, connexion refusée | `nginx -t`, `journalctl -u nginx` |
| 2 | Droits de lecture retirés sur `index.html` | Nginx tourne, mais la page renvoie **403** | `/var/log/nginx/error.log` |

---

## 0. Installation et validation de départ

```bash
curl -fsSLo index.html https://raw.githubusercontent.com/CollegeBoreal/INF1085-201-26A-04/main/6.Projects/index.html
sudo apt update
sudo apt install -y nginx
sudo install -m 0644 index.html /var/www/html/index.html
sudo nginx -t
sudo systemctl enable --now nginx
```

![Installation de Nginx](images/01-installation.png)

*Figure 1 : installation de Nginx et dépôt de la page. `nginx -t` confirme que la syntaxe est valide, et `enable --now` démarre le service et l'active au démarrage.*

```bash
systemctl is-active nginx
curl -fsS http://localhost/ | grep -F "Laboratoire INF1085"
ip -br address
```

![Tests de départ](images/02-tests.png)

*Figure 2 : le service est `active`, la page locale contient le titre « Laboratoire INF1085 » (statut `200 OK`) et la VM a l'adresse `10.7.236.222/23`. Le pare-feu `ufw` est inactif, donc il ne bloque pas le port 80.*

Depuis mon portable, sur le réseau du labo, à l'adresse **http://10.7.236.222** :

![Site affiché dans le navigateur](images/nav-site-ok.png)

*Figure 3 : le titre et le tableau des activités s'affichent depuis un poste du réseau.*

---

## 1. Panne n° 1 : une erreur de syntaxe dans la configuration

### 1.1 Sauvegarder, puis casser

Avant de modifier une configuration, je fais **toujours une sauvegarde**. Je la place dans `/root` et pas dans `sites-enabled/` : Nginx charge **tous** les fichiers de ce dossier, donc une copie à cet endroit serait lue elle aussi.

```bash
sudo cp /etc/nginx/sites-available/default /root/default.bak
sudo sed -i "s/listen 80 default_server;/listen 80 default_server/" /etc/nginx/sites-available/default
```

![Sauvegarde et erreur volontaire](images/03-panne1-casser.png)

*Figure 4 : `sites-enabled/default` est un lien vers `sites-available/default`. `diff` montre la seule différence : le `;` retiré à la ligne 22.*

### 1.2 Détecter : `nginx -t` et `reload`

```bash
sudo nginx -t
sudo systemctl reload nginx
systemctl is-active nginx
curl -sI http://localhost/ | head -1
```

![Détection avec nginx -t](images/04-panne1-detecter.png)

*Figure 5 : `nginx -t` refuse la configuration.*

Deux observations importantes :

- **L'erreur est signalée à la ligne 23 et non à la ligne 22.** Sans le `;`, Nginx lit les lignes 22 et 23 comme une seule instruction : `listen 80 default_server listen [::]:80 ...`. Il tombe donc sur le mot `listen` comme si c'était un paramètre (`invalid parameter "listen"`). Quand une erreur de syntaxe est signalée, il faut aussi regarder **la ligne d'avant**.
- **Le `reload` échoue, mais le site reste en ligne** (`active`, `200 OK`). Au rechargement, Nginx vérifie la nouvelle configuration, la rejette et continue avec l'ancienne qu'il a en mémoire. C'est pour ça que `reload` est plus sûr que `restart` en production.

### 1.3 Le `restart` fait tomber le service

```bash
sudo systemctl restart nginx
systemctl is-active nginx
curl -sS http://localhost/
sudo journalctl -u nginx -n 30 --no-pager
```

![Restart en échec et journalctl](images/05-panne1-restart.png)

*Figure 6 : avec `restart`, Nginx s'arrête puis ne peut plus redémarrer. Le service passe à `failed`, le port 80 ne répond plus, et `journalctl` donne la cause exacte : `invalid parameter "listen" in /etc/nginx/sites-enabled/default:23`.*

![Connexion refusée dans le navigateur](images/nav-panne1.png)

*Figure 7 : depuis le poste du labo, le navigateur affiche `ERR_CONNECTION_REFUSED`. Plus aucun programme n'écoute sur le port 80.*

### 1.4 Réparer

```bash
sudo cp /root/default.bak /etc/nginx/sites-available/default
sudo nginx -t
sudo systemctl restart nginx
```

![Réparation de la panne 1](images/06-panne1-reparer.png)

*Figure 8 : la sauvegarde est restaurée, `nginx -t` est de nouveau valide, le service est `active` et le titre est revenu.*

> **Bonne pratique :** toujours lancer `sudo nginx -t && sudo systemctl reload nginx`. Le `&&` n'applique la configuration que si le test réussit.

---

## 2. Panne n° 2 (bonus) : erreur 403, problème de droits

Cette fois, la configuration est correcte et le service fonctionne. C'est le **fichier** qui pose problème.

```bash
sudo chmod 000 /var/www/html/index.html
systemctl is-active nginx
curl -sI http://localhost/ | head -1
sudo tail -2 /var/log/nginx/error.log
```

![Erreur 403 et error.log](images/07-panne2-403.png)

*Figure 9 : `systemctl` affiche `active`, mais la page renvoie `403 Forbidden`. `systemctl` et `journalctl` ne montrent rien d'anormal. La cause se trouve dans le journal propre à Nginx, `/var/log/nginx/error.log` : `open() "/var/www/html/index.html" failed (13: Permission denied)`. Le processus de Nginx (utilisateur `www-data`) n'a plus le droit de lire le fichier.*

![403 Forbidden dans le navigateur](images/nav-panne2-403.png)

*Figure 10 : la page `403 Forbidden` vue depuis le navigateur.*

**Différence entre les deux pannes :**

| | Panne 1 (syntaxe) | Panne 2 (droits) |
|---|---|---|
| `systemctl is-active nginx` | `failed` | `active` |
| Réponse HTTP | aucune (connexion refusée) | `403 Forbidden` |
| Où trouver la cause | `nginx -t`, `journalctl -u nginx` | `/var/log/nginx/error.log` |

Un service « actif » ne veut donc pas dire que le site fonctionne : il faut aussi tester la réponse HTTP.

---

## 3. Réparation finale et validation du projet

```bash
sudo chmod 644 /var/www/html/index.html
sudo nginx -t
systemctl is-active nginx
curl -fsS http://localhost/ | grep -F "Laboratoire INF1085"
ip -br address
```

![Validation finale](images/08-final.png)

*Figure 11 : les droits `-rw-r--r--` sont rétablis (lecture pour tous, donc pour `www-data`). La configuration est valide, le service est `active` et `enabled`, la page répond `200 OK` avec le bon titre.*

![Site rétabli dans le navigateur](images/nav-final.png)

*Figure 12 : le site est de nouveau accessible depuis le poste du labo.*

## ✅ Critères de validation

| Vérification | Résultat attendu | Mon résultat |
|---|---|---|
| `sudo nginx -t` | La syntaxe de la configuration est valide. | ✅ `syntax is ok` / `test is successful` |
| `systemctl is-active nginx` | La commande affiche `active`. | ✅ `active` (et `enabled` au démarrage) |
| Requête HTTP locale | La page renvoie le titre « Laboratoire INF1085 ». | ✅ `HTTP/1.1 200 OK` + `<h1>Laboratoire INF1085</h1>` |
| Ouverture dans le navigateur | Le titre et le tableau s'affichent depuis un poste du labo. | ✅ Figures 3 et 12, http://10.7.236.222 |

## 📝 Ce que j'ai retenu

- Avant de modifier une configuration, je fais une **sauvegarde hors du dossier chargé** par le service.
- J'utilise `nginx -t` **avant** chaque `reload` ou `restart`.
- Un `reload` raté garde l'ancienne configuration, alors qu'un `restart` raté coupe le site.
- Une erreur de syntaxe peut être signalée **une ligne après** la vraie faute.
- `systemctl` dit si le **processus** tourne, `curl` dit si le **site** répond, et les **journaux** (`journalctl`, `/var/log/nginx/error.log`) disent **pourquoi**.

---

# 🗃️ Partie 2 : GLPI avec une base de données

## 🎯 Objectif

Pour le projet final, je vais plus loin qu'une page statique : j'installe une **vraie application web avec une base de données** derrière Nginx, puis je reprends la démarche de la partie 1 (**provoquer → détecter → réparer**) sur une architecture à trois composants.

**GLPI** (Gestionnaire Libre de Parc Informatique) est un logiciel libre utilisé par les services informatiques pour l'**inventaire du matériel** (ordinateurs, serveurs, imprimantes…) et le **suivi des tickets** d'assistance. GLPI n'apporte pas sa base de données : c'est à moi de la **créer** dans MariaDB.

```
Navigateur ──HTTP :8080──► Nginx ──socket FastCGI──► PHP-FPM (GLPI) ──TCP 127.0.0.1:3306──► MariaDB (base « glpi »)
```

| Composant | Rôle | Service |
|---|---|---|
| **Nginx** 1.24 | Serveur web : reçoit les requêtes et sert les fichiers | `nginx` |
| **PHP-FPM** 8.3 | Exécute le code PHP de GLPI | `php8.3-fpm` |
| **MariaDB** 10.11 | Stocke les données (ordinateurs, utilisateurs, tickets) | `mariadb` |
| **GLPI** 12.0.3 | L'application elle-même | dans `/var/www/glpi` |

Le site de la partie 1 reste en ligne sur le port **80**. GLPI est publié sur le port **8080**, dans son propre bloc `server`.

| Panne | Cause provoquée | Symptôme | Outil qui donne la cause |
|---|---|---|---|
| 1 | PHP-FPM arrêté | **502 Bad Gateway** | `/var/log/nginx/glpi-error.log`, `systemctl` |
| 2 | MariaDB arrêté | GLPI : *connection to the SQL server could not be established* (**500**) | `systemctl status mariadb`, `ss -ltn` |
| 3 | Mauvais mot de passe de base dans `config_db.php` | Même message, mais **tous les services sont actifs** | `journalctl -u mariadb` : `Access denied` |

En plus, un **script de surveillance sur mon portable** (`surveille-glpi.ps1`) teste le site toutes les 5 secondes et **m'envoie une alerte Windows** (notification + bip) dès qu'une erreur apparaît.

---

## 4. Installation de GLPI

### 4.1 Paquets : PHP-FPM, extensions PHP et MariaDB

```bash
sudo apt install -y php-fpm php-mysql php-xml php-curl php-gd php-mbstring php-zip php-intl \
                    php-bcmath php-ldap php-bz2 php-apcu mariadb-server
php -v ; mariadb --version ; nginx -v
systemctl is-active nginx php8.3-fpm mariadb
systemctl is-enabled nginx php8.3-fpm mariadb
```

![Paquets installés](images/glpi-01-paquets.png)

*Figure 13 : tous les paquets sont présents (PHP 8.3.6, MariaDB 10.11.14, Nginx 1.24.0). Les trois services sont `active` et `enabled`, donc ils redémarrent seuls avec la VM. GLPI 12 exige PHP ≥ 8.3, ce qui correspond à la version d'Ubuntu 24.04.*

### 4.2 Création de la base de données

GLPI ne crée pas sa base : je crée une base `glpi` en `utf8mb4`, et un utilisateur `glpi` qui n'a des droits **que sur cette base** (principe du moindre privilège). Le mot de passe est généré au hasard (`openssl rand -hex 12`) et gardé dans `/root/glpi-db.txt` (droits `600`).

```bash
sudo mysql -e "CREATE DATABASE glpi CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
sudo mysql -e "CREATE USER 'glpi'@'localhost' IDENTIFIED BY '********';"
sudo mysql -e "GRANT ALL PRIVILEGES ON glpi.* TO 'glpi'@'localhost'; FLUSH PRIVILEGES;"
sudo mysql_tzinfo_to_sql /usr/share/zoneinfo | sudo mysql mysql      # fuseaux horaires
sudo mysql -e "GRANT SELECT ON mysql.time_zone_name TO 'glpi'@'localhost'; FLUSH PRIVILEGES;"
```

![Création de la base](images/glpi-02-base.png)

*Figure 14 : la base `glpi` existe, et `SHOW GRANTS` confirme que l'utilisateur `glpi` a tous les droits sur `glpi.*` seulement, plus la lecture des fuseaux horaires demandée par GLPI.*

### 4.3 Téléchargement de GLPI

```bash
cd /tmp && curl -sSLO https://github.com/glpi-project/glpi/releases/download/12.0.3/glpi-12.0.3.tgz
sudo tar -xzf /tmp/glpi-12.0.3.tgz -C /var/www/
sudo chown -R www-data:www-data /var/www/glpi
```

![Téléchargement de GLPI](images/glpi-03-telechargement.png)

*Figure 15 : l'archive officielle (111 Mo) est extraite dans `/var/www/glpi`, puis donnée à `www-data`, l'utilisateur de Nginx et de PHP-FPM.*

### 4.4 Configuration de Nginx et de PHP

Seul le dossier `public/` est exposé sur le web (`root /var/www/glpi/public`) : les fichiers de configuration et les données restent inaccessibles depuis le navigateur. Les requêtes PHP sont transmises à PHP-FPM par le **socket** `/run/php/php8.3-fpm.sock`. GLPI a ses propres journaux (`glpi-error.log`), séparés de ceux de la partie 1.

![Configuration Nginx](images/glpi-04-nginx.png)

*Figure 16 : le bloc `server` de GLPI (port 8080), le réglage PHP `session.cookie_httponly = On` demandé par GLPI pour la sécurité des sessions, le lien dans `sites-enabled`, puis `nginx -t` avant le `reload` (bonne pratique de la partie 1).*

### 4.5 Installation de GLPI dans la base (ligne de commande)

```bash
cd /var/www/glpi
sudo -u www-data php bin/console database:install --db-host=localhost --db-name=glpi \
     --db-user=glpi --db-password='********' --default-language=fr_FR --no-interaction
sudo rm -f /var/www/glpi/install/install.php
```

![Installation de GLPI](images/glpi-05-installation.png)

*Figure 17 : l'installateur de GLPI crée les tables, les règles et les clés de sécurité dans la base (`Installation done`). Il est lancé en tant que `www-data` pour que les fichiers créés appartiennent au bon utilisateur. Ensuite je supprime `install.php`, pour que personne ne puisse relancer l'installation.*

![Vérification de l'installation](images/glpi-06-verification.png)

*Figure 18 : la base contient **447 tables** et les comptes par défaut. GLPI répond `HTTP 200` avec la page « Authentification - GLPI ». `ss -ltnp` montre Nginx sur les ports 80 et 8080, et MariaDB seulement sur `127.0.0.1:3306` : la base n'est pas joignable depuis le réseau.*

### 4.6 GLPI dans le navigateur

![Page de connexion](images/glpi-nav-01-login.png)

*Figure 19 : page de connexion de GLPI à l'adresse **http://10.7.236.222:8080**.*

![Tableau de bord](images/glpi-nav-02-accueil.png)

*Figure 20 : tableau de bord après la connexion avec le compte administrateur `glpi`. GLPI affiche lui-même un avertissement : les mots de passe par défaut doivent être changés en production.*

---

## 5. Travailler dans la base de données (SQL)

J'ajoute un lieu et trois ordinateurs du labo **directement en SQL** (`INSERT`), puis je modifie une fiche (`UPDATE`) et je vérifie avec une jointure (`JOIN`) entre `glpi_computers` et `glpi_locations`.

![Requêtes SQL](images/glpi-07-sql.png)

*Figure 21 : `INSERT`, `UPDATE` et `SELECT ... JOIN` sur la base `glpi`. Le commentaire de `PC-LABO-02` est passé à « Poste du professeur ».*

![Ordinateurs dans GLPI](images/glpi-nav-03-parc.png)

*Figure 22 : les trois machines ajoutées en SQL apparaissent dans **Parc > Ordinateurs**, avec leur numéro de série et le lieu « Labo INF1085 ». L'application lit bien les données de MariaDB.*

### 5.1 Sauvegarde et restauration de la base

```bash
sudo mkdir -p /root/sauvegardes
sudo mysqldump --single-transaction glpi | gzip | sudo tee /root/sauvegardes/glpi-$(date +%F).sql.gz >/dev/null
sudo mysql glpi -e "DELETE FROM glpi_computers WHERE name='SRV-PROXMOX-239';"     # erreur volontaire
sudo sh -c 'zcat /root/sauvegardes/glpi-$(date +%F).sql.gz | mysql glpi'          # restauration
```

![Sauvegarde et restauration](images/glpi-08-sauvegarde.png)

*Figure 23 : `mysqldump` crée une sauvegarde compressée de la base (118 Ko). Je supprime « par erreur » le serveur Proxmox, puis la restauration le fait revenir. `--single-transaction` permet de sauvegarder sans bloquer GLPI.*

---

## 6. Panne n° 1 : PHP-FPM arrêté (502 Bad Gateway)

```bash
sudo systemctl stop php8.3-fpm
curl -s -o /dev/null -w 'HTTP %{http_code}\n' http://localhost:8080/
systemctl is-active nginx php8.3-fpm mariadb
sudo tail -n 2 /var/log/nginx/glpi-error.log
ls -l /run/php/
```

![Panne 1 : détection](images/glpi-09-panne1.png)

*Figure 24 : la page renvoie **502**. `systemctl` montre que seul `php8.3-fpm` est `inactive`. Le journal de Nginx donne la cause exacte : `connect() to unix:/run/php/php8.3-fpm.sock failed (2: No such file or directory)`. Nginx fonctionne, mais il n'a plus personne à qui transmettre le PHP : le socket a disparu de `/run/php/`.*

![Panne 1 : navigateur](images/glpi-nav-04-panne1-502.png)

*Figure 25 : ce que voit l'utilisateur : `502 Bad Gateway`, une page produite par Nginx et non par GLPI.*

**Réparation :**

```bash
sudo systemctl start php8.3-fpm
```

![Panne 1 : réparation](images/glpi-10-panne1-reparer.png)

*Figure 26 : PHP-FPM est `active`, le socket `php8.3-fpm.sock` est revenu (propriétaire `www-data`), la page répond `HTTP 200`.*

---

## 7. Panne n° 2 : MariaDB arrêté

```bash
sudo systemctl stop mariadb
curl -s -o /dev/null -w 'HTTP %{http_code}\n' http://localhost:8080/
systemctl is-active nginx php8.3-fpm mariadb
sudo ss -ltn | grep 3306 || echo 'aucun service sur le port 3306'
```

![Panne 2 : symptôme](images/glpi-11-panne2.png)

*Figure 27 : cette fois la réponse est **500** (et non 502) : Nginx et PHP fonctionnent, c'est GLPI qui n'arrive plus à joindre sa base. Plus rien n'écoute sur le port 3306.*

![Panne 2 : navigateur](images/glpi-nav-05-panne2-bd.png)

*Figure 28 : GLPI affiche « The connection to the SQL server could not be established ».*

![Panne 2 : diagnostic](images/glpi-12-panne2-diag.png)

*Figure 29 : `systemctl status mariadb` indique `inactive (dead)` depuis 17:58:05, et `journalctl` montre un arrêt propre (`Shutdown complete`). Le journal de GLPI (`files/_log/php-errors.log`) enregistre aussi l'erreur (`CheckDatabaseStatusListener`, le contrôle de connexion à la base).*

**Réparation :**

```bash
sudo systemctl start mariadb
```

![Panne 2 : réparation](images/glpi-13-panne2-reparer.png)

*Figure 30 : MariaDB écoute de nouveau sur `127.0.0.1:3306` et GLPI répond `HTTP 200`.*

---

## 8. Panne n° 3 : mauvais mot de passe de la base

La panne la plus trompeuse : **tous les services tournent**, mais l'application ne marche pas. Je simule une erreur de modification de la configuration de GLPI, après en avoir fait une sauvegarde.

```bash
sudo cp -p /var/www/glpi/config/config_db.php /root/config_db.php.bak
sudo sed -i "s/dbpassword = '.*'/dbpassword = 'motdepasse-errone'/" /var/www/glpi/config/config_db.php
```

![Panne 3 : modification](images/glpi-14-panne3.png)

*Figure 31 : sauvegarde de `config_db.php` dans `/root`, puis remplacement du mot de passe.*

![Panne 3 : navigateur](images/glpi-nav-06-panne3.png)

*Figure 32 : même message qu'à la panne 2. Le navigateur ne suffit pas à trouver la cause.*

```bash
systemctl is-active nginx php8.3-fpm mariadb
sudo journalctl -u mariadb -n 2 --no-pager
sudo diff /root/config_db.php.bak /var/www/glpi/config/config_db.php
```

![Panne 3 : diagnostic](images/glpi-15-panne3-diag.png)

*Figure 33 : `HTTP 500` alors que les **trois services sont `active`**. C'est le journal de MariaDB qui donne la cause : `Access denied for user 'glpi'@'localhost' (using password: YES)`. Le serveur de base fonctionne, mais il refuse le mot de passe. `diff` avec la sauvegarde montre la ligne modifiée (le vrai mot de passe est masqué).*

> **À noter :** juste après la modification, la page répondait encore `200` pendant 1 à 2 secondes. PHP garde les fichiers compilés en cache (**OPcache**) et ne relit le fichier qu'après ce délai.

**Réparation :**

```bash
sudo cp -p /root/config_db.php.bak /var/www/glpi/config/config_db.php
```

![Panne 3 : réparation](images/glpi-16-panne3-reparer.png)

*Figure 34 : la configuration d'origine est restaurée et GLPI répond `HTTP 200`.*

**Comparaison des trois pannes :**

| | Panne 1 | Panne 2 | Panne 3 |
|---|---|---|---|
| Cause | PHP-FPM arrêté | MariaDB arrêté | mauvais mot de passe |
| Code HTTP | **502** | **500** | **500** |
| Services `active` | nginx, mariadb | nginx, php-fpm | **les trois** |
| Où trouver la cause | `glpi-error.log` (Nginx) | `systemctl status mariadb`, `ss` | `journalctl -u mariadb` (`Access denied`) |

**502** veut dire que Nginx ne joint pas PHP. **500** veut dire que PHP s'exécute mais que l'application plante. Il faut ensuite lire **le journal du composant suivant** dans la chaîne.

---

## 9. Alerte sur mon portable : `surveille-glpi.ps1`

Pour ne pas attendre qu'un utilisateur se plaigne, j'ai écrit un script PowerShell ([`surveille-glpi.ps1`](surveille-glpi.ps1)) qui tourne sur mon portable Windows :

- toutes les 5 secondes, il interroge http://10.7.236.222:8080 avec `curl.exe` ;
- il classe la réponse : `502` → PHP-FPM, `500` avec message SQL → base de données, pas de réponse → Nginx ou VM arrêtés ;
- à **chaque changement d'état**, il **émet un bip et affiche une notification Windows** (« GLPI en panne » puis « GLPI rétabli »).

```powershell
powershell -ExecutionPolicy Bypass -File surveille-glpi.ps1 -Pause 5
```

![Surveillance depuis le portable](images/glpi-19-surveillance.png)

*Figure 35 : le script a tourné pendant que je rejouais les trois pannes. On voit la panne 1 (502), la panne 2 et la panne 3 (erreur de base de données), et le retour à `OK` après chaque réparation. (L'heure du portable est l'heure de Toronto ; la VM est en UTC, 5 h de plus.)*

---

## 10. Sécurisation et validation finale

Les fichiers `config_db.php` (mot de passe de la base) et `glpicrypt.key` (clé de chiffrement de GLPI) étaient lisibles par **tous les utilisateurs** de la VM (`-rw-rw-r--`). Je les limite à `www-data` :

```bash
sudo chmod 640 /var/www/glpi/config/config_db.php /var/www/glpi/config/glpicrypt.key
```

![Sécurisation](images/glpi-17-securite.png)

*Figure 36 : après le `chmod 640`, l'utilisateur `ubuntu` ne peut plus lire le mot de passe (`Permission denied`), mais GLPI fonctionne toujours (`HTTP 200`), car il tourne en tant que `www-data`.*

![Validation finale](images/glpi-18-final.png)

*Figure 37 : configuration Nginx valide, trois services `active` et `enabled`, GLPI sur le port 8080, le site de la partie 1 toujours sur le port 80, et les données présentes dans la base.*

![GLPI final](images/glpi-nav-07-final.png)

*Figure 38 : GLPI fonctionne depuis le réseau du labo, avec les ordinateurs ajoutés en SQL.*

## ✅ Critères de validation (partie 2)

| Vérification | Résultat attendu | Mon résultat |
|---|---|---|
| `sudo nginx -t` | Syntaxe valide | ✅ `syntax is ok` |
| `systemctl is-active nginx php8.3-fpm mariadb` | Trois fois `active` | ✅ `active` ×3 (et `enabled` ×3) |
| Base de données | Base `glpi` créée et remplie | ✅ 447 tables, 3 ordinateurs ajoutés en SQL |
| Requête HTTP | GLPI répond | ✅ `HTTP 200`, « Authentification - GLPI » |
| Navigateur | GLPI accessible depuis le labo | ✅ http://10.7.236.222:8080 |
| Pannes | Provoquées, détectées, réparées | ✅ 3 pannes + alerte sur le portable |

**Pour tester :** http://10.7.236.222:8080, compte administrateur par défaut de GLPI `glpi` / `glpi`.

## 📝 Ce que j'ai retenu (partie 2)

- Une application web, c'est une **chaîne** (Nginx → PHP-FPM → MariaDB) : il faut tester chaque maillon.
- **502** = Nginx ne joint pas PHP-FPM. **500** = l'application plante, souvent à cause de la base.
- Un service `active` ne prouve rien : à la panne 3, tout est `active` et pourtant le site est en panne. Les **journaux** (`glpi-error.log`, `journalctl -u mariadb`, `files/_log/`) donnent la cause.
- On **sauvegarde avant de modifier** (`config_db.php.bak`, `mysqldump`) : chaque réparation a été une simple restauration.
- **Moindre privilège** : un utilisateur de base limité à sa base, MariaDB écoute seulement en local, les fichiers secrets en `640`.
- Une **surveillance automatique** prévient l'administrateur avant les utilisateurs.
