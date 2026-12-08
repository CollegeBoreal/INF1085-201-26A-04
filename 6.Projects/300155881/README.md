# Projet final – IT Inventory : Snipe-IT et MariaDB

**Étudiante :** Fairouz Sadoun  
**Numéro étudiant :** 300155881  
**Cours :** INF1085 – Administration Linux  
**Groupe :** 4  
**Collège :** Collège Boréal  
**Date :** 8 décembre 2026

 1. Présentation du projet

Pour mon projet final, j'ai installé Snipe-IT sur ma machine virtuelle Ubuntu Server dans Proxmox. Snipe-IT est une application de gestion de parc informatique. Mon objectif était de créer un inventaire du matériel, d'attribuer les équipements aux utilisateurs et de conserver les informations dans une base de données MariaDB.

J'ai utilisé Docker Compose pour déployer les deux services, puis Nginx pour permettre un accès HTTPS à l'application. J'ai aussi vérifié les données directement dans MariaDB et réalisé une sauvegarde SQL.

 2. Préparation de ma machine virtuelle

| Élément | Configuration |
| --- | --- |
| Serveur Proxmox | server239 |
| Nom de la VM | ubuntu-300155881 |
| Système | Ubuntu Server 24.04 LTS |
| Adresse IP | 10.7.236.224/23 |
| Processeurs virtuels | 2 |
| Mémoire | 2 Gio |
| Disque virtuel | 20 Gio |
| Accès d'administration | SSH |

Je me suis connectée à ma VM depuis Windows avec SSH. J'ai vérifié son nom, son adresse IP, sa mémoire et son espace disque.

```bash
hostname
ip -br a
free -h
df -h /
lsblk
```

![Vérification de la machine virtuelle](images/01-verification-vm.png)

Extension du volume LVM

Au début, mon volume logique de 10 Gio disposait seulement de 4,7 Gio libres. Le compte ubuntu n'avait pas les droits sudo. Je suis donc passée à mon compte d'administration pour vérifier le groupe de volumes et augmenter la taille du volume racine de 7 Gio.

```bash
su - fairouzsadoun
sudo vgs
sudo lvextend -r -L +7G /dev/ubuntu-vg/ubuntu-lv
df -h /
sudo vgs
lsblk
```

Après cette opération, le volume logique est passé à 17 Gio, avec environ 12 Gio disponibles. J'avais ainsi suffisamment d'espace pour installer les conteneurs.

![Extension LVM](images/02-extension-lvm.png)

 3. Installation de Docker et Docker Compose

J'ai mis à jour la liste des paquets et installé Docker, Docker Compose et Git.

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-v2 git
sudo systemctl enable --now docker
sudo docker --version
sudo docker compose version
sudo systemctl is-active docker
```

J'ai obtenu Docker 29.1.3, Docker Compose 2.40.3 et l'état `active` pour le service Docker.

![Installation et vérification de Docker](images/03-installation-docker.png)

4. Déploiement de Snipe-IT et MariaDB

J'ai créé le dossier de mon projet et téléchargé les fichiers de configuration officiels de Snipe-IT.

```bash
mkdir -p ~/snipeit
cd ~/snipeit
curl -fsSL https://raw.githubusercontent.com/snipe/snipe-it/master/docker-compose.yml -o docker-compose.yml
curl -fsSL https://raw.githubusercontent.com/snipe/snipe-it/master/.env.docker -o .env
chmod 600 .env
```

J'ai configuré le fichier `.env` avec des mots de passe de base de données générés aléatoirement, une clé d'application et le fuseau horaire `America/Toronto`. Au départ, l'adresse de l'application était `http://localhost:8000`.

J'ai limité la publication du port de Snipe-IT à l'interface locale de la VM, avec le mappage `127.0.0.1:8000:80`. MariaDB communique avec l'application par le réseau Docker, sans publication de son port sur le réseau du collège.

J'ai ensuite lancé les services.

```bash
sudo docker compose up -d
sudo docker compose ps
```

![Déploiement des conteneurs](images/04-deploiement-snipeit.png)

| Service | Image utilisée | Résultat |
| --- | --- | --- |
| Snipe-IT | snipe/snipe-it:latest | Up |
| MariaDB | mariadb:13.0.2 | Up (healthy) |

Docker Compose a créé le réseau `snipeit_default` et les volumes persistants `snipeit_storage` et `snipeit_db_data`.

![Vérification des deux conteneurs](images/05-verification-conteneurs.png)

5. Première connexion à Snipe-IT

Pour accéder à l'application depuis Windows sans exposer directement le port 8000, j'ai ouvert un tunnel SSH dans un autre onglet PowerShell.

```powershell
ssh -N -L 8000:127.0.0.1:8000 -i "$env:USERPROFILE\.ssh\inf1085_300155881" ubuntu@10.7.236.224
```

