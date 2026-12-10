# TP 1.Diagnostics — Du démarrage au stockage

**Meriem Abdedou · 300153602 · INF1085 · Groupe 2**

## Situation de départ

Le laboratoire porte sur un HP ProLiant DL360 G6 dont le démarrage posait problème après l’ajout d’un deuxième processeur. J’ai organisé les observations autour de trois questions. Quels composants ont été inspectés ? Jusqu’où le serveur est-il arrivé au démarrage ? Quelles étapes de préparation du stockage sont visibles ?

Les photos ci-dessous proviennent de la séance du **groupe 2** et sont également documentées dans le [rapport de Noureddine Kheloufi](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/1.Diagnostics/300151753/README.md).

## 1. Composants examinés

Le processeur et la mémoire interviennent dès l’autotest matériel. Les disques et le contrôleur de stockage entrent aussi en jeu lors de l’initialisation, puis pour le démarrage du système. L’inspection physique aide à repérer un composant déplacé ou mal installé. La vérification se fait hors tension, selon les consignes du laboratoire.

![Processeur hors de son socket](images/03-processeur.jpg)

*Figure 1. Processeur retiré pour l’inspection.*

![Barrettes mémoire hors du serveur](images/04-barrettes-memoire.jpg)

*Figure 2. Barrettes mémoire retirées. La photo montre les modules disponibles pendant l’inspection.*

![Trois disques dans leurs tiroirs](images/01-disques-sas.jpg)

*Figure 3. Trois disques SAS dans leurs tiroirs.*

![Carte retirée pendant l’inspection du stockage](images/02-module-raid.jpg)

*Figure 4. Carte retirée pendant l’inspection de la partie stockage. Le modèle du contrôleur est indiqué par l’utilitaire à la figure 7.*

## 2. Écran POST et relevé du BIOS

Le **POST** est l’autotest matériel qui précède le chargement du système. Sur la figure 5, l’écran HP ProLiant affiche **16 Go de mémoire installée**, **un Intel Xeon E5540 à 2,53 GHz** et **quatre cœurs activés**. Le serveur a progressé jusqu’à la détection du processeur et de la mémoire.

![Écran POST HP ProLiant avec 16 Go et un Xeon E5540](images/05-ecran-post.jpg)

*Figure 5. Écran POST après remontage.*

La figure 6 montre le BIOS du **DL360 G6** avec **8 192 Mo de mémoire configurée**, un processeur à **2,40 GHz** et la mention `Proc 2: Not Installed`. Les deux écrans présentent des configurations différentes. Les photos ne permettent pas de dater les essais ni d’établir lequel correspond à la configuration initiale.

![Écran BIOS avec 8 192 Mo et le deuxième emplacement sans processeur](images/06-bios.jpg)

*Figure 6. Relevé du BIOS avec un seul processeur indiqué.*

Pour déterminer si le deuxième processeur est en cause, il faudrait comparer les deux processeurs dans le premier socket, avec la même barrette mémoire et le même emplacement. Les photos confirment l’accès à des écrans de démarrage et du BIOS. Le résultat de cet essai comparatif reste à confirmer.

## 3. Préparation du stockage

L’utilitaire **ORCA** identifie le contrôleur **HP Smart Array P410i**. Son avertissement indique qu’un déplacement non valide de disque a été détecté pendant le POST. Il signale aussi que modifier la grappe peut faire perdre l’ancienne configuration et les données des volumes d’origine.

![Avertissement du contrôleur RAID pendant le POST](images/07-avertissement-raid.jpg)

*Figure 7. Avertissement affiché par le HP Smart Array P410i.*

L’écran suivant présente un **volume logique RAID 5** d’une taille affichée de **273,4 GB**. La demande de confirmation avec **F8** est toujours à l’écran. Cette photo documente donc la configuration proposée avant son enregistrement.

![Confirmation du volume logique RAID 5 de 273,4 GB](images/08-volume-raid5.jpg)

*Figure 8. Volume RAID 5 proposé dans ORCA.*

## 4. Système de fichiers et installation

Dans mon rapport **2.Proxmox**, une première capture montre le volume logique `/dev/sda` de **273,40 Gio** sélectionné dans l’installateur. Le récapitulatif de `server237` indique **ext4** sur ce disque. Ces écrans montrent les paramètres choisis avant l’installation. Aucune des photos fournies ne montre l’exécution du formatage.

- [Volume logique sélectionné dans l’installateur](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/2.Proxmox/300153602/images/figure5.jpeg)
- [Récapitulatif du choix d’ext4](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/2.Proxmox/300153602/images/figure7.jpeg)

## Bilan

Les preuves du groupe permettent d’identifier les composants inspectés, de lire les résultats affichés pendant le POST et dans le BIOS, puis de documenter le volume RAID 5 proposé. Les captures de l’installateur complètent le rapport avec le choix du système de fichiers. La cause de la panne initiale et l’exécution du formatage restent à confirmer.
