# Dépannage, validation matérielle et installation de Proxmox VE

**Étudiant** — Kheloufi Noureddine  
**Matricule** — 300151753  
**Cours** — INF1085 – Administration Linux  
**Serveur** — HP ProLiant DL360 G6

## 1. Situation de départ

En classe, nous avons travaillé sur un HP ProLiant DL360 G6 qui ne passait plus le POST après l’ajout d’un deuxième processeur. Le POST (*Power-On Self-Test*) est l’autotest que le serveur effectue à la mise sous tension pour initialiser et vérifier le matériel avant de charger le système d’exploitation.

Nous avons examiné les processeurs, leurs sockets et les barrettes de mémoire. Après le remontage, nous avons observé la séquence de démarrage, vérifié la mémoire dans le BIOS, préparé le stockage en RAID 5 et installé Proxmox VE.

## 2. Ouverture du serveur et retrait des disques

En ouvrant le capot, nous avons repéré les deux sockets de processeur, les emplacements DIMM, les ventilateurs et les connexions de la carte système. Les manipulations internes se font serveur arrêté et débranché, en suivant les procédures antistatiques du laboratoire.

Nous avons sorti les disques des baies avant pour observer le démarrage matériel indépendamment du système installé sur les disques.

![Disques retirés des baies avant du serveur](images/IMG_2705.jpg)

*Figure 1 — Disques retirés des baies avant du serveur.*

Nous avons aussi retiré la carte du contrôleur RAID pour identifier le composant qui gère le stockage. Au remontage, nous avons vérifié que le contrôleur reconnaissait les disques et présentait un volume logique.

![Carte du contrôleur RAID retirée](images/Carte%20contr%C3%B4leur%20RAID%20retir%C3%A9e.jpg)

*Figure 2 — Carte du contrôleur RAID après son retrait.*

## 3. Inspection des processeurs et remontage du refroidissement

Pour accéder aux processeurs, nous avons déposé les dissipateurs thermiques. Nous avons ensuite retiré les processeurs de leurs sockets pour contrôler leur orientation et leur position. Nous avons également examiné les broches des sockets à la recherche de dommages visibles.

![Processeur retiré de son socket](images/Processeur%20retir%C3%A9.jpg)

*Figure 3 — Processeur retiré après la dépose du dissipateur thermique.*

Nous avons remis les processeurs en place et vérifié leur fixation avant de remonter les dissipateurs et les ventilateurs. Les dissipateurs transfèrent la chaleur des processeurs, puis les ventilateurs l’évacuent hors du châssis.

## 4. Retrait et vérification des barrettes de mémoire

Nous avons retiré plusieurs barrettes pour vérifier leur disposition, puis nous les avons remises en place. Chaque emplacement DIMM est associé à un processeur. Pour un démarrage avec le premier processeur seul, il faut placer la barrette dans un emplacement associé à ce processeur et respecter l’ordre indiqué sur le schéma de peuplement du serveur.

![Barrettes de mémoire retirées](images/Barrettes%20de%20m%C3%A9moire%20retir%C3%A9es.jpg)

*Figure 4 — Barrettes de mémoire retirées pendant les vérifications.*

Pour isoler un problème de mémoire, on peut partir d’une configuration minimale avec une barrette fonctionnelle, puis réintroduire les autres barrettes une à une. Si le comportement change après un ajout, on peut tester la barrette et l’emplacement concernés.

## 5. Remise sous tension et diagnostic mémoire

Une fois les composants remontés, nous avons remis le serveur sous tension. L’écran HP ProLiant a affiché `Power and Thermal Calibration in Progress`, indiquant que le serveur avait commencé à initialiser son matériel. Le chargement ultérieur de Proxmox VE a confirmé que le démarrage avait progressé au-delà du POST.

![Écran de démarrage après remontage](images/%C3%89cran%20de%20d%C3%A9marrage%20apr%C3%A8s%20remontage.jpg)

*Figure 5 — Écran de démarrage du HP ProLiant après le remontage.*

Nous avons accédé au BIOS et lancé l’utilitaire **BIOS Memory Diagnostic**. Il affichait des barrettes de **16 384 Mo** et un total configuré de **65 536 Mo**, soit **64 Go de RAM**. Le diagnostic était encore en cours au moment du relevé. Son résultat final reste à relever.

