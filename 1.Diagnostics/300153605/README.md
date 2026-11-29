# Diagnostic et dépannage d'un serveur HP ProLiant DL360 G6

**Nom et prénom :** Siham Ighmouracene  
**Numéro étudiant :** 300153605  
**Cours :** INF1085 – Administration Linux  
**Collège :** Collège Boréal  

## 1. Contexte et problématique

Dans le cadre de notre cours d'administration Linux, nous avons étudié un problème de démarrage sur un serveur HP ProLiant DL360 G6.

Le problème concerne principalement le deuxième socket du processeur (CPU2), qui pourrait être endommagé.

L'objectif du laboratoire était de trouver l'origine de la panne et de vérifier le fonctionnement des composants du serveur.

![Intérieur du serveur](images/01_serveur.jpeg)

*Figure 1 : Composants internes du serveur HP ProLiant DL360 G6.*

## 2. Analyse du problème

Le serveur possède deux sockets permettant d'installer deux processeurs Intel Xeon.

Si les broches du socket sont endommagées, le processeur risque de ne pas fonctionner correctement.

Trois situations sont possibles :

- Broches légèrement pliées : inspection et réparation délicate.
- Socket endommagé : réparation spécialisée ou remplacement.
- Dommages importants : remplacement de la carte mère.

![Socket du processeur](images/02_broches_socket.jpeg)

*Figure 2 : Inspection des broches du socket.*

## 3. Méthode de diagnostic

### Préparation du serveur

- Éteindre le serveur.
- Débrancher l'alimentation.
- Ouvrir le boîtier.
- Identifier les sockets CPU1 et CPU2.
- Vérifier l'état des composants.

### Test du processeur

Le test proposé consiste à retirer le processeur du Socket 2 et à l'installer dans le Socket 1 afin de vérifier son fonctionnement.

### Configuration minimale

- Un processeur dans le Socket 1.
- Une barrette de mémoire RAM compatible.
- Une alimentation fonctionnelle.
- Un système de refroidissement correctement installé.

![Manipulation du serveur](images/03_manipulation_processeur.jpeg)

*Figure 3 : Manipulation des composants internes du serveur.*

## 4. Vérification du démarrage POST

Le POST (Power-On Self-Test) est un test automatique réalisé au démarrage du serveur pour vérifier ses composants.

| Composant | Résultat |
|---|---|
| Processeur | Intel Xeon E5540 |
| Fréquence | 2,53 GHz |
| Processeurs détectés | 1 |
| Cœurs activés | 4 |
| Hyper-Threading | Activé |
| BIOS | HP ProLiant P64 |

Le serveur reconnaît correctement un processeur Intel Xeon E5540.

Cependant, ce résultat ne permet pas de confirmer que le deuxième socket est défectueux.

![Informations du BIOS](images/04_demarrage_bios.jpeg)

*Figure 4 : Détection du processeur dans le BIOS.*

## 5. Vérification de la mémoire RAM

Nous avons consulté les informations du BIOS pour vérifier la mémoire RAM.

| Élément | Résultat |
|---|---|
| Emplacement | PROC 1 DIMM 3 |
| Capacité détectée | 8192 MB |
| Mémoire totale | 8 Go |
| État | OK |

Le serveur reconnaît correctement une barrette de mémoire RAM de 8 Go.

![Diagnostic RAM](images/05_diagnostic_memoire.jpeg)

*Figure 5 : Vérification de la mémoire RAM.*

## 6. Messages d'erreur et vérification sous Linux

### Erreur d'alimentation

Le BIOS affiche le message suivant :

`1615 – Power Supply Failure or Power Supply Unplugged in Bay 2`

Ce message indique que la deuxième alimentation est absente, débranchée ou défectueuse.

### Erreur de démarrage réseau

`PXE-E61: Media test failure, check cable`

Cette erreur indique que le serveur n'a pas réussi à démarrer depuis le réseau.

Elle ne signifie pas nécessairement que le processeur est défectueux.

![Erreur PXE](images/06_erreur_pxe.jpeg)

*Figure 6 : Message d'erreur pendant le démarrage.*

### Vérification sous Linux

Nous avons utilisé la commande :

    lscpu

Cette commande permet d'afficher les informations du processeur reconnu par Linux.

![Commande lscpu](images/07_processeur_linux.jpeg)

*Figure 7 : Informations du processeur sous Linux.*

## 7. Résultats et solutions proposées

### Résultats

- Le processeur Intel Xeon E5540 est reconnu.
- La mémoire RAM de 8 Go est détectée.
- Le serveur atteint les étapes de démarrage.
- Linux reconnaît le processeur.
- Un avertissement concernant l'alimentation apparaît.
- Une erreur de démarrage réseau PXE est visible.

Les résultats ne permettent pas de confirmer définitivement que le Socket 2 est défectueux.

### Solutions proposées

1. Vérifier l'installation du processeur et de la mémoire RAM.
2. Examiner les broches du Socket 2.
3. Tester les processeurs séparément dans le Socket 1.
4. Faire réparer le socket si nécessaire.
5. Remplacer la carte mère si les dommages sont importants.

## 8. Conclusion

Ce laboratoire m'a permis de mieux comprendre le fonctionnement d'un serveur HP ProLiant DL360 G6.

J'ai appris à examiner les composants internes, à consulter les informations du BIOS et à utiliser les commandes Linux pour réaliser un diagnostic.

Ce travail m'a également permis de comprendre l'importance de vérifier les composants un par un avant de remplacer une pièce.
