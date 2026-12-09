# 🔐 Sécurisation des accès administrateur à Proxmox VE

### Comptes individuels · Permissions ACL · Authentification SSH par clé publique

![Proxmox VE](https://img.shields.io/badge/Proxmox_VE-9.2.2-E57000?style=for-the-badge&logo=proxmox&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-PAM-263238?style=for-the-badge&logo=linux&logoColor=white)
![SSH](https://img.shields.io/badge/SSH-ED25519-198754?style=for-the-badge)

**Étudiant : Amine Belhenniche**  
**Numéro étudiant : 300151588**  
**Serveur : server238**  
**Machine virtuelle : Kali-amine — VM 105**  
**Date : 18 novembre 2026**

---

## 🎯 Objectif

L'objectif de cet atelier est de sécuriser les accès administrateur à Proxmox VE en utilisant un compte personnel plutôt que le compte partagé `root@pam`.

Ce travail présente la vérification du compte Linux, la gestion des permissions ACL, l'accès à la machine virtuelle Kali Linux et la procédure de configuration de l'authentification SSH par clé publique.

## 📚 Sommaire

1. Présentation de l'environnement
2. Vérification de l'accès au nœud
3. Vérification du compte Linux
4. Enregistrement dans Proxmox
5. Contrôle des permissions ACL
6. Connexion à l'interface Web
7. Vérification de la machine virtuelle
8. Connexion Linux et SSH
9. Configuration de la clé SSH
10. Validation finale
11. Recommandations et conclusion

## 🖥️ 1. Présentation de l'environnement

| Élément | Configuration |
|:--|:--|
| Hyperviseur | Proxmox VE 9.2.2 |
| Nœud | server238 |
| Adresse IP | 10.7.236.235 |
| Compte Linux | b300151588 |
| Compte Proxmox | b300151588@pam |
| Rôle | Administrator |
| Machine virtuelle | Kali-amine |
| ID de la VM | 105 |
| Système d'exploitation de la VM | Kali Linux |
| Mémoire RAM | 2048 Mo |
| Disque virtuel | 32 Go |
| Authentification | Linux PAM |
| Clé SSH prévue | ED25519 |

L'utilisation d'un compte individuel permet d'améliorer la sécurité, la gestion des permissions et la traçabilité des opérations réalisées sur le serveur.

## 🛡️ 2. Vérification de l'accès au nœud

Dans le Shell du serveur Proxmox, la commande suivante permet de vérifier l'identité de l'utilisateur connecté :

```bash
whoami
```

Pour vérifier le nom du serveur :

```bash
hostname
```

Le serveur utilisé dans cet atelier est `server238`.

*Capture à insérer : accès au Shell du serveur Proxmox.*

## 👤 3. Vérification du compte Linux

La commande suivante permet de vérifier l'existence de mon compte Linux :

```bash
id b300151588
```

Si le compte n'existe pas, un administrateur peut le créer avec :

```bash
adduser b300151588
```

Le compte personnel permet de distinguer mes opérations de celles des autres administrateurs.

*Capture à insérer : résultat réel de la commande id.*

## 🧩 4. Enregistrement dans Proxmox

Pour enregistrer le compte Linux dans Proxmox, si celui-ci n'existe pas déjà :

```bash
pveum user add b300151588@pam
```

Pour afficher les utilisateurs :

```bash
pveum user list
```

La liste des utilisateurs montre que mon compte `b300151588@pam` est présent et activé.

| Champ | Valeur |
|:--|:--|
| Utilisateur | b300151588@pam |
| Enable | 1 |
| Expire | 0 |
| Realm | pam |

*Figure 1 — Vérification du compte personnel dans Proxmox.*

## 🔑 5. Contrôle des permissions ACL

Pour attribuer les droits d'administrateur au compte personnel, si nécessaire :

```bash
pveum aclmod / -user b300151588@pam -role Administrator
```

Pour vérifier les permissions existantes :

```bash
pveum acl list
```

Les permissions visibles dans la liste ACL sont les suivantes :

| Champ | Résultat |
|:--|:--|
| Path | / |
| Roleid | Administrator |
| Type | user |
| Ugid | b300151588@pam |
| Propagate | 1 |

Le compte dispose du rôle Administrator sur la racine de Proxmox, avec propagation des permissions aux ressources enfants.

*Figure 2 — Vérification des permissions ACL du compte b300151588@pam.*

**Remarque :** dans un environnement professionnel, il est recommandé d'appliquer le principe du moindre privilège.

## 🌐 6. Connexion à l'interface Web

Pour accéder à l'interface Web de Proxmox, utiliser l'adresse suivante :

https://10.7.236.235:8006

Informations de connexion :

- **Utilisateur :** b300151588
- **Realm :** Linux PAM standard authentication
- **Mot de passe :** mot de passe personnel Linux
- **Serveur :** server238

Après la connexion, sélectionner la machine virtuelle `105 (Kali-amine)`.

*Capture à insérer : interface Proxmox ouverte avec mon compte personnel et ma VM sélectionnée.*

## 🖥️ 7. Vérification de la machine virtuelle Kali-amine

Pour afficher les machines virtuelles présentes sur le serveur :

```bash
qm list
```

Les informations visibles pour ma machine virtuelle sont :

| VMID | Nom | Statut | RAM | Disque |
|:--|:--|:--|:--|:--|
| 105 | Kali-amine | running | 2048 Mo | 32 Go |

Pour afficher sa configuration :

```bash
qm config 105
```

Pour vérifier son état :

```bash
qm status 105
```

Pour démarrer la machine virtuelle si elle est arrêtée :

```bash
qm start 105
```

La capture de la commande `qm list` confirme que la machine virtuelle Kali-amine est présente et en cours d'exécution.

*Figure 3 — Liste des machines virtuelles avec la VM 105 Kali-amine.*

## 💻 8. Connexion Linux et SSH

### Connexion SSH avec mot de passe

Depuis PowerShell sur Windows :

```powershell
ssh b300151588@10.7.236.235
```

Cette commande permet de se connecter à distance au serveur Proxmox avec mon compte personnel.

Pour vérifier l'identité et le serveur après la connexion :

```bash
whoami
hostname
```

*Capture à insérer après validation de la connexion SSH.*

## 🔐 9. Configuration de la clé SSH

### Étape 1 — Vérifier l'existence d'une clé SSH

Dans PowerShell :

```powershell
Get-ChildItem "$HOME\.ssh\*.pub"
```

Cette commande permet de vérifier si une clé publique existe déjà.

### Étape 2 — Générer une clé ED25519 si nécessaire

```powershell
ssh-keygen -t ed25519
```

Deux fichiers sont normalement générés :

- `id_ed25519` : clé privée.
- `id_ed25519.pub` : clé publique.

La clé privée doit rester confidentielle.

### Étape 3 — Transférer la clé publique

Dans PowerShell :

```powershell
Get-Content "$HOME\.ssh\id_ed25519.pub" | ssh b300151588@10.7.236.235 "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys"
```

Cette commande ajoute la clé publique au fichier `authorized_keys` du compte Linux sans supprimer les clés déjà présentes.

### Étape 4 — Vérifier les permissions SSH

Sur le serveur, avec mon compte personnel :

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

### Étape 5 — Tester l'authentification par clé publique

Depuis PowerShell :

```powershell
ssh -o PreferredAuthentications=publickey -o PasswordAuthentication=no b300151588@10.7.236.235
```

Le résultat attendu est l'ouverture d'une session Linux avec le compte personnel sans authentification par mot de passe du serveur.

```bash
b300151588@server238:~$
```

*Capture à insérer après réussite du test SSH par clé publique.*

## ✅ 10. Validation finale

| Contrôle | État |
|:--|:--:|
| Serveur Proxmox accessible lors de la capture | ✅ |
| Compte Proxmox présent | ✅ |
| Compte Proxmox activé | ✅ |
| Permissions Administrator | ✅ |
| Machine virtuelle Kali-amine créée | ✅ |
| VM 105 en cours d'exécution | ✅ |
| Mémoire RAM de 2 Go | ✅ |
| Disque virtuel de 32 Go | ✅ |
| Vérification du compte Linux avec id | À confirmer |
| Connexion Web avec mon compte | À confirmer |
| Connexion SSH avec mot de passe | À confirmer |
| Configuration de la clé ED25519 | À confirmer |
| Connexion SSH par clé publique | À confirmer |

## 🧠 11. Recommandations de sécurité

- Utiliser un compte individuel pour chaque administrateur.
- Réserver le compte `root@pam` aux opérations exceptionnelles.
- Utiliser des mots de passe complexes.
- Privilégier l'authentification SSH par clé publique.
- Ne jamais partager ou publier la clé privée sur GitHub.
- Vérifier régulièrement les permissions ACL.
- Appliquer le principe du moindre privilège.
- Maintenir le serveur Proxmox et les machines virtuelles à jour.
- Vérifier l'empreinte du serveur lors de la première connexion SSH.

---

## 🎯 Conclusion

Cet atelier m'a permis de comprendre la sécurisation des accès administrateur dans Proxmox VE, notamment la gestion des comptes individuels, les permissions ACL et le fonctionnement de l'authentification SSH par clé publique.

Mon compte `b300151588@pam` est présent dans Proxmox et dispose du rôle Administrator. Ma machine virtuelle `Kali-amine`, identifiée par le numéro 105, est également présente et opérationnelle dans la capture fournie.

La validation de la connexion SSH par clé publique permettra de compléter la sécurisation des accès.

---

**Amine Belhenniche — 300151588**  
**Collège Boréal — Technique des systèmes informatiques**  
**INF1085 — Administration Linux**  
**Proxmox VE 9.2.2 — server238**
