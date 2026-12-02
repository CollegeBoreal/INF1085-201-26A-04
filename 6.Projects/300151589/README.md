# Support TI du labo

**Projet INF1085 · Walid Dahmane · 300151589**

## Aperçu

Support TI du labo est une application web interne qui permet de signaler un problème informatique et de suivre sa résolution. Elle est hébergée sur la **VM 104 sous Kali Linux**, sur le serveur Proxmox `server236`.

[Ouvrir Support TI du labo depuis le réseau du laboratoire](http://10.7.236.213/support/)

![Interface Support TI depuis Windows avec le formulaire, les filtres et le ticket réseau ouvert](images/interface-support-ti.webp)

## Fonctionnalités

- Créer un ticket avec un titre, une catégorie, une priorité et une description.
- Afficher le nombre de tickets ouverts, en cours et résolus.
- Filtrer les tickets par catégorie ou par statut.
- Modifier le statut d’un ticket et enregistrer une note de résolution.
- Conserver les tickets, leurs statuts et leurs notes dans une base SQLite sur la VM.

## Architecture

| Composant | Rôle |
| --- | --- |
| Proxmox VE | Héberge la VM 104 sur `server236`. |
| Kali Linux | Exécute Nginx et l’application Node.js. |
| Nginx | Reçoit les requêtes HTTP sur le port 80 et transmet celles de `/support/` à Express. |
| Node.js et Express | Servent l’interface et traitent les requêtes de l’API. Le serveur écoute sur `127.0.0.1:3000`. |
| SQLite | Stocke les tickets dans `tickets.db`, créé au premier lancement. |
| HTML, CSS et JavaScript | Affichent le formulaire, les compteurs, les filtres et les tickets. |
| systemd | Gère le service `support-ti` sur la VM. |

## Installation sur la VM

### 1. Préparer les fichiers

Dans Kali, installe les dépendances et crée le dossier du projet.

```bash
sudo apt update
sudo apt install -y nginx nodejs npm curl
node -v
mkdir -p /home/walid-wolf/support-ti/public
```

Le projet utilise Node.js 22.13 ou plus récent pour le module intégré `node:sqlite`.

Depuis PowerShell sur Windows, ouvre le dossier qui contient les fichiers source du projet et transfère-les.

```powershell
scp .\server.js walid-wolf@10.7.236.213:/home/walid-wolf/support-ti/
scp .\index.html walid-wolf@10.7.236.213:/home/walid-wolf/support-ti/public/
```

Sur la VM, initialise le projet et installe Express.

```bash
cd /home/walid-wolf/support-ti
npm init -y
npm install express
```

### 2. Créer le service de l’application

Crée `/etc/systemd/system/support-ti.service` avec le contenu suivant.

```ini
[Unit]
Description=Support TI du labo
After=network.target

[Service]
User=walid-wolf
WorkingDirectory=/home/walid-wolf/support-ti
ExecStart=/usr/bin/node /home/walid-wolf/support-ti/server.js
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now support-ti
systemctl is-active support-ti
```

### 3. Configurer Nginx

Dans `/etc/nginx/sites-available/default`, ajoute les blocs suivants à l’intérieur du bloc `server` qui écoute sur le port 80.

```nginx
location = /support {
    return 301 /support/;
}

location /support/ {
    proxy_pass http://127.0.0.1:3000/;
}
```

```bash
sudo nginx -t && sudo systemctl reload nginx
curl -fsS http://localhost/support/api/tickets
```

L’API renvoie `[]` si aucun ticket n’a été créé. Après la création d’un ticket, elle renvoie la liste des tickets au format JSON.

## Vérifications

| Vérification | Résultat observé |
| --- | --- |
| Validation Nginx avec `sudo nginx -t` | La configuration est valide. |
| Requête locale sur `/support/api/tickets` | L’API répond avec une liste vide avant la création du premier ticket. |
| Ouverture depuis Windows | Le formulaire, les filtres et le ticket ouvert s’affichent à l’adresse du laboratoire. |
| Lecture de SQLite | La table `tickets` contient le ticket nº 1, de catégorie **Réseau**, au statut **Ouvert**. |

![Terminal Kali montrant le test Nginx, la réponse de l’API et le ticket numéro 1 dans SQLite](images/verification-nginx-sqlite.webp)

Pour reproduire la vérification de la base depuis la VM après avoir créé un ticket dans le navigateur, exécute les commandes suivantes.

```bash
cd /home/walid-wolf/support-ti
node -e 'const { DatabaseSync } = require("node:sqlite"); const db = new DatabaseSync("tickets.db", { readOnly: true }); console.table(db.prepare("SELECT id, title, category, status FROM tickets").all()); db.close();'
```

## Améliorations possibles

- Ajouter la date de création et un historique des changements de statut.
- Ajouter une connexion avec des rôles pour les étudiants et les techniciens.
- Ajouter une sauvegarde périodique du fichier SQLite.

## Bilan

- [x] Interface accessible depuis un poste Windows du laboratoire.
- [x] Configuration Nginx validée et API accessible via `/support/`.
- [x] Création d’un ticket vérifiée dans l’interface et dans SQLite.
- [ ] Vérifier le passage à **Résolu** et la conservation de la note après un redémarrage du service.
