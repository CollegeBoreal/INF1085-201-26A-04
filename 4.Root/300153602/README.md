# 4.Root — Compte administrateur individuel sur Proxmox

**Meriem Abdedou · 300153602 · Groupe 2**

Le TP a été réalisé sur le nœud `server238`. Le compte individuel `B300153602` a été créé sur Linux et enregistré dans le domaine Linux PAM de Proxmox.

## Création et permissions

1. Dans le Shell du nœud, `useradd -m B300153602` a créé le compte. La commande `id B300153602` a confirmé son UID `1011`.
2. Dans **Datacenter → Permissions → Users**, le compte `B300153602` a été ajouté au domaine **Linux PAM**. La liste des utilisateurs l’affichait comme actif.
3. Dans **Datacenter → Permissions**, l’entrée `B300153602@pam` a été ajoutée avec le rôle `Administrator` sur `/`, avec propagation. La liste des ACL a confirmé l’entrée.

![Compte B300153602 actif dans Linux PAM](4.Root-compte-PAM.png)

![Rôle Administrator sur / pour B300153602@pam, avec propagation](4.Root-permissions-ACL.png)


## Vérifications dans le Shell de Proxmox

Ces vérifications ont été exécutées sur le serveur Proxmox du groupe 2, à l’adresse `10.7.236.235`.

1. `hostname` affiche `server238`.

   ![Nom du nœud](4.Root-preuve-hote.png)

2. `id B300153602` affiche le compte Linux et son UID `1011`.

   ![Identité du compte Linux](4.Root-preuve-linux.png)

3. `pveum user list` affiche `B300153602@pam` avec l’indicateur d’activation à `1`. La capture est recadrée sur la ligne de mon compte.

   ![Compte PAM actif](4.Root-preuve-pam.png)

4. `pveum acl list` confirme le rôle `Administrator` sur `/`, avec propagation à `1`. La capture conserve l’en-tête et la ligne de mon compte.

   ![Rôle Administrator et propagation](4.Root-preuve-acl.png)

## Vérifications de connexion

| Test | Résultat observé |
| --- | --- |
| Interface Web Proxmox | La connexion dans Chrome a réussi. Proxmox affichait `B300153602@pam`. |
| SSH par clé Ed25519 | La connexion depuis PowerShell a réussi avec la clé dédiée au TP. La commande `whoami` a renvoyé `B300153602`. |

![Test SSH de Meriem depuis PowerShell, avec la sortie B300153602](4.Root-connexion-SSH.png)

[Consignes du TP 4.Root](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/4.Root)
