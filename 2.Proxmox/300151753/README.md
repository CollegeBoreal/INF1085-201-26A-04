# INF1085 — Installation de Proxmox VE 9.2

**Étudiant** — Noureddine Kheloufi  
**Numéro étudiant** — 300151753  
**Groupe** — 2  
**Session** — Automne 2026

## 1. Objectif et matériel

L’objectif du laboratoire était d’installer Proxmox VE sur un serveur physique pour y héberger des machines virtuelles. Nous avons utilisé le serveur HP ProLiant DL360 G7 nommé `server237` et une clé USB contenant l’image ISO de Proxmox VE 9.2.

![Serveur HP ProLiant DL360 G7 avec la clé USB branchée](images/2.jpeg)

*Figure 1 — Serveur du groupe et clé USB d’installation.*

Au démarrage, le serveur a effectué une calibration thermique et électrique.

![Écran de calibration au démarrage du serveur](images/1.jpeg)

*Figure 2 — Calibration au démarrage du serveur.*

Le BIOS P68 affichait deux processeurs Intel Xeon E5540 à 2,53 GHz, huit cœurs physiques actifs et l’Hyper-Threading activé. Il signalait également un avertissement concernant l’alimentation de la baie 1.

![Écran du BIOS avec les processeurs détectés](images/3.jpeg)

*Figure 3 — Processeurs détectés et avertissement d’alimentation.*

## 2. Démarrage de l’installateur

Dans le menu de démarrage du serveur, nous avons choisi **3 — One Time Boot to USB DriveKey** pour démarrer sur la clé USB.

![Menu de démarrage du serveur](images/4.jpeg)

*Figure 4 — Sélection du démarrage sur la clé USB.*

Dans le menu de Proxmox VE 9.2, nous avons sélectionné **Install Proxmox VE (Graphical)**.

![Menu de l’installateur Proxmox VE 9.2](images/5.jpeg)

*Figure 5 — Sélection du mode d’installation graphique.*

Nous avons modifié la ligne de démarrage dans GRUB pour ajouter `nomodeset`, puis appuyé sur `Ctrl+X` pour lancer l’installateur. Le paramètre `nomodeset` empêche la modification du mode d’affichage par les pilotes graphiques du noyau pendant le démarrage.

![Paramètre nomodeset dans GRUB](../300151834/images/figure2.jpeg)

*Figure 6 — Ajout du paramètre `nomodeset` dans GRUB. Capture du rapport d’Amirouche Lounaci.*

## 3. Licence, disque et compte administrateur

Nous avons accepté le contrat de licence de Proxmox VE.

![Contrat de licence de Proxmox VE](images/6.jpeg)

*Figure 7 — Contrat de licence de l’installateur.*

Nous avons sélectionné le volume logique `/dev/sda`, d’une capacité de **273,40 Gio**, comme disque d’installation. Le système de fichiers retenu était `ext4`.

![Sélection du volume logique de 273,40 Gio](images/7.jpeg)

*Figure 8 — Sélection du disque d’installation `/dev/sda`.*

Dans l’installateur, nous avons défini le mot de passe du compte administrateur `root` et saisi une adresse courriel pour les notifications.

## 4. Configuration du réseau de gestion

| Paramètre | Valeur utilisée |
| --- | --- |
| Interface de gestion | `nic0` (pilote `bnx2`) |
| Adresse MAC de l’interface | `3c:d9:2b:ec:fb:a4` |
| Nom d’hôte complet | `server237.labinfo.local` |
| Adresse IPv4 | `10.7.236.237/23` |
| Masque de sous-réseau | `255.255.254.0` |
| Passerelle par défaut | `10.7.237.1` |
| Serveur DNS | `8.8.8.8` |
| Option « Pin network interface names » | Cochée |

Le préfixe `/23` place le serveur et sa passerelle dans le même sous-réseau, `10.7.236.0/23`.

![Configuration réseau de server237 dans l’installateur Proxmox](../300151834/images/figure4.jpeg)

*Figure 9 — Configuration du réseau de gestion de `server237`. Capture du rapport d’Amirouche Lounaci.*

## 5. Installation et validation

L’écran récapitulatif indiquait **Canada** comme pays, **`America/Toronto`** comme fuseau horaire et **`en-us`** comme disposition du clavier. Le redémarrage automatique était activé.

![Résumé des paramètres avant l’installation](../300151834/images/figure7.jpeg)

*Figure 10 — Résumé des choix d’installation. Capture du rapport d’Amirouche Lounaci.*

Pendant l’installation, Proxmox a détecté un ancien groupe de volumes `pve` sur le disque NVMe et l’a renommé `pve-OLD-810787F6`. Après le redémarrage, la console a affiché l’adresse de gestion. [Interface Web de Proxmox](https://10.7.236.237:8006/)

![Console Proxmox VE après le redémarrage](../300151834/images/figure8.jpeg)

*Figure 11 — Adresse de l’interface Web affichée à la console. Capture du rapport d’Amirouche Lounaci.*

Les tests de connectivité rapportés par le groupe ont donné les résultats suivants.

| Destination du `ping` | Paquets transmis | Paquets reçus | Perte |
| --- | ---: | ---: | ---: |
| Passerelle `10.7.237.1` | 12 | 12 | 0 % |
| Adresse externe `8.8.8.8` | 4 | 4 | 0 % |

Les deux destinations répondaient au moment du laboratoire. Ces tests vérifient la connectivité IP. La résolution DNS se vérifie avec une requête portant sur un nom de domaine.

![Tests ping vers la passerelle et vers 8.8.8.8](../300151834/images/figure9.jpeg)

*Figure 12 — Tests de connectivité vers la passerelle et `8.8.8.8`, avec 0 % de perte. Capture du rapport d’Amirouche Lounaci.*

## 6. Questions de réflexion

1. **À quoi sert `nomodeset` ?** Il empêche les pilotes graphiques du noyau de changer le mode d’affichage au démarrage. Il peut aider lorsque l’écran devient noir au lancement de l’installateur.
2. **Pourquoi essayer `acpi=off` sur un ancien BIOS ?** Ce paramètre désactive ACPI. Un essai temporaire peut aider à déterminer si la gestion ACPI contribue à un blocage au démarrage.
3. **Quelle est la différence entre ACPI et APIC ?** ACPI fournit au système des informations sur le matériel et participe à la gestion de l’énergie. APIC gère la distribution des interruptions aux processeurs.
4. **Pourquoi `nolapic` peut-il réduire le nombre de processeurs visibles ?** Désactiver l’APIC local peut empêcher le noyau de démarrer des processeurs logiques supplémentaires.
5. **Comment vérifier les paramètres de démarrage utilisés ?** La commande `cat /proc/cmdline` affiche les paramètres transmis au noyau en cours d’exécution.

## Conclusion

Nous avons installé Proxmox VE 9.2 sur `server237`, configuré le réseau de gestion et vérifié que le serveur pouvait joindre sa passerelle ainsi que l’adresse externe `8.8.8.8`. L’interface Web permet d’administrer la plateforme et de créer des machines virtuelles.
