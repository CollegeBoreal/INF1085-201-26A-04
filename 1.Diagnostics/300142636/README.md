# Rapport de dÃ©pannage et validation POST â€“ HP ProLiant DL360 G6

## 1. Contexte et problÃ©matique

Le serveur rencontrait un problÃ¨me de dÃ©marrage (absence de POST / le serveur ne dÃ©marrait pas). ConformÃ©ment Ã  la procÃ©dure d'isolation de panne recommandÃ©e, l'objectif Ã©tait de tester individuellement le second processeur (CPU2) dans le premier emplacement (Socket 1 / Proc 1), afin d'Ã©carter un dysfonctionnement du Socket 2 ou d'un composant dÃ©fectueux.
<img width="900" height="1600" alt="WhatsApp Image 2026-09-24 at 09 26 23" src="images/01-contexte-serveur.jpg" />

## 2. Configuration matÃ©rielle de test (configuration minimale POST)

ConformÃ©ment aux prÃ©requis de la configuration minimale POST :

Processeur (Proc 1) : un processeur Intel Xeon E5620 (2,40 GHz) / E5540 (2,53 GHz) installÃ© dans le Socket 1.

MÃ©moire (DIMM) : une barrette de mÃ©moire installÃ©e dans le premier slot blanc du CPU1 (PROC 1 DIMM 3 / Slot A1).

Stockage et cartes : tests d'amorÃ§age rÃ©alisÃ©s sans cartes d'extension PCIe supplÃ©mentaires.

Alimentation : unitÃ©s d'alimentation connectÃ©es en configuration simple (message d'avertissement standard 1615-Power Supply Failure or Power Supply Unplugged in Bay 2, causÃ© par la seule prÃ©sence de la baie 1).
<img width="900" height="1600" alt="WhatsApp Image 2026-09-24 at 09 26 23 (1)" src="images/02-configuration-minimale-post.jpg" />
<img width="900" height="1600" alt="WhatsApp Image 2026-09-24 at 09 26 23 (1)" src="images/02-configuration-minimale-post.jpg" />



## 3. RÃ©sultats des tests et captures d'Ã©cran

A. Ã‰cran de dÃ©marrage BIOS et dÃ©tection du processeur
<img width="900" height="1600" alt="WhatsApp Image 2026-09-24 at 09 26 23 (3)" src="images/03-detection-processeur-post.jpg" />

Lors du dÃ©marrage, le serveur passe l'Ã©tape POST (Power-On Self-Test) :

Processeur dÃ©tectÃ© : 1 Processor(s) detected, 4 total cores enabled, Hyperthreading is enabled

ModÃ¨le : Intel(R) Xeon(R) CPU E5620 @ 2.40GHz (ou E5540 @ 2.53GHz)

Statut de dÃ©marrage : progression de l'Ã©talonnage thermique (Power and Thermal Calibration in Progress...) et chargement du BIOS sans erreur critique de socket.

B. Diagnostic de la mÃ©moire BIOS (BIOS Memory Diagnostic)

AccÃ¨s Ã  l'utilitaire de diagnostic mÃ©moire pour valider la configuration des bancs RAM :

PROC 1 DIMM 3 : 8192 MB dÃ©tectÃ©s.
<img width="1600" height="900" alt="WhatsApp Image 2026-09-24 at 09 26 23 (4)" src="images/04-diagnostic-memoire-bios.jpg" />


Tous les autres emplacements (PROC 1 et PROC 2) indiquent Â« Not Installed Â».

MÃ©moire totale configurÃ©e / disponible : 8192 MB OK.

## C. Configuration systÃ¨me BIOS (utilitaire RBSU)

Dans le ROM-Based Setup Utility (version 3.00) :

Proc 1 : Intel 2.53GHz, 8MB L3 Cache.

Proc 2 : Not Installed.
<img width="1600" height="900" alt="WhatsApp Image 2026-09-24 at 09 26 23 (6)" src="images/05-configuration-rbsu.jpg" />


MÃ©moire totale : dÃ©tection confirmÃ©e jusqu'Ã  65 536 MB (64 GB) selon la configuration finale des barrettes rÃ©installÃ©es.




D. Utilitaire de diagnostic systÃ¨me (Diagnostic Utility v2.15)

Le menu principal du diagnostic HP est accessible pour exÃ©cuter les tests ciblÃ©s :

Memory Test

CPU Test

Boot Disk Test

## 4. Conclusion du diagnostic

Validation du processeur et du Socket 1 : le processeur testÃ© dans le Socket 1 dÃ©marre correctement et valide le POST.
Cause identifiÃ©e : le test confirme que le processeur utilisÃ© est fonctionnel. Si le serveur ne dÃ©marrait pas lorsque le second socket Ã©tait occupÃ©, le problÃ¨me est localisÃ© au niveau du Socket 2 (broches pliÃ©es/endommagÃ©es) ou de son canal mÃ©moire dÃ©diÃ©.

HP ProLiant DL360 G6 â€“ Diagnostic et rÃ©solution de panne

Description

Ce projet documente le dÃ©pannage d'un serveur HP ProLiant DL360 G6 qui ne dÃ©marrait pas. L'objectif Ã©tait de procÃ©der par Ã©limination en testant la configuration minimale POST et en vÃ©rifiant l'Ã©tat du processeur et du socket.

Ã‰tape de test : isolation CPU et configuration minimale POST

Processeur : 1x Intel Xeon (Socket 1)

MÃ©moire : 1x 8 GB DIMM (Proc 1 Slot 3 / White Slot A1)

Alimentation : Bay 1 alimentÃ©e

RÃ©sultats obtenus

Power-On Self-Test (POST) : rÃ©ussi (1 Processor(s) detected).

Diagnostic mÃ©moire BIOS : barrette de 8192 MB dÃ©tectÃ©e sur PROC 1 DIMM 3.

Statut RBSU : Proc 1 reconnu, Proc 2 indiquÃ© comme non installÃ©.

Conclusion : le CPU et le Socket 1 sont pleinement fonctionnels. Le dÃ©faut de dÃ©marrage initial est attribuÃ© au Socket 2 ou Ã  ses broches.

Captures d'Ã©cran du diagnostic

Ã‰cran POST : dÃ©tection du CPU Xeon et vitesse QPI.

Memory Diagnostic : validation du slot DIMM 3.

RBSU Utility : configuration gÃ©nÃ©rale et mÃ©moire systÃ¨me.


