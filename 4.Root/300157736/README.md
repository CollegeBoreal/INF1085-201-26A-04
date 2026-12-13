
# 🔐 Sécurisation de l’accès à Proxmox VE

**Nom : Souhila Azzouz**  
**Numéro étudiant : 300157736**  
**Cours : INF1085 — Administration Linux**  
**Groupe : 4**  
**Établissement : Collège Boréal — Toronto**  
**Environnement : Proxmox VE 9.2.2**  
**Nœud : server1**  
**Compte Proxmox : B300157736@pam**  
**Adresse du serveur : 10.7.236.240**

---

## 🎯 Objectif

L’objectif de ce laboratoire est de sécuriser l’accès au serveur Proxmox VE en utilisant un compte administrateur individuel et une authentification SSH par clé publique.

L’utilisation d’un compte personnel permet d’assurer la traçabilité des opérations d’administration, de mieux gérer les permissions et de limiter l’utilisation du compte `root@pam` aux situations de dépannage et de récupération du système.

---

## 1. Vérification du compte et des droits

### 1.1 Connexion à l’interface Proxmox VE

J’ai accédé à l’interface Web de Proxmox VE à partir de l’adresse suivante.

```text
https://10.7.236.240:8006
```

Je me suis connectée avec mon compte étudiant en utilisant le domaine d’authentification Linux PAM.

| Paramètre | Valeur |
|---|---|
| Nom d’utilisateur | B300157736 |
| Domaine | Linux PAM |
| Compte Proxmox | B300157736@pam |
| Serveur | server1 |
| Adresse IP | 10.7.236.240 |
| Version | Proxmox VE 9.2.2 |

Après la connexion, j’ai sélectionné **server1 → Shell** pour accéder au terminal du serveur.

L’invite de commande affichée confirme l’ouverture de ma session personnelle.

```bash
B300157736@server1:~$
```

![Connexion au serveur Proxmox](images/01-session.png)

*Figure 1 — Connexion réussie au serveur Proxmox avec mon compte personnel B300157736@pam.*

### 1.2 Vérification de la liste des utilisateurs

Pour vérifier l’existence de mon compte dans Proxmox, j’ai consulté le résultat de la commande suivante depuis une session administrateur.

```bash
pveum user list
```

Cette commande permet d’afficher les utilisateurs enregistrés dans Proxmox VE ainsi que leur état.

![Liste des utilisateurs Proxmox](images/02-compte.png)

*Figure 2 — Vérification de l’existence et de l’activation de mon compte B300157736@pam.*

| Élément | Résultat |
|---|---|
| User ID | B300157736@pam |
| Enable | 1 |
| Expire | 0 |
| État | Actif |

Mon compte existe dans la liste des utilisateurs et il est activé.

### 1.3 Vérification des permissions administratives

J’ai vérifié les permissions attribuées à mon compte à l’aide de la commande suivante.

```bash
pveum acl list
```

Cette commande permet d’afficher les listes de contrôle d’accès (ACL) configurées dans Proxmox VE.

| Chemin | Utilisateur | Rôle | Propagation |
|---|---|---|---|
| `/` | B300157736@pam | Administrator | 1 (true) |

![Permissions administratives Proxmox](images/03-droits.png)

*Figure 3 — Attribution du rôle Administrator à mon compte B300157736@pam sur le chemin racine.*

Le résultat confirme que mon compte possède le rôle `Administrator` sur le chemin `/`, avec la propagation activée.

Ces permissions me permettent d’administrer les ressources Proxmox, notamment les machines virtuelles, les ressources de stockage et les configurations de l’environnement de virtualisation.

---

## 2. Installation et configuration de la clé SSH

### 2.1 Génération d’une paire de clés SSH

Depuis Windows PowerShell, j’ai généré une paire de clés SSH en utilisant l’algorithme Ed25519.

```powershell
ssh-keygen -t ed25519
```

Cette commande a généré deux fichiers dans le répertoire `.ssh` de mon ordinateur Windows.

| Fichier | Description |
|---|---|
| id_ed25519 | Clé privée conservée sur mon ordinateur |
| id_ed25519.pub | Clé publique à transférer vers le serveur |

Les clés ont été enregistrées dans le répertoire suivant.

```text
C:\Users\user\.ssh\
```

La clé privée doit rester confidentielle et ne doit jamais être publiée sur GitHub.

### 2.2 Transfert de la clé publique vers le serveur

Après la génération des clés, j’ai transféré ma clé publique vers mon compte personnel sur le serveur Proxmox avec la commande suivante.

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh B300157736@10.7.236.240 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

Lors de cette opération, le serveur m’a demandé le mot de passe de mon compte afin d’autoriser le transfert de la clé publique.

