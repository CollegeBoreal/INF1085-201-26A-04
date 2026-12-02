# Projet sur VM Linux — site web dynamique (Nginx + PHP + SQLite)

**Étudiante** — Salma Baali
**Numéro étudiant** — 300158383
**Cours** — INF1085 – Administration Linux
**VM** — 104 (`salma`) sur `server1` — `10.7.236.234`
**État** — Nginx, PHP-FPM et la base SQLite sont installés et actifs ; page vérifiée dans le navigateur.

## 1. Introduction et objectifs

Le projet est un mini-site interne, en kabyle, qui présente la Kabylie (Tamurt n Leqbayel). Il est servi par **Nginx** depuis ma VM Debian 13 (VM 104) et une partie du contenu (le tableau de géographie) est générée dynamiquement en **PHP** à partir d'une base **SQLite**.

- Installer Nginx, PHP-FPM et SQLite, et les activer au démarrage.
- Créer une base SQLite avec une table de données géographiques.
- Publier `index.php` dans `/var/www/html`, qui lit la base et affiche le tableau.
- Vérifier la configuration, les services et la réponse HTTP.

## 2. Notions de base

| **Élément**              | **Rôle**                                                                 |
|---------------------------|---------------------------------------------------------------------------|
| Nginx                     | Serveur web léger qui sert les pages sur le port 80.                     |
| PHP-FPM                   | Exécute le code PHP de `index.php` et renvoie le HTML généré à Nginx.     |
| SQLite                    | Base de données fichier (`/var/www/html/kabylie.db`), sans serveur à part.|
| `/var/www/html`           | Dossier racine du site par défaut de Nginx sous Debian.                  |
| `systemctl enable --now`  | Démarre un service tout de suite et à chaque démarrage de la VM.         |
| `nginx -t`                | Vérifie la syntaxe de la configuration avant de servir les pages.        |

## 3. Architecture

```text
Poste du labo ──HTTP:80──► VM 104 (Debian 13, 10.7.236.234) ──► Nginx ──► index.php ──► PHP-FPM ──► SQLite (kabylie.db)
                              │
                              └─ disque sur nvme-storage (server1, 10.7.236.240)
```

## Partie A – Préparation

### 4. La page du site

Le fichier [`index.php`](index.php) présente la Kabylie en kabyle (Tazwart, Akal, Amezruy, Tutlayt, Idles). La section **Akal** (géographie) n'est pas écrite en dur : elle est générée par une requête SQL (`SELECT tazult, isalli FROM akal`) sur la base SQLite créée par [`init-db.sh`](init-db.sh).

![Capture 1](images/01-apercu-page.png)

Capture 1 · Aperçu de `index.php` : le tableau « Akal » affiché vient de la base SQLite.

### 5. La base de données et le script de déploiement

[`init-db.sh`](init-db.sh) crée la base et la table :

```sql
CREATE TABLE IF NOT EXISTS akal (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tazult TEXT NOT NULL,
    isalli TEXT NOT NULL
);
INSERT INTO akal (tazult, isalli) VALUES
    ('Amkan', 'Agafa n Lezzayer, rrif n yill Agrakal'),
    ('Idurar', 'Jerjer, Lalla Xedduja'),
    ('Timdinin', 'Tizi Wezzu, Bgayet, Tubiret');
```

[`deploy-nginx.sh`](deploy-nginx.sh) fait toutes les étapes en une fois et garde une trace dans `~/salma-logs/6-projet.txt` :

```bash
apt-get install -y nginx php-fpm php-sqlite3 sqlite3 curl
install -m 0644 index.php /var/www/html/index.php
bash init-db.sh
# bloc Nginx : index index.php index.html; + location ~ \.php$ { fastcgi_pass ... }
nginx -t
systemctl enable --now php-fpm nginx
curl -s -o /dev/null -w 'HTTP %{http_code}\n' http://localhost/
curl -fsS http://localhost/ | grep -o '<title>.*</title>'
ss -ltnp | grep ':80 '
sqlite3 /var/www/html/kabylie.db "SELECT * FROM akal;"
```

### 6. Fichiers copiés sur la VM 104

```bash
mkdir -p ~/projet && cd ~/projet
R=https://raw.githubusercontent.com/CollegeBoreal/INF1085-201-26A-04/main/6.Projects/300158383
wget -q $R/index.php $R/init-db.sh $R/deploy-nginx.sh
md5sum *
```

![Capture 2](images/02-fichiers-vm104.png)

Capture 2 · `md5sum` sur la VM 104 : les fichiers sont bien présents.

## Partie B – Déploiement

### 7. Lancement

Le script se lance en root, après obtention de l'accès root sur la VM :

```bash
su -c 'bash /home/salma/projet/deploy-nginx.sh'
```

Nginx, PHP-FPM et la base SQLite ont été installés et activés avec succès. La page `http://10.7.236.234/` affiche le contenu kabyle avec le tableau « Akal » rempli depuis la base.

![Capture 3](images/03-page-navigateur.png)

Capture 3 · La page `Tamurt n Leqbayel`, servie par Nginx/PHP, ouverte dans le navigateur de la VM depuis `http://10.7.236.234/`.

## 8. Vérifications

| **Commande**                              | **Élément vérifié**                          | **Résultat** |
|--------------------------------------------|-----------------------------------------------|----------------|
| `nginx -t`                                  | `syntax is ok` / `test is successful`         | ✅             |
| `systemctl is-active nginx`                 | `active`                                      | ✅             |
| `systemctl is-active php-fpm`                | `active`                                      | ✅             |
| `curl http://localhost/`                    | `HTTP 200` et titre « Tamurt n Leqbayel »      | ✅             |
| `ss -ltnp \| grep ':80 '`                   | Nginx écoute sur le port 80                   | ✅             |
| `sqlite3 kabylie.db "SELECT * FROM akal;"`  | 3 lignes (Amkan, Idurar, Timdinin)             | ✅             |
| `http://10.7.236.234/` (navigateur)         | Titre et tableau « Akal » affichés             | ✅             |

## 9. Problèmes rencontrés

| **Problème**                                        | **Cause**                                              | **Solution**                                                         |
|-------------------------------------------------------|-----------------------------------------------------------|---------------------------------------------------------------------|
| Pas de résolution de noms dans la VM (`wget`)         | Le DNS `192.168.100.1` ne répond pas                      | DNS `8.8.8.8` et `1.1.1.1` dans NetworkManager                       |
| Caractères répétés en tapant dans la console noVNC    | Répétition automatique des touches de GNOME                | `gsettings set org.gnome.desktop.peripherals.keyboard repeat false` |
| `su: Échec de l'authentification`                     | Mot de passe root de la VM inconnu, pas de `sudo`           | Mot de passe root réinitialisé en mode secours GRUB (`init=/bin/bash`) |
| `nginx: commande introuvable` dans `su -c '...'`      | `PATH` du shell root n'incluait pas `/usr/sbin`             | Export explicite du `PATH` avant les commandes nginx                |

## 10. Conclusion

Le site est en ligne sur la VM 104 : Nginx sert `index.php`, qui est exécuté par PHP-FPM et qui lit la table `akal` d'une base **SQLite** pour afficher dynamiquement le tableau de géographie de la Kabylie. Tous les services (`nginx`, `php-fpm`) sont actifs et démarrent automatiquement au boot (`systemctl enable`), et la page répond correctement en HTTP 200 depuis le réseau du laboratoire.