J'ai ouvert `http://localhost:8000/setup` dans mon navigateur. J'ai également vérifié que le fichier de configuration `.env` n'était pas accessible depuis le serveur web.

```bash
curl -sS -o /dev/null -w 'HTTP %{http_code}\n' http://localhost:8000/.env
```

Le serveur m'a retourné le code HTTP 403 (accès interdit).

![Protection du fichier env](images/06-protection-env.png)

J'ai suivi l'assistant d'installation. À l'étape de migration de la base de données, le message « INFO Rien à migrer » indiquait qu'aucune migration supplémentaire n'était nécessaire. La version affichée était Snipe-IT 8.8.6.

![Migration de la base de données](images/07-migration-base-donnees.png)

J'ai créé mon compte administrateur et nommé l'application **Inventaire informatique - Collège Boréal**.

![Premier tableau de bord](images/08-tableau-de-bord-initial.png)

6. Création des utilisateurs et du matériel

J'ai créé deux utilisateurs de démonstration : Alex Martin et Sarah Bernard. Avec mon compte administrateur, l'application contient trois personnes. Je n'ai pas renseigné leurs intitulés de poste.

J'ai créé la catégorie **Ordinateurs portables**, de type Actif, puis les deux modèles Lenovo ThinkPad T 14 et Dell Latitude 5420.

J'ai ensuite créé et attribué les équipements suivants :

| Étiquette | Modèle | Numéro de série de démonstration | Utilisateur |
| --- | --- | --- | --- |
| IT-00001 | Lenovo ThinkPad T 14 | DEMO-LEN-001 | Alex Martin |
| IT-00002 | DELL Latitude 5420 | DEMO-DELL-002 | Sarah Bernard |

Les deux équipements sont en statut « Prêt à déployer » et sont effectivement déployés auprès des utilisateurs.

![Détails du Lenovo attribué à Alex Martin](images/09-attribution-lenovo.png)

![Liste des deux actifs](images/10-liste-actifs.png)

 7. Vérification de la base de données MariaDB

J'ai vérifié que les données saisies dans Snipe-IT étaient bien enregistrées dans MariaDB.

```bash
cd ~/snipeit
sudo docker compose exec db sh -c 'mariadb -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE" -e "SELECT asset_tag, serial FROM assets; SELECT id, first_name, last_name FROM users;"'
```

J'ai retrouvé les deux équipements et les trois personnes dans les tables `assets` et `users`.

![Résultats des requêtes SQL](images/11-verification-sql.png)

J'ai ensuite effectué une jointure SQL pour vérifier les attributions.

```bash
sudo docker compose exec db sh -c 'mariadb -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE" -e "SELECT a.asset_tag, u.first_name, u.last_name FROM assets a JOIN users u ON a.assigned_to = u.id;"'
```

| asset_tag | first_name | last_name |
| --- | --- | --- |
| IT-00001 | Alex | Martin |
| IT-00002 | Sarah | Bernard |

![Vérification des attributions avec une jointure SQL](images/12-attributions-sql.jpeg)

 8. Sauvegarde de la base de données

J'ai créé un dossier privé pour ma sauvegarde, puis exporté MariaDB avec `mariadb-dump`.

```bash
mkdir -p ~/snipeit-backups
chmod 700 ~/snipeit-backups
umask 077
sudo docker compose exec -T db sh -c 'mariadb-dump --single-transaction -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE"' > ~/snipeit-backups/snipeit.sql
ls -lh ~/snipeit-backups/
sha256sum ~/snipeit-backups/snipeit.sql
```

J'ai obtenu un fichier SQL de 138 Kio avec des permissions restrictives et calculé son empreinte SHA-256. Je n'ai pas encore testé une restauration complète de cette sauvegarde.

![Sauvegarde de MariaDB](images/13-sauvegarde-sql.jpeg)

9. Mise en place de HTTPS avec Nginx

Installation de Nginx

J'ai installé Nginx pour servir de reverse proxy entre le navigateur et le conteneur Snipe-IT.

```bash
sudo apt update
sudo apt install -y nginx
sudo systemctl enable --now nginx
sudo systemctl is-active nginx
nginx -v
```

J'ai vérifié que le service était actif et que la version installée était Nginx 1.24.0.

![Installation de Nginx](images/14-installation-nginx.jpeg)

 Création du certificat TLS

J'ai généré un certificat autosigné valable pendant 365 jours pour l'adresse IP de ma VM.

```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/snipeit.key \
  -out /etc/ssl/certs/snipeit.crt \
  -subj "/C=CA/O=College Boreal/CN=10.7.236.224" \
  -addext "subjectAltName=IP:10.7.236.224"

sudo chmod 600 /etc/ssl/private/snipeit.key
sudo openssl x509 -in /etc/ssl/certs/snipeit.crt -noout -subject -dates
```

Le certificat est valable du 8 décembre 2026 au 8 décembre 2027.

