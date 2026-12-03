# INF1085 — Installation de Proxmox VE 9.2

**Étudiant** — Noureddine Kheloufi  
**Numéro étudiant** — 300151753  
**Groupe** — 2  
**Session** — Automne 2026

## 1. Objectif et matériel

L’objectif du laboratoire était d’installer Proxmox VE sur un serveur physique
afin de le préparer à héberger des machines virtuelles. Nous avons utilisé
un serveur HP ProLiant DL360 G7 et une clé USB contenant l’image ISO
de Proxmox VE 9.2.

![HP ProLiant DL360 G7 avec la clé USB branchée](images/2.jpeg)

*Figure 1 — Serveur et clé USB d’installation.*

Au démarrage, le serveur effectue une calibration thermique et électrique.

![Calibration au démarrage du serveur HP](images/1.jpeg)

*Figure 2 — Calibration au démarrage.*

Le BIOS P68 détecte deux processeurs Intel Xeon E5540 à 2,53 GHz,
huit cœurs physiques actifs et l’Hyper-Threading activé. Il affiche
également un avertissement concernant l’alimentation de la baie 1.

![BIOS montrant les deux processeurs et les huit cœurs](images/3.jpeg)

*Figure 3 — Processeurs détectés et avertissement d’alimentation.*

## 2. Démarrage de l’installateur

Dans le menu de démarrage du serveur, nous avons choisi l’option
**3 — One Time Boot to USB DriveKey** pour démarrer une seule fois
sur la clé USB.

![Menu de démarrage ponctuel sur la clé USB](images/4.jpeg)

*Figure 4 — Sélection du démarrage sur USB.*

Le menu de Proxmox VE 9.2 propose plusieurs modes d’installation.
Nous avons utilisé l’entrée **Install Proxmox VE (Graphical)**.

![Menu d’installation de Proxmox VE 9.2](images/5.jpeg)

*Figure 5 — Choix du mode d’installation.*

La touche `e` permet de modifier l’entrée dans GRUB. La capture montre
les paramètres `nomodeset acpi=off` ajoutés à la ligne du noyau.
`nomodeset` empêche les pilotes graphiques de changer le mode vidéo.
`acpi=off` désactive ACPI. La combinaison `Ctrl+X` permet de démarrer
avec ces paramètres pour cet essai.

![Édition de GRUB avec nomodeset et acpi=off](images/8.png)

*Figure 6 — Modification temporaire des paramètres du noyau.*

## 3. Installation et choix du disque

L’installateur graphique présente d’abord le contrat de licence.
Après cette étape, il faut choisir le disque sur lequel Proxmox
sera installé.

![Contrat de licence dans l’installateur graphique](images/6.jpeg)

*Figure 7 — Contrat de licence.*

L’installateur affiche un SSD NVMe de 953,87 Gio et un volume
logique de 273,40 Gio. La capture montre la sélection du volume
logique `/dev/sda` de 273,40 Gio. Ce choix doit être vérifié
puisque l’installation efface les données du disque cible.

![Volume logique de 273,40 Gio sélectionné](images/7.jpeg)

*Figure 8 — Sélection du disque cible.*

L’étape suivante consiste à définir le mot de passe du compte
administrateur `root` et à saisir un courriel pour les notifications.

## 4. Configuration du réseau de gestion

Le tableau reprend les valeurs affichées dans l’installateur.

| Paramètre | Valeur affichée |
| --- | --- |
| Interface de gestion | `nic0` (pilote `bnx2`) |
| Nom d’hôte | `server1.labinfo.local` |
| Adresse IPv4 | `192.168.100.2/24` |
| Passerelle | `192.168.100.1` |
| Serveur DNS | `192.168.100.1` |

![Paramètres du réseau de gestion dans l’installateur](images/10.png)

*Figure 9 — Configuration réseau avant la confirmation.*

Avec cette configuration, l’adresse de gestion prévue est
`https://192.168.100.2:8006`. L’adresse active peut être vérifiée
à la console après le redémarrage.

## 5. Vérifications après l’installation

| Commande | Vérification |
| --- | --- |
| `pveversion` | Version installée de Proxmox VE |
| `cat /proc/cmdline` | Paramètres réellement utilisés par le noyau |
| `lscpu` et `nproc` | Sockets, cœurs et processeurs logiques disponibles |
| `lsblk` | Disques et partitions détectés |
| `ip -br addr` | Adresse IP active du serveur |

Avec les huit cœurs physiques et l’Hyper-Threading affichés dans
le BIOS, le résultat attendu sous Linux est de seize processeurs
logiques. Les commandes `lscpu` et `nproc` permettent de le confirmer.

## 6. Questions de réflexion

1. **À quoi sert `nomodeset` ?** Il empêche les pilotes graphiques
   de changer le mode vidéo pendant le démarrage. Il peut aider à
   contourner un écran noir.
2. **Pourquoi essayer `acpi=off` sur un ancien BIOS ?** Un essai
   temporaire permet de vérifier si les tables ACPI contribuent
   à un blocage au démarrage.
3. **Quelle est la différence entre ACPI et APIC ?** ACPI fournit
   des informations sur le matériel et la gestion de l’énergie.
   APIC dirige les interruptions vers les processeurs.
4. **Pourquoi `nolapic` peut-il réduire le nombre de processeurs
   visibles ?** Désactiver l’APIC local peut empêcher le noyau
   de mettre en service les autres processeurs logiques.
5. **Comment vérifier les paramètres de démarrage utilisés ?**
   La commande `cat /proc/cmdline` affiche les paramètres transmis
   au noyau en cours d’exécution.

## Conclusion

Ce laboratoire m’a permis de suivre l’installation de Proxmox VE 9.2
sur un serveur physique, depuis le démarrage sur la clé USB jusqu’à
la configuration du réseau de gestion. J’ai appris à modifier les
options de démarrage dans GRUB et à distinguer les informations
affichées par le BIOS des résultats à vérifier sous Linux.
