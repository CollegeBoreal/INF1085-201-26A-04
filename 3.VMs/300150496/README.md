# 🔐 root - Comptes administrateurs Proxmox

### Auteur : Medjras Aymen Mohamed Amine
### Numéro étudiant : B300150496
### Environnement : Serveur Proxmox VE (server237 - 10.7.236.237)
### Sujet : Création d'un compte administrateur individuel et sécurisation par clé SSH

## 🎯 1. Objectifs du travail

L'objectif de ce laboratoire est de limiter l'utilisation quotidienne du compte root@pam en créant un compte administrateur individuel. Cette méthode améliore la traçabilité des actions et sécurise les accès SSH.

> Les captures de ce document sont des illustrations de référence provenant du rapport initial, et non des preuves d'exécution avec mon compte.

![Environnement de référence](https://github.com/user-attachments/assets/ab353d1f-473b-475f-905d-f177b0d96f13)

## 🛠️ 2. Procédure

### 2.1. Création de l'utilisateur Linux

Créer un utilisateur Debian pour utiliser l'authentification PAM.

```bash
adduser --allow-bad-names B300150496
id B300150496
```

La commande `id` permet de vérifier l'UID, le GID et les groupes de l'utilisateur. Selon la version de Debian, l'option autorisant les majuscules peut être `--force-badname` plutôt que `--allow-bad-names`.

<img width="1680" height="936" alt="Capture de terminal _ utilisateurs Proxmox répertoriés" src="https://github.com/user-attachments/assets/84a62e44-5ea8-451f-90ab-4807524b8baf" />

### 2.2. Ajout de l'utilisateur dans Proxmox et attribution des droits

```bash
pveum user add B300150496@pam
pveum aclmod / -user B300150496@pam -role Administrator
pveum user list
pveum acl list
```

Vérifier que le compte possède le rôle Administrator sur le chemin `/`, avec propagation activée.

<img width="1818" height="865" alt="Terminal Proxmox _ utilisateurs et permissions" src="https://github.com/user-attachments/assets/b9832b12-6451-435f-a49f-ed4f1c1d10d1" />


### 2.3. Connexion à l'interface Web

- Adresse : https://10.7.236.237:8006
- User name : B300150496
- Realm : Linux PAM standard authentication

Tester la connexion avec le compte individuel.

<img width="1618" height="972" alt="Connexion Proxmox VE mise à jour" src="https://github.com/user-attachments/assets/645ca7c3-c7ed-465d-8aef-a73e7392cfe4" />

![Capture de référence 2](https://github.com/user-attachments/assets/85a060f0-cf93-41dd-88ea-3d1b2e059231)
![Capture de référence 3](https://github.com/user-attachments/assets/5c124142-bc97-4756-b9dd-aea2fdc94ce5)

### 2.4. Authentification par clé SSH

Générer une paire de clés Ed25519 depuis Windows PowerShell. Ne jamais partager la clé privée.

```powershell
ssh-keygen -t ed25519
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub" | ssh B300150496@10.7.236.237 "umask 077; mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

![Génération de clé — référence](https://github.com/user-attachments/assets/775825ff-c438-4e7b-a4f5-5457904fb12e)

Tester l'authentification par clé publique :

```powershell
ssh -o PreferredAuthentications=publickey B300150496@10.7.236.237
```

La connexion doit réussir sans demander le mot de passe du compte Linux. Une phrase secrète de la clé peut être demandée.

![Test SSH — référence](https://github.com/user-attachments/assets/2016f1ad-e3f7-4e80-8b2b-a9f454f48a08)

## 3. Recommandations de sécurité

- Créer un compte individuel pour chaque administrateur.
- Utiliser des clés SSH pour les accès à distance.
- Attribuer les droits nécessaires avec les ACL Proxmox.
- Réserver root@pam aux opérations de maintenance et de dépannage nécessitant ce compte.
- Ne pas confondre le rôle Administrator de Proxmox avec les privilèges root du système Linux.

## 🎓 Résultats attendus

- Compte individuel B300150496@pam fonctionnel.
- Traçabilité des tâches administratives dans l'interface Proxmox.
- Authentification SSH par clé publique fonctionnelle.
- Réduction de l'utilisation quotidienne du compte root.

Les résultats doivent être confirmés par des tests et des captures personnelles. L'installation d'une clé publique ne désactive pas automatiquement l'authentification SSH par mot de passe.
