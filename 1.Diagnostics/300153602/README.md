# 1.Diagnostics — Démarrage d’un HP ProLiant DL360 G6

**Meriem Abdedou · 300153602**

## Problème à diagnostiquer

Le scénario du TP porte sur un serveur qui n’achève plus le POST après l’ajout d’un deuxième processeur. Le POST est le contrôle matériel exécuté au démarrage, avant le chargement du système. Les éléments à vérifier sont le processeur ajouté, son socket et la mémoire associée.

## Démarche de test

1. Relever les voyants, les bips et le dernier message affiché. Ces indices permettent de distinguer un échec du POST d’un problème de démarrage du système.
2. Éteindre et débrancher le serveur avant toute manipulation. Suivre les consignes antistatiques et la configuration de mémoire recommandée pour le serveur.
3. Vérifier la configuration minimale avec le premier processeur et une barrette connue comme fonctionnelle. Utiliser ce test comme point de comparaison.
4. Tester le deuxième processeur dans le même socket et avec la même configuration mémoire, si le laboratoire l’autorise. Modifier un seul élément à la fois.
5. Si les deux processeurs passent le POST seuls, vérifier le second socket et le placement des barrettes avant de réessayer la configuration à deux processeurs.

## Comment interpréter les résultats

| Résultat possible | Vérification suivante |
| --- | --- |
| Le premier processeur passe le POST et le second échoue dans la même configuration | Vérifier le second processeur et sa compatibilité. |
| Les deux processeurs passent le POST seuls, mais le serveur échoue avec les deux | Vérifier le second socket, la fixation et la configuration mémoire. |
| Le POST se termine, puis un autre message d’erreur apparaît | Documenter le message et poursuivre le diagnostic à l’étape du démarrage du système. |

## Observations et preuves

Le tableau ci-dessus présente les résultats possibles de ma démarche. Pour conclure, il reste à noter si chaque processeur a passé le POST, ainsi que les messages ou les voyants observés.

## Écrans de démarrage du groupe 2

Nous avons pris ces photos ensemble pendant le TP du groupe 2. Amirouche les a publiées dans son rapport. [Rapport d’Amirouche](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/1.Diagnostics/300151834/README.md)

![Calibration thermique au démarrage, photo du groupe 2 publiée par Amirouche](images/figure8.jpeg)

![Écran BIOS avec 64 Go de mémoire, photo du groupe 2 publiée par Amirouche](images/figure11.jpeg)

## Préparation du disque pour Proxmox

Lors de la séance 2.Proxmox sur `server237`, notre groupe a sélectionné dans l’installateur le volume logique `/dev/sda` de 273,40 Gio. Le récapitulatif indique `ext4` comme système de fichiers. Les captures de cette séance montrent la sélection et la configuration avant l’installation.

- [Figure 5 — Sélection du volume logique de 273,40 Gio](../../2.Proxmox/300153602/images/figure5.jpeg)
- [Figure 7 — Récapitulatif de l’installation avec ext4 sur /dev/sda](../../2.Proxmox/300153602/images/figure7.jpeg)
- [Rapport 2.Proxmox de la séance sur server237](../../2.Proxmox/300153602/README.md)

## Photos du matériel du groupe 2

Ces trois photos illustrent le matériel utilisé pour le diagnostic. Elles figurent dans le [rapport de Yanis (300151548)](../300151548/README.md), qui renvoie au [dossier d’origine des images (300145955)](../300145955/README.md). Elles documentent le matériel de la séance. Le résultat de l’essai comparatif du POST reste à relever.

![Intérieur du serveur HP ProLiant DL360 G6](../300145955/images/00-interieur-serveur.jpeg)

![Processeur Intel Xeon et disques](../300145955/images/01-processeur-disques.jpeg)

![Rangée de ventilateurs du serveur](../300145955/images/02-ventilateurs.jpeg)

[Consignes du TP](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/1.Diagnostics)
