
# INF1085 – Administration Linux

## Rapport de laboratoire 4 « Root – Un compte par administrateur »

**ID étudiant** `300151753`

## 1. Présentation

Dans ce laboratoire, j’ai configuré mon compte personnel pour administrer Proxmox VE. L’utilisation d’un compte par administrateur permet d’associer les actions à la personne qui les effectue. J’ai utilisé `root@pam` pour attribuer le rôle demandé et effectuer les vérifications dans le Shell du nœud.

## 2. Environnement

| Élément | Configuration |
|---|---|
| Rack | Rack 2 |
| Serveur | S35, emplacement U33 |
| Nœud Proxmox | `server238` |
| Adresse Web | `https://10.7.236.235:8006` |
| Version | Proxmox VE 9.2.2 |
| Compte personnel | `B300151753@pam` |
| Poste client | Windows avec PowerShell |

## 3. Vérifier les utilisateurs Proxmox

Dans l’interface Web, j’ai ouvert le **Shell** de `server238` avec `root@pam` et affiché les comptes Proxmox.

```bash
pveum user list
```

Mon compte `B300151753@pam` figurait déjà dans la liste. Sa valeur `enable` était à `1`, ce qui confirme qu’il était activé.

![Figure 1 — Mon compte Proxmox est activé](images/utilisateur-proxmox.png)

## 4. Vérifier les rôles

J’ai affiché la liste des rôles disponibles dans Proxmox.

```bash
pveum role list
```

Le rôle `Administrator` apparaît dans le tableau, avec ses privilèges dans la colonne `privs`.

![Figure 2 — Le rôle Administrator dans la liste des rôles](images/roles.png)

## 5. Attribuer et vérifier les droits de mon compte

J’ai d’abord consulté les autorisations associées à mon compte. Le résultat affichait le rôle `PVEAdmin` sur `/vms/106`. J’ai ensuite attribué le rôle `Administrator` sur `/`, comme demandé dans le TP, puis relancé la vérification.

```bash
pveum acl list | grep -F 'B300151753@pam'
pveum aclmod / -user B300151753@pam -role Administrator
pveum acl list | grep -F 'B300151753@pam'
```

La deuxième vérification affiche le rôle `Administrator` sur `/` pour `B300151753@pam`. La valeur `1` dans la colonne de propagation indique que l’autorisation s’applique aussi aux ressources sous ce chemin.

![Figure 3 — Mes autorisations avant et après l’attribution du rôle](images/permissions.png)

## 6. Vérifier mon compte Linux

Je me suis connecté depuis PowerShell avec mon compte personnel. Dans la session SSH, j’ai exécuté `id`.

```text
ssh B300151753@10.7.236.235
id
```

Le résultat confirme que mon compte Linux `B300151753` existait déjà. Il a l’UID `1007`, le GID principal `1007` et appartient aussi au groupe `users`.

![Figure 4 — Résultat de la commande id sur server238](images/compte-linux.png)

## 7. Tester la connexion Web avec mon compte

J’ai accédé à `https://10.7.236.235:8006` avec l’identifiant `B300151753` et le domaine **Linux PAM**. Une fois connecté, l’interface affichait `B300151753@pam` en haut à droite.

Après l’attribution du rôle `Administrator`, j’ai actualisé la page et j’ai pu ouvrir le **Shell** de `server238` depuis mon compte personnel. J’ai ensuite ouvert une session Linux dans cette console avec `B300151753`.

![Figure 5 — Connexion à Proxmox VE avec mon compte personnel](images/connexion-web.png)

## 8. Créer la clé SSH

J’ai créé une paire de clés Ed25519 dans PowerShell sur mon PC Windows.

```powershell
ssh-keygen -t ed25519
```

J’ai utilisé l’emplacement proposé dans le dossier `.ssh` de mon profil Windows. La commande a créé `id_ed25519` pour la clé privée et `id_ed25519.pub` pour la clé publique.

![Figure 6 — Création de ma paire de clés Ed25519](images/creation-cle-ssh.png)

## 9. Copier la clé publique sur le serveur

Depuis PowerShell, j’ai envoyé le contenu de `id_ed25519.pub` vers le fichier `~/.ssh/authorized_keys` de mon compte sur `server238`.

```powershell
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub" | ssh B300151753@10.7.236.235 'umask 077; mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys'
```

J’ai utilisé le mot de passe du compte Linux pour cette installation. La commande a ajouté la clé publique au fichier `authorized_keys` et a fixé les permissions à `700` pour le dossier `.ssh` et `600` pour le fichier. Ma clé privée est restée sur mon PC.

## 10. Tester la connexion SSH avec la clé

J’ai indiqué explicitement la clé privée à utiliser et limité le test à l’authentification par clé publique.

```powershell
ssh -o PreferredAuthentications=publickey -o IdentitiesOnly=yes -i "$env:USERPROFILE\.ssh\id_ed25519" B300151753@10.7.236.235
```

J’ai obtenu l’invite `B300151753@server238:~$` sans qu’un mot de passe du serveur me soit demandé. Le test confirme que l’authentification par clé fonctionne.

![Figure 7 — Connexion SSH réussie avec la clé Ed25519](images/ssh-par-cle.png)

## 11. Difficultés rencontrées

- Lors du premier essai SSH, j’avais copié l’identifiant d’exemple `B300XXXXX`. La connexion a réussi lorsque je l’ai remplacé par mon identifiant complet `B300151753`.
- Le bouton **Shell** de Proxmox était grisé dans ma session personnelle. Après l’attribution du rôle `Administrator` et l’actualisation de la page, j’ai pu ouvrir le Shell.
- J’ai d’abord lancé `Get-ChildItem` dans le Shell Linux, qui a affiché `command not found`. J’ai relancé la commande dans Windows PowerShell pour vérifier les clés sur mon PC.

## 12. Résultat

- Mon compte Linux `B300151753` existe sur `server238` et son UID est `1007`.
- Mon compte Proxmox `B300151753@pam` est activé.
- Le rôle `Administrator` est attribué sur `/` avec la propagation activée.
- Je peux me connecter à Proxmox et ouvrir la console du nœud avec mon compte personnel.
- La connexion SSH par clé Ed25519 fonctionne depuis mon PC.

J’utilise mon compte personnel pour l’administration courante et je réserve le compte `root@pam` aux interventions qui nécessitent cet accès.
