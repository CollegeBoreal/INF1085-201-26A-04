# Installation de Proxmox VE 9 sur un HP ProLiant DL360 G7

## Procédure

1. Préparer une clé USB avec l’image ISO de Proxmox VE 9.
2. Démarrer sur la clé depuis le menu F11. Si l’installation affiche un écran noir, utiliser temporairement le paramètre noyau `nomodeset`.
3. Choisir le disque système et renseigner le nom d’hôte ainsi que les paramètres réseau attribués au groupe.
4. Après redémarrage, vérifier la version, les paramètres du noyau, les processeurs, la mémoire, les disques et le réseau.

## Photos du démarrage

![Serveur DL360 G7 et clé USB d’installation](https://github.com/CollegeBoreal/INF1085-201-26A-04/raw/main/2.Proxmox/300145955/images/01-serveur-dl360-g7-cle-usb.jpeg)

![POST affichant la mémoire et les processeurs](https://github.com/CollegeBoreal/INF1085-201-26A-04/raw/main/2.Proxmox/300145955/images/03-post-64go-2cpu.jpeg)

## Commandes de vérification

```bash
pveversion
cat /proc/cmdline
lscpu
nproc
cat /sys/devices/system/cpu/online
lsmem
lsblk
lspci
ip -br addr
ip route
```

Deux processeurs de quatre cœurs avec deux fils par cœur donnent huit cœurs physiques et seize processeurs logiques. La photo du POST illustre le démarrage matériel. La détection des processeurs par Linux et l’accès à Proxmox restent à confirmer avec les commandes ci-dessus.

## Questions de réflexion

1. `nomodeset` empêche le noyau d’activer le changement de mode graphique avancé au démarrage.
2. Un ancien BIOS peut fournir des tables ACPI incompatibles. `acpi=off` peut aider au diagnostic, mais il peut aussi perturber la détection du matériel et la gestion de l’énergie.
3. ACPI fournit des informations sur le matériel et l’alimentation. APIC distribue les interruptions.
4. Désactiver l’APIC local avec `nolapic` peut empêcher l’activation de plusieurs processeurs logiques.
5. `cat /proc/cmdline` affiche les paramètres effectivement utilisés au démarrage.

[Énoncé du cours](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/2.Proxmox)
