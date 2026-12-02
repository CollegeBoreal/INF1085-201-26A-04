# Secure IT Monitoring

## Déploiement, sécurisation et supervision d'une infrastructure informatique sous Linux

| Information | Détail |
|---|---|
| Établissement | Collège Boréal |
| Programme | Technologies des systèmes informatiques et de réseaux (TSIQ) |
| Cours | INF1085 – Administration Linux |
| Matricule | 300155884 |
| Projet | Secure IT Monitoring |
| Environnement | Proxmox VE / Ubuntu Server 24.04 LTS |
| Session | Automne 2026 |

## Accès rapide aux applications

Les applications sont accessibles depuis le réseau scolaire autorisé, via l'adresse IP de ma machine virtuelle : `10.7.236.225`.

| Application | Lien direct | Fonction |
|---|---|---|
| Uptime Kuma | [Consulter la supervision en temps réel (sans mot de passe)](https://10.7.236.225:3001/status/secure-it-monitoring) |
| Portainer | [Accéder à Portainer](https://10.7.236.225:9443) | Administration des conteneurs Docker |
| Nginx | [Accéder au site Secure IT Monitoring](https://10.7.236.225:8443) | Site web sécurisé en HTTPS |
| Uptime Kuma | [Accéder à Uptime Kuma](https://10.7.236.225:3001) | Supervision et disponibilité des services |
| Nginx HTTP | [Accéder au site HTTP](http://10.7.236.225:8080) | Test de disponibilité HTTP |

> **Note :** ces liens nécessitent un accès au réseau autorisé (`10.7.236.0/23`). Les services HTTPS utilisent une autorité de certification privée de laboratoire ; le navigateur peut afficher un avertissement si cette autorité n'est pas reconnue. Ne pas saisir d'identifiants tant que l'identité du serveur n'a pas été vérifiée. L'accès depuis le poste du professeur reste à confirmer.

## 1. Introduction

Dans le cadre de mon cours d'administration Linux, j'ai réalisé un projet de déploiement, de sécurisation et de supervision d'une infrastructure informatique sur une machine virtuelle Ubuntu hébergée dans Proxmox VE.

J'ai choisi de mettre en place une infrastructure permettant d'héberger un site web, d'administrer des conteneurs Docker, de surveiller la disponibilité des services et de recevoir des notifications en cas de panne. J'ai également automatisé la sauvegarde des données et renforcé la sécurité des accès.

### Objectifs

- Préparer et administrer un serveur Linux virtualisé.
- Déployer des applications avec Docker.
- Superviser un site web en HTTP et HTTPS.
- Détecter les interruptions de service et envoyer des alertes par courriel.
- Sécuriser les accès SSH, réseau et web.
- Automatiser les sauvegardes et vérifier la récupération des données.
- Permettre la consultation des applications depuis le réseau scolaire autorisé.

## 2. Architecture de l'infrastructure

```mermaid
flowchart TD
    A[Ordinateur client - réseau scolaire] --> B[Pare-feu UFW]
    B --> C[Redirections TCP systemd]
    subgraph VM[VM Ubuntu - Proxmox]
        C -->|9443 HTTPS| P[Portainer]
        C -->|8443 HTTPS / 8080 HTTP| N[Nginx]
        C -->|3001 HTTPS| K[Uptime Kuma]
        subgraph NET[Réseau Docker monitoring_network]
            N
            K -->|Sondes HTTP et HTTPS| N
        end
        P --> D[Docker Engine]
        P --> V1[(Volume Portainer)]
        K --> V2[(Volume Kuma - SQLite)]
        S[Script Bash + Cron] --> V1
        S --> V2
        S --> R[(Archives locales)]
        S --> N
    end
    K -->|SMTP TLS| G[Gmail - notifications]
```

### Technologies utilisées

| Technologie | Rôle |
|---|---|
| Proxmox VE | Virtualisation |
| Ubuntu Server 24.04.5 LTS | Système d'exploitation |
| LVM | Gestion du stockage |
| Docker Engine | Exécution des conteneurs |
| Portainer CE | Administration graphique de Docker |
| Nginx | Hébergement du site web |
| Uptime Kuma | Supervision des services |
| SQLite | Conservation des données de supervision |
| OpenSSH, UFW, Fail2ban | Sécurisation des accès |
| OpenSSL | Création des certificats TLS |
| Bash et Cron | Sauvegardes automatisées |
| systemd | Gestion des services et redirections TCP |
| XFCE et Firefox | Consultation graphique depuis la VM |

## 3. Préparation de la machine virtuelle

### 3.1 Configuration

| Ressource | Configuration |
|---|---|
| Nom | ubuntu-300155884 |
| ID Proxmox | 300155884 |
| Processeur | 2 vCPU |
| Mémoire | 2 Go |
| Disque virtuel | 20 Go |
| Volume logique racine | 16 Gio après extension |
| Adresse IPv4 | 10.7.236.225/23 |
| Passerelle | 10.7.237.1 |

### 3.2 Extension du stockage LVM

Avant de modifier le stockage, j'ai créé un snapshot de ma VM. J'ai ensuite augmenté le volume logique racine de 10 à 16 Gio, en redimensionnant également le système de fichiers.

```bash
sudo lvextend -r -L +6G /dev/ubuntu-vg/ubuntu-lv
lsblk
df -h
```

![Extension du stockage](images/06_verification_apres_extension.png)

### 3.3 Mise à jour et vérifications

J'ai actualisé les paquets, vérifié la connectivité réseau, la résolution DNS et l'état des services système.

```bash
sudo apt update
sudo apt upgrade
ip -br addr
ip route
systemctl --failed
```

## 4. Déploiement des applications

### 4.1 Docker

J'ai installé Docker Engine à partir du dépôt officiel ainsi que les extensions Buildx et Compose. J'ai validé le fonctionnement du moteur avec le conteneur de test hello-world.

```bash
sudo docker run --rm hello-world
sudo docker network create monitoring_network
sudo docker volume create portainer_data
sudo docker volume create uptime_kuma_data
```

Les applications ont été déployées avec `docker run`. Les volumes persistants permettent de conserver les données indépendamment du cycle de vie des conteneurs.

### 4.2 Portainer

Portainer fournit une interface graphique pour consulter et administrer les conteneurs, les images, les volumes et les réseaux Docker. J'ai connecté Portainer à mon environnement Docker local.

![Administration Docker](images/48_validation_dashboard_portainer.png)

### 4.3 Nginx

J'ai développé une page HTML/CSS présentant mon projet et les technologies utilisées. Nginx héberge cette page à partir d'un répertoire monté en lecture seule dans le conteneur.

![Site web](images/142_acces_site_nginx_https.png)

### 4.4 Uptime Kuma

J'ai installé Uptime Kuma pour surveiller la disponibilité du site. Sa base SQLite conserve la configuration des moniteurs et l'historique des événements dans le volume `uptime_kuma_data`.

Nginx et Uptime Kuma partagent le réseau Docker `monitoring_network`. Portainer utilise le réseau bridge par défaut et communique avec Docker via son socket Unix.

## 5. Supervision et notifications

### 5.1 Configuration des moniteurs

| Moniteur | Adresse interne | Intervalle |
|---|---|---|
| Secure IT Monitoring - Nginx | http://nginx:80 | 30 secondes |
| Secure IT Monitoring - HTTPS | https://nginx:443 | 30 secondes |

Les moniteurs effectuent des requêtes HTTP et vérifient les codes de réponse attendus (200 à 299). Le moniteur HTTPS vérifie également le certificat TLS. La surveillance de son expiration a été activée.

![Supervision HTTPS](images/149_validation_supervision_https.png)

### 5.2 Notifications Gmail

J'ai configuré un compte Gmail dédié aux notifications, avec authentification à deux facteurs et mot de passe d'application. Uptime Kuma utilise SMTP avec TLS sur le port 465.

Les identifiants et mots de passe ne sont pas publiés dans ce dépôt.

### 5.3 Simulation d'une panne

Pour vérifier la détection des interruptions, j'ai volontairement arrêté mon conteneur Nginx.

```bash
sudo docker stop nginx
```

Uptime Kuma a détecté l'indisponibilité du site et envoyé une notification DOWN.

![Détection de la panne](images/79_detection_panne_nginx.png)

![Notification DOWN](images/80_reception_notification_down.png)

J'ai ensuite redémarré manuellement le conteneur.

```bash
sudo docker start nginx
```

La supervision a détecté le rétablissement du service et envoyé une notification UP.

![Notification UP](images/84_reception_notification_up.png)

Ce test valide la détection et la notification des incidents, mais ne constitue pas un mécanisme de réparation automatique.

## 6. Sécurisation de l'infrastructure

### 6.1 SSH

J'ai configuré une authentification par clé Ed25519 protégée par une phrase secrète. Après avoir vérifié la connexion par clé, j'ai désactivé l'authentification par mot de passe et la connexion SSH directe de root.

Fichier `/etc/ssh/sshd_config.d/00-secure-monitoring.conf` :

```text
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitEmptyPasswords no
MaxAuthTries 3
AllowTcpForwarding local
X11Forwarding no
AllowAgentForwarding no
```

J'ai validé la syntaxe avec `sudo sshd -t` et testé une nouvelle connexion avant de poursuivre.

### 6.2 Pare-feu UFW

J'ai activé UFW avec une politique de refus des connexions entrantes par défaut et d'autorisation des connexions sortantes. Le port SSH 22 reste autorisé. Les ports web ont ensuite été autorisés uniquement depuis le sous-réseau scolaire configuré, comme décrit à la section 9.

### 6.3 Fail2ban

J'ai installé Fail2ban pour limiter les tentatives répétées d'authentification SSH.

Fichier `/etc/fail2ban/jail.d/99-secure-monitoring.local` :

```ini
[sshd]
enabled = true
port = 22
backend = systemd
maxretry = 5
findtime = 600
bantime = 3600
```

La configuration prévoit un blocage d'une heure après cinq échecs en dix minutes. J'ai vérifié l'état du service et les paramètres appliqués, sans provoquer volontairement un bannissement sur le réseau scolaire.

![Configuration Fail2ban](images/130_validation_nouveaux_parametres_fail2ban.png)

### 6.4 Certificats TLS

J'ai initialement utilisé un certificat autosigné pour Nginx. Afin de permettre l'accès HTTPS par adresse IP aux trois applications, j'ai ensuite créé une autorité de certification privée avec OpenSSL et signé un certificat serveur RSA de 2048 bits.

Le certificat serveur contient les noms et adresses suivants dans son extension SAN :

- 10.7.236.225
- 127.0.0.1
- localhost
- nginx

Le certificat serveur est valable du 2 décembre 2026 au 2 décembre 2027. Il est utilisé par Nginx, Portainer et Uptime Kuma. La CA publique a également été fournie à Uptime Kuma via `NODE_EXTRA_CA_CERTS` pour la validation de la sonde HTTPS.

```bash
sudo openssl verify \
  -CAfile /etc/secure-monitoring-tls/ca.crt \
  /etc/secure-monitoring-tls/server.crt
```

Les connexions HTTPS ont été vérifiées avec curl et le certificat public de la CA. Cette autorité étant privée, les navigateurs qui ne lui font pas confiance affichent encore un avertissement. Je n'ai pas rendu obligatoire son installation sur les ordinateurs clients.

Les clés privées ne doivent jamais être publiées. L'utilisation d'un même certificat et d'une même clé pour les trois services est un compromis de laboratoire ; des clés distinctes seraient préférables en production.

![Validation TLS](images/204_validation_nouveau_certificat_https_nginx.png)

## 7. Sauvegarde et restauration

### 7.1 Automatisation avec Bash

J'ai développé un script Bash qui sauvegarde les fichiers Nginx, les données persistantes de Portainer et d'Uptime Kuma ainsi que les configurations SSH, UFW et Fail2ban.

Le script arrête brièvement Portainer et Uptime Kuma pour limiter les risques d'incohérence des bases de données, crée une archive compressée, vérifie sa lisibilité, redémarre les services et calcule une empreinte SHA256. Un verrou empêche deux exécutions simultanées.

| Élément | Emplacement |
|---|---|
| Script exécuté par root | `/usr/local/sbin/secure-monitoring-backup` |
| Archives | `/var/backups/secure-it-monitoring/` |
| Journaux | `/var/log/secure-it-monitoring/backup.log` |
| Rétention configurée | Environ 7 jours |

### 7.2 Planification Cron

```cron
0 3 * * * root /usr/local/sbin/secure-monitoring-backup
```

La sauvegarde s'exécute quotidiennement à 03h00 UTC. J'ai testé la planification avec une fréquence temporaire d'une minute, puis rétabli la fréquence quotidienne. Une exécution quotidienne à 03h00 a également été constatée.

![Exécution Cron](images/166_preuve_execution_cron.png)

### 7.3 Test de restauration

J'ai extrait une archive dans un répertoire de test isolé, sans écraser les données de production. J'ai comparé les empreintes du fichier HTML, vérifié les configurations restaurées et exécuté `PRAGMA integrity_check` sur la base SQLite restaurée. Le contrôle a retourné `ok` et les deux moniteurs étaient présents dans la base.

![Intégrité des données restaurées](images/168_validation_integrite_donnees_restaurees.png)

Ce test valide la récupération des fichiers et l'intégrité de la base SQLite. Une restauration complète de tous les services sur une nouvelle VM n'a pas été réalisée.

Les sauvegardes restent locales et non chiffrées, avec des permissions restrictives. Le script initial ne couvre pas encore les nouvelles unités systemd ni le répertoire de la CA privée. Ces éléments devront faire l'objet d'une stratégie de sauvegarde sécurisée complémentaire.

## 8. Interface graphique

Pour faciliter la démonstration directement depuis la console Proxmox, j'ai installé XFCE, LightDM et Firefox sur Ubuntu.

```bash
sudo apt install --no-install-recommends xfce4 lightdm lightdm-gtk-greeter xorg firefox dbus-x11
sudo systemctl start lightdm
```

J'ai ainsi pu consulter les interfaces de Portainer, Nginx et Uptime Kuma depuis la VM. J'ai également désactivé la composition graphique XFCE après avoir rencontré des problèmes d'affichage dans la console.

![Interface graphique Proxmox](images/189_connexion_interface_graphique_proxmox.png)

![Uptime Kuma depuis Proxmox](images/193_validation_uptime_kuma_console_proxmox.png)

## 9. Accès réseau aux applications

### 9.1 Redirections TCP avec systemd

Initialement, les ports Docker étaient accessibles uniquement sur `127.0.0.1`, via la console locale ou un tunnel SSH. Pour permettre au professeur de consulter les applications avec l'adresse IP de la VM, j'ai utilisé `systemd-socket-proxyd`.

Cette solution conserve les ports Docker sur l'interface locale et crée des points d'écoute distincts sur l'adresse `10.7.236.225`. Le trafic entrant passe ainsi par le filtrage UFW de l'hôte, sans republier directement les ports Docker sur le réseau.

Exemple pour le port 8443 :

`/etc/systemd/system/monitoring-8443.socket`

```ini
[Unit]
Description=Secure IT Monitoring - Port 8443

[Socket]
ListenStream=10.7.236.225:8443

[Install]
WantedBy=sockets.target
```

`/etc/systemd/system/monitoring-8443.service`

```ini
[Unit]
Description=Secure IT Monitoring - Proxy 8443

[Service]
ExecStart=/usr/lib/systemd/systemd-socket-proxyd 127.0.0.1:8443
```

Le même principe est appliqué aux ports 8080, 9443 et 3001. Les sockets ont été activées pour le démarrage automatique.

### 9.2 Filtrage réseau

Les quatre ports sont autorisés par UFW depuis `10.7.236.0/23` sur l'interface `ens18`. Ce périmètre correspond au sous-réseau directement connecté à la VM ; il ne représente pas nécessairement l'ensemble du réseau scolaire.

![Validation des redirections](images/201_validation_redirections_ports_externes.png)

### 9.3 Adresses des applications

| Application | Adresse |
|---|---|
| Portainer | https://10.7.236.225:9443 |
| Site Nginx | https://10.7.236.225:8443 |
| Uptime Kuma | https://10.7.236.225:3001 |
| Site HTTP (test) | http://10.7.236.225:8080 |

Les trois adresses HTTPS ont été validées avec curl et la CA privée. Le port HTTP reste disponible pour les tests ; sa redirection vers HTTPS n'a pas été configurée. L'accès depuis le poste du professeur reste à confirmer. Les interfaces d'administration doivent rester réservées aux personnes autorisées.

## 10. Tests et validation

### 10.1 Redémarrage de la VM

J'ai effectué un redémarrage complet de la machine virtuelle avant les dernières modifications d'accès réseau et de certificats. Docker, SSH, UFW, Fail2ban et Cron ont redémarré automatiquement, ainsi que les trois conteneurs.

![Redémarrage automatique des services](images/175_validation_demarrage_automatique_services.png)

### 10.2 Bilan des tests

| Test | Résultat |
|---|---|
| Déploiement Docker | Réussi |
| Accès au site HTTP | Réussi |
| Détection d'une panne Nginx | Réussie |
| Notifications DOWN et UP | Reçues |
| Authentification SSH par clé | Réussie |
| Refus de l'authentification SSH par mot de passe | Confirmé |
| Configuration UFW et Fail2ban | Vérifiée |
| Sauvegarde manuelle et automatique | Réussie |
| Contrôle SHA256 des archives | Réussi |
| Restauration isolée des fichiers et intégrité SQLite | Réussie |
| Redémarrage complet de la VM (avant dernières modifications) | Réussi |
| Nginx HTTPS avec nouvelle CA | HTTP 200 |
| Portainer HTTPS avec nouvelle CA | HTTP 200 |
| Uptime Kuma HTTPS avec nouvelle CA | HTTP 302 vers le tableau de bord |
| État des deux moniteurs après changement de CA | À confirmer |
| Accès HTTPS depuis le poste du professeur | À confirmer |
| Redémarrage complet après configuration des sockets | À confirmer |

### 10.3 Ressources système

Lors du bilan réalisé avant l'installation de l'interface graphique, le volume racine de 16 Gio était utilisé à environ 54 %, avec environ 7 Gio disponibles. La mémoire disponible était d'environ 1,4 Gio. Après installation de XFCE et ouverture de Firefox, la consommation mémoire a augmenté et le stockage utilisé atteignait environ 65 %. Ces valeurs sont des mesures ponctuelles, et non des garanties de capacité.

![Bilan des ressources](images/187_bilan_final_ressources_services.png)

## 11. Conclusion

Ce projet m'a permis de mettre en pratique les connaissances acquises en administration Linux, virtualisation, réseaux, conteneurisation et sécurité informatique.

J'ai déployé une infrastructure composée de trois applications complémentaires, configuré la surveillance d'un site web, testé la détection d'une panne et automatisé la sauvegarde des données. J'ai également sécurisé les accès SSH, configuré un pare-feu, mis en place Fail2ban et déployé des certificats TLS pour les trois applications.

Cette réalisation m'a permis de mieux comprendre le fonctionnement des services Linux, la persistance des données Docker et l'importance de la supervision dans une infrastructure informatique.

### Limites et perspectives

- La supervision étant hébergée sur la même VM que le site, elle ne peut pas envoyer d'alerte si toute la VM devient indisponible.
- Les sauvegardes devraient être chiffrées et copiées vers un emplacement indépendant.
- Une restauration complète sur une nouvelle VM reste à tester.
- Une autorité de certification institutionnelle ou des certificats reconnus par les clients amélioreraient la confiance TLS.
- Les accès d'administration externes devraient être limités au strict nécessaire et retirés après l'évaluation s'ils ne sont plus utiles.
- Les nouvelles configurations TLS et systemd doivent être intégrées à la stratégie de sauvegarde, sans publier les clés privées.

## Références techniques

- [Documentation Ubuntu Server](https://documentation.ubuntu.com/server/)
- [Documentation Docker](https://docs.docker.com/)
- [Documentation Portainer](https://docs.portainer.io/)
- [Uptime Kuma](https://github.com/louislam/uptime-kuma)
- [Documentation Nginx](https://nginx.org/en/docs/)
- [Documentation systemd](https://www.freedesktop.org/software/systemd/man/)

---

Projet réalisé dans le cadre du cours INF1085 – Administration Linux, Collège Boréal.
