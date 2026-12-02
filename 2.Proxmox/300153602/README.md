# Installation de Proxmox VE 9

Le laboratoire porte sur l’installation de Proxmox VE sur un serveur HP ProLiant DL360 G7. Il faut préparer une clé USB à partir de l’image ISO, démarrer sur la clé depuis le menu F11 et sélectionner le disque attribué. Le nom d’hôte, le réseau et le compte administrateur sont configurés selon les paramètres du groupe. Si l’installateur affiche un écran noir, on peut tester le paramètre `nomodeset` dans GRUB.

## Vérifications après le redémarrage

```bash
pveversion
cat /proc/cmdline
lscpu
nproc
lsblk
ip -br address
```

## Questions de réflexion

1. `nomodeset` désactive la configuration du mode graphique par le noyau au démarrage. Cela peut aider si l’installateur affiche un écran noir.
2. Un ancien BIOS peut avoir des tables ACPI incompatibles. `acpi=off` peut aider à identifier le problème, mais peut aussi affecter la gestion de l’énergie et la détection du matériel.
3. ACPI décrit la configuration du matériel et la gestion de l’énergie. APIC gère la distribution des interruptions aux processeurs.
4. `nolapic` désactive le contrôleur local d’interruptions. Selon la plateforme, cela peut empêcher l’utilisation de plusieurs processeurs logiques.
5. `cat /proc/cmdline` affiche les paramètres utilisés par le noyau lors du démarrage.

## Bilan de référence après le redémarrage

Le rapport de référence indique que Proxmox VE 9.2 a été installé, que `nproc` a affiché 16 processeurs logiques et que `nomodeset` était actif au démarrage.

![Installation réussie](images/16-installation-reussie.jpg)

![Processeurs logiques détectés](images/18-nproc.jpg)

[Consulter le rapport de référence](../300153932)

## Captures de référence de l’installation Proxmox

### Préparation et démarrage

![Serveur HP ProLiant DL360 G7](../300153605/images/01-serveur-hp-dl360-g7.jpg)

![Téléchargement de l’image ISO](../300153605/images/isodownload.jpeg)

![Initialisation du serveur](../300153605/images/powercalibration.jpeg)

![Menu de démarrage du serveur](../300153605/images/bootmenu.jpeg)

### Configuration de l’installateur

![Menu de l’installateur Proxmox](../300153605/images/proxmoxboot.jpeg)

![Paramètre nomodeset dans GRUB](../300153605/images/grubnomodeset.jpeg)

![Chargement de l’installateur](../300153605/images/proxmoxstartup.jpeg)

![Conditions d’utilisation](../300153605/images/eula.jpeg)

![Sélection du disque d’installation](../300153605/images/defaultdiskselection.jpeg)

### Installation et vérification

![Résumé de la configuration](../300153605/images/installationsummary.jpeg)

![Installation en cours](../300153605/images/installprogress.jpeg)

![Erreur rencontrée pendant une tentative](../300153605/images/installationfailed.jpeg)

![Installation réussie](../300153605/images/installsuccess.jpeg)

![Test de connectivité](../300153605/images/1.jpeg)
