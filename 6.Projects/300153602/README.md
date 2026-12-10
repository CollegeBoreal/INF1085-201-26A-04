# Projet 6 — Laboratoire INF1085

Ce site présente quatre travaux d’administration Linux et de virtualisation sur la VM Kali 107. Le navigateur charge les activités depuis une API Python. À chaque requête, l’API lit la table `projets` dans SQLite.

## Architecture

| Composant | Rôle |
| --- | --- |
| Nginx | Sert la page HTML et relaie les requêtes vers l’API locale. |
| Python | Répond à `GET /inf1085/api/projets` avec une liste JSON. |
| SQLite | Stocke l’identifiant, le nom et l’objectif de chaque activité. |

## Déploiement sur la VM

Depuis le dossier de la remise, sur la VM Kali 107, installer les fichiers et initialiser la base.

```bash
sudo install -d -m 0755 /opt/inf1085-projet /var/www/html/inf1085
sudo install -m 0644 api.py projets.sql /opt/inf1085-projet/
sudo python3 /opt/inf1085-projet/api.py --init-db
sudo chmod 0644 /opt/inf1085-projet/projets.sqlite3
sudo install -m 0644 inf1085-api.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable inf1085-api
sudo systemctl restart inf1085-api
sudo install -m 0644 inf1085-api.conf /etc/nginx/snippets/
```

Dans le bloc `server` de Nginx qui sert déjà `/var/www/html`, ajouter `include /etc/nginx/snippets/inf1085-api.conf;` une seule fois. Valider la configuration avant de remplacer la page et de recharger Nginx.

```bash
sudo nginx -t
sudo install -m 0644 index.html /var/www/html/inf1085/index.html
sudo systemctl reload nginx
```

## Démonstration

1. Ouvrir [le site](http://10.7.236.218/inf1085/) et vérifier que les quatre activités s’affichent.
2. Ouvrir [la réponse JSON](http://10.7.236.218/inf1085/api/projets) et vérifier que les mêmes activités y figurent.
3. Depuis la VM, afficher les lignes de SQLite.

```bash
python3 -c 'import sqlite3; db=sqlite3.connect("file:/opt/inf1085-projet/projets.sqlite3?mode=ro", uri=True); print(*db.execute("SELECT id, activite FROM projets ORDER BY id"), sep="\n")'
```

## Résultats sur la VM 107

Le test de configuration Nginx a réussi. Les services `nginx` et `inf1085-api` sont actifs. L’API renvoie les quatre activités, et le navigateur les affiche dans le tableau après les avoir chargées depuis SQLite.

![Page du projet avec les quatre activités chargées depuis SQLite](images/site-sqlite.jpg)

![Réponse JSON de l’API du projet](images/api-projets.jpg)

## Captures du déploiement initial

[Page affichée dans Chrome](6.Projects-site-deploye.png) · [Vérification du service Nginx](6.Projects-nginx-actif.png)
