# Rapport de laboratoire – Diagnostic et configuration d'un serveur HP ProLiant DL360 G6

## Identification

| Champ | Information |
|---|---|
| Étudiante | Siham Ighmouracene |
| Matricule | 300153605 |
| Cours | INF1085 – Administration Linux |


---

## 1. Introduction et objectifs

Dans le cadre du cours d'administration Linux, nous avons travaillé en groupe sur des serveurs HP ProLiant afin de comprendre leur fonctionnement, d'identifier leurs composants internes et de réaliser un diagnostic matériel.

Les objectifs de ce laboratoire sont les suivants :

- Identifier les composants internes du serveur.
- Comprendre le rôle des différents composants.
- Démonter et remonter le serveur.
- Diagnostiquer les problèmes de démarrage.
- Vérifier les processeurs et la mémoire RAM.
- Analyser les informations affichées pendant le POST.
- Comprendre la configuration des disques en RAID 5.
- Préparer le serveur pour l'installation de Proxmox.

---

## 2. Inventaire du matériel

Le serveur étudié est un HP ProLiant DL360 G6.

| Composant | Caractéristiques |
|---|---|
| Serveur | HP ProLiant DL360 G6 |
| Processeur | Intel Xeon E5540 |
| Fréquence | 2,53 GHz |
| Nombre de cœurs par processeur | 4 |
| Sockets | CPU 1 et CPU 2 |
| Mémoire RAM détectée pendant mon test | 8 Go |
| Stockage | Disques durs SAS |
| Contrôleur RAID étudié en groupe | HP Smart Array P410i |
| Alimentation | Blocs d'alimentation redondants |
| Refroidissement | Ventilateurs et dissipateurs thermiques |
| Gestion à distance | HP iLO 2 |

![Intérieur du serveur](images/01_serveur.jpeg)

*Figure 1 : Identification des composants internes du serveur.*

---

## 3. Démontage et inspection du serveur

Avant de manipuler les composants, il est nécessaire de respecter les règles de sécurité afin d'éviter d'endommager le matériel.

Les étapes de démontage sont les suivantes :

1. Éteindre complètement le serveur.
2. Débrancher les câbles d'alimentation.
3. Ouvrir le capot supérieur du serveur.
4. Identifier les blocs d'alimentation.
5. Retirer les disques durs.
6. Identifier les barrettes de mémoire RAM.
7. Retirer les dissipateurs thermiques.
8. Examiner les processeurs et leurs sockets.
9. Identifier le contrôleur RAID.
10. Vérifier visuellement l'état des composants.

Cette inspection permet de détecter les composants endommagés, mal installés ou défectueux.

---

## 4. Diagnostic du problème de démarrage

Le problème étudié concerne principalement le deuxième socket du processeur, appelé CPU 2.

Le serveur peut accueillir deux processeurs Intel Xeon. Lorsque les broches d'un socket sont pliées ou endommagées, le serveur peut rencontrer des problèmes de démarrage.

![Inspection du socket](images/02_broches_socket.jpeg)

*Figure 2 : Inspection des broches du socket du processeur.*

### Causes possibles

- Broches du socket pliées.
- Processeur mal installé.
- Processeur défectueux.
- Mémoire RAM mal positionnée.
- Problème d'alimentation.
- Carte mère endommagée.

Pour identifier la cause exacte, il est nécessaire de tester les composants séparément.

---

## 5. Tests progressifs des processeurs

La méthode de diagnostic consiste à démarrer le serveur avec une configuration minimale, puis à ajouter progressivement les composants.

### Configuration minimale

- Un processeur installé dans le socket CPU 1.
- Une barrette de mémoire RAM compatible.
- Une alimentation fonctionnelle.
- Un dissipateur thermique correctement installé.
- Un système de ventilation fonctionnel.

![Manipulation du processeur](images/03_manipulation_processeur.jpeg)

*Figure 3 : Manipulation des composants internes du serveur.*

### Tableau des tests

| Test | Configuration | Résultat |
|---|---|---|
| Test 1 | Un processeur | Processeur détecté |
| Test 2 | Une barrette de mémoire RAM | 8 Go détectés |
| Test 3 | Vérification du BIOS | Informations accessibles |
| Test 4 | Vérification de l'alimentation | Avertissement concernant le bloc 2 |
| Test 5 | Vérification sous Linux | Processeur reconnu |