![Génération et transfert de la clé SSH](images/04-cle.png)

*Figure 4 — Génération de la paire de clés Ed25519 et transfert de la clé publique vers le serveur Proxmox.*

### 2.3 Configuration des permissions SSH

La commande précédente a exécuté les opérations suivantes sur le serveur Linux.

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
cat >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

Les permissions configurées permettent de protéger le répertoire SSH et le fichier contenant les clés publiques autorisées.

| Commande | Fonction |
|---|---|
| `mkdir -p ~/.ssh` | Créer le répertoire SSH au besoin |
| `chmod 700 ~/.ssh` | Réserver l’accès au répertoire à son propriétaire |
| `cat >> ~/.ssh/authorized_keys` | Ajouter la clé publique reçue |
| `chmod 600 ~/.ssh/authorized_keys` | Réserver la lecture et l’écriture au propriétaire |

---

## 3. Test final de connexion SSH

### 3.1 Connexion depuis Windows PowerShell

Après avoir installé ma clé publique, j’ai effectué une nouvelle connexion SSH vers le serveur Proxmox.

```powershell
ssh B300157736@10.7.236.240
```

La connexion a été établie avec succès et le terminal a affiché les informations suivantes.

```text
Linux server1 7.0.2-6-pve

B300157736@server1:~$
```

![Connexion SSH réussie](images/05-ssh.png)

*Figure 5 — Connexion SSH réussie depuis Windows PowerShell vers le serveur Proxmox avec mon compte personnel.*

Contrairement au premier transfert de la clé publique, cette connexion s’est effectuée sans nouvelle demande du mot de passe du compte Linux.

### 3.2 Vérification complémentaire de l’authentification

Pour confirmer explicitement l’authentification par clé publique, la commande suivante peut être utilisée depuis Windows PowerShell.

```powershell
ssh -o PreferredAuthentications=publickey B300157736@10.7.236.240 whoami
```

Résultat attendu.

```text
B300157736
```

Cette vérification complémentaire reste à documenter.

---

## 4. Bonnes pratiques de sécurité

Dans le cadre de ce laboratoire, j’ai étudié les bonnes pratiques permettant de sécuriser l’administration d’un serveur Proxmox VE.

- Utiliser un compte individuel pour chaque administrateur.
- Éviter le partage du compte root.
- Utiliser une authentification SSH par clé publique.
- Protéger les clés privées.
- Configurer correctement les permissions du répertoire SSH.
- Vérifier les rôles et les listes de contrôle d’accès.
- Assurer la traçabilité des opérations administratives.
- Réserver le compte root aux interventions d’urgence.

---

## 5. Bilan du laboratoire

| Vérification | Résultat |
|---|---|
| Existence du compte personnel | ✅ Confirmée |
| Activation du compte PAM | ✅ Confirmée |
| Connexion à l’interface Web Proxmox | ✅ Réussie |
| Accès au Shell de server1 | ✅ Réussi |
| Attribution du rôle Administrator | ✅ Confirmée |
| Vérification des ACL | ✅ Réalisée |
| Propagation des permissions | ✅ Activée |
| Génération des clés Ed25519 | ✅ Réalisée |
| Transfert de la clé publique | ✅ Réussi |
| Configuration des permissions SSH | ✅ Réalisée |
| Connexion SSH sans nouvelle demande du mot de passe | ✅ Réussie |
| Test imposant exclusivement la clé publique | ⏳ À confirmer |

---

## 6. Conclusion

Ce laboratoire m’a permis de comprendre l’importance de la sécurisation des accès administratifs dans un environnement de virtualisation Proxmox VE.

J’ai vérifié l’existence de mon compte personnel `B300157736@pam` ainsi que les permissions administratives qui lui sont attribuées.

J’ai également généré une paire de clés SSH Ed25519, transféré ma clé publique vers le serveur et configuré les permissions nécessaires.

Après cette configuration, j’ai réussi à établir une connexion SSH depuis Windows PowerShell vers le serveur `server1` sans ressaisir le mot de passe de mon compte Linux.

Cette expérience m’a permis de développer mes compétences en administration Linux, en gestion des utilisateurs, en configuration des permissions et en sécurisation des connexions à distance.

---

## 📚 Références du cours

- [Collège Boréal — INF1085 — 4.Root](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/4.Root)
- [Critères de participation — Groupe 4](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/4.Root/.scripts/Participation-group4.md)
- [Configuration des clés SSH — X.Linux/3.keys](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/X.Linux/3.keys)

---

**Réalisé par Souhila Azzouz**  
**Numéro étudiant : 300157736**  
**INF1085 — Administration Linux**  
**Collège Boréal — Automne 2026**
