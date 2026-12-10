# TP 1.Diagnostics — Du démarrage au stockage

**Meriem Abdedou · 300153602 · INF1085 · Groupe 2**

## Situation de départ

Le HP ProLiant DL360 G6 présentait un problème de démarrage après l’ajout d’un deuxième processeur. Le diagnostic vise à déterminer si l’échec du POST est lié au processeur ajouté, à son socket ou à la mémoire associée. La vérification du stockage permet ensuite d’identifier un volume logique utilisable par l’installateur de Proxmox.

Photos de la séance du **groupe 2**.

## 1. Composants examinés

Le processeur et la mémoire interviennent dès l’autotest matériel. Les disques et le contrôleur de stockage entrent aussi en jeu lors de l’initialisation, puis pour le démarrage du système. L’inspection physique aide à repérer un composant déplacé ou mal installé. La vérification se fait hors tension, selon les consignes du laboratoire.

![Processeur hors de son socket](images/03-processeur.jpg)

*Figure 1. Processeur retiré pour l’inspection.*

Le retrait du dissipateur donne accès au processeur et à son socket. Cette inspection permet de chercher une broche endommagée ou un mauvais positionnement. Au remontage, le dissipateur doit être correctement fixé pour évacuer la chaleur. La photo documente le retrait du processeur. L’état des broches et le résultat de son essai restent à relever.

![Barrettes mémoire hors du serveur](images/04-barrettes-memoire.jpg)

*Figure 2. Barrettes mémoire retirées. La photo montre les modules disponibles pendant l’inspection.*

Pour le test avec un seul processeur, il faut utiliser une barrette connue comme fonctionnelle et la placer dans l’emplacement indiqué sur le schéma de peuplement. Garder cette barrette dans le même emplacement pendant les essais permet de comparer les processeurs en changeant un seul composant à la fois.

![Trois disques dans leurs tiroirs](images/01-disques-sas.jpg)

*Figure 3. Trois disques SAS dans leurs tiroirs.*

Le retrait des disques permet un essai de démarrage centré sur le POST. Si l’écran du POST apparaît sans disque, le serveur a pu commencer ses vérifications matérielles. L’absence d’un système à démarrer est alors attendue. Après remise en place des disques, le contrôleur permet de vérifier leur détection et la présence d’un volume logique.

![Carte retirée pendant l’inspection du stockage](images/02-module-raid.jpg)

*Figure 4. Carte retirée pendant l’inspection de la partie stockage. Le modèle du contrôleur est indiqué par l’utilitaire à la figure 7.*

## 2. Écran POST et relevé du BIOS

Le **POST** est l’autotest matériel qui précède le chargement du système. Sur la figure 5, l’écran HP ProLiant affiche **16 Go de mémoire installée**, **un Intel Xeon E5540 à 2,53 GHz** et **quatre cœurs activés**. Le serveur a progressé jusqu’à la détection du processeur et de la mémoire.

![Écran POST HP ProLiant avec 16 Go et un Xeon E5540](images/05-ecran-post.jpg)

*Figure 5. Écran POST après remontage.*

La figure 6 montre le BIOS du **DL360 G6** avec **8 192 Mo de mémoire configurée**, un processeur à **2,40 GHz** et la mention `Proc 2: Not Installed`. Les deux écrans présentent des configurations différentes. Les photos ne permettent pas de dater les essais ni d’établir lequel correspond à la configuration initiale.

![Écran BIOS avec 8 192 Mo et le deuxième emplacement sans processeur](images/06-bios.jpg)

*Figure 6. Relevé du BIOS avec un seul processeur indiqué.*

Pour isoler la panne, le test de référence consiste à démarrer avec le premier processeur et une barrette fonctionnelle. On essaie ensuite le deuxième processeur dans le même socket en gardant la même mémoire.

| Résultat du test comparatif | Interprétation |
| --- | --- |
| Le premier processeur permet d’atteindre le POST et le deuxième échoue dans la même configuration. | Le deuxième processeur ou sa compatibilité devient la première piste. |
| Les deux processeurs fonctionnent séparément dans le premier socket, mais le démarrage échoue lorsqu’ils sont installés ensemble. | Vérifier le deuxième socket et le placement des barrettes associées. |
| Le serveur affiche son inventaire matériel, puis signale une erreur de démarrage. | Relever le message et poursuivre l’analyse du stockage ou de l’ordre de démarrage. |

Les photos attestent que le serveur a affiché un écran POST et qu’un accès au BIOS a été observé. Le résultat du test comparatif reste à confirmer.

## 3. Préparation du stockage

L’utilitaire **ORCA** identifie le contrôleur **HP Smart Array P410i**. Son avertissement indique qu’un déplacement non valide de disque a été détecté pendant le POST. Il signale aussi que modifier la grappe peut faire perdre l’ancienne configuration et les données des volumes d’origine.

![Avertissement du contrôleur RAID pendant le POST](images/07-avertissement-raid.jpg)

*Figure 7. Avertissement affiché par le HP Smart Array P410i.*

L’écran suivant présente un **volume logique RAID 5** d’une taille affichée de **273,4 GB**. La demande de confirmation avec **F8** est toujours à l’écran. Cette photo documente donc la configuration proposée avant son enregistrement.

![Confirmation du volume logique RAID 5 de 273,4 GB](images/08-volume-raid5.jpg)

*Figure 8. Volume RAID 5 proposé dans ORCA.*

Une photo complémentaire du groupe 2 montre la sélection de trois disques SAS de 146,8 Go et du niveau RAID 5 dans ORCA. Le RAID 5 répartit les données et la parité sur les disques. La capacité équivalente à un disque sert à la parité, ce qui permet de tolérer la panne d’un disque. Le contrôleur présente l’ensemble à l’installateur comme un volume logique. [Photo de la sélection dans ORCA](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/1.Diagnostics/300151753/images/S%C3%A9lection%20des%20disques%20pour%20le%20RAID%205.jpg)

## 4. Système de fichiers et installation

Dans mon rapport **2.Proxmox**, une première capture montre que l’installateur reconnaît le volume logique `/dev/sda` de **273,40 Gio**. Le récapitulatif de `server237` indique **ext4** pour le disque sélectionné. Le contrôleur RAID regroupe les disques physiques en un volume logique. Le formatage sert ensuite à créer la structure ext4 sur une partition du volume pour que le système puisse y écrire ses fichiers. Les deux captures montrent les paramètres choisis avant l’installation. L’exécution du formatage reste sans capture.

- [Volume logique sélectionné dans l’installateur](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/2.Proxmox/300153602/images/figure5.jpeg)
- [Récapitulatif du choix d’ext4](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/2.Proxmox/300153602/images/figure7.jpeg)

## Bilan

Les preuves du groupe permettent d’identifier les composants inspectés, de lire les résultats affichés pendant le POST et dans le BIOS, puis de documenter le volume RAID 5 proposé. Les captures de l’installateur complètent le rapport avec le choix du système de fichiers. La cause de la panne initiale et l’exécution du formatage restent à confirmer.
