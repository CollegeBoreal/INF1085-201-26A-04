# 4.Root — Compte individuel Proxmox

Yanis Saaoui · 300151548 · Groupe 2

## Compte Proxmox

Le compte `B300151548@pam` est inscrit et activé dans Proxmox sur le nœud `server238` (`10.7.236.235`). Un compte individuel permet d’associer les actions à leur auteur. Le compte `root@pam` est réservé au dépannage et aux urgences.

![Compte B300151548 activé dans Proxmox](compte-proxmox.png)

## Compte Linux

Le compte Linux `B300151548` a été créé sur `server238` avec `adduser B300151548`. La console a confirmé la mise à jour du mot de passe.

![Création du compte Linux sur server238](creation-compte-linux.png)

## Permissions

Le rôle `Administrator` est attribué à `B300151548@pam` sur le chemin `/`, avec propagation activée. L’attribution a été vérifiée dans la liste des permissions du centre de données.

## Connexions

La connexion à l’interface Web avec le domaine Linux PAM a été confirmée lors du test. Depuis Windows, une clé publique ED25519 a été ajoutée au fichier `~/.ssh/authorized_keys` du compte sur `server238`.

Le test SSH a ouvert la session `B300151548@server238` avec l’authentification par mot de passe et l’authentification interactive désactivées.

![Connexion SSH par clé à server238 depuis Windows](connexion-ssh.png)
