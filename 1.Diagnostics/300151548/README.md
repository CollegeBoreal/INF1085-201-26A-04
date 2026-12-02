# Diagnostic d’un serveur qui ne démarre pas

## Objectif

Déterminer si le processeur 2 ou son emplacement empêche le serveur de passer le POST, le test matériel effectué au démarrage.

## Démarche

1. Préparer, serveur hors tension, un montage témoin avec le processeur 1 dans le socket 1 et une barrette de mémoire.
2. Démarrer et vérifier le POST. Noter les voyants et les codes d’erreur.
3. Éteindre le serveur, placer le processeur 2 dans le socket 1 et garder la même barrette.
4. Redémarrer et comparer les observations.

Si les deux processeurs passent le POST dans le même montage, le socket 2 et son circuit mémoire deviennent les principales pistes. Si seul le processeur 1 réussit, le processeur 2 devient le principal suspect. Si les deux échouent, vérifier la mémoire, l’alimentation et le montage témoin avant de conclure.

## Photos du matériel du labo

![Intérieur du serveur HP ProLiant DL360 G6](https://github.com/CollegeBoreal/INF1085-201-26A-04/raw/main/1.Diagnostics/300145955/images/00-interieur-serveur.jpeg)

![Processeur Intel Xeon et disques](https://github.com/CollegeBoreal/INF1085-201-26A-04/raw/main/1.Diagnostics/300145955/images/01-processeur-disques.jpeg)

![Rangée de ventilateurs](https://github.com/CollegeBoreal/INF1085-201-26A-04/raw/main/1.Diagnostics/300145955/images/02-ventilateurs.jpeg)

## Résultat du test

Le résultat du POST lors de l’essai comparatif reste à confirmer.

[Énoncé du cours](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/1.Diagnostics)
