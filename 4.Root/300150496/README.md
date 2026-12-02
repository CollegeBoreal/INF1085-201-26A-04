# 🔐 root – Comptes administrateurs Proxmox

### Auteur : Aymen
### Numéro étudiant : 300150496
### Environnement : Serveur Proxmox VE (server237 – 10.7.236.237)
### Sujet : Création d'un compte administrateur individuel et sécurisation par clé SSH.

## 🎯 1. Objectifs du travail

L'objectif de ce laboratoire est de remplacer l'utilisation quotidienne du compte root@pam par un compte administrateur individuel. Cette méthode permet d'assurer la traçabilité des actions, d'éviter le partage des mots de passe et de sécuriser l'accès au serveur grâce à une authentification par clé SSH.

*Insérer la capture de l'environnement Proxmox.*

## 🛠️ 2. Procédure et preuves

### 2.1. Création de l'utilisateur Linux

La première étape consiste à créer un utilisateur au niveau du système d'exploitation Linux (Debian) du serveur Proxmox. L'authentification utilise le realm @pam (Pluggable Authentication Modules).

**Commandes à exécuter :**

```
adduser B300150496
id B300150496
```

Lors de la création, les informations de l'utilisateur doivent être renseignées. La commande `id` permet ensuite de vérifier son UID, son GID et son appartenance aux groupes.

**Preuve :**

*Insérer la capture de la création de l'utilisateur B300150496.*

### 2.2. Ajout de l'utilisateur dans Proxmox et attribution des droits

Une fois l'utilisateur Linux créé, il faut l'enregistrer dans la base de données de Proxmox et lui attribuer les droits d'administration.

**Commandes à exécuter :**

```
pveum user add B300150496@pam

pveum aclmod / -user B300150496@pam -role Administrator

pveum user list

pveum acl list
```

Ces commandes permettent d'ajouter l'utilisateur, de lui attribuer le rôle Administrator sur le chemin racine (/) et de vérifier ses permissions.

**Preuve :**

*Insérer la capture montrant le compte B300150496@pam et le rôle Administrator.*

### 2.3. Connexion à l'interface Web

Le nouveau compte administrateur doit être testé sur l'interface graphique de Proxmox.

**Paramètres de connexion :**

- Adresse : https://10.7.236.237:8006
- User name : B300150496
- Realm : Linux PAM standard authentication
- Password : mot de passe défini lors de la création du compte.

Cette étape permet de vérifier que le compte individuel fonctionne correctement sans utiliser le compte root.

**Preuves :**

*Insérer la capture de la page de connexion.*

*Insérer la capture de l'interface Proxmox après connexion.*

*Insérer la capture des permissions du compte B300150496@pam.*

### 2.4. Authentification par clé SSH

Pour sécuriser l'accès en ligne de commande, une paire de clés SSH de type Ed25519 doit être générée sur le poste client Windows. La clé publique doit ensuite être copiée sur le serveur Proxmox.

**Commandes à exécuter dans Windows PowerShell :**

Génération de la clé SSH :

```
ssh-keygen -t ed25519
```

Copie de la clé publique vers le serveur :

```
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh B300150496@10.7.236.237 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

**Preuve de génération :**

*Insérer la capture de la génération de la paire de clés SSH.*

**Test de connexion SSH :**

```
ssh B300150496@10.7.236.237
```

Cette commande permet de vérifier que l'utilisateur peut accéder au serveur grâce à sa clé SSH, sans saisir le mot de passe du compte Linux.

**Preuve :**

*Insérer la capture de la connexion SSH avec le compte B300150496.*

## 🔒 3. Recommandations de sécurité

Les bonnes pratiques de sécurité recommandées dans ce laboratoire sont les suivantes :

- Créer un compte individuel pour chaque administrateur.
- Éviter le partage du compte root.
- Utiliser les clés SSH pour sécuriser les connexions à distance.
- Utiliser les ACL Proxmox pour gérer les permissions.
- Protéger la clé privée SSH.
- Réserver le compte root aux opérations de maintenance et aux situations d'urgence.

## 🎓 4. Résultats attendus

- ✅ Création du compte individuel B300150496@pam.
- ✅ Attribution du rôle Administrator.
- ✅ Connexion à l'interface Web de Proxmox.
- ✅ Authentification SSH par clé publique.
- ✅ Traçabilité des actions administratives dans l'onglet Tasks.
- ✅ Réduction de l'utilisation du compte root.

## 5. Conclusion

Ce laboratoire permet de comprendre l'importance de la gestion des comptes administrateurs et de la sécurisation des accès à un serveur Proxmox VE.

La création du compte individuel B300150496@pam permet d'améliorer la gestion des permissions et la traçabilité des opérations administratives. L'utilisation d'une clé SSH renforce également la sécurité des connexions à distance.

Ces pratiques contribuent à une administration plus sécurisée et professionnelle de l'infrastructure informatique.

**Réalisé par : Aymen**

**Numéro étudiant : 300150496**
