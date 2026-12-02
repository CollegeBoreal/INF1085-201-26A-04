# Dépannage, validation matérielle et installation de Proxmox VE

**Étudiant** — Kheloufi Noureddine  
**Matricule** — 300151753  
**Cours** — INF1085 – Administration Linux  
**Serveur** — HP ProLiant DL360 G6

## 1. Situation de départ

En classe, nous avons travaillé sur un HP ProLiant DL360 G6 qui ne passait plus le POST après l’ajout d’un deuxième processeur. Le POST est l’autotest que le serveur effectue à la mise sous tension pour initialiser et vérifier le matériel avant de charger le système d’exploitation.

Nous avons commencé par examiner les éléments liés au problème de démarrage, notamment les processeurs, leurs sockets et les barrettes de mémoire. Après le remontage, nous avons observé la séquence de démarrage, vérifié la mémoire dans le BIOS, préparé le stockage en RAID 5 et installé Proxmox VE.

## 2. Ouverture du serveur et retrait des disques

En ouvrant le capot, nous avons repéré les deux sockets de processeur, les rangées d’emplacements DIMM, les ventilateurs et les connexions de la carte système. Les manipulations internes se font serveur arrêté et débranché, en suivant les procédures antistatiques du laboratoire.

Nous avons sorti les disques de leurs baies à l’avant du châssis. Ce retrait temporaire permet d’observer le démarrage matériel sans que le serveur tente de charger un système depuis les disques. Nous avons aussi retiré la carte du contrôleur RAID pour repérer le composant qui gère le stockage. Au remontage, il faut vérifier que le contrôleur retrouve les disques et le volume logique.

![Disques durs retirés](images/IMG_2705.jpg)

*Figure 1 — Disques retirés des baies avant du serveur.*

![Carte du contrôleur RAID retirée](<images/Carte contrôleur RAID retirée.jpg>)

*Figure 2 — Carte du contrôleur RAID après son retrait.*

## 3. Inspection des processeurs et remontage du refroidissement

Pour accéder aux processeurs, nous avons déposé les dissipateurs thermiques. Nous avons ensuite retiré les processeurs de leurs sockets afin de contrôler leur orientation et leur position. L’ouverture des sockets permettait aussi d’examiner les broches et de rechercher un dommage visible.

Nous avons remis les processeurs en place et vérifié leur fixation avant de remonter les dissipateurs. Nous avons également remis les ventilateurs en place. Les dissipateurs transfèrent la chaleur des processeurs et les ventilateurs évacuent cette chaleur hors du châssis. Ces éléments doivent être en place avant la mise sous tension.

![Processeur retiré](<images/Processeur retiré.jpg>)

*Figure 3 — Processeur retiré après la dépose du dissipateur thermique.*

## 4. Retrait et vérification des barrettes de mémoire

Nous avons retiré plusieurs barrettes pour vérifier leur disposition, puis nous les avons remises en place. Le placement compte parce que les emplacements DIMM sont associés à un processeur. Pour un démarrage avec CPU1 seul, il faut placer la barrette dans un emplacement associé à CPU1 et respecter l’ordre indiqué sur le schéma de peuplement du serveur.

La démarche progressive consiste à partir d’une configuration minimale avec une barrette fonctionnelle, puis à réintroduire les autres barrettes par étapes. Si le comportement change après l’ajout d’une barrette, on peut reprendre le test pour examiner la barrette et l’emplacement concernés.

![Barrettes de mémoire retirées](<images/Barrettes de mémoire retirées.jpg>)

*Figure 4 — Barrettes de mémoire retirées pendant les vérifications.*

## 5. Remise sous tension et diagnostic mémoire

Une fois les composants remontés, nous avons remis le serveur sous tension. L’écran HP ProLiant a affiché le message `Power and Thermal Calibration in Progress`. À ce stade, le serveur avait commencé l’initialisation du matériel et la calibration thermique. Le chargement de Proxmox VE, plus tard dans le laboratoire, confirme que le démarrage a progressé au-delà du POST.

![Écran de démarrage après remontage](<images/Écran de démarrage après remontage.jpg>)

*Figure 5 — Écran de démarrage du HP ProLiant après le remontage.*

