# Comptes administrateurs Proxmox : un compte par administrateur

**Étudiante** — Salma Baali  
**Numéro étudiant** — 300158383  
**Cours** — INF1085 – Administration Linux  
**Groupe** — 2-31  
**Serveur** — `server1` (HP ProLiant DL360 G7, étiquette S20) — `10.7.236.240`

## 1. Introduction et objectifs

Remplacer l'usage partagé de `root@pam` par un compte personnel. Ainsi, chaque action dans Proxmox est associée à une personne, et le mot de passe `root` n'a plus à circuler entre les membres du groupe.

## 2. Pourquoi ne pas partager root

| Situation | Avec `root@pam` partagé | Avec `B300158383@pam` |
|---|---|---|
| Savoir qui a modifié une VM | Impossible, tout est fait par « root » | Le journal des tâches affiche mon compte |
| Départ d'un membre du groupe | Il faut changer le mot de passe root pour tous | On désactive seulement son compte |
| Mot de passe | Connu de tout le groupe | Connu de moi seule |
| Accès SSH | Mot de passe root | Clé publique personnelle |

`root@pam` reste utile pour le dépannage, la réinitialisation de mots de passe et la récupération du système.

## Partie A – Création du compte

### 3. Créer le compte Linux

Le royaume `pam` de Proxmox s'appuie sur les comptes Linux du nœud. Le compte doit donc d'abord exister sur `server1` :

```bash
adduser --allow-bad-names --disabled-password --comment 'Salma Baali' B300158383
passwd B300158383
id B300158383
```

Sur Debian 13, `adduser` refuse par défaut les noms qui commencent par une majuscule. L'option `--allow-bad-names` accepte `B300158383`. Le compte a été créé sans mot de passe, puis le mot de passe est défini avec `passwd`. `id` confirme l'UID **1005** et le groupe principal `B300158383`.

![Capture 1](images/01-adduser.png)

Capture 1 · `id B300158383` : `uid=1005(B300158383) gid=1005(B300158383) groups=1005(B300158383),100(users)`.

### 4. Déclarer le compte dans Proxmox

```bash
pveum user add B300158383@pam --comment "Salma Baali - INF1085"
pveum user list
```

Le compte apparaît dans la liste avec le royaume `pam`. Proxmox ne stocke pas de mot de passe pour ce compte : il réutilise celui du compte Linux.

![Capture 2](images/02-pveum-user.png)

Capture 2 · `pveum user list` : `B300158383@pam`, commentaire « Salma Baali - INF1085 », `enable 1`, royaume `pam`.

### 5. Donner le rôle Administrator

Un utilisateur sans ACL peut se connecter, mais ne voit rien. On lui attribue le rôle `Administrator` à la racine `/`, qui s'applique à tout le centre de données :

```bash
pveum aclmod / -user B300158383@pam -role Administrator
pveum acl list
```

| Champ | Valeur | Sens |
|---|---|---|
| Path | `/` | Tout le centre de données (nœuds, VM, stockages) |
| UGID | `B300158383@pam` | Le compte concerné |
| Role | `Administrator` | Tous les privilèges |
| Propagate | `1` | Le droit s'applique aussi aux objets enfants |

![Capture 3](images/03-acl.png)

Capture 3 · `pveum acl list` : path `/`, rôle `Administrator`, type `user`, `B300158383@pam`, propagate `1`. En dessous, `pveum role list` détaille les privilèges du rôle (Datastore.\*, VM.\*, Sys.\*, Permissions.Modify…).

## Partie B – Connexions avec mon compte

### 6. Connexion à l'interface Web

Le mot de passe du compte Linux est défini sur `server1` :

```bash
passwd B300158383
passwd -S B300158383
```

```text
passwd: password updated successfully
B300158383 P 2026-12-01 0 99999 7 -1
```

Dans le navigateur : `https://10.7.236.240:8006`, utilisateur `B300158383`, royaume **Linux PAM standard authentication**. Une fois connectée, l'interface affiche **B300158383@pam** en haut à droite, et le rôle `Administrator` donne accès au nœud `server1`, aux VM et aux stockages.

![Capture 4](images/04-connexion-web.png)

Capture 4 · Interface Web de Proxmox VE 9.2.2 ouverte avec le compte `B300158383@pam` : nœud `server1`, VM et stockages visibles.

### 7. Connexion SSH par clé

La paire de clés `ed25519` est générée sur mon poste Windows, puis la clé publique est ajoutée au compte `B300158383` de `server1`, avec les bonnes permissions :

```powershell
ssh-keygen -t ed25519 -f $env:USERPROFILE\.ssh\id_ed25519
Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub
```

```bash
# sur server1, en root
install -d -m 700 -o B300158383 -g B300158383 /home/B300158383/.ssh
echo 'ssh-ed25519 AAAA… B300158383@boreal' >> /home/B300158383/.ssh/authorized_keys
chown B300158383:B300158383 /home/B300158383/.ssh/authorized_keys
chmod 600 /home/B300158383/.ssh/authorized_keys
ssh-keygen -lf /home/B300158383/.ssh/authorized_keys
```

```text
-rw------- 1 B300158383 B300158383 99 Dec  1 04:02 authorized_keys
256 SHA256:eyX1dNRmizCoBU1ws7jsxBDPpJovqh0WCLndh7jdmLg B300158383@boreal (ED25519)
```

Test depuis mon poste : aucun mot de passe n'est demandé.

```text
PS C:\Users\Lenovo> ssh B300158383@10.7.236.240 "whoami; hostname"
B300158383
server1
```

## 8. Vérifications

```bash
pveum user list
pveum role list
pveum acl list
```

```text
uid=1005(B300158383) gid=1005(B300158383) groups=1005(B300158383),100(users)
| B300158383@pam | Salma Baali - INF1085 | ... | 1 | 0 | ... | pam |
| /    | Administrator | user | B300158383@pam | 1 |
```

| Vérification | Attendu | Résultat |
|---|---|---|
| `id B300158383` | Le compte Linux existe | ✅ |
| `pveum user list` | `B300158383@pam` est listé | ✅ |
| `pveum acl list` | `Administrator` sur `/` | ✅ |
| Interface Web | Connexion réussie avec mon compte | ✅ `B300158383@pam` |
| `ssh B300158383@10.7.236.240` | Aucun mot de passe demandé | ✅ `B300158383` / `server1` |

## 9. Problèmes rencontrés

| Problème | Cause | Correction |
|---|---|---|
| Nom d'utilisateur avec une majuscule (`B300158383`) | Par défaut, `adduser` sous Debian n'accepte que des noms en minuscules | Ajout de l'option `--allow-bad-names` dès la création |

## 10. Conclusion

J'ai maintenant un compte personnel `B300158383@pam` avec le rôle `Administrator`, une connexion Web à mon nom et un accès SSH par clé ed25519 qui fonctionne sans mot de passe. Mes actions sur `server1` sont traçables, et le compte `root` reste réservé aux urgences.
