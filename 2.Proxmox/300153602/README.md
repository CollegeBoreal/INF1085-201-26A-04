# Installation de Proxmox VE 9.2 sur server237

L’installation décrite dans ce rapport a été réalisée en groupe sur `server237` (`10.7.236.237`). Les captures documentent cette séance de groupe. Ma VM Kali 107, utilisée pour les travaux suivants, est hébergée sur `server238`.

**Rapport de** · Meriem Abdedou  
**Établissement** · Collège Boréal, Toronto  
**Programme** · Techniques des systèmes informatiques, 2ᵉ année  
**Cours** · Administration système

Ce guide documente l’installation de Proxmox VE 9.2 à partir de l’ISO (révision 1), la configuration du réseau de gestion et les tests de connectivité effectués depuis la console du serveur.

## Emplacement des photos

Placez ce fichier `README.md` dans le dossier du projet, puis placez les neuf photos dans le sous-dossier `images/` au même niveau. Les liens utilisent des chemins relatifs comme `images/figure1.jpeg`. Conservez les noms de `figure1.jpeg` à `figure9.jpeg`, y compris l’extension `.jpeg`.

## 1. Démarrer l’installateur

Dans le menu de démarrage de Proxmox VE 9.2, sélectionnez **Install Proxmox VE (Graphical)**.

![Figure 1 — Menu de démarrage de Proxmox VE 9.2](images/figure1.jpeg)

La capture suivante montre l’édition de l’entrée dans GRUB. Depuis le menu, appuyez sur **E** pour ouvrir l’éditeur. Le paramètre `nomodeset` est ajouté à la fin de la ligne qui commence par `linux`. Appuyez sur **Ctrl+X** ou **F10** pour démarrer avec ce paramètre.

![Figure 2 — Ajout de nomodeset à la ligne du noyau dans GRUB](images/figure2.jpeg)

## 2. Choisir le disque d’installation

Dans **Target Harddisk**, sélectionnez le volume logique `/dev/sda` de **273,40 Gio**, puis cliquez sur **Next**. Le disque NVMe `/dev/nvme0n1` apparaît aussi dans la liste. Le récapitulatif confirme l’utilisation d’`ext4` sur `/dev/sda`.

Vérifiez le disque avant de lancer l’installation, car l’installateur efface les partitions et les données de la cible choisie.

![Figure 5 — Sélection du volume logique /dev/sda](images/figure5.jpeg)

## 3. Configurer les paramètres régionaux et le compte administrateur

Choisissez **Canada**, le fuseau horaire **America/Toronto** et le clavier **en-us**, comme indiqué dans le récapitulatif. Saisissez et confirmez ensuite le mot de passe du compte `root`, puis renseignez l’adresse courriel destinée aux notifications.

![Figure 3 — Configuration du mot de passe root et du courriel](images/figure3.jpeg)

## 4. Configurer le réseau de gestion

Dans **Management Network Configuration**, entrez les valeurs du laboratoire.

| Paramètre | Valeur |
| --- | --- |
| Interface de gestion | `nic0` |
| Nom d’hôte complet (FQDN) | `server237.labinfo.local` |
| Adresse IPv4 et préfixe | `10.7.236.237/23` |
| Passerelle par défaut | `10.7.237.1` |
| Serveur DNS | `8.8.8.8` |

![Figure 4 — Configuration du réseau de gestion](images/figure4.jpeg)

## 5. Vérifier le récapitulatif et lancer l’installation

Dans **Summary**, vérifiez le disque, le système de fichiers et les paramètres réseau. La case **Automatically reboot after successful installation** est cochée. Cliquez sur **Install** pour lancer le partitionnement et l’installation.

![Figure 7 — Récapitulatif des paramètres avant installation](images/figure7.jpeg)

La capture suivante montre l’extraction des paquets à **51 %**. Attendez la fin de l’installation et le redémarrage du serveur.

![Figure 6 — Installation en cours à 51 %](images/figure6.jpeg)

## 6. Relever l’adresse de l’interface web

Après le redémarrage, la console de `server237` affiche l’adresse `https://10.7.236.237:8006/`. Ouvrez cette adresse dans un navigateur depuis un poste qui a accès au réseau du laboratoire.

![Figure 8 — Console de server237 et adresse de l’interface web](images/figure8.jpeg)

## 7. Vérifier la connectivité depuis le serveur

```bash
ping 10.7.237.1
ping -c 4 8.8.8.8
```

Le premier test a été arrêté avec **Ctrl+C** après 12 réponses. Le second s’est arrêté automatiquement après quatre requêtes.

| Destination | Paquets envoyés | Paquets reçus | Pertes |
| --- | ---: | ---: | ---: |
| Passerelle `10.7.237.1` | 12 | 12 | 0 % |
| Adresse externe `8.8.8.8` | 4 | 4 | 0 % |

Ces résultats confirment que les deux adresses IP répondent depuis le serveur. La résolution des noms DNS et la connexion à l’interface web restent à vérifier séparément.

![Figure 9 — Résultats des tests ping depuis server237](images/figure9.jpeg)
