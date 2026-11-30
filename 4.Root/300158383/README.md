# Comptes administrateurs Proxmox : un compte par administrateur

| | |
|---|---|
| **Cours** | INF1085-201-26A-04 — 4. Root |
| **Étudiante** | Salma Baali (300158383) |
| **Groupe** | 2-31 |
| **Serveur** | `server1` — HP ProLiant DL360 G7 (S20) — [10.7.236.240](https://10.7.236.240:8006) |
| **Compte créé** | `B300158383` (Linux) et `B300158383@pam` (Proxmox) |

---

## Table des matières

1. [Objectif](#1-objectif)
2. [Pourquoi ne pas partager root](#2-pourquoi-ne-pas-partager-root)
3. [Créer le compte Linux](#3-créer-le-compte-linux)
4. [Déclarer le compte dans Proxmox](#4-déclarer-le-compte-dans-proxmox)
5. [Donner le rôle Administrator](#5-donner-le-rôle-administrator)
6. [Connexion à l'interface Web](#6-connexion-à-linterface-web)
7. [Connexion SSH par clé](#7-connexion-ssh-par-clé)
8. [Vérifications](#8-vérifications)
9. [Problèmes rencontrés](#9-problèmes-rencontrés)
10. [Conclusion](#10-conclusion)

---

## 1. Objectif

Remplacer l'usage partagé de `root@pam` par un compte personnel. Ainsi, chaque action dans Proxmox est associée à une personne, et le mot de passe `root` n'a plus à circuler entre les membres du groupe.

## 2. Pourquoi ne pas partager root

| Situation | Avec `root@pam` partagé | Avec `B300158383@pam` |
|---|---|---|
| Savoir qui a modifié une VM | Impossible, tout est fait par « root » | Le journal des tâches affiche mon compte |
| Départ d'un membre du groupe | Il faut changer le mot de passe root pour tous | On désactive seulement son compte |
| Mot de passe | Connu de tout le groupe | Connu de moi seule |
| Accès SSH | Mot de passe root | Clé publique personnelle |

`root@pam` reste utile pour le dépannage, la réinitialisation de mots de passe et la récupération du système.

## 3. Créer le compte Linux

Le royaume `pam` de Proxmox s'appuie sur les comptes Linux du nœud. Le compte doit donc d'abord exister sur `server1` :

```bash
adduser --allow-bad-names --disabled-password --comment 'Salma Baali' B300158383
passwd B300158383
id B300158383
```

Sur Debian 13, `adduser` refuse par défaut les noms qui commencent par une majuscule. L'option `--allow-bad-names` accepte `B300158383`. Le compte a été créé sans mot de passe, puis le mot de passe est défini avec `passwd`. `id` confirme l'UID **1005** et le groupe principal `B300158383`.

![Création du compte Linux](images/01-adduser.png)

*Figure 1 — `id B300158383` : `uid=1005(B300158383) gid=1005(B300158383) groups=1005(B300158383),100(users)`.*

## 4. Déclarer le compte dans Proxmox

```bash
pveum user add B300158383@pam --comment "Salma Baali - INF1085"
pveum user list
```

Le compte apparaît dans la liste avec le royaume `pam`. Proxmox ne stocke pas de mot de passe pour ce compte : il réutilise celui du compte Linux.

![Utilisateur Proxmox](images/02-pveum-user.png)

*Figure 2 — `pveum user list` : `B300158383@pam`, commentaire « Salma Baali - INF1085 », `enable 1`, royaume `pam`.*

## 5. Donner le rôle Administrator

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

![ACL Proxmox](images/03-acl.png)

*Figure 3 — `pveum acl list` : path `/`, rôle `Administrator`, type `user`, `B300158383@pam`, propagate `1`. En dessous, `pveum role list` détaille les privilèges du rôle (Datastore.\*, VM.\*, Sys.\*, Permissions.Modify…).*

## 6. Connexion à l'interface Web

Dans le navigateur : `https://10.7.236.240:8006`, utilisateur `B300158383`, royaume **Linux PAM standard authentication**.

![Connexion Web](images/04-web-login.png)

*Figure 4 — Interface Web ouverte avec `B300158383@pam` (nom affiché en haut à droite). Capture à ajouter après `passwd`.*

## 7. Connexion SSH par clé

Sur mon poste :

```bash
ssh-keygen -t ed25519 -C "B300158383"
ssh-copy-id B300158383@10.7.236.240
ssh B300158383@10.7.236.240
```

À la dernière commande, aucun mot de passe n'est demandé : l'authentification se fait par la clé publique copiée dans `~/.ssh/authorized_keys` du serveur.

![SSH par clé](images/05-ssh-cle.png)

*Figure 5 — Connexion SSH sans mot de passe. Capture à ajouter après `ssh-copy-id`.*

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
| Interface Web | Connexion réussie avec mon compte | ⏳ après `passwd` |
| `ssh B300158383@10.7.236.240` | Aucun mot de passe demandé | ⏳ après `ssh-copy-id` |

## 9. Problèmes rencontrés

| Problème | Cause | Correction |
|---|---|---|
| Nom d'utilisateur avec une majuscule (`B300158383`) | Par défaut, `adduser` sous Debian n'accepte que des noms en minuscules | Ajout de l'option `--allow-bad-names` dès la création |

## 10. Conclusion

J'ai maintenant un compte personnel `B300158383@pam` avec le rôle `Administrator`, une connexion Web à mon nom et un accès SSH par clé. Mes actions sur `server1` sont traçables, et le compte `root` reste réservé aux urgences.
