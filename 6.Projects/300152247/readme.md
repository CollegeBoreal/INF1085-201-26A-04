Documentation du projet
J’ai installé MediaWiki 1.43.12 sur une VM Debian 13 hébergée dans Proxmox. J’ai nommé le wiki AnissPedia, créé deux articles en anglais et installé une extension pour changer la langue de l’interface.
1. Connexion à la VM
Depuis PowerShell sur Windows, je me suis connecté à la VM avec SSH.
ssh b300152247@10.7.236.216

Dans la session SSH Debian, j’ai vérifié le système et l’adresse IP.
cat /etc/os-release
ip -br addr

2. Correction du DNS et installation de MediaWiki
apt ne pouvait pas télécharger les paquets parce que la VM ne résolvait pas les noms des dépôts Debian. J’ai testé la connectivité, ajouté temporairement le serveur DNS 1.1.1.1, puis relancé l’installation.
ping -c 3 1.1.1.1
cat /etc/resolv.conf
echo 'nameserver 1.1.1.1' | sudo tee -a /etc/resolv.conf
getent ahostsv4 deb.debian.org

sudo apt update
sudo apt install apache2 libapache2-mod-php mediawiki php-sqlite3

3. Configuration du wiki et de la base SQLite
J’ai créé le répertoire de la base de données sur Debian.
sudo install -d -o www-data -g www-data -m 750 /var/lib/mediawiki-data

Dans l’installateur accessible depuis le navigateur, j’ai sélectionné SQLite, indiqué /var/lib/mediawiki-data comme répertoire, gardé my_wiki comme nom de base et créé mon compte administrateur. L’assistant a ensuite généré LocalSettings.php.

Depuis PowerShell sur Windows, j’ai transféré le fichier téléchargé vers la VM.
scp "$env:USERPROFILE\Downloads\LocalSettings.php" b300152247@10.7.236.216:~/

Sur ma VM, le fichier transféré se trouvait dans un dossier également nommé LocalSettings.php. J’ai donc utilisé ce chemin source dans la session SSH Debian.
sudo install -o root -g www-data -m 640 "$HOME/LocalSettings.php/LocalSettings.php" /etc/mediawiki/LocalSettings.php

4. Création des articles
J’ai ajouté une section Articles à la page d’accueil et publié deux pages en anglais.
- Politics — Three Major World Powers présente les rôles des États-Unis, de la Chine et de la Russie.
- United Nations présente l’Assemblée générale, le Conseil de sécurité et le droit de veto.
5. Installation de l’extension de langue
J’ai installé UniversalLanguageSelector depuis le dépôt Wikimedia, avec la branche REL1_43 correspondant à ma version de MediaWiki.
sudo apt install git
sudo git clone --depth 1 --branch REL1_43 https://gerrit.wikimedia.org/r/mediawiki/extensions/UniversalLanguageSelector /var/lib/mediawiki/extensions/UniversalLanguageSelector

sudo nano /etc/mediawiki/LocalSettings.php

J’ai ajouté cette ligne dans LocalSettings.php.
wfLoadExtension( 'UniversalLanguageSelector' );

J’ai vérifié la syntaxe de la configuration.
sudo php -l /etc/mediawiki/LocalSettings.php

L’extension apparaît dans Installed extensions sur la page Special:Version. J’ai testé le changement de langue en chinois. Les menus et les boutons ont changé de langue. Le contenu des articles se traduit sur des pages distinctes.

<img width="1887" height="1022" alt="image" src="https://github.com/user-attachments/assets/0a1ed97e-480c-4963-849d-94a2b112562c" />
<img width="985" height="880" alt="image" src="https://github.com/user-attachments/assets/ab5f066f-7c31-4495-bd78-147e60058e62" />

