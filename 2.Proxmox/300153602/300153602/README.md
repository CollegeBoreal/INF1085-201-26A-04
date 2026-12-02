# Installation de Proxmox VE 9

Le laboratoire utilise un HP ProLiant DL360 G7. Préparer une clé USB à partir de l’ISO, démarrer sur la clé depuis le menu F11 et lancer l’installation sur le disque attribué. Configurer le nom d’hôte, le réseau et le compte selon les paramètres du groupe. Si l’installateur affiche un écran noir, tester `nomodeset` sur la ligne du noyau au démarrage.

## Vérifications après redémarrage

```bash
pveversion
cat /proc/cmdline
lscpu
nproc
lsblk
ip -br address
```

## Questions de réflexion

1. `nomodeset` désactive la configuration graphique avancée du noyau au démarrage pour permettre l’utilisation d’un mode vidéo simple.
2. Un BIOS ancien peut exposer des tables ACPI incompatibles ou incomplètes. `acpi=off` peut aider à isoler ce problème, avec des effets possibles sur la gestion de l’énergie et la détection de matériel.
3. ACPI décrit le matériel et les fonctions d’énergie. APIC gère la distribution des interruptions aux processeurs.
4. `nolapic` désactive le contrôleur local des interruptions. Selon la plateforme, cela peut empêcher l’activation de plusieurs processeurs logiques.
5. `cat /proc/cmdline` affiche les paramètres réellement utilisés par le noyau.


## Bilan après redémarrage

Le rapport source documente l’installation de Proxmox VE 9.2 et 16 processeurs logiques détectés par `nproc`. Le rapport indique également que le paramètre `nomodeset` était actif au démarrage.

![Installation réussie](images/16-installation-reussie.jpg)

![Processeurs logiques détectés](images/18-nproc.jpg)

[README source](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/2.Proxmox/300153932)
### Captures de référence de l’installation Proxmox

#### Préparation et démarrage

![Serveur HP ProLiant DL360 G7](../300153605/images/01-serveur-hp-dl360-g7.jpg)

![Téléchargement de l’image ISO](../300153605/images/isodownload.jpeg)

![Initialisation du serveur](../300153605/images/powercalibration.jpeg)

![Menu de démarrage du serveur](../300153605/images/bootmenu.jpeg)

#### Configuration de l’installateur

![Menu de l’installateur Proxmox](../300153605/images/proxmoxboot.jpeg)

![Paramètre nomodeset dans GRUB](../300153605/images/grubnomodeset.jpeg)

![Chargement de l’installateur](../300153605/images/proxmoxstartup.jpeg)

![Conditions d’utilisation](../300153605/images/eula.jpeg)

![Sélection du disque d’installation](../300153605/images/defaultdiskselection.jpeg)

#### Installation et vérification

![Résumé de la configuration](../300153605/images/installationsummary.jpeg)

![Installation en cours](../300153605/images/installprogress.jpeg)

![Erreur rencontrée pendant une tentative](../300153605/images/installationfailed.jpeg)

![Installation réussie](../300153605/images/installsuccess.jpeg)

![Test de connectivité](../300153605/images/1.jpeg)
