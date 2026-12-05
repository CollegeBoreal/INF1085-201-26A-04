# Comptes administrateurs Proxmox

Un compte individuel permet d’associer les actions à un administrateur. Le compte root reste disponible pour les interventions de maintenance et de récupération. Dans le laboratoire, le rôle doit correspondre aux tâches autorisées par le professeur.

Sur le nœud attribué, créer le compte Linux individuel puis enregistrer le même compte dans le domaine PAM de Proxmox. Utiliser le compte demandé pour le laboratoire.

```bash
adduser B300153602
id B300153602
pveum user add B300153602@pam
pveum user list
pveum role list
pveum acl list
```

## Vérifications du labo

- Confirmer que `id B300153602` affiche le compte Linux et que `pveum user list` affiche `B300153602@pam`.
- Faire vérifier par l’administrateur du labo le rôle et le chemin attribués à ce compte dans **Centre de données → Permissions** ou avec `pveum acl list`.
- Tester la connexion à l’interface Web de Proxmox sur le port `8006` en sélectionnant **Linux PAM**.
- Tester SSH avec la clé publique Ed25519 associée au compte. Après connexion, exécuter `whoami` et vérifier que la sortie correspond à `B300153602`.

| Vérification | Résultat observé |
| --- | --- |
| Compte Linux et compte Proxmox | Compte Linux vérifié sur `server238` avec `id B300153602` (UID 1011). Compte `B300153602@pam` actif dans Proxmox. |
| Rôle et chemin de l’ACL | Rôle `Administrator` vérifié dans les ACL sur `/`, avec propagation. |
| Connexion Web | Réussie sur `server238` dans une fenêtre Chrome privée. Proxmox affiche la session `B300153602@pam`. |
| Connexion SSH par clé et sortie de `whoami` | Réussie depuis le poste Windows sur `server238` avec la clé Ed25519. La commande `whoami` a renvoyé `B300153602`. |

![Test SSH par clé et sortie de whoami](4.Root-connexion-SSH.png)

## Exemple de référence

La capture suivante provient du rapport de référence et illustre une attribution du rôle `Administrator` sur `/`.

![Exemple d’attribution de permissions](images/permissions.jpg)

[Rapport de référence](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/4.Root/300153932)
