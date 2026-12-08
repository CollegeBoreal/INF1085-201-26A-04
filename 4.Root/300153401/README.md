# TP4 — Root : administration Proxmox et SSH

**Étudiant :** Younes Chaghi — 300153401  
**Serveur :** server238 — 10.7.236.235  
**Section :** INF1085-201-26A-04

## Objectif

Vérifier un compte administrateur individuel Proxmox et tester l’accès SSH par clé afin de limiter l’utilisation du compte root partagé.

## 1. Vérification du compte et des permissions

Le compte Linux et le compte PAM existaient déjà. Les commandes suivantes ont confirmé leur configuration, sans recréer le compte :

```bash
id B300153401
pveum user list | grep B300153401
pveum acl list | grep B300153401
```

UID et GID : 1001. Le compte PAM est actif et possède le rôle Administrator sur `/`, avec propagation.

![Compte et ACL](images/01-compte-et-acl.png)

## 2. Connexion personnelle à Proxmox

Le mot de passe a été réinitialisé pour permettre le test. La connexion à `https://10.7.236.235:8006` avec le compte `B300153401` et le domaine Linux PAM a réussi.

![Interface Proxmox](images/02-interface-proxmox.png)

## 3. Connexion SSH par mot de passe

Depuis PowerShell :

```powershell
ssh B300153401@10.7.236.235
```

Les commandes `whoami`, `id` et `hostname` confirment le compte et le serveur.

![Connexion SSH](images/03-connexion-ssh.png)

## 4. Authentification par clé SSH

Une paire ED25519 distincte, protégée par une phrase secrète, a été générée sur le PC de Yahia utilisé pour les tests avec autorisation déclarée. La clé publique a été ajoutée à `~/.ssh/authorized_keys`. La clé privée n’est pas publiée.

```powershell
ssh -o PasswordAuthentication=no -o IdentitiesOnly=yes -i "$HOME\.ssh\id_ed25519_younes" B300153401@10.7.236.235
```

La connexion a réussi avec la phrase secrète de la clé, sans mot de passe du compte. Les permissions du dossier `.ssh` et du fichier `authorized_keys` sont respectivement 700 et 600.

![SSH par clé](images/04-ssh-par-cle.png)

## Bilan et sécurité

- Compte individuel et rôle Administrator : vérifiés.
- Connexions Web, SSH par mot de passe et SSH par clé : réussies.
- Le rôle a été vérifié via les ACL ; la commande `pveum role list` n’a pas été testée séparément.
- Une autre paire de clés a été générée par erreur sur le serveur ; elle n’a pas servi au test Windows.
- Le compte root partagé doit être réservé aux opérations nécessaires. La clé de test du PC de Yahia doit être révoquée lorsque cet accès n’est plus nécessaire. Younes doit conserver le contrôle de ses propres identifiants.

Travail réalisé avec l’assistance de Yahia, depuis son PC. Validation du professeur non confirmée.

[Consignes du TP4](../README.md)
