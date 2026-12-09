# 🔐 Laboratoire 4 — root

 1. Informations générales

| Information | Valeur |
|---|---|
| Établissement | Collège Boréal |
| Cours | INF1085 — Administration Linux |
| Étudiante | Fairouz Sadoun |
| Identifiant étudiant | 300155881 |
| Groupe | 04 |
| Date | 2 décembre 2026 |
| Serveur Proxmox | server239 |
| Adresse IP | 10.7.236.239 |
| Version Proxmox VE | 9.2.2 |
| Compte personnel | B300155881@pam |

2. Objectif

Dans ce laboratoire, j'ai appris à sécuriser l'accès à Proxmox en utilisant un compte administrateur individuel au lieu d'utiliser systématiquement le compte partagé root. J'ai créé mon utilisateur Linux, configuré ses permissions dans Proxmox et testé l'authentification SSH par mot de passe puis par clé publique.

 3. Création de mon utilisateur Linux

Dans le Shell du serveur Proxmox, j'ai d'abord vérifié si mon compte existait.

```bash
id B300155881
```

Le système m'a indiqué que cet utilisateur n'existait pas.

![Vérification avant création](images/01-verification-utilisateur.png)

J'ai ensuite créé mon utilisateur avec la commande :

```bash
adduser B300155881
```

J'ai choisi un mot de passe personnel, laissé les champs facultatifs vides et confirmé les informations. J'ai vérifié la création du compte :

```bash
id B300155881
```

Résultat obtenu :

```text
uid=1008(B300155881) gid=1008(B300155881) groups=1008(B300155881),100(users)
```

![Création et vérification du compte Linux](images/02-creation-utilisateur.png)

 4. Ajout de mon compte dans Proxmox

J'ai vérifié la liste des utilisateurs, puis ajouté mon compte au domaine PAM pour utiliser mon authentification Linux dans Proxmox.

```bash
pveum user list | grep 'B300155881'
pveum user add B300155881@pam
pveum user list | grep 'B300155881'
```

Mon compte B300155881@pam apparaît dans la liste et il est activé.

![Ajout du compte dans Proxmox](images/03-ajout-proxmox.png)

## 5. Attribution du rôle Administrator

Conformément aux consignes du professeur, j'ai attribué le rôle Administrator à mon compte sur le chemin racine de Proxmox.

```bash
pveum aclmod / -user B300155881@pam -role Administrator
pveum acl list | grep 'B300155881@pam'
```

Voici les permissions obtenues :

| Paramètre | Résultat |
|---|---|
| Chemin | / |
| Rôle | Administrator |
| Type | user |
| Utilisateur | B300155881@pam |
| Propagation | 1 |

![Vérification du rôle et des permissions ACL](images/04-permissions-acl.png)

J'ai également consulté les rôles existants :

```bash
pveum role list
```

![Liste des rôles Proxmox](images/05-liste-roles.jpg)

Les permissions Proxmox sont gérées par les ACL. Le rôle Administrator dans Proxmox ne donne pas automatiquement les privilèges root dans le terminal Linux.

 6. Connexion à l'interface Web

J'ai accédé au serveur à l'adresse :

```text
https://10.7.236.239:8006
```

J'ai quitté le compte root@pam et je me suis connectée avec mon compte personnel B300155881 dans le domaine Linux PAM. J'ai ouvert le Shell du serveur et utilisé mes identifiants Linux. Le journal des tâches affiche mes sessions Shell sous B300155881@pam.

![Connexion Web avec mon compte personnel](images/06-connexion-web.png)

 7. Vérification de ma paire de clés SSH existante

Depuis Windows PowerShell, j'ai vérifié les fichiers présents dans mon dossier SSH :

```powershell
Get-ChildItem "$env:USERPROFILE\.ssh"
```

| Fichier | Utilisation |
|---|---|
| inf1085_300155881 | Clé privée |
| inf1085_300155881.pub | Clé publique |
| known_hosts | Enregistrement des serveurs SSH connus |
| known_hosts.old | Ancienne copie du fichier known_hosts |

![Mes clés SSH existantes](images/07-cles-existantes.jpg)

J'ai réutilisé ma paire de clés Ed25519 créée dans le laboratoire précédent. Je n'avais donc pas besoin de générer une nouvelle clé.

 8. Connexion SSH avec mot de passe

Dans PowerShell, j'ai lancé la connexion vers le serveur Proxmox :

```powershell
ssh B300155881@10.7.236.239
```

