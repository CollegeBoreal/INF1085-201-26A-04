# 🎫 Rapport de déploiement — Application web maxi - guinéen

# 🧑‍🎓 Étudiante : Rougaiyatou Diallo — Matricule : 300156627

# 📺 Programme : Techniques des systèmes informatiques (Collège Boréal)


VM cible : rougaiyatoudiallo@10.7.236.227 (~/maxi_deploy)

URL de l'application : http://10.7.236.227:61730/

API & Base SQLite : port 8080 (api_server.py) et /home/rougaiyatoudiallo/maxi_deploy/maxi_guineen.db

# 🚀. Synthèse du déploiement et accès

L'application web maxi - guinéen (compilée avec Flutter Web) et son API Python (api_server.py) sont déployées sur la machine virtuelle Debian (10.7.236.227).

URL d'accès de l'application : [http://10.7.236.227:61730/](http://10.7.236.227:61730/)

# 🚀 Aperçu du projet

L'objectif de ce projet est de proposer une interface web accessible et réactive permettant de consulter et gérer les contenus de maxi - guinéen (navigation entre les sections, consultation des produits et articles, et publication de nouveaux éléments) tout en s'appuyant sur un service backend dédié hébergé sur la VM du laboratoire.

# ✨ Architecture et fonctionnalités
L'application Flutter Web est compilée sur Windows (C:\Users\Admin\maxi_guineen), transférée sur la VM Debian (10.7.236.227) et servie en continu avec persistance dans SQLite :

Frontend (61730) : diffusion de build/web via python3 -m http.server 61730 --directory web --bind 0.0.0.0 (sections Accueil, Produits, Articles, Publier).

Backend (8080) : API REST Python (api_server.py) exposant /api/health, /api/services, /api/products, /api/articles et /api/payments.

Base SQLite (maxi_guineen.db) : tables services, products, articles et payments (seq, id, reference, item_id, item_name, amount, currency, method, customer_name, customer_phone, status, created_at).

Continuité de service : lancement avec nohup et détachement avec disown -a, journaux dans web.log et api.log.

### Structure de la base de données (maxi_guineen.db)

``` Requette
Emplacement exact : /home/rougaiyatoudiallo/maxi_deploy/maxi_guineen.db

Table services : seq, id, title, category, details, badge

Table products : seq, id, name, category, price, origin, description, inStock

Table articles : seq, id, title, author, date, readTime, tag, summary, content

Table payments : seq, id, reference, item_id, item_name, amount, currency, method, customer_name, customer_phone, status, created_at

```

# ✨ 3. Étapes détaillées de mise en œuvre

# ✨ 3.1 Préparation du répertoire distant et transfert des fichiers

Depuis PowerShell (PS C:\Users\Admin\maxi_guineen>), compilation web et transfert des artefacts vers la VM :

```PowerShell
ssh rougaiyatoudiallo@10.7.236.227 "mkdir -p ~/maxi_deploy/web"
flutter build web
scp -r build\web\* rougaiyatoudiallo@10.7.236.227:~/maxi_deploy/web/
Insérer ici la capture d'écran de PowerShell montrant la copie des fichiers build\web\* vers ~/maxi_deploy/web/.
Légende : Transfert des fichiers compilés Flutter Web vers la VM Debian (10.7.236.227)
```

# ✨ Le déploiement sépare la compilation et l'exécution :



# ✨ 3. Étapes détaillées de mise en œuvre

# ✨ 3.1 Préparation du répertoire distant et transfert des fichiers

Depuis PowerShell (PS C:\Users\Admin>), création de l'arborescence sur la VM et transfert des artefacts :

```PowerShell
ssh rougaiyatoudiallo@10.7.236.227 "mkdir -p ~/maxi_deploy/web"
scp -r C:\Users\Admin\maxi_guineen\build\web\* rougaiyatoudiallo@10.7.236.227:~/maxi_deploy/web/
scp C:\Users\Admin\maxi_guineen\bin\server.dart rougaiyatoudiallo@10.7.236.227:~/maxi_deploy/server.dart
```

Insérer ici la capture d'écran de PowerShell montrant la copie des fichiers build\web\* vers ~/maxi_deploy/web/.
Légende : Transfert des fichiers compilés Flutter Web vers la VM Debian (10.7.236.227).

<img width="942" height="1061" alt="2" src="https://github.com/user-attachments/assets/72e3d916-840d-4024-88b2-9bbecb4bbcd4" />


# ✨ Adresse et port dans le navigateur : 

l'utilisation de l'URL complète [http://10.7.236.227:61730/](http://10.7.236.227:61730/) dans la barre d'adresse est requise (l'accès sans le port :61730 entraîne ERR_CONNECTION_REFUSED).

# ✨ 3.3 Détachement (disown -a), contrôle des processus et vérification SQLite

Afin que les serveurs ne soient pas arrêtés à la fermeture du terminal (pts/0), la commande disown -a a été exécutée, suivie du contrôle des processus, de l'API et de la base SQLite :

```bash
disown -a
ps aux | grep -E "61730|api_server.py"
cat web.log
python3 -c "import sqlite3; conn = sqlite3.connect('/home/rougaiyatoudiallo/maxi_deploy/maxi_guineen.db'); print('Tables:', conn.execute(\"SELECT name FROM sqlite_master WHERE type='table'\").fetchall()); print('Payments:', conn.execute('SELECT reference, item_name, amount, method, customer_name, status, created_at FROM payments').fetchall())"
```

# ✨ Stabilité de la connexion SSH (port 22) : 

en cas de fermeture de session (Connection closed by 10.7.236.227 port 22), l'accès console a permis de confirmer l'adresse IP (hostname -I -> 10.7.236.227) et de redémarrer le service SSH (sudo systemctl restart ssh).

Permissions et lancement en arrière-plan : attribution des droits d'accès (chmod -R a+rX web) et lancement des processus en tâche de fond avec redirection des sorties vers web.log et api.log :

```bash
cd ~/maxi_deploy
chmod -R a+rX web
nohup python3 -m http.server 61730 --directory web --bind 0.0.0.0 > web.log 2>&1 < /dev/null &
nohup python3 api_server.py > api.log 2>&1 < /dev/null &
```

Insérer ici la capture du terminal Debian montrant sudo systemctl restart ssh et hostname -I (10.7.236.227).
Légende : Vérification de l'adresse IP de la VM et redémarrage du démon SSH.

<img width="937" height="976" alt="3" src="https://github.com/user-attachments/assets/546ea2d7-7f4b-4d48-9f9f-19d3fea5cb47" />


# ✨ 3.3 Détachement (disown -a) et contrôle des processus et journaux
Afin que le serveur web ne soit pas arrêté à la fermeture du terminal (pts/0), la commande disown -a a été exécutée, suivie d'un contrôle des processus actifs et du journal HTTP :

```bash
disown -a
ps aux | grep -E "61730|api_server.py"
cat web.log
```
Résultats observés :

Processus api_server.py actif (PID 8105).

Processus python3 -m http.server 61730 --directory web --bind 0.0.0.0 actif (PID 8573) et détaché.

Journal web.log enregistrant les requêtes GET /, /flutter_bootstrap.js, /main.dart.js et /assets/... avec les codes HTTP 200 et 304.

Insérer ici la capture du terminal montrant disown -a, ps aux | grep -E "61730|api_server.py" et cat web.log.

<img width="941" height="247" alt="4" src="https://github.com/user-attachments/assets/95422cb7-cce2-495f-bfbf-1ee7a482e37e" />

Résultats observés :

```bash

Processus api_server.py actif en arrière-plan sur le port 8080 et relié à /home/rougaiyatoudiallo/maxi_deploy/maxi_guineen.db.

Processus python3 -m http.server 61730 --directory web --bind 0.0.0.0 actif en arrière-plan et détaché
```

Base SQLite /home/rougaiyatoudiallo/maxi_deploy/maxi_guineen.db créée et alimentée avec les tables services, products, articles et payments (incluant les transactions enregistrées via POST /api/payments avec référence PAY-... et statut PAYE).

Insérer ici la capture du terminal montrant disown -a, ps aux | grep -E "61730|api_server.py", cat web.log et la vérification de maxi_guineen.db.

Légende : Confirmation de l'exécution en arrière-plan des services web (port 61730) et API (port 8080), ainsi que de la persistance dans SQLite (maxi_guineen.db).
# ✨ 3. Aperçu dans le navigateur
# ✨ PRODUITS:

<img width="1917" height="1035" alt="5" src="https://github.com/user-attachments/assets/657c7fa6-f137-4994-bcf5-0fdf17de99dc" />

# ✨ ARTICLES:

<img width="1916" height="1036" alt="6" src="https://github.com/user-attachments/assets/bdb0617b-26e6-4252-9e04-37305b19a4b6" />


# ✨ PUBLIER:

<img width="1917" height="1037" alt="7" src="https://github.com/user-attachments/assets/9e92c11e-b483-4dc1-841b-cef2787226d6" />

# ✨ 4. Points de contrôle pour la correction
Garder la VM 10.7.236.227 allumée et accessible sur le réseau.

Vérifier que les ports 61730 et 8080 sont actifs via ps aux | grep -E "61730|api_server.py".

Contrôler la base SQLite /home/rougaiyatoudiallo/maxi_deploy/maxi_guineen.db ainsi que web.log et api.log.
