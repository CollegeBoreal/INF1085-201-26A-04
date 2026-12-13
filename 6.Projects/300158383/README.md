# Projet sur VM Linux — service web de documentation

**Étudiante** — Salma Baali  
**Numéro étudiant** — 300158383  
**Cours** — INF1085 – Administration Linux  
**VM** — 104 (`salma`) sur `server1` — `10.7.236.234`  
**État** — Nginx installé sur la VM 104 ; page publiée et vérifiée dans le navigateur à `http://10.7.236.234/` (2 décembre 2026)

## 1. Introduction et objectifs

Le projet est un mini-site interne qui présente la Kabylie en kabyle (« Tamurt n Leqbayel »). Il est servi par **Nginx** depuis ma VM Debian 13 (VM 104) et consultable depuis un poste du réseau du laboratoire.

- Installer Nginx et l'activer au démarrage.
- Publier la page `index.html` dans `/var/www/html`.
- Vérifier la configuration, le service et la réponse HTTP.

## 2. Notions de base

| **Élément**            | **Rôle**                                                                 |
|------------------------|--------------------------------------------------------------------------|
| Nginx                  | Serveur web léger qui sert des pages HTML sur le port 80.                |
| `/var/www/html`        | Dossier racine du site par défaut de Nginx sous Debian.                  |
| `systemctl enable --now` | Démarre le service tout de suite et à chaque démarrage de la VM.       |
| `nginx -t`             | Vérifie la syntaxe de la configuration avant de servir les pages.        |
| `install -m 0644`      | Copie un fichier avec les droits lecture pour tous, écriture pour root.  |

## 3. Architecture

```text
Poste du labo ──HTTP:80──► VM 104 (Debian 13, 10.7.236.234) ──► Nginx ──► /var/www/html/index.html
                              │
                              └─ disque sur nvme-storage (server1, 10.7.236.240)
```

## Partie A – Préparation

### 4. La page du site

Le fichier [`index.html`](index.html) est la page publiée : elle présente la Kabylie en kabyle (« Tamurt n Leqbayel ») avec un tableau de géographie. Une première version de la page, « Laboratoire INF1085 », listait mes six activités du cours.

![Capture 1](images/01-apercu-page.png)

Capture 1 · Première version de la page : titre « Laboratoire INF1085 » et tableau des activités.

### 5. Le script de déploiement

Le script [`deploy-nginx.sh`](deploy-nginx.sh) fait toutes les étapes en une fois, et garde une trace dans `~/salma-logs/6-projet.txt` :

```bash
apt-get update
apt-get install -y nginx curl
install -m 0644 /home/salma/projet/index.html /var/www/html/index.html
nginx -t
systemctl enable --now nginx
systemctl is-active nginx
curl -s -o /dev/null -w 'HTTP %{http_code}\n' http://localhost/
curl -fsS http://localhost/ | grep -o '<title>.*</title>'
ss -ltnp | grep ':80 '
ip -br address
```

### 6. Fichiers copiés sur la VM 104

Les deux fichiers sont téléchargés dans `~/projet` sur la VM. Les sommes MD5 sont identiques à celles des fichiers du dépôt.

```bash
mkdir -p ~/projet && cd ~/projet
R=https://raw.githubusercontent.com/CollegeBoreal/INF1085-201-26A-04/main/6.Projects/300158383
wget -q $R/index.html $R/deploy-nginx.sh
md5sum *
```

![Capture 2](images/02-fichiers-vm104.png)

Capture 2 · `md5sum` sur la VM 104 : `deploy-nginx.sh` et `index.html` sont bien présents.

## Partie B – Déploiement

### 7. Lancement

Après avoir obtenu l'accès root sur la VM, le script a été lancé en root :

```bash
su -c 'bash /home/salma/projet/deploy-nginx.sh'
```

Nginx a été installé et activé, et la page a été publiée dans `/var/www/html`. Le contenu final de la page présente la Kabylie en kabyle (« Tamurt n Leqbayel »).

### 8. Résultat

La page s'affiche dans le navigateur à l'adresse `http://10.7.236.234/`, ce qui confirme que Nginx sert bien le site sur le port 80 de la VM 104.

![Capture 3](images/03-page-navigateur.png)

Capture 3 · La page « Tamurt n Leqbayel » servie par Nginx, ouverte dans le navigateur à `http://10.7.236.234/` (2 décembre 2026).

| **Vérification**                      | **Élément vérifié**                         | **Résultat** |
|---------------------------------------|---------------------------------------------|--------------|
| Installation de Nginx                 | Paquet installé par `deploy-nginx.sh`       | ✅           |
| `http://10.7.236.234/` (navigateur)   | Titre et tableau de la page affichés        | ✅ (capture 3) |

> Pour consulter le site, la VM 104 doit être démarrée dans Proxmox (`10.7.236.240`). Nginx est activé avec `systemctl enable --now nginx` et redémarre donc automatiquement avec la VM.

## 9. Problèmes rencontrés

| **Problème**                                   | **Cause**                                         | **Solution**                                      |
|------------------------------------------------|---------------------------------------------------|---------------------------------------------------|
| Pas de résolution de noms dans la VM (`wget`)  | Le DNS `192.168.100.1` ne répond pas              | DNS `8.8.8.8` et `1.1.1.1` dans NetworkManager    |
| Caractères répétés en tapant dans la console noVNC | Répétition automatique des touches de GNOME   | `gsettings set org.gnome.desktop.peripherals.keyboard repeat false` |
| `su: Échec de l'authentification`              | Pas d'accès root au départ, pas de `sudo`         | Accès root obtenu, puis script lancé en root      |

## 10. Conclusion

Le site est déployé sur la VM 104 : Nginx est installé, activé au démarrage, et sert la page à l'adresse `http://10.7.236.234/`, comme le montre la capture 3. Les fichiers `index.php` et `init-db.sh` (version PHP + SQLite) sont aussi préparés dans ce dossier pour une prochaine étape.
