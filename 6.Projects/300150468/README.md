# Gestionnaire d'Inventaire & Incidents IT (Kali Linux / SQLite / Python / Flask)

## Informations de l'étudiant et du projet

* **Nom et prénom :** Mohand Said Saheb
* **Identifiant (ID) :** 300150468
* **Formation :** DEC en Techniques des systèmes informatiques (Collège Boréal, Toronto) & Baccalauréat en génie électrique et électrotechnique
* **Environnement d'exécution :** Machine virtuelle Kali Linux (`b300150468@10.7.236.154`) accessible via SSH (depuis Windows PowerShell) et bureau / navigateur local (noVNC / Firefox)
* **Répertoire du projet :** `~/projet_it`
* **Date de réalisation :** 1er décembre 2026

## Description du projet

Ce projet consiste à concevoir, déployer et valider un **gestionnaire d'inventaire et de suivi des incidents IT** reposant sur une **base de données relationnelle SQLite (`inventaire_it.db`)** composée de **4 tables liées par clés étrangères** :

1. **`sites`** : localisation géographique des infrastructures (`id_site`, `nom_site`, `ville`).
2. **`equipements`** : parc matériel rattaché à un site (`id_equipement`, `nom_equipement`, `type_equipement`, `statut`, `id_site`).
3. **`techniciens`** : intervenants du support IT (`id_technicien`, `nom_complet`, `role`).
4. **`incidents`** : tickets d'incidents liés à un équipement et assignés à un technicien (`id_incident`, `titre`, `priorite`, `etat`, `id_equipement`, `id_technicien`).

L'architecture repose sur trois niveaux d'interaction complémentaires :

* **Administration SQL directe (`sqlite3`)** : création du schéma relationnel via `init_db.sql`, contrôle de l'intégrité référentielle (`FOREIGN KEY`) et requêtes multi-tables (`JOIN`).
* **Application en ligne de commande (CLI) en Python (`app.py`)** : interface interactive en terminal permettant la consultation jointe des 4 tables, la création de tickets, la mise à jour d'état et le calcul de statistiques agrégées (`COUNT`, `GROUP BY`).
* **Interface graphique Web en Python / Flask (`web_app.py`)** : tableau de bord web exécuté sur le port `5000` (accessible via tunnel SSH `-L 5000:127.0.0.1:5000` depuis Windows et en local sur Firefox dans Kali Linux), affichant les compteurs temps réel, le formulaire d'ajout et l'action de résolution d'incidents.

## Architecture de la base de données relationnelle

```text
+----------------+       +--------------------+       +-------------------+       +-------------------+
|     sites      |       |    equipements     |       |     incidents     |       |    techniciens    |
+----------------+       +--------------------+       +-------------------+       +-------------------+
| PK id_site     |<------| FK id_site         |       | PK id_incident    |       | PK id_technicien  |
|    nom_site    |       | PK id_equipement   |<------| FK id_equipement  |       |    nom_complet    |
|    ville       |       |    nom_equipement  |       | FK id_technicien  |------>|    role           |
+----------------+       |    type_equipement |       |    titre          |       +-------------------+
                         |    statut          |       |    priorite       |
                         +--------------------+       |    etat           |
                                                      +-------------------+
```

## Étapes de réalisation et captures d'écran

### Étape 1 — Installation des paquets (`sqlite3` et `python3-pip`)

Mise à jour des dépôts APT et installation de `sqlite3` (version `3.54.1-2`) ainsi que de `python3-pip` sur la machine virtuelle Kali Linux (`b300150468@kali`) afin de préparer l'environnement de base de données et de développement Python.


![Installation de sqlite3 et python3-pip sur Kali Linux](./images/1.png)

### Étape 2 — Création du répertoire de travail et vérification de SQLite

Création du répertoire dédié `~/projet_it`, positionnement dans le dossier et vérification de la disponibilité et de la version du moteur SQLite intégré à Python (`OK - SQLite: 3.54.1`).

![Création du dossier projet_it et vérification SQLite 3.54.1](./images/2.png)

### Étape 3 — Rédaction du script d'initialisation SQL (`init_db.sql`)

Création du fichier `init_db.sql` définissant les tables relationnelles (`sites`, `equipements`, `techniciens`, `incidents`) avec clés primaires (`INTEGER PRIMARY KEY AUTOINCREMENT`), contraintes `NOT NULL` et clés étrangères (`FOREIGN KEY ... REFERENCES ...`), suivie de l'insertion des données initiales.


![Script SQL init_db.sql : création des tables, clés étrangères et insertions](./images/3.png)

### Étape 4 — Initialisation de la base `inventaire_it.db` et vérification par jointure

Exécution du script `init_db.sql` pour générer `~/projet_it/inventaire_it.db`, vérification de la liste des 4 tables via `.tables` (`equipements`, `incidents`, `sites`, `techniciens`) et exécution d'une requête `SELECT` avec triple jointure (`JOIN`) en affichage tabulaire (`-header -column`).


![Initialisation de inventaire_it.db, liste des 4 tables et requête JOIN](./images/4.png)

### Étape 5 — Développement et lancement de l'application CLI Python (`app.py`)

