# Projet sur VM Linux — service web de documentation

**Étudiante** — Salma Baali  
**Numéro étudiant** — 300158383  
**Cours** — INF1085 – Administration Linux  
**VM** — 104 (`salma`) sur `server1` — `10.7.236.234`  
**État** — page et script prêts, déploiement de Nginx en attente de l'accès root de la VM

## 1. Introduction et objectifs

Le projet est un mini-site interne qui présente mes activités du cours INF1085. Il doit être servi par **Nginx** depuis ma VM Debian 13 (VM 104) et être consultable depuis un poste du réseau du laboratoire.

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

Le fichier [`index.html`](index.html) contient le titre **Laboratoire INF1085** et un tableau de mes six activités du cours.

![Capture 1](images/01-apercu-page.png)

Capture 1 · Aperçu de `index.html` : titre « Laboratoire INF1085 » et tableau des activités.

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

Le script se lance en root :

```bash
su -c 'bash /home/salma/projet/deploy-nginx.sh'
```

> Étape en attente : le compte `salma` n'est pas dans le groupe `sudo` et le mot de passe root de la VM n'a pas été accepté. L'accès root a été demandé au professeur ; les résultats et captures seront ajoutés ici dès le déploiement.

## 8. Vérifications prévues

| **Commande**                         | **Élément à vérifier**                    | **Résultat** |
|--------------------------------------|-------------------------------------------|--------------|
| `nginx -t`                           | `syntax is ok` / `test is successful`     | ⏳           |
| `systemctl is-active nginx`          | `active`                                  | ⏳           |
| `curl http://localhost/`             | `HTTP 200` et titre « Laboratoire INF1085 » | ⏳         |
| `ss -ltnp \| grep ':80 '`            | Nginx écoute sur le port 80               | ⏳           |
| `http://10.7.236.234/` (navigateur)  | Titre et tableau affichés                 | ⏳           |

## 9. Problèmes rencontrés

| **Problème**                                   | **Cause**                                         | **Solution**                                      |
|------------------------------------------------|---------------------------------------------------|---------------------------------------------------|
| Pas de résolution de noms dans la VM (`wget`)  | Le DNS `192.168.100.1` ne répond pas              | DNS `8.8.8.8` et `1.1.1.1` dans NetworkManager    |
| Caractères répétés en tapant dans la console noVNC | Répétition automatique des touches de GNOME   | `gsettings set org.gnome.desktop.peripherals.keyboard repeat false` |
| `su: Échec de l'authentification`              | Mot de passe root de la VM inconnu, pas de `sudo` | Accès root demandé au professeur                  |

## 10. Conclusion

La page `index.html` et le script de déploiement sont prêts et copiés sur la VM 104, qui a accès à Internet. Il reste à lancer le script en root pour installer Nginx, publier la page et faire les vérifications de la section 8.
