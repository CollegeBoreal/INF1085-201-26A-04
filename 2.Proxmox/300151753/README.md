# INF1085 — Installation de Proxmox VE 9.2 sur un HP ProLiant DL360 G7

**Étudiant** — Noureddine Kheloufi  
**Numéro étudiant** — 300151753  
**Session** — Automne 2026

## 1. Objectif et matériel

L’objectif du laboratoire était d’installer Proxmox VE sur un serveur physique afin de le préparer à héberger des machines virtuelles. Notre serveur est le HP ProLiant DL360 G7 de la deuxième ligne du tableau d’attribution.

| Élément | Valeur |
| --- | --- |
| Position | `2-33` |
| Numéro de série | `CZJ2030LYF` |
| Clé USB d’installation | `S35` |
| Disque NVMe | Présent |
| Adresse IP attribuée | `10.7.236.238` |

![HP ProLiant DL360 G7 avec la clé USB branchée](images/2.jpeg)

*Figure 1 — Serveur et clé USB d’installation.*

Au démarrage, le serveur a effectué une calibration thermique et électrique.

![Calibration au démarrage du serveur](images/1.jpeg)

*Figure 2 — Calibration au démarrage du serveur.*

Le BIOS affiche les processeurs détectés et les informations matérielles du serveur.

![Informations matérielles affichées par le BIOS](images/3.jpeg)

*Figure 3 — Écran du BIOS.*

## 2. Démarrage de l’installateur

Dans le menu de démarrage du serveur, nous avons choisi **3 — One Time Boot to USB DriveKey** pour démarrer sur la clé USB.

![Menu de démarrage du serveur](images/4.jpeg)

*Figure 4 — Sélection du démarrage sur la clé USB.*

Dans le menu de Proxmox VE 9.2, nous avons sélectionné **Install Proxmox VE (Graphical)**.

![Menu d’installation de Proxmox VE 9.2](images/5.jpeg)

*Figure 5 — Sélection du mode d’installation graphique.*

Dans GRUB, la touche `e` permet de modifier temporairement les paramètres de démarrage. La capture de l’essai montre `nomodeset` et `acpi=off` sur la ligne du noyau. La combinaison `Ctrl+X` lance le démarrage avec les paramètres affichés.

![Édition des paramètres de démarrage dans GRUB](images/8.png)

*Figure 6 — Modification temporaire des paramètres du noyau dans GRUB.*

## 3. Licence, disque et compte administrateur

Nous avons accepté le contrat de licence de Proxmox VE.

![Contrat de licence de Proxmox VE](images/6.jpeg)

*Figure 7 — Contrat de licence de l’installateur.*

La capture de l’installateur montre le volume logique `/dev/sda` de **273,40 Gio** sélectionné comme disque cible.

![Sélection du volume logique de 273,40 Gio](images/7.jpeg)

*Figure 8 — Sélection du disque d’installation `/dev/sda`.*

L’installateur demande ensuite de définir le mot de passe du compte administrateur `root` et de saisir une adresse courriel pour les notifications.

## 4. Configuration du réseau de gestion

| Paramètre | Valeur |
| --- | --- |
| Interface de gestion affichée dans l’installateur | `nic0` (pilote `bnx2`) |
| Nom d’hôte proposé | `server238.labinfo.local` |
| Adresse IPv4 du serveur | `10.7.236.238/23` |
| Masque de sous-réseau | `255.255.254.0` |
| Réseau | `10.7.236.0/23` |
| Passerelle par défaut | `10.7.237.1` |
| Serveur DNS | `8.8.8.8` |

Dans l’installateur, l’adresse à saisir est `10.7.236.238` et le préfixe est `23`. Ce préfixe place le serveur et sa passerelle dans le même sous-réseau.

## 5. Installation et vérifications

Après avoir vérifié les paramètres dans l’écran récapitulatif, on peut lancer l’installation. Après le redémarrage, l’adresse de gestion attendue est [https://10.7.236.238:8006/](https://10.7.236.238:8006/).

| Commande | Vérification |
| --- | --- |
| `pveversion` | Version installée de Proxmox VE |
| `ip -br addr` | Adresse active `10.7.236.238/23` |
| `ip route` | Route par défaut via `10.7.237.1` |
| `ping -c 4 10.7.237.1` | Connectivité vers la passerelle |
| `ping -c 4 8.8.8.8` | Connectivité IP vers une adresse externe |
| `getent hosts debian.org` | Résolution d’un nom de domaine |
| `lsblk` | Disques et partitions détectés |

## 6. Questions de réflexion

1. **À quoi sert `nomodeset` ?** Il empêche le noyau de changer le mode d’affichage pendant le démarrage. Il peut aider si l’écran reste noir au lancement de l’installateur.
2. **Pourquoi essayer `acpi=off` sur un ancien serveur ?** Ce paramètre désactive ACPI. Un essai temporaire peut aider à déterminer si ACPI contribue à un blocage au démarrage.
3. **Quelle est la différence entre ACPI et APIC ?** ACPI fournit au système des informations sur le matériel et participe à la gestion de l’énergie. APIC gère la distribution des interruptions aux processeurs.
4. **Pourquoi `nolapic` peut-il réduire le nombre de processeurs visibles ?** Désactiver l’APIC local peut empêcher le noyau de démarrer des processeurs logiques supplémentaires.
5. **Comment vérifier les paramètres de démarrage utilisés ?** La commande `cat /proc/cmdline` affiche les paramètres transmis au noyau en cours d’exécution.

## Conclusion

Ce laboratoire m’a permis de suivre les étapes d’installation de Proxmox VE sur le HP ProLiant DL360 G7 à la position `2-33`. L’adresse de gestion attribuée au serveur est `10.7.236.238/23`, avec `10.7.237.1` comme passerelle et `8.8.8.8` comme serveur DNS. Après le redémarrage, les vérifications permettent de confirmer la configuration réseau et l’accès à l’interface Web.
