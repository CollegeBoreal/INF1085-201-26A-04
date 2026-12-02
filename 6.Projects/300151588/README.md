# INF1085 — Déploiement de Nextcloud sur Proxmox VE
## Accès à Nextcloud

[Accéder à mon serveur Nextcloud](http://10.7.236.212:8080)

**Numéro étudiant :** 300151588  
**Date :** 2 décembre 2026  
**Sujet :** Mise en place d’un service de stockage et de partage de fichiers sur une VM Linux.

## 1. Objectif

Déployer un cloud privé accessible depuis un poste Windows du réseau du laboratoire. Nextcloud permet de centraliser les fichiers, de créer des dossiers et de gérer le partage. Le projet utilise Apache plutôt que Nginx et repose sur Docker Compose pour isoler les services. Le choix de ce sujet alternatif reste à confirmer auprès du professeur.

## 2. Environnement et architecture

| Élément | Configuration observée |
|---|---|
| Hyperviseur | Proxmox VE (environnement déclaré) |
| Système invité | Kali GNU/Linux Rolling 2026.2 |
| CPU | 1 vCPU |
| RAM | 1,9 Gio (environ 2 Go) |
| Disque | 32 Go |
| Swap | 1,7 Gio |
| Réseau | eth0, 10.7.236.212/23 |
| Application | Nextcloud 33.0.11 |
| Serveur web | Apache (image Docker Nextcloud) |
| Base de données | MariaDB 11.4 (image configurée) |

```mermaid
flowchart TD
    PC[Poste Windows - navigateur] -->|HTTP port 8080| VM
    subgraph P[Proxmox VE]
      subgraph VM[VM Kali Linux]
        A[Nextcloud - Apache et PHP] -->|Réseau Docker interne| B[MariaDB]
        A --> V1[(Volume nextcloud)]
        B --> V2[(Volume db)]
      end
    end
```

## 3. Identification et préparation de la VM

```bash
cat /etc/os-release
ip -br address
free -h
nproc
lsblk
```

![Identification du système](images/01-systeme.png)

![Ressources matérielles](images/02-ressources.png)

### Vérification des prérequis

```bash
sudo apt update
ping -c 4 google.com
df -h
sudo ss -tulpn
```

Le ping a réussi sans perte de paquets. Environ 16 Go de stockage étaient disponibles. Le port SSH 22 était en écoute; aucun service HTTP ou HTTPS n'était affiché avant installation.

![Vérification réseau et problème APT](images/03-apt-reseau.png)

![Stockage et ports](images/04-disque-ports.png)

## 4. Dépannage des dépôts APT

La commande `apt update` signalait l’absence de sources APT. Le script d'installation prévoit de créer le fichier `/etc/apt/sources.list.d/kali.sources` lorsque le dépôt Kali Rolling n'est pas configuré :

```text
Types: deb
URIs: http://http.kali.org/kali/
Suites: kali-rolling
Components: main contrib non-free non-free-firmware
Signed-By: /usr/share/keyrings/kali-archive-keyring.gpg
```

Puis il actualise les index et installe les dépendances. Le déploiement ultérieur réussi est cohérent avec la résolution du problème; aucune capture séparée de la correction APT n'a été fournie.

## 5. Installation automatisée

Le fichier [install-nextcloud.sh](install-nextcloud.sh) contient le script utilisé pour le déploiement. Depuis la VM Kali :

```bash
sudo bash install-nextcloud.sh
```

Le script installe Docker, active son service et crée une configuration dans `/opt/nextcloud-inf1085`. Les secrets sont générés localement et conservés dans `.env` avec les permissions 600. Ils ne doivent jamais être ajoutés à GitHub.

### Configuration des conteneurs

| Service | Image | Rôle |
|---|---|---|
| app | nextcloud:33-apache | Interface web, PHP, fichiers |
| db | mariadb:11.4 | Base de données |

Le port 8080 de la VM est redirigé vers le port 80 du conteneur applicatif. MariaDB n'est pas publiée directement sur le réseau du laboratoire. Les volumes Docker assurent la persistance des données.

## 6. Validation technique

Commandes de vérification (Compose v2; utiliser `docker-compose` si nécessaire) :

```bash
cd /opt/nextcloud-inf1085
sudo docker compose ps
curl -fsS http://10.7.236.212:8080/status.php
sudo docker compose exec -T -u www-data app php occ status
```

Le résultat observé confirme `installed: true`, `maintenance: false`, `needsDbUpgrade: false` et la version 33.0.11. La capture est recadrée pour exclure le mot de passe administrateur affiché plus bas dans le terminal original.

![Validation HTTP et OCC](images/05-validation.jpg)

## 7. Accès depuis Windows

L'adresse utilisée sur le réseau du laboratoire est `http://10.7.236.212:8080`. La page de connexion s'affiche et la connexion au compte administrateur a permis d'accéder au tableau de bord.

![Page de connexion](images/06-connexion.jpg)

![Tableau de bord après connexion](images/07-dashboard.jpg)

## 8. Test de stockage

Un dossier `projet-info` a été créé et un document PDF de 466 Ko y est visible dans l'interface. La capture confirme que le document est présent dans le dossier. Le téléchargement et le partage restent à vérifier séparément.

![Dossier et fichier PDF](images/08-televersement.png)

## 9. Bilan des tests

| Vérification | Résultat |
|---|---|
| Connectivité réseau | Réussie |
| Installation Nextcloud | Réussie |
| État OCC | Installé, hors maintenance, aucune mise à niveau DB requise |
| Accès HTTP depuis Windows | Réussi |
| Connexion administrateur | Réussie |
| Création de dossier et présence du PDF | Réussies |
| Téléchargement du PDF | À vérifier |
| Partage et contrôle des permissions | À vérifier |
| Persistance après redémarrage | À vérifier |
| HTTPS | Non configuré / non validé |

## 10. Sécurité et limites

L'accès HTTP n'est pas chiffré : limiter le service au laboratoire autorisé et éviter les données sensibles. Avant une utilisation réelle, configurer HTTPS, renouveler le mot de passe administrateur initial (visible sur une photo non publiée), définir des comptes non administrateurs et mettre en place des sauvegardes. La VM dispose de ressources modestes, adaptées à une démonstration limitée; les performances sous charge n'ont pas été mesurées. Ne pas publier `.env`, les identifiants, ni les liens de partage secrets.

## 11. Conclusion

Nextcloud a été déployé sur une VM Kali Linux à l'aide de Docker Compose. Les contrôles HTTP et OCC ainsi que les captures du navigateur démontrent que l'application fonctionne et que le tableau de bord et les fichiers sont accessibles depuis Windows. Le téléchargement, le partage, la persistance après redémarrage et la sécurisation HTTPS restent à valider. Le projet illustre l'administration Linux, le dépannage APT, la conteneurisation et la validation d'un service réseau.

## Références

- [Projet du cours INF1085](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/6.Projects)
- [Documentation Nextcloud](https://docs.nextcloud.com/)
- [Image Docker Nextcloud](https://hub.docker.com/_/nextcloud)
- [Image Docker MariaDB](https://hub.docker.com/_/mariadb)
- [Documentation Kali — dépôts](https://www.kali.org/docs/general-use/kali-linux-sources-list-repositories/)
