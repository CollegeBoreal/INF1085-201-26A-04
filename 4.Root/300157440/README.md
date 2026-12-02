# Sécurisation de l’accès à Proxmox VE

**Cours :** INF1085 — 4.Root  
**Matricule :** 300157440  
**Date :** 2 décembre 2026  
**Serveur :** server1 — 10.7.236.240  
**Compte :** B300157440@pam

## 1. Objectif

Utiliser un compte administrateur individuel pour gérer Proxmox VE et sécuriser la connexion SSH par clé publique, plutôt que d’utiliser le compte root partagé.

## 2. Vérification du compte et des droits

Mon compte Linux existait déjà. Je me suis connecté au serveur depuis PowerShell et j’ai vérifié mon identité.

```bash
whoami
id
hostname
```

Le résultat confirme le compte `B300157440`, UID 1004, sur `server1`.

![Vérification du compte](images/01-verification-compte.png)

Dans Datacenter → Permissions, j’ai vérifié les droits existants de mon compte.

| Chemin | Utilisateur | Rôle | Propagation |
|---|---|---|---|
| / | B300157440@pam | Administrator | true |

![Permissions Proxmox](images/02-permissions-proxmox.png)

Je n’ai pas recréé le compte ni modifié ses droits, car ils étaient déjà configurés.

## 3. Création et installation de la clé SSH

Depuis PowerShell Windows, j’ai généré une nouvelle paire de clés ED25519 avec un nom distinct afin de conserver l’ancienne clé.

```powershell
ssh-keygen -t ed25519 -f "$HOME\.ssh\id_ed25519_boreal"
```

![Création de la clé](images/03-creation-cle.png)

J’ai transféré uniquement la clé publique vers le serveur et ouvert une session SSH avec mon compte personnel.

```powershell
scp -o PubkeyAuthentication=no "$HOME\.ssh\id_ed25519_boreal.pub" B300157440@10.7.236.240:~/cle-boreal.pub
ssh -o PubkeyAuthentication=no B300157440@10.7.236.240
```

Sur le serveur, j’ai ajouté la nouvelle clé sans supprimer l’ancienne et réglé les permissions.

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
cat ~/cle-boreal.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
ssh-keygen -lf ~/.ssh/authorized_keys
exit
```

Deux empreintes ED25519 sont affichées. La clé privée reste sur mon PC et ne doit pas être publiée sur GitHub.

![Installation de la clé](images/04-installation-cle.png)

## 4. Test final

Depuis PowerShell, j’ai testé uniquement l’authentification par clé publique avec la nouvelle clé.

```powershell
ssh -i "$HOME\.ssh\id_ed25519_boreal" -o IdentitiesOnly=yes -o PreferredAuthentications=publickey B300157440@10.7.236.240 whoami
```

Après la saisie de la phrase secrète de la clé privée, le serveur a retourné `B300157440`, sans demander le mot de passe du compte Linux.

![Test SSH réussi](images/05-test-ssh.png)

## 5. Conclusion

Mon compte personnel possède le rôle Administrator dans Proxmox. La connexion Web et la connexion SSH par clé publique sont fonctionnelles. Le compte root reste réservé aux opérations qui le nécessitent, notamment le dépannage. Aucun droit des autres utilisateurs n’a été modifié.
