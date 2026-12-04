# INF1085 — Dépannage, validation matérielle et installation de Proxmox VE

**Étudiant** — Noureddine Kheloufi  
**Matricule** — 300151753  
**Cours** — INF1085 – Administration Linux  
**Serveur du diagnostic** — HP ProLiant DL360 G6

## 1. Situation de départ

Nous avons travaillé sur un serveur HP ProLiant DL360 G6 qui ne terminait plus son POST après l’ajout d’un deuxième processeur. Le POST (*Power-On Self-Test*) est l’autotest qui vérifie les principaux composants à la mise sous tension, avant le chargement du système d’exploitation.

Nous avons examiné les processeurs, leurs sockets et les barrettes de mémoire. Après le remontage, nous avons vérifié la séquence de démarrage et la mémoire dans le BIOS, préparé le stockage en RAID 5, puis démarré Proxmox VE.

## 2. Photos du diagnostic matériel

Les trois photos ci-dessous proviennent de `README (3).md`, où elles sont regroupées au début du rapport.

![Photo 1 du diagnostic matériel](https://github.com/user-attachments/assets/30f449b0-4e14-4d16-8e4e-7e154c7e3790)

![Photo 2 du diagnostic matériel](https://github.com/user-attachments/assets/c6b993bb-def1-4a59-831f-e4d259eea4bf)

![Photo 3 du diagnostic matériel](https://github.com/user-attachments/assets/bdea7d88-0e1d-4d52-934e-318bdde2774f)

## 3. Ouverture du serveur et inspection des composants

Après avoir arrêté et débranché le serveur, nous avons ouvert le capot pour repérer les sockets des processeurs, les emplacements DIMM, les ventilateurs et les connexions de la carte système.

Nous avons retiré les disques des baies avant pour observer le démarrage matériel indépendamment du système installé sur le stockage. Nous avons également retiré la carte du contrôleur RAID pour identifier le composant chargé de gérer les disques et les volumes logiques.

Nous avons déposé les dissipateurs thermiques, retiré les processeurs et inspecté les sockets à la recherche de dommages visibles. Nous avons ensuite remis les processeurs en place, vérifié leur fixation et remonté les dissipateurs et les ventilateurs avant la mise sous tension.

## 4. Vérification de la mémoire et du démarrage

Nous avons retiré plusieurs barrettes de mémoire pour vérifier leur disposition, puis nous les avons remontées. Les emplacements DIMM sont associés aux processeurs. Pour un test avec le premier processeur seul, la barrette doit être placée dans un emplacement associé à ce processeur, selon le schéma de peuplement du serveur.

Après le remontage, l’écran HP ProLiant a affiché `Power and Thermal Calibration in Progress`. Ce message indiquait que le serveur avait commencé à initialiser son matériel. Le chargement ultérieur de Proxmox VE a confirmé que le démarrage avait progressé au-delà du POST.

L’utilitaire **BIOS Memory Diagnostic** affichait des barrettes de **16 384 Mo** et un total configuré de **65 536 Mo**, soit **64 Go de RAM**. Le BIOS reconnaissait la mémoire de la configuration testée. Le diagnostic était encore en cours au moment du relevé et son résultat final reste à confirmer.

## 5. Configuration du stockage en RAID 5

Après la remise en place des disques, le contrôleur de stockage a affiché un avertissement au démarrage. Nous avons ouvert l’utilitaire du **HP Smart Array P410i** pour vérifier sa configuration.

Nous avons sélectionné **trois disques SAS de 146,8 Go** et créé un volume logique en **RAID 5**. Les données et la parité sont réparties entre les disques. L’équivalent de la capacité d’un disque est consacré à la parité, ce qui permet au volume de tolérer la panne d’un disque.

La capacité utile théorique est de **293,6 Go**, soit `(3 − 1) × 146,8 Go`. Cette capacité correspond à environ **273,4 Gio**. Après la création du volume, nous avons vérifié qu’il apparaissait dans l’utilitaire du contrôleur. Le volume logique a servi de destination à l’installation de Proxmox VE.

## 6. Installation et démarrage de Proxmox VE

Après l’installation et le redémarrage, la console a affiché `Welcome to the Proxmox Virtual Environment`, puis l’invite `root@server1:~#`. Nous avons ainsi confirmé l’accès à la console locale.

L’adresse affichée sur cette console était `https://192.168.100.2:8006/`. L’accès à l’interface Web reste à vérifier depuis un autre poste connecté au réseau correspondant.

### Paramètres attribués au groupe 2

La fiche du laboratoire Proxmox indique un **HP ProLiant DL360 G7** à la position **`2-33`**, sur la deuxième ligne du tableau. Les paramètres ci-dessous sont ceux attribués à ce serveur.

| Paramètre | Valeur attribuée |
| --- | --- |
| Position | `2-33` |
| Adresse de gestion | `10.7.236.238/23` |
| Masque de sous-réseau | `255.255.254.0` |
| Réseau | `10.7.236.0/23` |
| Passerelle | `10.7.237.1` |
| Serveur DNS | `8.8.8.8` |
| Adresse Web attendue après configuration | `https://10.7.236.238:8006/` |

## 7. Résultats et analyse du problème de démarrage

| Élément | Résultat observé sur le serveur du diagnostic |
| --- | --- |
| Processeurs et sockets | Processeurs retirés puis réinstallés. Positionnement et fixation vérifiés. |
| Refroidissement | Dissipateurs et ventilateurs remontés avant la mise sous tension. |
| Mémoire | 64 Go reconnus par le BIOS. Diagnostic encore en cours au moment du relevé. |
| Démarrage | Initialisation matérielle, accès au BIOS et chargement de Proxmox VE. |
| Stockage | Trois disques SAS regroupés en un volume logique RAID 5. |
| Proxmox VE | Accès à la console locale confirmé. Accès Web à vérifier. |

Le serveur a redémarré après le remontage. Plusieurs composants ayant été manipulés avant cet essai, la cause précise de l’absence initiale de POST reste à déterminer.

Si le problème se reproduit, on peut tester chaque processeur séparément dans le premier socket en gardant la même barrette fonctionnelle dans l’emplacement DIMM recommandé. Si les deux processeurs passent le POST dans cette configuration, les vérifications peuvent se poursuivre sur le deuxième socket et les emplacements mémoire qui lui sont associés.

## Conclusion

Nous avons remonté le serveur, confirmé que le BIOS reconnaissait 64 Go de RAM, configuré un volume RAID 5 et démarré Proxmox VE jusqu’à la console locale. Pour terminer la validation, il reste à relever le résultat final du diagnostic mémoire et à tester l’accès à l’interface Web depuis un autre poste.
