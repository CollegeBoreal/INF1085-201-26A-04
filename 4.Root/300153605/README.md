# Comptes administrateurs Proxmox – server239

| Information | Détail |
|---|---|
| Nom et prénom | Siham Ighmouracene |
| Numéro étudiant | 300153605 |
| Cours | INF1085 – Administration Linux |
| Groupe | 3 |
| Serveur | server239 |
| Adresse IP | 10.7.236.239 |
| Compte administrateur | B300153605@pam |

## Objectif

L'objectif de cet atelier est de sécuriser l'accès au serveur Proxmox en utilisant un compte administrateur personnel plutôt que le compte root.

Cette méthode permet d'améliorer la sécurité et de savoir qui effectue les modifications sur le serveur.

## 1. Connexion SSH au serveur

J'ai ouvert Windows PowerShell et je me suis connectée au serveur Proxmox avec la commande suivante :

    ssh root@10.7.236.239

Après avoir entré le mot de passe, la connexion au serveur a réussi.

![Connexion root](images/01-connexion-root.png)

*Figure 1 : Connexion SSH au serveur Proxmox.*

## 2. Vérification de l'utilisateur Linux

J'ai vérifié si mon compte Linux existait déjà avec la commande :

    id B300153605

Le résultat confirme que mon utilisateur existe déjà sur le serveur. Il n'est donc pas nécessaire de le recréer.

![Utilisateur Linux](images/02-utilisateur-linux.png)

*Figure 2 : Vérification du compte Linux.*

## 3. Vérification du compte Proxmox

J'ai affiché la liste des utilisateurs avec la commande :

    pveum user list

Mon compte B300153605@pam apparaît dans la liste.

La valeur `enable = 1` confirme que mon compte est actif.

Le domaine PAM permet d'utiliser le même compte Linux pour accéder à Proxmox et se connecter en SSH.

![Utilisateurs Proxmox](images/03-utilisateurs-proxmox.png)

*Figure 3 : Liste des utilisateurs Proxmox.*

## 4. Vérification des droits administrateur

J'ai vérifié les permissions avec la commande :

    pveum acl list

Le résultat confirme que mon compte possède le rôle Administrator.

| Paramètre | Résultat |
|---|---|
| Path | / |
| Roleid | Administrator |
| Type | user |
| Ugid | B300153605@pam |
| Propagate | 1 |

Mon compte possède donc les droits d'administration sur l'environnement Proxmox.

![Permissions ACL](images/04-permissions-acl.png)

*Figure 4 : Vérification des permissions administrateur.*

## 5. Connexion à l'interface Web

J'ai ouvert mon navigateur et accédé à l'adresse suivante :

[https://10.7.236.239:8006](https://10.7.236.239:8006)

J'ai utilisé mon identifiant B300153605, mon mot de passe personnel et le domaine Linux PAM.

La connexion a réussi et mon compte apparaît en haut à droite de l'interface Proxmox.

![Interface Web](images/05-interface-web.png)

*Figure 5 : Connexion à Proxmox avec mon compte personnel.*

## 6. Création d'une paire de clés SSH

J'ai ouvert un deuxième onglet PowerShell et vérifié les fichiers SSH présents sur mon ordinateur.

    Get-ChildItem $env:USERPROFILE\.ssh

J'ai ensuite créé une paire de clés SSH :

    ssh-keygen -t ed25519

Deux fichiers ont été créés :

- `id_ed25519` : la clé privée.
- `id_ed25519.pub` : la clé publique.

La clé privée doit rester sur mon ordinateur et ne doit jamais être partagée.

![Création des clés SSH](images/06-creation-cle.png)

*Figure 6 : Création de la paire de clés SSH.*

## 7. Installation de la clé publique

Depuis PowerShell, j'ai utilisé la commande suivante pour copier ma clé publique sur le serveur :

    Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub | ssh B300153605@10.7.236.239 "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys; chmod 700 ~/.ssh; chmod 600 ~/.ssh/authorized_keys"

Cette commande permet d'ajouter la clé publique dans le fichier `authorized_keys` et de configurer les permissions SSH.

Lors de la première tentative, j'ai rencontré une erreur de mot de passe. Après une nouvelle tentative, la commande s'est terminée correctement.

![Copie de la clé publique](images/07-copie-cle.png)

*Figure 7 : Installation de la clé publique sur le serveur.*

## 8. Test de la connexion SSH

J'ai testé la connexion avec mon compte personnel :

    ssh -o PreferredAuthentications=publickey B300153605@10.7.236.239

J'ai rencontré une difficulté avec la phrase de passe de ma clé SSH.

Pour vérifier ma clé, j'ai exécuté :

    ssh-keygen -y -f "$env:USERPROFILE\.ssh\id_ed25519"

Après une nouvelle tentative, la connexion SSH a réussi.

    B300153605@server239:~$

Je peux maintenant me connecter au serveur avec ma clé SSH sans utiliser le mot de passe de mon compte Linux.

![Connexion SSH](images/08-connexion-ssh.png)

*Figure 8 : Connexion SSH avec mon compte personnel.*

## 9. Vérifications finales

J'ai exécuté les commandes suivantes :

    whoami
    hostname
    ls -la ~/.ssh

| Vérification | Résultat |
|---|---|
| Utilisateur connecté | B300153605 |
| Nom du serveur | server239 |
| Fichier authorized_keys | Présent |
| Permissions du dossier .ssh | 700 |
| Permissions du fichier authorized_keys | 600 |

Les résultats confirment que la connexion SSH avec mon compte personnel fonctionne correctement.

![Vérifications SSH](images/09-verifications-ssh.png)

*Figure 9 : Vérification du compte et des permissions SSH.*

## 10. Vérification des rôles Proxmox

J'ai affiché la liste des rôles depuis la session root :

    pveum role list

J'ai également vérifié la présence du rôle Administrator :

    pveum role list | grep Administrator

Le résultat confirme que le rôle Administrator est présent et possède les permissions nécessaires pour administrer Proxmox.

![Liste des rôles](images/10-liste-roles.png)

*Figure 10 : Vérification des rôles Proxmox.*

## Recommandations de sécurité

| Méthode | Recommandation |
|---|---|
| Utiliser uniquement le compte root | ❌ |
| Partager le mot de passe root | ❌ |
| Créer un compte par administrateur | ✅ |
| Utiliser SSH avec un mot de passe | ⚠️ |
| Utiliser SSH avec une clé publique | ✅ |
| Utiliser les ACL Proxmox | ✅ |
| Réserver root aux interventions nécessaires | ✅ |

## État d'avancement

| Étape | État |
|---|---|
| Connexion au serveur | ✅ Réussie |
| Utilisateur Linux | ✅ Vérifié |
| Compte Proxmox PAM | ✅ Vérifié |
| Droits administrateur | ✅ Vérifiés |
| Connexion Web | ✅ Réussie |
| Création des clés SSH | ✅ Réalisée |
| Installation de la clé publique | ✅ Réalisée |
| Connexion SSH sécurisée | ✅ Réussie |
| Vérification des utilisateurs | ✅ Réalisée |
| Vérification des rôles | ✅ Réalisée |
| Vérification des permissions ACL | ✅ Réalisée |

## Conclusion

Cet atelier m'a permis de comprendre l'importance d'utiliser un compte administrateur personnel sur Proxmox.

J'ai vérifié mon compte, mes permissions et configuré une connexion SSH sécurisée avec une clé publique.

Je peux maintenant accéder à Proxmox avec mon propre compte. Le compte root doit rester réservé aux interventions qui nécessitent ses privilèges.