![Création du certificat TLS](images/15-certificat-tls.png)

Configuration du reverse proxy

J'ai créé le fichier `/etc/nginx/sites-available/snipeit` avec la configuration suivante :

```nginx
server {
    listen 10.7.236.224:80;
    server_name 10.7.236.224;
    return 301 https://10.7.236.224$request_uri;
}

server {
    listen 10.7.236.224:443 ssl;
    server_name 10.7.236.224;

    ssl_certificate /etc/ssl/certs/snipeit.crt;
    ssl_certificate_key /etc/ssl/private/snipeit.key;
    ssl_protocols TLSv1.2 TLSv1.3;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header X-Forwarded-Proto https;
    }
}
```

J'ai activé la configuration et vérifié sa syntaxe.

```bash
sudo ln -s /etc/nginx/sites-available/snipeit /etc/nginx/sites-enabled/snipeit
sudo nginx -t
```

![Configuration et validation Nginx](images/16-configuration-nginx.jpeg)

J'ai modifié l'adresse de Snipe-IT dans le fichier `.env` et activé les paramètres liés à HTTPS.

```bash
cd ~/snipeit
cp -p .env .env.avant-https
sed -i 's|^APP_URL=.*|APP_URL=https://10.7.236.224|' .env
sed -i 's|^SECURE_COOKIES=.*|SECURE_COOKIES=true|' .env
sed -i 's|^APP_FORCE_TLS=.*|APP_FORCE_TLS=true|' .env

sudo docker compose up -d --force-recreate --no-deps app
sudo nginx -t
sudo systemctl reload nginx
sudo docker compose ps
```

![Activation de HTTPS](images/17-activation-https.jpeg)

Architecture finale

```text
Navigateur
    |
    | HTTP 80 : redirection vers HTTPS
    | HTTPS 443 : TLS
    v
Nginx sur Ubuntu (10.7.236.224)
    |
    | HTTP 127.0.0.1:8000
    v
Conteneur Snipe-IT
    |
    | Réseau Docker privé, port 3306
    v
Conteneur MariaDB + volume persistant
```

 10. Vérification de l'accès HTTPS

J'ai ouvert l'adresse `https://10.7.236.224` dans Chrome depuis mon poste. Le navigateur a affiché un avertissement car mon certificat est autosigné et n'est pas approuvé par une autorité de certification reconnue.

J'ai comparé l'empreinte SHA-256 du certificat affiché dans Chrome avec celle obtenue sur mon serveur avant de poursuivre le test.

![Détails du certificat dans le navigateur](images/18-certificat-navigateur.jpeg)

J'ai réussi à me connecter à Snipe-IT en HTTPS. J'ai constaté que mes deux équipements, les trois personnes et les attributions étaient toujours présents après la recréation du conteneur de l'application.

![Tableau de bord final accessible en HTTPS](images/19-tableau-de-bord-https.png)

 11. Tests finaux

J'ai vérifié les codes de réponse HTTP, l'état des conteneurs et l'activation des services.

| Test | Résultat observé |
| --- | --- |
| Redirection HTTP vers HTTPS | 301 |
| Accès à la page HTTPS | 200 |
| Accès au fichier .env | 403 |
| Conteneur Snipe-IT | Up |
| Conteneur MariaDB | Up (healthy) |
| Port 8000 de Snipe-IT | Limité à 127.0.0.1 |
| Port 3306 de MariaDB | Non publié sur l'hôte |
| Services Docker et Nginx | enabled |
| Connexion au tableau de bord | Réussie |

![Résultats des tests finaux](images/20-tests-finaux.jpeg)

12. Sécurité et limites

J'ai protégé mes fichiers de configuration, limité l'accès direct au conteneur et configuré HTTPS. Je ne publie pas mon fichier `.env`, la clé privée TLS, les cookies de session ni ma sauvegarde SQL sur GitHub.

Le certificat autosigné permet le chiffrement, mais Chrome ne lui accorde pas automatiquement sa confiance. Pour une utilisation en production, je choisirais un certificat approuvé. J'ai aussi constaté que le pare-feu UFW était inactif. Une configuration du pare-feu, une restauration de test de la sauvegarde et une vérification après un redémarrage complet de la VM restent des améliorations possibles. Je n'ai pas vérifié l'accès depuis le poste du professeur.

 13. Conclusion

Ce projet m'a permis de mettre en pratique plusieurs notions du cours Administration Linux : la gestion du stockage LVM, l'accès SSH, les services système, Docker Compose, MariaDB, la sauvegarde et la configuration d'un reverse proxy HTTPS.

J'ai réussi à installer Snipe-IT sur ma VM, à créer deux équipements, à les attribuer aux utilisateurs et à vérifier les données avec des requêtes SQL. Mon application fonctionne et les tests finaux ont donné les résultats attendus.