Implémentation du script interactif `~/projet_it/app.py` regroupant la consultation jointe des 4 tables, l'ajout d'incidents, la mise à jour d'état, les statistiques (`COUNT(*)` / `GROUP BY`) et le menu principal en boucle (`0` à `4`).

![Code et lancement du menu interactif CLI app.py](./images/5.png)

### Étape 6 — Vérification des fichiers présents dans `~/projet_it`

Contrôle de l'arborescence et de la taille des fichiers du projet avec `ls -lh ~/projet_it` confirmant la présence de `app.py` (`3,5K`), `init_db.sql` (`2,0K`) et de la base SQLite persistante `inventaire_it.db` (`24K`).


![Liste des fichiers app.py, init_db.sql et inventaire_it.db dans ~/projet_it](./images/6.png)

### Étape 7 — Lancement du serveur Web Flask (`web_app.py`) et gestion du port 5000

Démarrage de `python3 ~/projet_it/web_app.py` indiquant que le port `5000` est déjà en écoute (`Address already in use` / `Port 5000 is in use by another program`), confirmant qu'une instance du serveur web Flask est déjà active sur la VM Kali.


![Message Port 5000 is in use by another program lors du lancement de web_app.py](./images/10.png)

### Étape 8 — Visualisation de l'interface graphique Web (5 incidents enregistrés)

Ouverture de l'interface Web **« Gestionnaire d'Inventaire & Incidents IT (4 Tables SQLite) »** présentant les cartes statistiques (`Total incidents : 5`, `Ouverts : 4`, `Résolus : 1`, `Équipements : 4`), le formulaire dynamique d'ajout et la liste complète des 5 incidents issus de la jointure des 4 tables (incluant le ticket n° 5 *« Espace disque faible sur partition système »* sur `SRV-DC01`).


![Interface Web Flask affichant les 5 incidents et les statistiques](./images/11.png)

### Étape 9 — Accès au navigateur Firefox à l'intérieur de la machine virtuelle Kali

Ouverture de Mozilla Firefox directement sur le bureau graphique de la machine virtuelle Kali Linux (via noVNC) et préparation de l'URL locale dans la barre d'adresse.


![Navigateur Firefox sur la VM Kali avec URL collée dans la barre d'adresse](./images/12.png)

### Étape 10 — Validation finale de l'interface Web directement dans Kali (`http://127.0.0.1:5000`)

Affichage effectif de la page **« Gestionnaire d'Inventaire & Incidents IT (4 Tables SQLite) »** dans le navigateur Firefox de la VM Kali sur `http://127.0.0.1:5000`, validant de bout en bout le fonctionnement de la base de données relationnelle et de l'application web en local.


![Interface Web Flask affichée dans le navigateur de la VM Kali sur http://127.0.0.1:5000](./images/13.jpg)

## Commandes de vérification pour l'enseignant

Si l'enseignant souhaite inspecter directement les fichiers, la structure de la base de données, les contraintes relationnelles et le fonctionnement des applications sur la machine virtuelle Kali, il peut exécuter les commandes suivantes :

### 1. Vérifier les fichiers du projet et les permissions

```bash
ls -lh ~/projet_it
```

### 2. Inspecter la base de données SQLite (`inventaire_it.db`), les 4 tables et les clés étrangères

```bash
sqlite3 ~/projet_it/inventaire_it.db ".tables"
sqlite3 ~/projet_it/inventaire_it.db ".schema"
sqlite3 ~/projet_it/inventaire_it.db "PRAGMA foreign_keys = ON; PRAGMA foreign_key_check;"
```

### 3. Consulter le contenu brut de chacune des 4 tables

```bash
sqlite3 -header -column ~/projet_it/inventaire_it.db "SELECT * FROM sites;"
sqlite3 -header -column ~/projet_it/inventaire_it.db "SELECT * FROM equipements;"
sqlite3 -header -column ~/projet_it/inventaire_it.db "SELECT * FROM techniciens;"
sqlite3 -header -column ~/projet_it/inventaire_it.db "SELECT * FROM incidents;"
```

### 4. Vérifier la jointure complète des 4 tables et les statistiques (`GROUP BY`)

```bash
sqlite3 -header -column ~/projet_it/inventaire_it.db "
SELECT i.id_incident, i.titre, i.priorite, i.etat,
       e.nom_equipement, s.nom_site, t.nom_complet AS technicien
FROM incidents i
JOIN equipements e ON i.id_equipement = e.id_equipement
JOIN sites s ON e.id_site = s.id_site
JOIN techniciens t ON i.id_technicien = t.id_technicien
ORDER BY i.id_incident;
"

sqlite3 -header -column ~/projet_it/inventaire_it.db "
SELECT etat, priorite, COUNT(*) AS total
FROM incidents
GROUP BY etat, priorite
ORDER BY etat, priorite;
"
```

### 5. Tester l'application CLI (`app.py`) et l'application Web (`web_app.py`)

```bash
# Application interactive en ligne de commande (saisir 0 pour quitter)
python3 ~/projet_it/app.py

# Application Web Flask (accessible sur http://127.0.0.1:5000 ou via tunnel SSH -L 5000:127.0.0.1:5000)
python3 ~/projet_it/web_app.py
```
