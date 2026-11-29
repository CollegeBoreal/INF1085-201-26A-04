# 🛡️ CyberLab — Centre de supervision et de cybersécurité Linux

**🌐 [Voir la démo interactive de CyberLab (GitHub Pages)](https://murtada-nmd.github.io/cyberlab-demo/)**  
*Cette URL sera opérationnelle après publication de la démo dans un dépôt personnel `Murtada-Nmd/cyberlab-demo`. La démo affiche des données fictives et ne donne aucun accès à la VM.*

**Cours :** INF1085 — Laboratoire Linux / virtualisation  
**Projet :** Tableau de bord de supervision et sécurité défensive  
**Version déployée :** CyberLab Dashboard v2.1  
**Environnement :** VM Linux Mint 22.3 sur Proxmox VE  
**État du TP :** installation, collecte Fail2ban, API et principaux tests de sécurité **validés le 29 novembre 2026**.

![CyberLab v2.1 — Tableau de bord final et indicateurs de supervision](images/16-dashboard-v2-1-vue-generale.png)

*Figure 1 — Interface finale CyberLab v2.1 : machine `murtada-nmd`, indicateurs CPU / RAM / disque et quatre services surveillés.*

## 🎯 Objectifs

Mettre en place, sur une machine virtuelle Linux, un mini-centre de supervision *blue team* permettant de :

- surveiller CPU, mémoire, disque et trafic réseau ;
- contrôler l'état de quatre services (`ssh`, `nginx`, `fail2ban`, `cyberlab`) ;
- afficher la configuration UFW et les compteurs du jail SSH de Fail2ban ;
- protéger l'interface avec une authentification HTTP Basic ;
- éviter d'exécuter l'application Web en tant que `root` ;
- collecter périodiquement les statistiques sensibles via un service système distinct ;
- valider les résultats par des commandes Linux, des requêtes HTTP et des captures.

> **Périmètre :** projet pédagogique de cybersécurité défensive. Les mesures affichées sont principalement des instantanés ; ce n'est pas un SIEM ni un dispositif de réponse automatique aux incidents.

## 1. Environnement vérifié

| Élément | Configuration observée |
|---|---|
| Plateforme | Proxmox VE / virtualisation KVM |
| Système invité | Linux Mint 22.3 « Zena » (base Ubuntu Noble) |
| Nom de la VM | `murtada-nmd` |
| Compte Linux | `ndiogoudioum` (non-root) |
| IP statique | `10.7.236.203/23` sur `ens18` |
| Passerelle | `10.7.237.1` |
| Noyau | `7.0.0-43-generic` |
| Processeurs logiques | 4 |
| Mémoire allouée | 4 148 Mio (~3,9 Gio visibles) |
| Disque système | 30 Go (~28,9 Gio utilisables) |
| Python | 3.12.3 |
| Frameworks / serveur | Flask, psutil, Gunicorn, Nginx |
| Sécurité | SSH, Fail2ban, UFW, HTTP Basic |

![Identification Linux et machine virtuelle](images/01-environnement-linux-mint.png)

## 2. Architecture

```text
Firefox sur la VM / client Windows via tunnel SSH
                           |
                     HTTP Basic
                           |
                Nginx 127.0.0.1:8080
                           |
                Gunicorn 127.0.0.1:8000
                           |
                     Flask (app.py)
                      /          \
       psutil / systemctl       lecture JSON
       CPU/RAM/Disque/SSH          |
                                  v
                    /var/lib/cyberlab/fail2ban.json
                                  ^
                                  |
                       Collecteur Python (root)
                                  ^
                                  |
                         Timer systemd ~60 s
                                  ^
                                  |
                           Fail2ban / sshd
```

**Principe de séparation des privilèges :** le collecteur interroge `fail2ban-client` et écrit un fichier JSON. L'application Flask (utilisateur non privilégié) lit ce fichier, sans exécuter de commande Fail2ban en tant que `root`.

## 3. Structure du dépôt

```text
300142636/
├── README.md
├── app.py
├── .gitignore
├── docs/                  # Démo publique GitHub Pages (simulée)
│   ├── index.html
│   ├── app.js
│   ├── style.css
│   └── .nojekyll
├── tests/
│   └── test_cyberlab.py    # Tests non destructifs à exécuter sur la VM
├── templates/
│   └── index.html
├── static/
│   ├── app.js
│   └── style.css
├── deployment/
│   ├── fail2ban_collector.py
│   ├── cyberlab-fail2ban-collector.service
│   ├── cyberlab-fail2ban-collector.timer
│   ├── cyberlab.service.example
│   └── nginx-cyberlab.example
└── images/
    └── captures du TP
```

Les fichiers `*.example` sont des **modèles de référence**, pas une exportation vérifiée des fichiers de configuration utilisés sur la VM. Aucun mot de passe, clé SSH privée, ni fichier `htpasswd` n'est inclus.

## 4. Installation et premiers tests

Sur la VM Linux Mint :

```bash
sudo apt update
sudo apt install -y python3-pip python3-venv nginx openssh-server ufw fail2ban apache2-utils
mkdir -p ~/CyberLab
cd ~/CyberLab
python3 -m venv .venv
source .venv/bin/activate
python -m pip install flask psutil gunicorn
```

Copier `app.py`, `templates/` et `static/` depuis ce dépôt vers `~/CyberLab/`, puis tester l'application en local :

```bash
cd ~/CyberLab
.venv/bin/python -m py_compile app.py
.venv/bin/python app.py
# dans un second terminal :
curl -I http://127.0.0.1:5000/
```

Le serveur de développement Flask sur le port 5000 a d'abord été validé avec un statut `200 OK`, puis remplacé par Gunicorn :

```bash
cd ~/CyberLab
source .venv/bin/activate
gunicorn --workers 2 --bind 127.0.0.1:8000 app:app
# dans un second terminal :
curl -I http://127.0.0.1:8000/
```

La version de production du TP est lancée par `cyberlab.service` via systemd, avec Nginx en proxy sur `127.0.0.1:8080`. Les modèles se trouvent dans `deployment/` ; **adapter les chemins et vérifier les services avant de les réutiliser**.

![Premier dashboard validé](images/02-dashboard-initial.png)

## 5. Durcissement de base

### 5.1 Pare-feu UFW

Les règles appliquées pendant le TP :

```bash
sudo ufw allow 22/tcp
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
sudo ufw status verbose
```

L'état observé est `active`, avec `deny (incoming)`, `allow (outgoing)` et uniquement `22/tcp` autorisé en entrée (IPv4/IPv6). Vérifier l'accès SSH avant tout changement du pare-feu.

### 5.2 Fail2ban

Le jail `sshd` a été configuré et contrôlé avec :

```bash
sudo systemctl status fail2ban --no-pager
sudo fail2ban-client status sshd
sudo fail2ban-client get sshd maxretry
sudo fail2ban-client get sshd findtime
sudo fail2ban-client get sshd bantime
```

| Paramètre | Valeur validée |
|---|---:|
| `maxretry` | 5 tentatives |
| `findtime` | 600 s (10 min) |
| `bantime` | 600 s (10 min) |

![Fail2ban : état du jail SSH](images/03-fail2ban-jail-sshd.png)

### 5.3 Authentification HTTP Basic (Nginx)

```bash
sudo htpasswd -c /etc/nginx/.cyberlab_htpasswd cyberadmin
sudo chown root:www-data /etc/nginx/.cyberlab_htpasswd
sudo chmod 640 /etc/nginx/.cyberlab_htpasswd
sudo nginx -t
sudo systemctl reload nginx
```

> **Attention :** l'option `-c` recrée le fichier et doit être utilisée seulement à sa création. Pour ajouter d'autres utilisateurs, omettre `-c`. Le mot de passe n'est jamais enregistré dans le dépôt ni placé sur la ligne de commande de `curl`.

Les requêtes HTTP réalisées sur le proxy ont confirmé :

```bash
curl -I http://127.0.0.1:8080/              # 401 Unauthorized
curl -I -u cyberadmin http://127.0.0.1:8080/ # 200 OK après mot de passe
```

![Validation de l'authentification HTTP](images/14-test-authentification-http.png)

**Important :** HTTP Basic sans HTTPS ne chiffre pas le mot de passe. Ici le port 8080 écoute sur loopback ; pour un accès depuis Windows, préférer un **tunnel SSH** plutôt que de publier 8080 sur le réseau :

```powershell
ssh -N -L 5500:127.0.0.1:8080 ndiogoudioum@10.7.236.203
```

Ouvrir ensuite `http://127.0.0.1:5500/` sur le PC Windows.

## 6. Collecte des statistiques Fail2ban

Le fichier `/var/lib/cyberlab/fail2ban.json` comprend les compteurs `currently_failed`, `total_failed`, `currently_banned`, `total_banned`, ainsi que `maxretry`, `findtime`, `bantime` et une date UTC de collecte.

Installation du collecteur fourni dans `deployment/` :

```bash
cd ~/CyberLab
sudo install -D -o root -g root -m 0755 \
    deployment/fail2ban_collector.py \
    /usr/local/libexec/cyberlab-fail2ban-collector.py
sudo install -d -o root -g root -m 0755 /var/lib/cyberlab
sudo python3 /usr/local/libexec/cyberlab-fail2ban-collector.py
cat /var/lib/cyberlab/fail2ban.json
```

Ce fichier est écrit par `root` et lisible par l'application ; il n'expose pas la liste des adresses IP bannies.

### 6.1 Automatisation systemd

```bash
sudo install -m 0644 deployment/cyberlab-fail2ban-collector.service \
    /etc/systemd/system/
sudo install -m 0644 deployment/cyberlab-fail2ban-collector.timer \
    /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl start cyberlab-fail2ban-collector.service
sudo systemctl enable --now cyberlab-fail2ban-collector.timer
systemctl status cyberlab-fail2ban-collector.timer --no-pager
systemctl list-timers --all | grep cyberlab
```

Le service `Type=oneshot` peut afficher `inactive (dead)` après une exécution réussie. Le timer doit afficher `active (waiting)` et annoncer la prochaine collecte.

![Collecteur JSON](images/08-collector-fail2ban-json.png)

## 7. Intégration CyberLab v2.1

L'API locale expose un objet `fail2ban_stats` :

```bash
curl -fsS -u cyberadmin http://127.0.0.1:8080/api/status \
  | python3 -m json.tool
```

Pour ne voir que la partie Fail2ban :

```bash
curl -fsS -u cyberadmin http://127.0.0.1:8080/api/status \
  | python3 -c 'import sys,json; d=json.load(sys.stdin); print(json.dumps(d.get("fail2ban_stats"),indent=2))'
```

L'API utilise `available` pour indiquer la présence des données, `age_seconds` pour leur âge et `stale` pour signaler une collecte trop ancienne (seuil de 180 secondes). Un échantillon validé affichait **46 secondes**, `available: true` et `stale: false`.

Le 29 novembre 2026, la sortie de `fail2ban-client`, celle du JSON et celle de l'API ont été comparées : **1 échec en cours, 2 échecs cumulés, 0 IP bloquée, 0 bannissement**. Les compteurs ne sont pas un historique permanent et peuvent changer ou être réinitialisés.

![API et collecteur synchronisés](images/12-synchronisation-jail-json-api.png)

Dans Firefox, l'Observatoire Fail2ban présente quatre cartes et les durées du jail :

![Observatoire Fail2ban dans CyberLab v2.1](images/11-observatoire-fail2ban.png)

### 7.1 Captures finales du tableau de bord — 29 novembre 2026

Les quatre captures supplémentaires documentent l'interface **après déploiement de la v2.1**, avec le module Fail2ban intégré. Elles représentent différents instants d'observation : une valeur CPU ou un compteur Fail2ban peut changer entre deux images sans que cela constitue une anomalie.

#### Vue d'ensemble et services actifs

![Vue générale du tableau de bord CyberLab v2.1](images/16-dashboard-v2-1-vue-generale.png)

*Figure 2 — Accueil du tableau de bord. Les cartes indiquent notamment 40,0 % de CPU, 45,5 % de RAM, 42,3 % de disque et 4 services actifs sur 4. Ces valeurs sont ponctuelles, pas des constantes.*

#### Évolution des ressources et disponibilité

![Graphique CPU RAM et état de la VM](images/17-dashboard-v2-1-evolution-ressources.png)

*Figure 3 — Historique CPU/RAM depuis l'ouverture de la page, état des services et informations réseau de la VM. La capture affiche 4 cœurs logiques, le noyau `7.0.0-43-generic` et l'IPv4 `10.7.236.203`.*

#### Sécurité et statistiques SSH / Fail2ban

![Sécurité UFW services et observatoire Fail2ban](images/18-dashboard-v2-1-securite-fail2ban.png)

*Figure 4 — Vue Sécurité & services : SSH, Nginx, Fail2ban et CyberLab sont marqués actifs. L'observatoire affiche 0 échec actuel, 2 échecs cumulés et aucun bannissement lors de cette capture, avec un seuil de 5 échecs sur 10 minutes et une durée de blocage de 10 minutes.*

L'interface affiche « UFW activé (config.) » : cette information provient de la configuration. La vérification effective du pare-feu reste `sudo ufw status verbose`, présentée à la section 8.

#### Informations sur la machine virtuelle

![Données de la machine et trafic réseau](images/19-dashboard-v2-1-infrastructure.png)

*Figure 5 — Infrastructure : hôte `murtada-nmd`, Linux Mint 22.3, noyau `7.0.0-43-generic` et volume réseau comptabilisé depuis le démarrage (environ 0,3 Gio reçus et 0,1 Gio envoyés au moment de la capture).*

**Point d'attention sur l'interface :** les captures de la vue générale présentent une mention « Dernière mesure : 01 h 35 min… » alors que le graphique annonce un rafraîchissement toutes les 10 secondes. Il reste à déterminer ce que représente exactement cet horodatage ou si son affichage est à corriger. Ce point ne contredit pas à lui seul la fraîcheur vérifiée de `fail2ban_stats` (`stale: false`) dans l'API : ce sont deux indicateurs distincts.

## 8. Validation finale — 29 novembre 2026

| Contrôle | Commande / vérification | Observation |
|---|---|---|
| Services essentiels | `systemctl is-active ssh nginx fail2ban cyberlab` | **4 × `active`** |
| Pare-feu | `sudo ufw status verbose` | **Active**, entrées refusées sauf SSH |
| Authentification requise | `curl -I http://127.0.0.1:8080/` | **401 Unauthorized** |
| Authentification correcte | `curl -I -u cyberadmin http://127.0.0.1:8080/` | **200 OK** |
| Gunicorn | `sudo ss -ltnp` | **127.0.0.1:8000** |
| Proxy CyberLab | `sudo ss -ltnp` | **127.0.0.1:8080** |
| Collecte périodique | `systemctl is-active cyberlab-fail2ban-collector.timer` | **active** |
| API Fail2ban | `/api/status` | **available=true, stale=false** |
| Interface v2.1 | Firefox, captures des sections 7.1 | **Vue générale, graphiques, Fail2ban et infrastructure visibles** |

![Services et règles UFW](images/13-tests-services-ufw.png)

![Authentification et en-têtes de sécurité HTTP](images/14-test-authentification-http.png)

![Ports écoutés et timer systemd](images/15-ports-et-timer.png)

### En-têtes HTTP observés

Les réponses authentifiées incluent les protections `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store` et une politique CSP restrictive. Ces en-têtes renforcent la protection du navigateur mais ne remplacent ni TLS ni l'authentification.

## 9. Script de test exécutable (smoke tests)

Le dépôt inclut `tests/test_cyberlab.py`, un **script Python exécutable sans dépendances supplémentaires** qui effectue une série de vérifications **non destructives** sur la VM Linux Mint. Il contrôle les quatre services (`ssh`, `nginx`, `fail2ban`, `cyberlab`), le timer de collecte, l'écoute locale des ports `8000` et `8080`, la présence et la fraîcheur du JSON Fail2ban, l'authentification HTTP Basic (`401` sans identifiants, `200` avec identifiants), les en-têtes HTTP, les endpoints `/healthz` et `/api/status`, ainsi que les principaux indicateurs remontés dans l'API.

Depuis la **VM**, après avoir copié le dossier `tests/` dans `~/CyberLab/tests/` :

```bash
cd ~/CyberLab
chmod +x tests/test_cyberlab.py
./tests/test_cyberlab.py
```

Le script demande le mot de passe HTTP Basic de `cyberadmin` de manière interactive ; celui-ci **n'est ni affiché ni enregistré**. On peut également lancer :

```bash
python3 tests/test_cyberlab.py --user cyberadmin
```

Chaque contrôle affiche `[OK]`, `[ECHEC]` ou `[IGNORE]` ; le programme se termine avec le **code de sortie 0** en l'absence d'échec, ou **1** si au moins un contrôle échoue. Les tests marqués `[IGNORE]` (par exemple la lecture de `sudo ufw status verbose` lorsque `sudo -n` n'est pas disponible) ne constituent pas des validations : exécuter manuellement les vérifications correspondantes.

> **Limites :** le script est conçu pour une exécution locale sur la VM configurée comme dans ce TP. Il n'ouvre pas de port et n'essaie pas de déclencher des bannissements SSH. Le fait que le script réussisse ne constitue pas un audit de sécurité complet ; conserver les captures de validation manuelle dans `images/`. Le test du pare-feu est ignoré si la commande `sudo -n ufw status verbose` nécessite un mot de passe : vérifier alors séparément `sudo ufw status verbose`.

---

## 10. Problèmes rencontrés et résolutions

| Problème constaté | Diagnostic | Résolution mise en œuvre |
|---|---|---|
| Erreur Flask `500` après lancement via systemd | `FileNotFoundError: 'systemctl'` dans le journal Gunicorn | Chemin absolu `/usr/bin/systemctl` dans l'application et ajustement du service |
| Nginx renvoyait `500` | L'application Gunicorn échouait ; Nginx relayait l'erreur | Correction de l'application, redémarrage de `cyberlab` et vérification avec `curl` |
| Accès au dashboard sans mot de passe | Pas encore de protection au niveau de Nginx | Création de `cyberadmin` dans le fichier htpasswd et test `401`/`200` |
| Compteurs Fail2ban absents du dashboard | v2 ne comprenait pas `fail2ban_stats` dans l'API | Mise à jour vers v2.1, vérification par `grep` et appels API |
| Valeurs entre captures différentes | Mesures réalisées à des instants distincts | Comparaison simultanée entre jail, fichier JSON et API |

## 11. Limites et améliorations futures

1. **Port Nginx 80 :** observé à l'écoute sur `0.0.0.0:80` et `[::]:80`. Les règles UFW actuelles refusent les connexions entrantes, mais supprimer le site Nginx par défaut s'il n'est pas nécessaire réduirait la surface d'exposition.
2. **Accès HTTP Basic :** réservé à loopback / tunnel SSH. Envisager HTTPS et une authentification plus avancée pour une utilisation multi-utilisateur.
3. **Indicateur UFW :** l'interface lit la configuration `/etc/ufw/ufw.conf` ; seule la commande `sudo ufw status verbose` vérifie directement les règles appliquées.
4. **Statistiques Fail2ban :** les compteurs ne constituent pas une conservation permanente des tentatives ni un journal d'audit.
5. **Graphique CPU / RAM :** historique du navigateur depuis son ouverture, sans stockage historique côté serveur.
6. **Jail Fail2ban pour Nginx :** possibilité future de surveiller les échecs HTTP Basic, après validation des journaux Nginx et sans bloquer les accès administrateur.
7. **Indicateur « Dernière mesure » :** clarifier le calcul/formatage de la durée affichée sur la page, distincte de l'âge du fichier Fail2ban.

## 12. Conclusion

Le projet **CyberLab v2.1** a été déployé sur une VM Linux Mint sous Proxmox VE. Il combine supervision système, contrôle de services, pare-feu UFW, protection SSH par Fail2ban, authentification Nginx et collecte automatique de statistiques par systemd. Les commandes Linux, les réponses HTTP et les nouvelles captures du navigateur confirment les fonctionnalités testées le **29 novembre 2026**.

Ce TP illustre la séparation des privilèges entre un collecteur système et une interface Web de consultation, et constitue une base concrète pour approfondir la supervision et la cybersécurité défensive sous Linux.

## 12. Démonstration interactive publique sur GitHub Pages

Le répertoire [`docs/`](docs/) contient une version **HTML / CSS / JavaScript statique** du tableau de bord. Il réutilise l'interface CyberLab, avec des données **explicitement simulées** (CPU, RAM, disque, services et compteurs Fail2ban). Le bouton **Actualiser** renouvelle la simulation et le graphique évolue.

**Important :** ce n'est pas le service Flask réel. GitHub Pages ne prend pas en charge le backend Python, et la VM réelle reste accessible uniquement dans le labo/tunnel SSH. Aucune IP interne, aucune clé et aucun identifiant d'authentification réel ne sont publiés dans la démo.

Pour publier cette démonstration dans un dépôt personnel :

1. Créer un dépôt public **`cyberlab-demo`** sous le compte GitHub `Murtada-Nmd`.
2. Copier le dossier `docs/` de ce projet **à la racine** du nouveau dépôt.
3. Dans ce dépôt personnel, aller dans **Settings → Pages → Build and deployment → Deploy from a branch**.
4. Choisir **main** et **/docs**, puis enregistrer.
5. Ouvrir la page de démonstration : `https://murtada-nmd.github.io/cyberlab-demo/` après sa publication.

Dans le dépôt du cours, le lien de démonstration figure au début de ce README. Ne pas modifier la configuration GitHub Pages de tout le dépôt partagé du cours pour un projet individuel.
