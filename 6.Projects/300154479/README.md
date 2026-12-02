# 🩺 Projects - Diagnostic d'une panne Nginx : provoquer, détecter, réparer

| Champ | Valeur |
|-------|--------|
| Prénom | Joris Dylane |
| Nom | Touossock Ngabou |
| Numéro étudiant | 300154479 |
| Serveur | `server239` - 10.7.236.239 |
| VM | `300154479` - `ubuntu-300154479` (Ubuntu 24.04.5 LTS) |
| Adresse du projet | **http://10.7.236.222** |
| Date | 2 décembre 2026 |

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
