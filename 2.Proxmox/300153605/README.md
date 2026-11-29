# Installation de Proxmox VE 9 sur un HP ProLiant DL360 G7

**Nom et prénom :** Siham Ighmouracene  
**ID :** 300153605  
**Cours :** INF1085 – Administration Linux  
**Adresse IP :** 10.7.236.239  

## Introduction

Dans ce laboratoire, nous avons installé Proxmox VE 9.2 sur un serveur physique HP ProLiant DL360 G7 afin de mettre en place un environnement de virtualisation.

Nous avons effectué l'installation, configuré le réseau et testé le fonctionnement du serveur.

## 1. Préparation du matériel

Nous avons préparé notre serveur HP ProLiant DL360 G7 en branchant l'écran, le clavier, le câble réseau et l'alimentation électrique.

![Serveur HP](images/01-serveur-hp-dl360-g7.jpg)

## 2. Téléchargement de l'image ISO

Nous avons téléchargé l'image ISO de Proxmox VE 9.2 afin de préparer une clé USB bootable pour installer le système.

![Téléchargement ISO](images/isodownload.jpeg)

## 3. Démarrage à partir de la clé USB

Après avoir allumé le serveur, nous avons attendu la fin de l'initialisation du matériel.

Nous avons appuyé sur F11 pour accéder au menu de démarrage, puis sélectionné USB DriveKey.

![Initialisation du serveur](images/powercalibration.jpeg)

![Menu de démarrage](images/bootmenu(1).jpeg)

## 4. Modification des paramètres GRUB

Dans le menu de Proxmox, nous avons sélectionné l'installation graphique et appuyé sur la touche `e`.

Nous avons ajouté le paramètre :

    nomodeset

Ce paramètre permet d'éviter certains problèmes graphiques pendant le démarrage sur un ancien serveur.

![Menu Proxmox](images/proxmoxboot(1).jpeg)

![Configuration GRUB](images/grubnomodeset(1).jpeg)

## 5. Initialisation de Proxmox

Le programme d'installation a chargé les pilotes et détecté les composants matériels du serveur.

Nous avons ensuite accepté les conditions d'utilisation.

![Initialisation Proxmox](images/proxmoxstartup(1).jpeg)

![Conditions d'utilisation](images/eula(1).jpeg)

## 6. Sélection du disque

Nous avons sélectionné le disque SSD NVMe de 1024 Go pour installer Proxmox.

Nous avons conservé le système de fichiers ext4.

![Sélection du disque](images/defaultdiskselection(1).jpeg)

## 7. Configuration du compte administrateur

Nous avons configuré le mot de passe du compte root ainsi que l'adresse courriel.

Le compte root permet d'administrer le serveur et de gérer les machines virtuelles.

![Configuration administrateur](images/credentials(1).jpeg)

## 8. Configuration du réseau

Nous avons attribué une adresse IP statique au serveur selon les paramètres fournis par le professeur.

| Paramètre | Valeur |
|---|---|
| Position du serveur | 2-32 |
| Nom du serveur | server239 |
| Hostname | server239.labinfo.local |
| Adresse IP | 10.7.236.239/23 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |

L'adresse IP statique permet d'accéder facilement au serveur depuis un autre ordinateur.

![Configuration réseau](images/networkconfig(1).jpeg)

## 9. Lancement de l'installation

Nous avons vérifié le résumé de la configuration avant de lancer l'installation.

Proxmox a préparé le disque et installé les paquets nécessaires.

![Résumé de la configuration](images/installationsummary(1).jpeg)

![Installation en cours](images/installprogress(1).jpeg)

## 10. Problème rencontré

Pendant l'installation, nous avons rencontré une erreur concernant le paquet `liblockfile-bin`.

Cette erreur a interrompu l'installation. Nous avons effectué une nouvelle tentative qui nous a permis de terminer l'installation avec succès.

La cause exacte de cette erreur n'a pas été identifiée.

![Erreur d'installation](images/installationfailed(1).jpeg)

## 11. Installation réussie

Après l'installation, le message **Installation successful!** est apparu.

L'adresse de l'interface d'administration est :

[https://10.7.236.239:8006](https://10.7.236.239:8006)

Cette interface permet de gérer le serveur, le stockage et les machines virtuelles.

![Installation réussie](images/installsuccess(1).jpeg)

## 12. Connexion au serveur

Après le redémarrage, nous nous sommes connectés avec le compte administrateur root.

Nous avons obtenu l'accès au terminal Linux du serveur server239, ce qui confirme que le système a correctement démarré.

![Connexion au serveur](images/consolelogin(1).jpeg)

## 13. Test de connectivité

Nous avons exécuté la commande suivante :

    ping 10.7.237.1

Nous avons reçu plusieurs réponses de la passerelle, ce qui confirme que le serveur communique correctement avec celle-ci.

![Test de connectivité](images/1(4).jpeg)

## 14. Vérification du matériel

Les commandes suivantes permettent de vérifier les ressources et la configuration du serveur.

| Commande | Utilité |
|---|---|
| `cat /proc/cmdline` | Vérifier les paramètres de démarrage |
| `lscpu` | Afficher les informations des processeurs |
| `nproc` | Vérifier le nombre de CPU logiques |
| `lsmem` | Afficher la mémoire RAM |
| `lsblk` | Vérifier les disques et les partitions |
| `lspci` | Identifier les périphériques PCI |
| `lsmod` | Afficher les modules du noyau |
| `ip a` | Vérifier la configuration réseau |
| `cat /proc/interrupts` | Vérifier les interruptions |
| `cat /sys/devices/system/cpu/online` | Vérifier les processeurs actifs |

Le résultat attendu est de détecter 8 cœurs physiques et 16 processeurs logiques. Ces résultats restent à confirmer.

## Questions de réflexion

### 1. À quoi sert le paramètre nomodeset ?

Il permet d'éviter certains problèmes graphiques et les écrans noirs pendant le démarrage.

### 2. Pourquoi un ancien BIOS peut-il nécessiter acpi=off ?

Pour contourner certains problèmes de compatibilité entre le BIOS et le noyau Linux moderne.

### 3. Quelle est la différence entre ACPI et APIC ?

ACPI gère l'énergie et les informations matérielles, tandis qu'APIC gère les interruptions des processeurs.

### 4. Pourquoi nolapic peut-il réduire le nombre de processeurs visibles ?

Parce qu'il désactive le contrôleur local d'interruptions et peut empêcher Linux d'utiliser plusieurs processeurs.

### 5. Quelle commande permet de vérifier les paramètres de démarrage ?

    cat /proc/cmdline

## Conclusion

Ce laboratoire nous a permis d'apprendre à installer Proxmox VE sur un serveur physique, à modifier les paramètres de démarrage et à configurer une adresse IP statique.

Malgré l'erreur rencontrée pendant l'installation, nous avons réussi à démarrer le serveur et à vérifier sa connectivité réseau.

Il reste à confirmer les ressources matérielles avant de poursuivre les travaux de virtualisation.