Le fonctionnement avec un seul processeur est confirmé.

Le fonctionnement du deuxième socket reste à confirmer par des tests supplémentaires sur mon serveur.

---

## 6. Vérification du démarrage POST

Le POST signifie Power-On Self-Test.

Il s'agit d'un test automatique effectué par le serveur pendant son démarrage afin de vérifier le fonctionnement des composants matériels.

Le POST permet notamment de vérifier :

- Les processeurs.
- La mémoire RAM.
- Les alimentations.
- Les périphériques.
- Les contrôleurs de stockage.

### Résultats observés

| Élément | Résultat |
|---|---|
| Processeur | Intel Xeon E5540 |
| Fréquence | 2,53 GHz |
| Processeurs détectés | 1 |
| Cœurs activés | 4 |
| Hyper-Threading | Activé |
| BIOS | HP ProLiant P64 |

![Informations du BIOS](images/04_demarrage_bios.jpeg)

*Figure 4 : Vérification du démarrage et détection du processeur.*

Le serveur reconnaît correctement le processeur Intel Xeon E5540.

### Tests réalisés au sein du groupe

Les essais documentés par notre groupe montrent également une configuration fonctionnelle avec un processeur et une autre configuration avec deux processeurs détectés.

Ces résultats montrent l'intérêt de tester les composants séparément avant de procéder au remontage complet du serveur.

---

## 7. Vérification de la mémoire RAM

La mémoire RAM a été vérifiée à partir des informations affichées dans le BIOS.

| Élément | Résultat |
|---|---|
| Emplacement | PROC 1 DIMM 3 |
| Capacité | 8192 MB |
| Mémoire détectée | 8 Go |
| État | OK |

![Diagnostic de la mémoire RAM](images/05_diagnostic_memoire.jpeg)

*Figure 5 : Vérification de la mémoire RAM dans le BIOS.*

La barrette de mémoire est correctement reconnue par le serveur.

Chaque processeur possède ses propres emplacements de mémoire. Il est donc important de respecter les règles d'installation des barrettes lorsque le serveur fonctionne avec un seul processeur.

---

## 8. Options de démarrage du serveur

Pendant le démarrage, plusieurs touches permettent d'accéder aux outils de configuration du serveur.

| Touche | Fonction |
|---|---|
| F1 | Continuer le démarrage |
| F9 | Accéder à la configuration du BIOS (RBSU) |
| F10 | Accéder aux outils de maintenance selon la configuration |
| F11 | Accéder au menu de démarrage |
| F12 | Démarrer depuis le réseau |

Le menu de démarrage permet de sélectionner différents supports :

- Disque dur.
- Clé USB.
- CD-ROM.
- Réseau.

Ces options sont importantes pour préparer l'installation d'un système d'exploitation comme Proxmox.

---

## 9. Gestion à distance avec HP iLO

HP iLO signifie Integrated Lights-Out.

Cette technologie permet d'administrer un serveur à distance, même lorsque le système d'exploitation n'est pas démarré.

Elle permet notamment de :

- Consulter l'état du serveur.
- Accéder à la console distante.
- Allumer ou redémarrer le serveur.
- Consulter les journaux matériels.
- Identifier certaines anomalies.

![Configuration iLO 2 – Capture du groupe](images/20260917_142240.jpg)

*Figure 6 : Utilitaire de configuration HP iLO 2 documenté par notre groupe.*

---

## 10. Configuration du stockage en RAID 5

Dans le cadre du travail de groupe, le stockage a été configuré à l'aide du contrôleur HP Smart Array P410i.

Le RAID 5 permet de regrouper plusieurs disques physiques dans un seul volume logique.

Il utilise un système de parité répartie entre les disques afin de permettre la récupération des données lorsqu'un seul disque tombe en panne.

### 10.1. Caractéristiques du stockage documenté par le groupe

| Élément | Caractéristique |
|---|---|
| Contrôleur | HP Smart Array P410i |
| Nombre de disques | 3 |
| Type de disques | SAS |
| Capacité par disque | 146,8 Go |
| Niveau RAID | RAID 5 |
| Capacité logique affichée | 273,4 |
| État | OK |

### 10.2. Suppression de l'ancien volume logique

Pour préparer une nouvelle configuration, l'ancien volume logique a été supprimé lors de la manipulation documentée par le groupe.

Cette opération entraîne la suppression des données présentes sur le volume.

