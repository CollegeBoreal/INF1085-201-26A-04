# Remise en service d’un HP ProLiant DL360 G6

**Étudiant** — Kheloufi Noureddine  
**Matricule** — 300151753  
**Cours** — INF1085 – Administration Linux

## 1. Problème de départ

En classe, nous avons travaillé sur un serveur HP ProLiant DL360 G6 qui ne passait plus le POST après l’ajout d’un deuxième processeur. Le POST est l’autotest que le serveur effectue à la mise sous tension. Nous avons vérifié les composants qui pouvaient empêcher le démarrage, puis remonté le serveur pour voir jusqu’où il pouvait démarrer.

## 2. Démontage et vérification des composants

### Disques durs et contrôleur RAID

Nous avons retiré les disques de leurs baies à l’avant du serveur. Le retrait des disques permet de vérifier le démarrage matériel sans charger le système installé. Nous avons également retiré la carte du contrôleur RAID pour repérer le composant qui gère les disques.

![Disques durs retirés](images/IMG_2705.jpg)

*Figure 1 — Disques durs sortis de leurs baies.*

![Carte du contrôleur RAID retirée](images/carte-controleur-raid-retiree.jpg)

*Figure 2 — Carte du contrôleur RAID retirée pendant le démontage.*

### Processeurs et refroidissement

Après avoir ouvert le châssis, nous avons repéré les deux sockets, les ventilateurs et les emplacements mémoire. Nous avons retiré les dissipateurs pour accéder aux processeurs. Nous avons ensuite retiré et réinstallé les processeurs pour contrôler leur orientation et leur fixation. Avant de remettre le serveur sous tension, nous avons remonté les dissipateurs qui évacuent la chaleur des processeurs.

![Processeur retiré](images/processeur-retire.jpg)

*Figure 3 — Processeur retiré de son socket pour inspection.*

### Mémoire vive

Nous avons retiré plusieurs barrettes de RAM et vérifié leur placement au remontage. Chaque processeur est associé à des emplacements DIMM précis. Une barrette doit donc être placée dans un emplacement compatible avec la configuration des processeurs.

![Barrettes de mémoire retirées](images/barrettes-de-memoire-retirees.jpg)

*Figure 4 — Barrettes de mémoire retirées pendant le diagnostic.*

## 3. Remise sous tension et vérification dans le BIOS

Après le remontage, nous avons remis le serveur sous tension. L’écran HP ProLiant est apparu avec le message `Power and Thermal Calibration in Progress`, qui indique que le serveur a commencé sa séquence de démarrage.

![Écran de démarrage après remontage](images/ecran-de-demarrage-apres-remontage.jpg)

*Figure 5 — Écran de démarrage après le remontage du serveur.*

Nous avons accédé au BIOS et lancé son utilitaire de diagnostic mémoire. Il indiquait **65 536 MB** de mémoire configurée, soit **64 Gio**, et affichait des barrettes de **16 384 MB**. Le diagnostic était encore en cours au moment du relevé. La quantité affichée confirme la reconnaissance de la mémoire dans la configuration testée. Le résultat final du test reste à relever.

![Écran du BIOS](images/ecran-du-bios.jpg)

*Figure 6 — Accès à l’utilitaire de configuration du BIOS.*

## 4. Configuration du stockage en RAID 5

Au redémarrage, le contrôleur a affiché un avertissement lié au stockage. Nous avons ouvert l’utilitaire du **HP Smart Array P410i** pour vérifier les disques et préparer le volume qui allait accueillir Proxmox VE.

![Avertissement du contrôleur RAID](images/avertissement-du-controleur-raid.jpg)

*Figure 7 — Avertissement affiché par le contrôleur RAID au démarrage.*

Dans l’utilitaire, nous avons sélectionné **trois disques SAS de 146,8 Go** et choisi le **RAID 5**. La parité est répartie entre les disques et utilise l’équivalent de la capacité d’un disque. La capacité utile théorique est donc d’environ **293,6 Go**. Le RAID 5 permet au volume de continuer à fonctionner si un disque tombe en panne.

![Sélection des disques pour le RAID 5](images/selection-des-disques-pour-le-raid-5.jpg)

*Figure 8 — Sélection des disques dans l’utilitaire du contrôleur.*

Nous avons ensuite vérifié que le contrôleur affichait le volume logique en RAID 5. Ce volume a servi de support à l’installation de Proxmox VE.

![Validation du volume RAID 5](images/validation-du-volume-raid-5.jpg)

*Figure 9 — Écran de validation du volume logique RAID 5.*

## 5. Installation et démarrage de Proxmox VE

Une fois le stockage prêt, nous avons installé Proxmox VE sur le volume RAID. Le serveur a démarré sur Proxmox et nous avons accédé à la console locale. L’invite `root@server1:~#` indiquait qu’une session locale était ouverte. La console affichait aussi l’adresse d’administration `https://192.168.100.2:8006/`. L’accès à cette interface depuis un autre poste reste à vérifier.

## 6. Bilan du diagnostic

Le serveur a retrouvé l’affichage après le remontage, a reconnu la mémoire et a démarré jusqu’à la console de Proxmox VE. Plusieurs composants ayant été manipulés avant le redémarrage, la cause exacte de l’absence initiale de POST reste à déterminer.

Si la panne se reproduit, il faudra relever les voyants, les bips et le comportement des ventilateurs, puis mettre le serveur hors tension, le débrancher et appliquer les procédures antistatiques du laboratoire. L’essai comparatif consiste à confirmer le POST avec CPU1 seul, puis à installer CPU2 seul dans le même socket 1 avec la même barrette fonctionnelle dans l’emplacement recommandé. Si seul CPU2 échoue, il devient la cause la plus probable. Si les deux processeurs passent le POST, la vérification se poursuit sur les broches du socket 2 et le placement de la mémoire associée. Si une broche est cassée, il faudra comparer le coût du remplacement de la carte système avec un devis de réparation spécialisée.
