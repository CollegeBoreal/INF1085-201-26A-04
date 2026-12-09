# Projet Linux – Mon propre serveur Git avec Gitea et PostgreSQL

**Cours :** INF1085-201 – Administration Linux
**Étudiante :** Ariane Maeva Diffo Tsafack – 300145955
**Machine virtuelle :** VM 107 – b300145955-vm (Ubuntu Server 26.04.1 LTS), sur server237 (Proxmox VE)
**Adresse de la VM :** 10.7.236.204
**Adresse de Gitea :** http://10.7.236.204:3000

---

## 1. Présentation du projet

Pour ce projet, j'ai installé **Gitea** dans ma machine virtuelle. Gitea est un logiciel libre qui permet d'héberger soi-même des dépôts Git, un peu comme un **GitHub personnel**. On peut y créer des comptes, des dépôts, des fichiers, des tickets, etc.

Comme le projet devait avoir une **base de données**, j'ai relié Gitea à une base **PostgreSQL**. Toutes les informations du site (utilisateurs, dépôts, tickets…) sont enregistrées dans cette base, et je montre dans ce rapport que je peux les retrouver avec des requêtes SQL.

J'ai installé les deux logiciels avec **Docker** et **Docker Compose**, ce qui permet de lancer l'application et sa base de données dans deux conteneurs séparés, avec un seul fichier de configuration.

```
Mon portable (navigateur)
        │  http://10.7.236.204:3000
        ▼
VM 107 – Ubuntu Server (10.7.236.204)
 └── Docker
      ├── conteneur « gitea »     → le site web (port 3000) et Git par SSH (port 2222)
      │         │
      │         ▼ réseau interne Docker
      └── conteneur « gitea-db »  → la base de données PostgreSQL 16 (port 5432)
```

---

## 2. Préparation de la machine virtuelle

### 2.1 Adresse IP de la VM

J'ai d'abord vérifié l'adresse de ma VM avec `ip a`. Sa carte réseau `ens18` a l'adresse **10.7.236.204/23**, sur le même réseau que le serveur Proxmox.

![Adresse IP de la VM](images/01-ip-vm.png)

### 2.2 Connexion en SSH

