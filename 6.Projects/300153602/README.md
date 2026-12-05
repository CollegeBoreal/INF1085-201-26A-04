# Projet 6 — Site de documentation avec Nginx

Le mini-site **Laboratoire INF1085** présente les activités de diagnostic, de virtualisation, d’administration et de stockage du cours. Il utilise le fichier `index.html` de cette remise.

## Déploiement sur la VM du labo

- **VM** — Kali Linux, VM 107 sur `server238`.
- **Service** — Nginx.
- **Adresse depuis le réseau du labo** — [http://10.7.236.218/inf1085/](http://10.7.236.218/inf1085/).
- **Fichier installé** — `/var/www/html/inf1085/index.html`. Le sous-répertoire permet de conserver la page par défaut.

Nginx était déjà installé sur cette VM. Depuis le dossier contenant `index.html`, le déploiement a utilisé les commandes suivantes.

```bash
sudo nginx -t
sudo install -d -m 0755 /var/www/html/inf1085
sudo install -m 0644 index.html /var/www/html/inf1085/index.html
sudo systemctl enable --now nginx
```

## Résultats observés

| Vérification | Résultat |
| --- | --- |
| Configuration Nginx | `nginx -t` a validé la syntaxe. |
| État du service | `systemctl is-active nginx` a affiché `active`. |
| Test HTTP sur la VM | La requête vers `http://127.0.0.1/inf1085/` a renvoyé le titre HTML « Laboratoire INF1085 ». |
| Test dans Chrome depuis le poste | La page du labo et les quatre lignes de son tableau se sont affichées. |

![Site Laboratoire INF1085 affiché dans Chrome](6.Projects-site-deploye.png)

![Validation Nginx, service actif et réponse HTTP locale](6.Projects-nginx-actif.png)