L'utilitaire affiche un avertissement demandant de confirmer la suppression avec la touche F3.

![Suppression de l'ancien volume – Capture du groupe](images/20260917_142343.jpg)

*Figure 7 : Avertissement avant la suppression du volume logique.*

### 10.3. Création du volume RAID 5

La procédure utilisée est la suivante :

1. Démarrer le serveur.
2. Accéder à l'utilitaire du contrôleur RAID.
3. Sélectionner la création d'un nouveau volume logique.
4. Sélectionner les trois disques SAS.
5. Choisir le niveau RAID 5.
6. Vérifier les paramètres.
7. Enregistrer la configuration.
8. Vérifier l'état du volume logique.

### 10.4. Vérification du volume logique

Le résultat documenté par le groupe indique :

- Logical Drive : 1.
- Niveau RAID : RAID 5.
- Capacité affichée : 273,4.
- État : OK.

![Volume logique RAID 5 – Capture du groupe](images/20260917_142823.jpg)

*Figure 8 : Vérification du volume logique RAID 5.*

---

## 11. Calcul de la capacité du RAID 5

La capacité utile d'un RAID 5 est calculée avec la formule suivante :

```math
C_{utile} = (n-1) \times C_{disque}
```

Dans notre exemple de groupe :

- Nombre de disques : 3.
- Capacité d'un disque : 146,8 Go.

```math
C_{utile} = (3-1) \times 146,8
```

```math
C_{utile} = 293,6 \text{ Go}
```

La capacité théorique est donc de 293,6 Go, soit environ 273,4 Gio lorsqu'elle est exprimée en unités binaires.

Cette différence est liée aux unités utilisées pour afficher la capacité du stockage.

### Avantages du RAID 5

- Bonne utilisation de la capacité des disques.
- Tolérance à la panne d'un disque.
- Bonnes performances en lecture.
- Possibilité de reconstruire les données après le remplacement d'un disque défectueux.

Le RAID 5 ne remplace cependant pas une sauvegarde.

---

## 12. Préparation et formatage des disques

La configuration du RAID permet de préparer les disques physiques pour qu'ils soient reconnus comme un seul volume logique.

Les étapes de préparation du stockage sont :

1. Vérifier les disques physiques.
2. Supprimer l'ancien volume logique si nécessaire.
3. Créer un nouveau volume RAID 5.
4. Enregistrer la configuration.
5. Vérifier que le volume logique est reconnu.
6. Préparer le volume pour l'installation du système d'exploitation.

La création du RAID ne correspond pas directement au formatage d'un système de fichiers.

Le partitionnement et le formatage du volume seront effectués pendant l'installation de Proxmox.

Cette étape permettra au serveur d'utiliser le stockage pour le système d'exploitation et les machines virtuelles.

---

## 13. Analyse des messages d'erreur

### 13.1. Erreur d'alimentation

Le serveur affiche le message suivant :

```text
1615 – Power Supply Failure or Power Supply Unplugged in Bay 2
```

Ce message indique que le deuxième bloc d'alimentation est absent, débranché ou défectueux.

Pour résoudre ce problème, il faut :

- Vérifier le câble d'alimentation.
- Vérifier l'installation du bloc d'alimentation.
- Tester le bloc séparément.
- Remplacer le bloc si nécessaire.

### 13.2. Erreur de démarrage réseau

Le serveur affiche également le message suivant :

```text
PXE-E61: Media test failure, check cable
```

Cette erreur signifie que le serveur n'a pas réussi à démarrer depuis le réseau.

Elle peut être liée à l'absence d'une connexion réseau fonctionnelle ou d'un service de démarrage réseau.

![Erreur de démarrage PXE](images/06_erreur_pxe.jpeg)

*Figure 9 : Analyse du message d'erreur PXE.*

Cette erreur ne signifie pas nécessairement que le processeur est défectueux.

---

## 14. Vérification du processeur sous Linux

La commande suivante a été utilisée :

```bash
lscpu
```

Cette commande permet d'afficher les informations concernant le processeur, notamment :

- L'architecture.
- Le modèle du processeur.
- Le nombre de processeurs logiques.
- Le nombre de cœurs.
- La fréquence du processeur.

![Informations du processeur sous Linux](images/07_processeur_linux.jpeg)

*Figure 10 : Vérification du processeur avec la commande lscpu.*

Cette vérification confirme que le processeur est reconnu par Linux.

### Autres commandes utiles pour le diagnostic

```bash
lsblk
```

Permet d'afficher les disques et les partitions.

```bash
free -h
```

Permet de consulter la quantité de mémoire RAM disponible.

```bash
lspci
```

Permet d'identifier les périphériques PCI, notamment les contrôleurs matériels.

---

## 15. Remontage et vérification finale

Après les différentes manipulations, le remontage du serveur doit respecter les étapes suivantes :

1. Installer correctement les processeurs.
2. Remettre les dissipateurs thermiques.
3. Installer les barrettes de mémoire dans les emplacements appropriés.
4. Remettre les disques durs.
5. Installer les blocs d'alimentation.
6. Vérifier les connexions.
7. Fermer le capot.
8. Démarrer le serveur.
9. Vérifier les informations du POST.
10. Vérifier le stockage et la mémoire.

### Résultats complémentaires du groupe

Sur un autre serveur étudié par notre groupe, le BIOS a détecté deux processeurs et 60 Go de mémoire sur les 64 Go installés.

![Diagnostic final du groupe](images/20260917_144105.jpg)

*Figure 11 : Informations du BIOS après remontage du serveur du groupe.*

L'écart de 4 Go peut être expliqué par une barrette mal installée, défectueuse ou placée dans un emplacement incorrect.

Ce résultat montre l'importance de comparer la configuration attendue aux informations réellement affichées par le BIOS.

---

## 16. Tableau récapitulatif du diagnostic

### Résultats de mon serveur

| Composant | Résultat observé | État |
|---|---|---|
| Serveur | HP ProLiant DL360 G6 | Démarrage possible |
| Processeur | Intel Xeon E5540 | Fonctionnel |
| Processeurs détectés | 1 | Confirmé |
| Deuxième socket | À vérifier | Diagnostic à poursuivre |
| Mémoire RAM | 8 Go | OK |
| BIOS | Accessible | OK |
| Alimentation 2 | Message d'avertissement | À vérifier |
| Démarrage réseau | Erreur PXE | À vérifier |
| Détection sous Linux | Processeur reconnu | OK |

### Résultats complémentaires du laboratoire en groupe

| Élément | Résultat documenté |
|---|---|
| Test avec deux processeurs | Deux processeurs détectés |
| Contrôleur RAID | HP Smart Array P410i |
| Disques physiques | 3 disques SAS |
| Configuration du stockage | RAID 5 |
| Volume logique | 273,4 Gio environ |
| État du RAID | OK |

---

## 17. Solutions proposées

Pour poursuivre le diagnostic du serveur, les solutions suivantes sont proposées :

- Tester les deux processeurs séparément.
- Vérifier les broches du deuxième socket.
- Vérifier les emplacements des barrettes de mémoire.
- Tester le deuxième bloc d'alimentation.
- Vérifier la configuration du stockage.
- Contrôler les informations affichées pendant le POST.
- Vérifier l'ordre de démarrage dans le BIOS.
- Préparer le serveur pour l'installation de Proxmox.

---

## 18. Conclusion

Ce laboratoire m'a permis de mieux comprendre le fonctionnement d'un serveur HP ProLiant DL360 et le rôle de ses différents composants.

J'ai appris à identifier les processeurs, la mémoire RAM, les alimentations et les contrôleurs de stockage. J'ai également appris à analyser les informations du BIOS et les messages d'erreur affichés pendant le démarrage.

Les tests effectués sur mon serveur ont permis de confirmer le fonctionnement d'un processeur Intel Xeon E5540 et la détection de 8 Go de mémoire RAM.

Le travail réalisé en groupe m'a également permis de comprendre les tests avec deux processeurs, la configuration du RAID 5, la création d'un volume logique et la préparation des disques.

Ce laboratoire constitue une étape importante pour la préparation du serveur avant l'installation de Proxmox et la création des machines virtuelles.

---

## 19. Références

- Cours INF1085 – Administration Linux.
- Documentation et observations réalisées pendant le laboratoire.
- Documentation technique HP ProLiant.
- Documentation technique HP Smart Array P410i.
- Rapports et captures réalisés par les membres du groupe.
- [Dépôt GitHub du cours INF1085](https://github.com/CollegeBoreal/INF1085-201-26A-05)

---

**Travail réalisé par : Siham Ighmouracene**

**Matricule : 300153605**
