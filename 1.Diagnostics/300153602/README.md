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

Les résultats de ces essais et les photos de la séance restent à documenter. Le tableau ci-dessus présente des résultats possibles.

[Consignes du TP](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/1.Diagnostics)