Lors de ma première connexion, SSH m'a demandé de confirmer l'identité du serveur. J'ai vérifié son empreinte depuis le Shell Proxmox avec la commande :

```bash
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

![Vérification de l'empreinte du serveur dans le Shell](images/06-connexion-web-et-empreinte.jpg)

L'empreinte correspondait à celle affichée par PowerShell. J'ai accepté la clé du serveur. La première connexion s'est fermée, puis j'ai relancé la commande SSH et saisi mon mot de passe Linux. La connexion a réussi.

```text
B300155881@server239:~$
```

![Connexion SSH avec le mot de passe personnel](images/08-connexion-ssh-mot-de-passe.jpg)

 9. Installation de ma clé publique sur le serveur

J'ai quitté la session SSH avec la commande `exit`. Depuis PowerShell, j'ai transféré uniquement ma clé publique dans le fichier authorized_keys de mon compte Linux.

```powershell
Get-Content "$env:USERPROFILE\.ssh\inf1085_300155881.pub" | ssh -o PubkeyAuthentication=no B300155881@10.7.236.239 "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys"
```

J'ai saisi mon mot de passe Linux. Cette commande crée le dossier .ssh si nécessaire et ajoute la clé publique au fichier authorized_keys, avec des permissions restrictives pour les nouveaux fichiers. Elle ne transfère pas ma clé privée.

![Installation de ma clé publique](images/09-installation-cle-publique.jpg)

 10. Test de la connexion SSH par clé

J'ai testé l'authentification en précisant la clé privée à utiliser :

```powershell
ssh -i "$env:USERPROFILE\.ssh\inf1085_300155881" -o IdentitiesOnly=yes -o PreferredAuthentications=publickey B300155881@10.7.236.239
```

PowerShell m'a demandé la phrase secrète de ma clé privée. Après l'avoir saisie, j'ai accédé au serveur sans avoir à saisir le mot de passe de mon compte Linux.

![Connexion SSH réussie par clé](images/10-connexion-ssh-cle.png)

### Vérification finale

```bash
whoami
hostname
ssh-keygen -lf ~/.ssh/authorized_keys
```

J'ai obtenu mon identifiant B300155881, le nom du serveur server239 et l'empreinte de ma clé publique Ed25519, portant le commentaire ubuntu-300155881.

![Vérification de mon identité et de ma clé autorisée](images/11-verification-finale.png)

La phrase secrète sert à protéger ma clé privée sur mon ordinateur, tandis que le mot de passe Linux sert à authentifier mon compte auprès du serveur. Ma clé privée reste confidentielle.

 11. Bonnes pratiques de sécurité

| Bonne pratique | Avantage |
|---|---|
| Créer un compte individuel | Identifier les actions de chaque administrateur |
| Attribuer les permissions par ACL | Contrôler les accès aux ressources Proxmox |
| Utiliser une clé SSH | Renforcer l'authentification |
| Protéger la clé privée par une phrase secrète | Éviter son utilisation non autorisée |
| Ne pas partager les mots de passe | Préserver la sécurité des comptes |
| Réserver root aux interventions nécessaires | Limiter l'utilisation des privilèges élevés |

J'ai compris que le compte root doit être réservé au dépannage, à la maintenance d'urgence, aux réinitialisations de mots de passe et à la récupération du système. Je n'ai pas modifié ce compte partagé.

 12. Bilan

| Tâche | Résultat |
|---|---|
| Création et vérification de mon utilisateur Linux | ✅ Réussie |
| Ajout du compte PAM dans Proxmox | ✅ Réussi |
| Attribution et vérification du rôle Administrator | ✅ Réussies |
| Consultation des rôles | ✅ Réussie |
| Connexion à Proxmox avec mon compte personnel | ✅ Réussie |
| Vérification de mes clés existantes | ✅ Réussie |
| Connexion SSH avec mot de passe | ✅ Réussie |
| Installation de ma clé publique | ✅ Réussie |
| Authentification SSH par clé et vérification finale | ✅ Réussies |

13. Conclusion

Ce laboratoire m'a permis de comprendre pourquoi il est préférable d'utiliser un compte administrateur personnel plutôt qu'un compte root partagé. J'ai créé mon compte B300155881, configuré ses permissions dans Proxmox et sécurisé ma connexion à distance en réutilisant ma clé SSH Ed25519. J'ai vérifié que je pouvais me connecter au serveur server239 sans saisir mon mot de passe Linux lorsque j'utilise ma clé.

J'ai atteint les objectifs du laboratoire et je peux désormais administrer Proxmox avec mon propre compte.