Je me suis ensuite connectée à ma VM depuis mon portable (avec le VPN de l'école), pour pouvoir copier-coller les commandes :

```bash
ssh b300145955@10.7.236.204
```

![Connexion SSH à la VM](images/02-connexion-ssh.png)

### 2.3 Installation de Docker

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-v2
```

- `docker.io` installe le moteur Docker, qui fait tourner les conteneurs.
- `docker-compose-v2` installe Docker Compose, qui permet de lancer plusieurs conteneurs ensemble à partir d'un fichier.

![Installation de Docker](images/03-installation-docker.png)

![Fin de l'installation](images/04-installation-docker-fin.png)

J'ai vérifié les versions installées : **Docker 29.1.3** et **Docker Compose 2.40.3**.

```bash
sudo docker --version
sudo docker compose version
```

![Versions de Docker](images/05-versions-docker.png)

---

## 3. Le fichier docker-compose.yml

J'ai créé un dossier pour le projet, puis le fichier `docker-compose.yml`, qui décrit les deux services :

```bash
mkdir ~/gitea && cd ~/gitea
```

```yaml
services:
  gitea:
    image: gitea/gitea:latest
    container_name: gitea
    restart: always
    environment:
      - USER_UID=1000
      - USER_GID=1000
      - GITEA__database__DB_TYPE=postgres
      - GITEA__database__HOST=db:5432
      - GITEA__database__NAME=gitea
      - GITEA__database__USER=gitea
      - GITEA__database__PASSWD=gitea123
    volumes:
      - ./gitea-data:/data
    ports:
      - "3000:3000"
      - "2222:22"
    depends_on:
      - db

  db:
    image: postgres:16
    container_name: gitea-db
    restart: always
    environment:
      - POSTGRES_USER=gitea
      - POSTGRES_PASSWORD=gitea123
      - POSTGRES_DB=gitea
    volumes:
      - ./postgres-data:/var/lib/postgresql/data
```

Explication des éléments importants :

| Élément | Rôle |
|---|---|
| `image` | L'image Docker à utiliser : Gitea (dernière version) et PostgreSQL 16 |
| `environment` du service **db** | Crée la base `gitea`, avec l'utilisateur `gitea` et son mot de passe |
| `environment` du service **gitea** | Indique à Gitea d'utiliser PostgreSQL, sur l'hôte `db` (le nom du service de la base) et le port 5432 |
| `ports` | Rend Gitea accessible depuis l'extérieur de la VM : le port 3000 pour le site web, et le port 2222 de la VM pour le SSH de Git (le port 22 est déjà utilisé par le SSH de la VM) |
| `volumes` | Enregistre les données sur le disque de la VM (`gitea-data` et `postgres-data`), pour qu'elles ne soient pas perdues si un conteneur est supprimé |
| `depends_on` | Démarre la base de données avant Gitea |
| `restart: always` | Redémarre automatiquement les conteneurs, par exemple après un redémarrage de la VM |

Le mot de passe `gitea123` est un mot de passe de laboratoire. Pour un vrai serveur, il faudrait un mot de passe fort, gardé dans un fichier `.env` séparé.

![Contenu du fichier docker-compose.yml](images/06-docker-compose-yml.png)

---

## 4. Lancement des conteneurs

```bash
sudo docker compose up -d
```

Docker a téléchargé les images de Gitea et de PostgreSQL, puis il a créé le réseau `gitea_default` et démarré les deux conteneurs. L'option `-d` les fait tourner en arrière-plan.

![Lancement avec docker compose up](images/07-docker-compose-up.png)

J'ai vérifié que les deux conteneurs étaient bien en marche :

```bash
sudo docker ps
```

Les conteneurs **gitea** et **gitea-db** ont le statut **Up**. Gitea écoute sur les ports 3000 et 2222, et PostgreSQL sur le port 5432, seulement à l'intérieur du réseau Docker.

![Conteneurs en marche](images/08-docker-ps.png)

---

## 5. Configuration de Gitea

Depuis le navigateur de mon portable, je suis allée sur **http://10.7.236.204:3000**. Au premier accès, Gitea affiche une page de configuration initiale.

**Paramètres de la base de données :** ils étaient déjà remplis grâce aux variables du fichier docker-compose (PostgreSQL, hôte `db:5432`, utilisateur et base `gitea`).

![Paramètres de la base de données](images/09-config-base-de-donnees.png)

**Configuration générale :** j'ai donné un titre au site (« Gitea de Ariane Maeva-300145955 ») et vérifié le port SSH (2222), le port HTTP (3000) et l'adresse du site (http://10.7.236.204:3000/).

![Configuration générale](images/10-config-generale.png)

**Compte administrateur :** dans les paramètres facultatifs, j'ai créé mon compte administrateur **Ariane**.

![Compte administrateur](images/11-compte-administrateur.png)

Après avoir cliqué sur « Installer Gitea », je suis arrivée sur la page d'accueil, connectée en tant qu'Ariane. Le petit bouclier bleu sur l'avatar indique un compte administrateur.

![Page d'accueil de Gitea](images/12-accueil-gitea.png)

---

## 6. Utilisation de Gitea

Pour avoir des données à retrouver dans la base, j'ai utilisé Gitea comme un vrai utilisateur.

### 6.1 Création d'un dépôt

J'ai créé le dépôt **Projet-linux**, avec la description « Projet INF1085 – Gitea et PostgreSQL ».

![Création du dépôt](images/13-nouveau-depot.png)

Comme je n'avais pas coché l'option qui crée un README, le dépôt était vide au départ. Gitea affiche alors les commandes pour envoyer des fichiers avec Git, ainsi que l'adresse de clonage du dépôt : `http://10.7.236.204:3000/Ariane/Projet-linux.git`.

![Dépôt vide](images/14-depot-vide.png)

### 6.2 Ajout d'un fichier

J'ai ajouté le fichier **notes.md** directement depuis le site, avec le bouton « Nouveau fichier ». Il a été enregistré par le commit `2696a304e3` (« Ajouter notes.md »).

![Fichier notes.md](images/15-fichier-notes.png)

### 6.3 Création d'un ticket

Dans l'onglet Tickets, j'ai créé le ticket **#1 « Installer Gitea avec PostgreSQL »**. Il est ouvert.

![Ticket #1](images/16-ticket.png)

### 6.4 Création d'un deuxième utilisateur

Dans « Administration du site », puis « Identité et accès » et « Comptes utilisateurs », j'ai créé un deuxième compte, **User1**. J'ai coché l'option qui l'oblige à changer son mot de passe à la première connexion.

![Création de User1](images/17-creation-utilisateur.png)

![User1 créé](images/18-utilisateur-cree.png)

---

## 7. Vérification des données dans PostgreSQL

C'est la partie qui montre que Gitea utilise bien la base de données.

### 7.1 Connexion à la base

```bash
sudo docker exec -it gitea-db psql -U gitea -d gitea
```

`docker exec -it gitea-db` ouvre une session dans le conteneur de la base, et `psql -U gitea -d gitea` lance le client PostgreSQL (version 16.16) avec l'utilisateur `gitea`, sur la base `gitea`. L'invite devient `gitea=#`.

![Connexion à PostgreSQL](images/19-psql.png)

### 7.2 Les bases de données

```sql
\l
```

La base **gitea** existe bien, et elle appartient à l'utilisateur **gitea**. Les bases `postgres`, `template0` et `template1` sont créées par défaut par PostgreSQL.

![Liste des bases](images/20-liste-bases.png)

### 7.3 Le nombre de tables

```sql
SELECT count(*) AS nombre_de_tables FROM information_schema.tables WHERE table_schema = 'public';
```

Gitea a créé **117 tables** dans la base pendant son installation : utilisateurs, dépôts, tickets, commentaires, etc.

![Nombre de tables](images/21-nombre-tables.png)

### 7.4 Les utilisateurs

```sql
SELECT id, name, email, is_admin, to_timestamp(created_unix) AS cree_le FROM "user";
```

| id | name | email | is_admin | cree_le |
|---|---|---|---|---|
| 1 | Ariane | 300145955@monboreal.ca | t (vrai) | 2026-12-02 12:33 |
| 2 | User1 | user1@gmail.com | f (faux) | 2026-12-02 12:47 |

On retrouve mes deux comptes. Ariane est administratrice, et User1 est un utilisateur normal. La date de création est enregistrée en secondes (format Unix), donc j'ai utilisé `to_timestamp` pour l'afficher en date lisible. Le nom de la table `user` est entre guillemets, car `user` est un mot réservé en SQL.

![Utilisateurs dans la base](images/22-sql-utilisateurs.png)

### 7.5 Les dépôts

```sql
SELECT id, owner_name, name, description, is_private FROM repository;
```

Le dépôt **Projet-linux** appartient à **Ariane**, avec sa description. Il est public (`is_private = f`).

![Dépôts dans la base](images/23-sql-depots.png)

### 7.6 Les tickets

```sql
SELECT id, repo_id, index, name, is_closed FROM issue;
```

Le ticket **« Installer Gitea avec PostgreSQL »** est lié au dépôt n°1 (`repo_id = 1`). Il porte le numéro #1 dans ce dépôt (`index = 1`), et il est ouvert (`is_closed = f`).

![Tickets dans la base](images/24-sql-tickets.png)

Tout ce que j'ai fait sur le site web se retrouve donc bien dans la base PostgreSQL.

### 7.7 Où sont stockées les données

```bash
ls -l ~/gitea
sudo du -sh ~/gitea/gitea-data ~/gitea/postgres-data
```

Le dossier du projet contient le fichier `docker-compose.yml` et les deux dossiers créés par les volumes : **gitea-data** (480 Ko : configuration et dépôts Git) et **postgres-data** (71 Mo : les fichiers de la base de données). Ces données sont sur le disque de ma VM, donc elles sont conservées même si les conteneurs sont arrêtés ou recréés.

![Volumes de données](images/25-volumes.png)

---

## 8. Problèmes rencontrés

| Problème | Solution |
|---|---|
| L'adresse de ma VM avait changé (j'avais noté 10.4.236.204) | J'ai vérifié avec `ip a` dans la console Proxmox : la bonne adresse est 10.7.236.204 |
| Je ne trouvais pas où créer le compte administrateur | Il se trouve dans « Paramètres facultatifs », puis « Paramètres de compte administrateur », plus haut sur la page d'installation |
| Le dépôt était vide après sa création | Je n'avais pas coché l'option README. J'ai ajouté le fichier `notes.md` depuis le site, ce qui a créé le premier commit |

---

## 9. Conclusion

Dans ce projet, j'ai installé un serveur Git complet dans ma machine virtuelle : **Gitea**, relié à une base de données **PostgreSQL**, les deux lancés avec **Docker Compose**. J'ai configuré le site, créé un compte administrateur, un deuxième utilisateur, un dépôt, un fichier et un ticket.

J'ai ensuite vérifié dans PostgreSQL, avec des requêtes SQL, que toutes ces informations étaient bien enregistrées dans la base de données : les 2 utilisateurs, le dépôt et le ticket. Les données sont gardées sur le disque de la VM grâce aux volumes Docker.

Ce projet m'a permis de comprendre comment une application web utilise une base de données, comment Docker Compose relie plusieurs services entre eux, et comment rendre un service accessible sur le réseau. Le résultat est un service fonctionnel, accessible à l'adresse http://10.7.236.204:3000.
