# Moodle - Projet d’administration Linux

**Ibrahim Hamdan Alhamed - 300157287 - Collège Boréal**  
**Date : 2 décembre 2026**

## Accès pour le professeur

- **Site Moodle : [http://10.7.236.228](http://10.7.236.228)**
- **Connexion : [http://10.7.236.228/login/index.php](http://10.7.236.228/login/index.php)**
Site Moodle : http://10.7.236.228

Administrateur
Utilisateur : admin
Mot de passe : Ben@!2022

Professeur
Utilisateur : prof
Mot de passe : Ben@!2000

Étudiant
Utilisateur : etudiant
Mot de passe : Boreal@!2026

- Cours : **Introduction à Linux**, nom abrégé **LINUX101**.
- Devoir : **Devoir 1 - Les commandes de base de Linux**.
  

Cette adresse est une IP privée. Le professeur doit être connecté à un réseau pouvant joindre la VM : réseau du collège ou VPN autorisé donnant accès à ce sous-réseau. Ce lien ne rend pas le site accessible depuis Internet. La VM et l’hôte Proxmox doivent rester allumés. L’adresse doit rester identique pour que le lien fonctionne.

Le compte de démonstration **Professeur Demo** est inscrit comme **Enseignant** au cours. Le compte **Iba Kane** est inscrit comme **Étudiant**. Les identifiants de connexion et mots de passe doivent être transmis au professeur séparément et vérifiés avant la présentation. Le nom affiché du profil n’est pas nécessairement son identifiant de connexion. Aucun mot de passe n’est fourni dans ce dossier.

## Résultat du projet

Moodle a été installé dans la VM Debian 101. Un étudiant a déposé le fichier PDF de démonstration `projet.pdf`. Le compte Professeur Demo a enregistré une note de **80/100** et un commentaire. L’étudiant a pu consulter ces deux éléments. La note est une donnée de test, pas une évaluation réelle du contenu du PDF.

## Environnement

| Élément | Valeur observée |
|---|---|
| Hyperviseur | Proxmox VE 9.2.2 |
| VM | 101, Ibrahim-Debian, hostname ibrahim |
| Système | Debian GNU/Linux 13.7 (trixie) |
| Ressources | 2 vCPU, 2 Gio RAM, disque 20 Go |
| Adresse de la VM | 10.7.236.228/23 |
| Passerelle | 10.7.236.1 |
| Serveur web | Apache 2.4.71 |
| PHP | 8.4.28 |
| Base de données | MariaDB 11.8.9 |
| Application | Moodle 5.3.1 |

L’application se trouve dans la VM, et non sur l’hôte Proxmox. Apache sert les pages PHP de Moodle et reste nécessaire à cette installation.

### Capture : versions des composants

![Versions de PHP, Apache et MariaDB sur la VM Debian](captures/preuve-versions.png)

*Cette capture présente les versions relevées dans le terminal de la VM. Elle complète le tableau de l’environnement utilisé pour l’installation de Moodle.*

## Contenu du dossier

- `Rapport-Moodle-300157287.docx` : rapport modifiable.
- `Rapport-Moodle-300157287.pdf` : rapport à consulter ou soumettre.
- `README.md` : accès, installation, exploitation et documentation.
- `config/` : exemples de configuration et script SQL de création ; aucun secret réel.
- `captures/` : images affichées dans ce README et preuves techniques sélectionnées.

**Pour voir les images :** extraire tout le fichier ZIP, conserver `README.md` et le dossier `captures/` côte à côte, puis ouvrir le README dans un lecteur Markdown (par exemple l’aperçu de VS Code). Les chemins relatifs permettent aussi d’afficher les images sur GitHub si le dossier complet y est déposé.

## Installation réalisée

Les commandes suivantes documentent les étapes suivies. Ne pas les relancer en bloc sur le serveur déjà installé.

### 1. Accès à Debian

Dans PowerShell Windows :

```powershell
ssh ibrahim@10.7.236.228
```

Puis dans Debian, passage au compte root avec `su -`. Les commandes d’administration ci-dessous s’exécutent dans la VM au prompt `root@ibrahim:~#`.

### 2. Dépendances

Apache était déjà installé. Les dépendances ont été installées avec :

```bash
apt install mariadb-server libapache2-mod-php php php-cli php-mysql php-xml php-curl php-gd php-intl php-mbstring php-zip php-soap unzip -y
systemctl enable --now mariadb
apt install wget composer cron -y
```

### 3. Base MariaDB

Ouvrir `mariadb` en root Linux. Le fichier `config/creation-base.sql` documente les commandes de création. Il contient un mot de passe fictif à remplacer pour une nouvelle installation.

La base **moodle** utilise `utf8mb4` et la collation `utf8mb4_unicode_ci`. Le compte **moodleuser@localhost** possède les droits sur **moodle.*** uniquement. Le préfixe des tables Moodle est **mdl_**.

Moodle crée ses tables lors de son installation. Elles conservent notamment les comptes, cours, inscriptions, devoirs, métadonnées de remise, notes et commentaires. Exemples de tables usuelles : `mdl_user`, `mdl_course`, `mdl_user_enrolments`, `mdl_role_assignments`, `mdl_assign`, `mdl_assign_submission`, `mdl_grade_grades`, `mdl_files`. Cette liste explique le modèle ; elle ne constitue pas un inventaire SQL extrait de cette instance.

Les fichiers déposés sont stockés dans **/var/moodledata**, tandis que leurs métadonnées sont référencées dans MariaDB. Une sauvegarde de la base seule ne suffit donc pas à conserver les PDF remis.

Vérifications possibles, sans modification des données :

```sql
SHOW DATABASES LIKE 'moodle';
SHOW GRANTS FOR 'moodleuser'@'localhost';
USE moodle;
SHOW TABLES;
```

### 4. Téléchargement et fichiers

```bash
cd /root
wget -O moodle-5.3.1.tgz https://download.moodle.org/download.php/direct/stable503/moodle-5.3.1.tgz
gzip -t /root/moodle-5.3.1.tgz
tar -xzf /root/moodle-5.3.1.tgz -C /var/www/
mkdir -p /var/moodledata
chown www-data:www-data /var/moodledata
chmod 700 /var/moodledata
cd /var/www/moodle
composer install --no-dev --classmap-authoritative
```

Le test `gzip -t` a réussi. Composer a terminé la génération des fichiers de chargement automatique. Les modules nécessaires ont été validés dans l’installateur.

### 5. Apache et PHP

Configuration finale : `config/moodle.conf`, à placer dans `/etc/apache2/sites-available/moodle.conf` sur une nouvelle installation. Le DocumentRoot doit être **/var/www/moodle/public**.

```bash
a2dissite 000-default.conf
a2ensite moodle.conf
a2enmod rewrite
apache2ctl configtest
systemctl restart apache2
```

La règle de réécriture envoie les chemins qui ne correspondent pas à un fichier ou un dossier existant vers `r.php`. Elle a corrigé l’échec des routes terminant par `.php`.

Réglages PHP : `config/99-moodle.ini`, utilisés dans `/etc/php/8.4/apache2/conf.d/99-moodle.ini` et `/etc/php/8.4/cli/conf.d/99-moodle.ini`. Le dépôt maximal est de 20 Mo, `max_input_vars` vaut 5000 et la limite mémoire PHP est de 256 Mo.

### 6. Configuration Moodle

Le fichier **/var/www/moodle/config.php** contient les paramètres de connexion à MariaDB et le mot de passe réel. Il ne doit pas être publié ni ajouté à Git.

| Paramètre | Valeur |
|---|---|
| dbtype / dblibrary | mariadb / native |
| dbhost | localhost |
| dbname / dbuser | moodle / moodleuser |
| prefix | mdl_ |
| wwwroot | http://10.7.236.228 |
| dataroot | /var/moodledata |
| directorypermissions | 0700 |
| routerconfigured | true |

Le fichier a été créé manuellement car le serveur web ne pouvait pas écrire dans le dossier du code. Permissions appliquées : propriétaire `root:www-data`, mode `640`. Le paramètre `$CFG->routerconfigured = true;` est placé avant `require_once(__DIR__ . '/lib/setup.php');`. Il déclare la configuration, mais les règles Apache assurent réellement le routage.

Langue : français. Nom complet : **Plateforme pédagogique d’Ibrahim**. Nom abrégé : **Moodle-Ibrahim**. Fuseau choisi : **America/Toronto**. Auto-enregistrement désactivé ; comptes créés manuellement.

## Utilisation et scénario de validation

1. L’administrateur crée le cours LINUX101 et les comptes de démonstration.
2. Dans les participants du cours, il attribue le rôle Enseignant à Professeur Demo et Étudiant à Iba Kane.
3. Le devoir est créé avec une description, des consignes, une remise PDF (1 fichier, 20 Mo) et un feedback par commentaires.
4. L’étudiant se connecte, ouvre le cours, sélectionne le devoir puis « Ajouter un travail », dépose le PDF et enregistre.
5. Le professeur ouvre le devoir, choisit « Évaluer », saisit la note et le commentaire puis enregistre.
6. L’étudiant rouvre le devoir et consulte la section « Feedback ».

**Résultat observé : 80,00/100,00, évalué par Professeur Demo, avec le commentaire de démonstration.**

Le barème écrit dans les consignes mentionne 10 points, mais le réglage réellement utilisé et testé est sur 100. Pour une utilisation réelle, harmoniser les consignes et la note maximale. La date limite observée est le **9 décembre 2026 à 00:00** (et non 23:59).

### Capture : résultat dans le compte étudiant

![Statut Noté et feedback visibles dans le compte étudiant](captures/preuve-note-etudiant.png)

*Le fichier `projet.pdf` apparaît comme remis pour évaluation. Le statut est « Noté ». La section Feedback affiche la note de démonstration 80,00/100,00, le nom Professeur Demo et son commentaire. Cette vue confirme que l’étudiant peut consulter le résultat de l’évaluation.*

## Tâches automatiques cron

Fichier **/etc/cron.d/moodle**, documenté dans `config/moodle-cron` :

```cron
* * * * * www-data /usr/bin/php /var/www/moodle/admin/cli/cron.php >/dev/null 2>&1
```

Permissions du fichier : `644`. Service activé avec `systemctl enable --now cron`. Exécution manuelle validée : **Cron run completed correctly**. La programmation chaque minute et le service actif ont été confirmés ; l’exécution planifiée n’a pas été auditée par lecture du journal.

### Capture : exécution de cron

![Exécution manuelle du cron Moodle terminée correctement](captures/preuve-cron.png)

*Le terminal affiche « Cron run completed correctly ». Cette preuve valide l’exécution manuelle du script ; la programmation automatique chaque minute est décrite ci-dessus.*

## Contrôles et dépannage

```bash
systemctl is-active apache2 mariadb cron
apache2ctl configtest
php -l /var/www/moodle/config.php
runuser -u www-data -- /usr/bin/php /var/www/moodle/admin/cli/checks.php
runuser -u www-data -- /usr/bin/php /var/www/moodle/admin/cli/cron.php
tail -n 50 /var/log/apache2/moodle-error.log
```

Résultats obtenus : **Syntax OK**, aucune erreur de syntaxe PHP et **Toutes les vérifications « status » sont OK** après correction du routeur.

Si `su` n’est pas reconnu et que le prompt commence par `PS C:\`, la session est revenue dans PowerShell : rétablir SSH avant de lancer les commandes Linux. Si le site est inaccessible, vérifier la connexion au réseau du collège, l’état de la VM et Apache. Si le cours n’apparaît pas, vérifier l’inscription du compte dans les participants du cours.

### Capture : validation finale du routeur

![Validation Apache et contrôles Moodle réussis après correction du routeur](captures/preuve-routeur-ok.png)

*Après activation de `rewrite` et redémarrage d’Apache, le test de configuration indique « Syntax OK ». La commande `checks.php` confirme ensuite : « Toutes les vérifications “status” sont OK ». Cette capture montre le résultat obtenu après correction du routage.*

## Sauvegarde et restauration de la base et des fichiers

**Procédure documentée, non exécutée et non testée pendant cette séance. Aucun export SQL réel n’est inclus dans le dossier.** Une sauvegarde doit associer la base, `moodledata` et la configuration. Pour un ensemble cohérent, prévoir une fenêtre d’intervention, activer la maintenance et suspendre cron pendant la copie, puis réactiver les services.

Exemple de sauvegarde manuelle à exécuter en root Debian, après préparation de la fenêtre de maintenance :

```bash
install -d -m 700 /root/sauvegarde-moodle
mariadb-dump --single-transaction --quick --default-character-set=utf8mb4 moodle > /root/sauvegarde-moodle/moodle.sql
tar -czf /root/sauvegarde-moodle/moodledata.tar.gz -C /var moodledata
cp -p /var/www/moodle/config.php /root/sauvegarde-moodle/config.php
chmod 600 /root/sauvegarde-moodle/moodle.sql /root/sauvegarde-moodle/config.php
```

Conserver aussi la version du code et des plugins. Copier les sauvegardes vers un stockage distinct avec accès restreint. Les exports contiennent des données personnelles et ne doivent pas être publiés dans un dépôt de devoir.

Pour restaurer sur une VM de remplacement : réinstaller les versions compatibles du code, PHP et MariaDB ; créer la base et le compte ; importer la sauvegarde avec `mariadb moodle < /chemin/moodle.sql` ; extraire `moodledata.tar.gz` dans `/var` ; rétablir les permissions `www-data` ; remettre `config.php` et adapter l’URL si nécessaire ; reconfigurer Apache et cron ; tester connexions, PDF et notes avant réouverture. Une restauration sur une base existante remplace des données : ne pas lancer cette opération sur l’instance de démonstration sans sauvegarde préalable.

## Limites et améliorations

- Site en HTTP : HTTPS et certificat non configurés. Les contrôles « status » réussis ne prouvent pas que le trafic est chiffré.
- Accès limité au réseau privé ; aucun nom de domaine ni accès public mis en place.
- SMTP non configuré et adresse du professeur fictive : la réception de courriels n’a pas été validée. Les notifications internes sont visibles dans l’interface.
- Mot de passe MariaDB utilisé pendant le laboratoire simple : à renforcer avant un usage réel et à synchroniser dans `config.php`.
- L’heure affichée dans les preuves ne correspond pas à l’heure de capture ; vérifier l’horloge de la VM et les fuseaux avant une utilisation réelle des échéances.
- Aucune sauvegarde ou restauration réelle validée. Ressources de 2 Gio adaptées uniquement au périmètre de démonstration testé ; aucune mesure de charge multi-utilisateur.

## Documentation officielle

- Installation : https://docs.moodle.org/503/en/Installing_Moodle
- Version 5.3 et prérequis : https://moodledev.io/general/releases/5.3
- Téléchargements : https://download.moodle.org/releases/latest/
- Routeur : https://docs.moodle.org/503/en/Configuring_the_Router
- Cron : https://docs.moodle.org/503/en/Cron
- Sauvegarde MariaDB : https://mariadb.com/docs/server/clients-and-utilities/backup-restore-and-import-clients/mariadb-dump

Les preuves du dossier proviennent des captures prises pendant l’installation et les tests du 2 décembre 2026. Les exemples de configuration servent à la documentation et ne sont pas un export intégral du serveur.