Nous avons accédé au BIOS et lancé l’utilitaire **BIOS Memory Diagnostic**. Il affichait des barrettes de **16 384 MB** et un total configuré de **65 536 MB**, soit environ **64 Go**. Le BIOS reconnaissait donc la mémoire de la configuration testée. Le diagnostic était encore en cours au moment du relevé, et son résultat final reste à relever.

![Écran du BIOS](<images/Écran du BIOS.jpg>)

*Figure 6 — Écran de l’utilitaire de configuration du BIOS.*

## 6. Vérification et configuration du stockage en RAID 5

Pendant le démarrage, le contrôleur de stockage a affiché un avertissement. Nous avons ouvert l’utilitaire du **HP Smart Array P410i** pour vérifier la configuration après la remise en place des disques.

![Avertissement du contrôleur RAID](<images/Avertissement du contrôleur RAID.jpg>)

*Figure 7 — Avertissement du contrôleur RAID au démarrage.*

Nous avons sélectionné **trois disques SAS de 146,8 Go chacun** et choisi le **RAID 5** pour créer le volume destiné à Proxmox VE. Ce niveau de RAID répartit les données et la parité sur les disques. L’équivalent d’un disque est consacré à la parité, ce qui permet au volume de tolérer la panne d’un disque. La capacité utile théorique est d’environ **293,6 Go**, soit `(3 − 1) × 146,8 Go`.

![Sélection des disques pour le RAID 5](<images/Sélection des disques pour le RAID 5.jpg>)

*Figure 8 — Sélection des trois disques dans l’utilitaire du contrôleur.*

Après la configuration, nous avons vérifié que le contrôleur présentait un volume logique en **RAID 5**. C’est ce volume que le programme d’installation de Proxmox pouvait utiliser comme disque de destination.

![Validation du volume RAID 5](<images/Validation du volume RAID 5.jpg>)

*Figure 9 — Affichage du volume logique RAID 5 dans l’utilitaire du contrôleur.*

## 7. Installation et démarrage de Proxmox VE

Après la préparation du volume, nous avons installé **Proxmox VE** et démarré le serveur sur le système installé. La console a affiché le message `Welcome to the Proxmox Virtual Environment`, puis l’invite `root@server1:~#`. Nous avions donc accès à une session locale sur le serveur.

La console affichait également l’adresse d’administration `https://192.168.100.2:8006/`. Pour confirmer l’accès Web, il reste à ouvrir cette adresse depuis un autre poste relié au réseau du laboratoire.

## 8. Résultats et analyse du problème de démarrage

| Élément vérifié | Résultat |
| --- | --- |
| Processeurs et sockets | Processeurs retirés puis réinstallés. Positionnement et fixation contrôlés. |
| Refroidissement | Dissipateurs et ventilateurs remis en place avant le démarrage. |
| Mémoire | 65 536 MB reconnus par le BIOS. Diagnostic encore en cours au moment du relevé. |
| Séquence de démarrage | Écran HP ProLiant, calibration thermique, accès au BIOS et chargement de Proxmox VE. |
| Stockage | Trois disques SAS regroupés en un volume logique RAID 5. |
| Proxmox VE | Session locale ouverte. Accès Web à vérifier depuis un autre poste. |

Le serveur a redémarré après le remontage. Comme plusieurs composants ont été manipulés avant cet essai, la cause précise de l’absence initiale de POST reste à déterminer.

Si la panne se reproduit, il faudra relever les voyants, les bips et le comportement des ventilateurs, puis mettre le serveur hors tension et le débrancher avant de modifier la configuration. Pour isoler la panne, il faudra confirmer le POST avec **CPU1 seul dans le socket 1**, puis essayer **CPU2 seul dans le même socket**, avec la même barrette fonctionnelle dans le même emplacement DIMM recommandé.

- Si CPU1 passe le POST et que CPU2 échoue, CPU2 devient la cause la plus probable.
- Si les deux passent le POST dans le socket 1, il faut inspecter les broches du socket 2 et vérifier le placement des barrettes associées à CPU2.
- Si une broche est cassée, il faut comparer le prix total du remplacement de la carte système avec un devis de réparation spécialisée du socket.

## Conclusion

Nous avons démonté et remonté le serveur, vérifié la mémoire dans le BIOS, configuré le stockage et démarré Proxmox VE. Le résultat principal du laboratoire est l’accès à la console locale après le remontage. Pour compléter la validation, il reste à relever le résultat final du test mémoire et à vérifier l’accès Web à Proxmox depuis un autre poste.