![Écran du BIOS](images/%C3%89cran%20du%20BIOS.jpg)

*Figure 6 — Écran de l’utilitaire de configuration du BIOS.*

## 6. Vérification et configuration du stockage en RAID 5

Pendant le démarrage, le contrôleur de stockage a affiché un avertissement. Nous avons ouvert l’utilitaire du **HP Smart Array P410i** pour vérifier la configuration après la remise en place des disques.

![Avertissement du contrôleur RAID](images/Avertissement%20du%20contr%C3%B4leur%20RAID.jpg)

*Figure 7 — Avertissement du contrôleur RAID au démarrage.*

Nous avons sélectionné trois disques SAS de **146,8 Go** chacun et choisi le **RAID 5** pour créer le volume destiné à Proxmox VE. Les données et la parité sont réparties sur les disques. L’équivalent de la capacité d’un disque sert à la parité, ce qui permet au volume de tolérer la panne d’un disque. La capacité utile théorique est d’environ **293,6 Go**, soit `(3 − 1) × 146,8 Go`.

![Sélection des disques pour le RAID 5](images/S%C3%A9lection%20des%20disques%20pour%20le%20RAID%205.jpg)

*Figure 8 — Sélection des trois disques dans l’utilitaire du contrôleur.*

Après la configuration, nous avons vérifié que le contrôleur présentait un volume logique en RAID 5. Ce volume a servi de destination à l’installation de Proxmox VE.

![Validation du volume RAID 5](images/Validation%20du%20volume%20RAID%205.jpg)

*Figure 9 — Volume logique RAID 5 dans l’utilitaire du contrôleur.*

## 7. Installation et démarrage de Proxmox VE

Après la préparation du volume, nous avons installé Proxmox VE et démarré le serveur sur le système installé. La console a affiché `Welcome to the Proxmox Virtual Environment`, puis l’invite `root@server1:~#`. Nous avons ainsi confirmé l’accès à une session locale sur le serveur.

La console affichait l’adresse d’administration `https://192.168.100.2:8006/`. Pour confirmer l’accès Web, il reste à ouvrir cette adresse depuis un autre poste relié au même réseau de laboratoire.

## 8. Résultats et analyse du problème de démarrage

| Élément vérifié | Résultat |
| --- | --- |
| Processeurs et sockets | Processeurs retirés puis réinstallés. Positionnement et fixation contrôlés. |
| Refroidissement | Dissipateurs et ventilateurs remis en place avant la mise sous tension. |
| Mémoire | 64 Go reconnus par le BIOS. Diagnostic encore en cours au moment du relevé. |
| Séquence de démarrage | Calibration thermique, accès au BIOS et chargement de Proxmox VE. |
| Stockage | Trois disques SAS regroupés dans un volume logique RAID 5. |
| Proxmox VE | Accès à la console locale confirmé. Accès Web à vérifier. |

Le serveur a redémarré après le remontage. Comme plusieurs composants ont été manipulés avant cet essai, la cause précise de l’absence initiale de POST reste à déterminer.

Si la panne se reproduit, il faudra relever les voyants, les bips et le comportement des ventilateurs, puis arrêter et débrancher le serveur avant de modifier la configuration. Pour isoler la panne, on pourra tester chaque processeur séparément dans le premier socket, avec la même barrette fonctionnelle dans le même emplacement DIMM recommandé.

- Si le premier processeur passe le POST et que le deuxième échoue dans les mêmes conditions, le deuxième processeur devient le principal suspect.
- Si les deux processeurs passent le POST dans le premier socket, il faudra inspecter le deuxième socket et vérifier le placement des barrettes associées au deuxième processeur.
- Si une broche est endommagée, on pourra comparer le coût du remplacement de la carte système avec un devis de réparation spécialisée du socket.

## Conclusion

Nous avons démonté et remonté le serveur, vérifié la mémoire reconnue par le BIOS, configuré un volume RAID 5 et démarré Proxmox VE. L’accès à la console locale a confirmé le démarrage du système après le remontage. Pour terminer la validation, il reste à relever le résultat final du diagnostic mémoire et à vérifier l’accès Web à Proxmox VE depuis un autre poste.
