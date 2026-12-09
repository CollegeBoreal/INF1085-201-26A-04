# 📡 Projet - Supervision du labo avec Uptime Kuma

| Champ | Valeur |
|-------|--------|
| Nom | Yacoub Bâ |
| Numéro étudiant | 300153932 |
| Serveur | `server239` - [10.7.236.239](https://10.7.236.239:8006) (Proxmox VE 9.2.2) |
| VM | `300153932` (`yacoub-vm`), Ubuntu Server 24.04.5 LTS, `ubuntu@10.7.236.220` |
| Application | [Uptime Kuma](https://github.com/louislam/uptime-kuma) 1.x dans Docker |
| Adresse | http://10.7.236.220:3001 |
| Base de données | SQLite (`/app/data/kuma.db`, volume Docker `uptime-kuma`) |
| API | `GET /metrics` (format Prometheus, clé d'API) |
| Date | 9 décembre 2026 |

## 🎯 Objectif

Installer sur ma VM un service de **supervision** : une application web qui vérifie toutes les 60 secondes que des services du labo répondent (site web, ping, port TCP) et qui garde l'historique de disponibilité (*uptime*) dans une **base de données**. Les résultats sont aussi lisibles par une **API**.

Dans une entreprise, l'administrateur doit savoir qu'un serveur est tombé **avant** les utilisateurs : c'est le rôle de ce type d'outil.

## 🏗️ Architecture

```text
Mon PC (Chrome)
   │  http://10.7.236.220:3001
   ▼
server239 - Proxmox VE (10.7.236.239)            ← hyperviseur
 └── VM 300153932 « yacoub-vm » (Ubuntu 24.04, IP fixe 10.7.236.220)
      └── Docker
           └── conteneur « uptime-kuma »  (port 3001)
                ├── application Node.js (interface web + sondes)
                └── /app/data  ──►  volume Docker « uptime-kuma »
                                     └── kuma.db  (base SQLite)
```

| Couche | Rôle |
|--------|------|
| Proxmox | Fait tourner ma VM, isolée des VM des autres étudiants |
| VM Ubuntu | Système complet avec IP fixe (lab [3.VMs](../../3.VMs/300153932/README.md)) |
| Docker | Lance l'application dans un conteneur, sans l'installer dans le système |
| Volume `uptime-kuma` | Garde la base de données même si le conteneur est supprimé ou recréé |

## 1. Installation de Docker et d'Uptime Kuma

Tout est dans le script [`install.sh`](install.sh). Connexion à la VM avec ma clé SSH (lab [4.Root](../../4.Root/300153932/README.md)) :

```bash
ssh -i ~/.ssh/b300153932 ubuntu@10.7.236.220
```

Étapes du script :

```bash
sudo apt-get install -y docker.io          # Docker depuis les dépôts Ubuntu
sudo systemctl enable --now docker         # démarre Docker et au boot
sudo usermod -aG docker ubuntu             # docker sans sudo pour ubuntu
sudo docker pull louislam/uptime-kuma:1    # image de l'application
sudo docker run -d --name uptime-kuma --restart unless-stopped \
     -p 3001:3001 -v uptime-kuma:/app/data louislam/uptime-kuma:1
```

| Option | Explication |
|--------|-------------|
| `-d` | Le conteneur tourne en arrière-plan |
| `--restart unless-stopped` | Uptime Kuma redémarre tout seul après un redémarrage de la VM |
| `-p 3001:3001` | Le port 3001 de la VM est redirigé vers l'application |
| `-v uptime-kuma:/app/data` | La base de données est gardée dans un volume Docker |

Vérification :

```bash
sudo docker ps
```

```text
CONTAINER ID   IMAGE                    STATUS                    PORTS                    NAMES
c7d8edcc12ec   louislam/uptime-kuma:1   Up (health: starting)     0.0.0.0:3001->3001/tcp   uptime-kuma
```

Depuis mon PC, l'adresse répond :

```bash
curl -s -o /dev/null -w "%{http_code}\n" http://10.7.236.220:3001    # 302 (redirection vers /setup puis /dashboard)
```

## 2. Configuration dans le navigateur

Au premier accès à http://10.7.236.220:3001, Uptime Kuma demande de créer le **compte administrateur** (`yacoub`). C'est important de le faire tout de suite : le premier qui ouvre la page devient administrateur.

## 3. Les sondes (monitors)

J'ai créé 7 sondes, de 4 types différents :

| # | Sonde | Type | Cible | Ce qui est vérifié | Résultat attendu |
|--:|-------|------|-------|--------------------|------------------|
| 1 | `proxmox` | HTTP(s) | `https://10.7.236.239:8006` | L'interface web Proxmox répond (option **Ignorer les erreurs SSL/TLS**, car le certificat est auto-signé) | 🟢 |
| 2 | `moodel` | HTTP(s) | `https://moodle.valiha.com` | Un site externe répond `200 OK` | 🟢 |
| 3 | `yacoub-vm (ping)` | Ping | `10.7.236.220` | Ma VM répond au réseau (ICMP) | 🟢 |
| 4 | `SSH VM` | Port TCP | `10.7.236.220:22` | Le service SSH de ma VM écoute | 🟢 |
| 5 | `Repo du cours` | HTTP(s) - Mot-clé | `https://github.com/CollegeBoreal/INF1085-201-26A-04` | La page répond **et** contient le mot `INF1085` | 🟢 |
| 6 | `Service en panne` | HTTP(s) | `http://10.7.236.220:9999` | Rien n'écoute sur ce port : test de détection de panne | 🔴 |
| 7 | `Mini serveur web` | Port TCP | `10.7.236.220:8080` | Service démarré et arrêté à la main (voir [section 6](#6-test-de-panne)), vérifié toutes les 20 s | 🔴 → 🟢 → 🔴 |

![Tableau de bord Uptime Kuma](images/01-tableau-de-bord.jpg)

*Tableau de bord : 5 sondes en ligne, 2 hors ligne (les 2 pannes volontaires). La liste des événements montre la sonde `proxmox` d'abord en erreur `unable to verify the first certificate`, puis `200 - OK` une fois l'option SSL/TLS cochée.*

## 4. La base de données SQLite

Uptime Kuma garde **tout** dans une base SQLite : comptes, sondes, et chaque vérification (une ligne par vérification dans la table `heartbeat`). Le fichier est dans le volume Docker, donc sur le disque de la VM :

```bash
sudo docker volume inspect uptime-kuma --format '{{.Mountpoint}}'
# /var/lib/docker/volumes/uptime-kuma/_data   (contient kuma.db)
```

L'image contient le client `sqlite3` (version 3.27.2). Liste des tables :

```bash
sudo docker exec uptime-kuma sqlite3 /app/data/kuma.db ".tables"
```

```text
api_key                    monitor_tag
docker_host                monitor_tls_info
group                      notification
heartbeat                  notification_sent_history
incident                   proxy
maintenance                setting
maintenance_status_page    status_page
monitor                    status_page_cname
monitor_group              tag
monitor_maintenance        user
monitor_notification
```

### Requête 1 : disponibilité de chaque sonde

Jointure entre `heartbeat` (les vérifications) et `monitor` (les sondes) ; `status = 1` veut dire « en ligne » :

```sql
SELECT m.name AS sonde, m.type,
       count(*)                                    AS verifications,
       sum(h.status = 1)                           AS en_ligne,
       round(100.0 * sum(h.status = 1) / count(*), 1) AS uptime_pct,
       round(avg(h.ping))                          AS ping_moyen_ms
FROM heartbeat h JOIN monitor m ON m.id = h.monitor_id
GROUP BY m.id ORDER BY m.id;
```

| sonde | type | vérifications | en ligne | uptime % | ping moyen (ms) |
|-------|------|--------------:|---------:|---------:|----------------:|
| proxmox | http | 41 | 8 | 19.5 | 699 |
| moodel | http | 36 | 36 | 100.0 | 1400 |
| yacoub-vm (ping) | ping | 7 | 7 | 100.0 | 2 |
| SSH VM | port | 7 | 7 | 100.0 | 21 |
| Repo du cours | keyword | 7 | 7 | 100.0 | 2219 |
| Service en panne | http | 7 | 0 | 0.0 | - |
| Mini serveur web | port | 21 | 7 | 33.3 | 60 |

> `proxmox` n'a que 19.5 % : les 33 premières vérifications ont échoué à cause du certificat, avant que je coche « Ignorer les erreurs SSL/TLS ». Depuis, elle est toujours en ligne.

### Requête 2 : historique du test de panne

```sql
SELECT substr(time, 12, 8) AS heure,
       CASE status WHEN 1 THEN 'UP' ELSE 'DOWN' END AS etat, msg
FROM heartbeat
WHERE monitor_id = 7
  AND time BETWEEN '2026-12-09 18:11:40' AND '2026-12-09 18:15:40'
ORDER BY id;
```

| heure (UTC) | état | message |
|-------------|------|---------|
| 18:11:45 | DOWN | connect ECONNREFUSED 10.7.236.220:8080 |
| 18:12:05 | DOWN | connect ECONNREFUSED 10.7.236.220:8080 |
| 18:12:25 | **UP** | |
| 18:12:46 | **UP** | |
| 18:13:08 | **UP** | |
| 18:13:28 | **UP** | |
| 18:13:49 | **UP** | |
| 18:14:14 | **UP** | |
| 18:14:34 | **UP** | |
| 18:14:55 | DOWN | connect ECONNREFUSED 10.7.236.220:8080 |
| 18:15:15 | DOWN | connect ECONNREFUSED 10.7.236.220:8080 |
| 18:15:35 | DOWN | connect ECONNREFUSED 10.7.236.220:8080 |

La base garde les heures en **UTC** ; l'interface les affiche à l'heure de Toronto (UTC-5), donc 18:12 dans la base = 13:12 à l'écran.

## 5. L'API `/metrics`

Uptime Kuma publie l'état de toutes les sondes sur `GET /metrics`, au format **Prometheus** (le format standard lu par Prometheus/Grafana). L'accès est protégé par une **clé d'API**, créée dans **Paramètres → Clés API** :

![Clé d'API](images/02-cle-api.jpg)

*Clé `rapport-inf1085`, active, sans date d'expiration. La valeur de la clé n'est affichée qu'une seule fois, à la création : elle n'est pas dans ce rapport.*

Sans clé, l'API refuse l'accès :

```bash
curl -s -o /dev/null -w "%{http_code}\n" http://10.7.236.220:3001/metrics
# 401
```

Avec la clé (authentification HTTP Basic : nom d'utilisateur vide, mot de passe = la clé) :

```bash
curl -u ":<CLE_API>" http://10.7.236.220:3001/metrics
```

Extrait de la réponse (`200`) : le temps de réponse de chaque sonde, en millisecondes (`-1` = pas de réponse) :

```text
monitor_response_time{monitor_name="moodel",monitor_type="http",monitor_url="https://moodle.valiha.com",...} 929
monitor_response_time{monitor_name="proxmox",monitor_type="http",monitor_url="https://10.7.236.239:8006",...} 224
monitor_response_time{monitor_name="yacoub-vm (ping)",monitor_type="ping",monitor_hostname="10.7.236.220",...} 7.43
monitor_response_time{monitor_name="SSH VM",monitor_type="port",monitor_hostname="10.7.236.220",monitor_port="22"} 38
monitor_response_time{monitor_name="Repo du cours",monitor_type="keyword",...} 1539
monitor_response_time{monitor_name="Service en panne",monitor_type="http",monitor_url="http://10.7.236.220:9999",...} -1
```

La même réponse contient aussi `monitor_status` (`1` = en ligne, `0` = hors ligne) pour chaque sonde. Un autre programme (un script, Prometheus, Grafana…) peut donc lire l'état du labo sans passer par l'interface web.

## 6. Test de panne

But : prouver qu'Uptime Kuma détecte **la panne** et **le retour** d'un service.

1. La sonde `Mini serveur web` (port 8080, vérifiée toutes les 20 s) est **rouge** : rien n'écoute sur le port 8080.
2. Je démarre un petit serveur web Python sur la VM, qui s'arrête tout seul après 150 secondes (`timeout`, car Ctrl+C ne marche pas dans la console noVNC) :

   ```bash
   timeout 150 python3 -m http.server 8080
   ```

3. À la vérification suivante, la sonde passe au **vert** :

   ![Service en ligne](images/03-panne-vert.jpg)

4. Après 150 secondes, `timeout` arrête le serveur : la sonde repasse au **rouge** et Uptime Kuma affiche une alerte `[Mini serveur web] [DOWN] connect ECONNREFUSED 10.7.236.220:8080` :

   ![Service hors ligne](images/04-panne-rouge.jpg)

La barre d'historique montre bien la suite **rouge → vert → rouge**, et la même chose est enregistrée dans la base (requête 2 de la [section 4](#4-la-base-de-données-sqlite)).

## ⚠️ Problèmes rencontrés

| Problème | Cause | Solution |
|----------|-------|----------|
| La connexion SSH coupait pendant l'installation | Mon PC perdait le réseau du labo | Script lancé avec `setsid nohup ... &` : il continue sur la VM même si SSH est coupé, et écrit tout dans `/tmp/kuma-install.log` |
| `apt-get update` en erreur sur `security.ubuntu.com` | Le miroir Ubuntu était en cours de synchronisation | Erreur ignorée, les listes de paquets déjà présentes suffisaient |
| `Failed to fetch ... containerd ... Remote end closed connection` | Internet très lent depuis le labo (~83 ko/s) et coupures | Boucle de 10 essais + `-o Acquire::Retries=10` ; apt garde les fichiers déjà téléchargés |
| Décompression de l'image très lente | La VM tourne sans accélération KVM (`kvm=0`) | Patience : environ 1 h au total pour Docker + l'image |
| `Login incorrect` dans la console Proxmox | L'utilisateur `yacoub` a été supprimé au lab 4 ; `ubuntu` n'avait pas de mot de passe (clé SSH seulement) | Mot de passe donné à `ubuntu` (minuscules et chiffres seulement, car la console noVNC perd la touche Shift) |

## ✅ Conclusion

Uptime Kuma tourne dans un conteneur Docker sur ma VM Proxmox et surveille 7 services du labo et d'Internet. Le projet montre :

- **la virtualisation** : une VM isolée sur `server239` ;
- **la conteneurisation** : Docker, avec un volume pour garder les données et un redémarrage automatique ;
- **le réseau** : IP fixe, ports exposés (3001), tests ping / TCP / HTTP ;
- **une base de données** : SQLite, interrogée avec des requêtes SQL (jointure, agrégation) ;
- **une API** : `/metrics` au format Prometheus, protégée par une clé ;
- **la supervision** : une panne est détectée en moins de 20 secondes, et le retour du service aussi.

Pour aller plus loin : envoyer les alertes sur Discord ou par courriel (menu **Notifications**), et brancher Prometheus + Grafana sur l'API `/metrics` pour avoir des graphiques sur plusieurs mois.
