# AnissPedia

**Un wiki sur la politique et la géographie mondiales, déployé sur Debian 13 dans Proxmox.**

![Proxmox VE](https://img.shields.io/badge/Proxmox-VE-E57000)
![Debian 13](https://img.shields.io/badge/Debian-13-A81D33)
![MediaWiki 1.43.12](https://img.shields.io/badge/MediaWiki-1.43.12-006699)
![SQLite](https://img.shields.io/badge/Database-SQLite-003B57)

J’ai installé et configuré MediaWiki sur une machine virtuelle Debian. J’ai publié deux articles en anglais et ajouté **UniversalLanguageSelector** pour permettre aux utilisateurs de choisir la langue de l’interface.

## Architecture

```mermaid
flowchart LR
    Browser["Navigateur sur le réseau du lab"] --> Apache["Apache et PHP sur la VM Debian"]
    Apache --> Wiki["MediaWiki"]
    Wiki --> DB["SQLite"]
    Wiki --> ULS["UniversalLanguageSelector"]
```

| Composant | Rôle |
| --- | --- |
| **Proxmox VE** | Héberge la machine virtuelle Debian |
| **Apache et PHP** | Servent et exécutent l’application web |
| **MediaWiki** | Gère les pages, les comptes et l’historique des modifications |
| **SQLite** | Stocke les données du wiki |
| **UniversalLanguageSelector** | Permet de choisir la langue des menus et des boutons |

## Contenu du wiki

| Article | Sujet |
| --- | --- |
| **Politics — Three Major World Powers** | Les rôles des États-Unis, de la Chine et de la Russie dans les affaires mondiales |
| **United Nations** | L’Assemblée générale, le Conseil de sécurité et le droit de veto |

## Déploiement

### 1. Connexion à la VM

Depuis PowerShell sur Windows, remplacer `UTILISATEUR` et `IP_VM` par les valeurs de la VM.

```powershell
ssh UTILISATEUR@IP_VM
```

Dans la session SSH Debian, vérifier le système et les interfaces réseau.

```bash
cat /etc/os-release
ip -br addr
```

### 2. Diagnostic du DNS et installation des paquets

Pendant le déploiement, la VM répondait au ping vers `1.1.1.1`, mais `apt` échouait avec `Temporary failure resolving 'deb.debian.org'`. Le fichier `/etc/resolv.conf` ne contenait aucun serveur DNS.

```bash
ping -c 3 1.1.1.1
cat /etc/resolv.conf
getent ahostsv4 deb.debian.org
```

J’ai ajouté un serveur DNS **temporairement** et vérifié que Debian pouvait résoudre le nom du dépôt avant de relancer `apt`.

```bash
echo 'nameserver 1.1.1.1' | sudo tee -a /etc/resolv.conf
getent ahostsv4 deb.debian.org
sudo apt update
sudo apt install apache2 libapache2-mod-php mediawiki php-sqlite3
```

### 3. Configuration de MediaWiki et de SQLite

Créer le répertoire de données avec les permissions nécessaires à Apache.

```bash
sudo install -d -o www-data -g www-data -m 750 /var/lib/mediawiki-data
```

Dans le navigateur, ouvrir `http://IP_VM/mediawiki/` et renseigner l’assistant.

| Paramètre | Valeur |
| --- | --- |
| Nom du wiki | `AnissPedia` |
| Type de base de données | `SQLite` |
| Nom de la base de données | `my_wiki` |
| Répertoire de données | `/var/lib/mediawiki-data` |

Après la création du compte administrateur, l’assistant génère `LocalSettings.php`. Depuis PowerShell, transférer le fichier téléchargé vers la VM.

```powershell
scp "$env:USERPROFILE\Downloads\LocalSettings.php" UTILISATEUR@IP_VM:~/anisspedia-settings.php
```

Dans la session SSH, installer le fichier à l’emplacement attendu par MediaWiki.

```bash
sudo install -o root -g www-data -m 640 \
  "$HOME/anisspedia-settings.php" \
  /etc/mediawiki/LocalSettings.php
```

### 4. Installation du sélecteur de langue

La branche `REL1_43` correspond à la série MediaWiki installée sur la VM.

```bash
sudo apt install git
sudo git clone --depth 1 --branch REL1_43 \
  https://gerrit.wikimedia.org/r/mediawiki/extensions/UniversalLanguageSelector \
  /var/lib/mediawiki/extensions/UniversalLanguageSelector
sudo nano /etc/mediawiki/LocalSettings.php
```

Ajouter cette ligne à `LocalSettings.php`.

```php
wfLoadExtension( 'UniversalLanguageSelector' );
```

Vérifier la syntaxe PHP.

```bash
sudo php -l /etc/mediawiki/LocalSettings.php
```

## Vérifications effectuées

- La page d’accueil affiche les liens vers **Politics** et **United Nations**.
- `Special:Version` affiche **UniversalLanguageSelector** dans la liste des extensions installées.
- En sélectionnant **中文**, les éléments de l’interface passent en chinois. Par exemple, **Edit** devient **编辑**. Les articles conservent la langue dans laquelle ils ont été rédigés.

## Accès à la démonstration

Le wiki est accessible depuis le réseau du laboratoire lorsque la VM est en cours d’exécution. La page `Special:Version` permet de vérifier l’extension pendant la démonstration.

**Auteur** · Aniss  
**Projet** · Déploiement et administration d’un wiki sur Proxmox
<img width="1887" height="1022" alt="image" src="https://github.com/user-attachments/assets/0a1ed97e-480c-4963-849d-94a2b112562c" />
<img width="985" height="880" alt="image" src="https://github.com/user-attachments/assets/ab5f066f-7c31-4495-bd78-147e60058e62" />

