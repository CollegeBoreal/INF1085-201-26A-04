ANISSPEDIA

Installation et configuration d’un wiki sur Proxmox
Réalisé par Aniss
Environnement · Debian 13, MediaWiki 1.43.12, Apache, PHP et SQLite
🟦 1. CONNEXION À LA MACHINE VIRTUELLE
Depuis PowerShell sur Windows, je me suis connecté à ma VM Debian en SSH.
ssh b300152247@10.7.236.216

Dans la session SSH, j’ai vérifié la version de Debian et l’adresse IP de la VM.
cat /etc/os-release
ip -br addr

🟧 2. CORRECTION DU DNS ET INSTALLATION
La VM pouvait joindre 1.1.1.1, mais elle ne pouvait pas résoudre le nom du dépôt Debian. J’ai ajouté temporairement un serveur DNS, vérifié la résolution du nom et installé les paquets.
ping -c 3 1.1.1.1
cat /etc/resolv.conf
echo 'nameserver 1.1.1.1' | sudo tee -a /etc/resolv.conf
getent ahostsv4 deb.debian.org
sudo apt update
sudo apt install apache2 libapache2-mod-php mediawiki php-sqlite3

🟩 3. CONFIGURATION DE MEDIAWIKI
J’ai créé le répertoire de la base de données SQLite sur Debian.
sudo install -d -o www-data -g www-data -m 750 /var/lib/mediawiki-data

Dans l’assistant web, j’ai choisi SQLite, indiqué ce répertoire, gardé my_wiki comme nom de base et créé mon compte administrateur. L’assistant a généré LocalSettings.php.

J’ai transféré le fichier depuis PowerShell sur Windows.
scp "$env:USERPROFILE\Downloads\LocalSettings.php" b300152247@10.7.236.216:~/

Sur ma VM, le fichier transféré se trouvait dans un dossier du même nom. J’ai utilisé son chemin complet pour le placer à l’emplacement attendu par MediaWiki.
sudo install -o root -g www-data -m 640 \
  "$HOME/LocalSettings.php/LocalSettings.php" \
  /etc/mediawiki/LocalSettings.php

🟪 4. PUBLICATION DES ARTICLES
J’ai ajouté une section Articles à la page d’accueil d’AnissPedia pour accéder à deux articles en anglais.
Article	Sujet
Politics — Three Major World Powers	Les rôles des États-Unis, de la Chine et de la Russie
United Nations	L’Assemblée générale, le Conseil de sécurité et le droit de veto


🟨 5. INSTALLATION DU SÉLECTEUR DE LANGUE
J’ai installé UniversalLanguageSelector depuis le dépôt Wikimedia, avec la branche REL1_43 qui correspond à ma version de MediaWiki.
sudo apt install git
sudo git clone --depth 1 --branch REL1_43 \
  https://gerrit.wikimedia.org/r/mediawiki/extensions/UniversalLanguageSelector \
  /var/lib/mediawiki/extensions/UniversalLanguageSelector
sudo nano /etc/mediawiki/LocalSettings.php

J’ai ajouté cette ligne à LocalSettings.php, puis vérifié la syntaxe du fichier.
wfLoadExtension( 'UniversalLanguageSelector' );

sudo php -l /etc/mediawiki/LocalSettings.php

J’ai confirmé que l’extension apparaît sous Installed extensions. En sélectionnant le chinois dans le menu de langue, j’ai vérifié que les boutons et les menus s’affichent en chinois. Les articles conservent la langue dans laquelle ils ont été rédigés.
🔗 ACCÈS AU PROJET
Le wiki est accessible depuis le réseau du laboratoire lorsque la VM est en cours d’exécution.
- Ouvrir AnissPedia
- Vérifier l’extension sur la page Special:Version
<img width="1887" height="1022" alt="image" src="https://github.com/user-attachments/assets/0a1ed97e-480c-4963-849d-94a2b112562c" />
<img width="985" height="880" alt="image" src="https://github.com/user-attachments/assets/ab5f066f-7c31-4495-bd78-147e60058e62" />

