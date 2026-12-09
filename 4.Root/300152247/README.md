# RAPPORT DE LABORATOIRE — 4.ROOT
## Un compte par administrateur

**Auteur** · Aniss  
**ID étudiant** · `300152247`

## 1. Présentation

Ce laboratoire porte sur l’utilisation d’un compte personnel pour administrer Proxmox. Un compte par administrateur permet d’attribuer les permissions à la bonne personne et de retrouver qui a effectué une opération. Le compte `root` est réservé aux opérations qui nécessitent cet accès.

L’objectif est de vérifier mon compte Proxmox, de relever ses permissions et de tester une connexion SSH à l’aide d’une clé publique.

## 2. Environnement

| Élément | Valeur |
|---|---|
| Nœud Proxmox | `server238` |
| Interface Web | [Proxmox VE](https://10.7.236.235:8006) |
| Compte Proxmox | `B300152247@pam` |
| Utilisateur Linux à vérifier | `B300152247` |
| Poste client | Windows avec PowerShell |

Les commandes `pveum` et `id` de ce rapport s’exécutent sur **le nœud Proxmox `server238`**. L’adresse `10.7.236.216` correspond à ma VM Debian `101 (AnissCh)`. Pour accéder au nœud, j’utilise **`10.7.236.235`**.

Si le professeur autorise la connexion SSH avec `root` pour cette vérification, la commande se lance depuis PowerShell.

```powershell
ssh root@10.7.236.235
```

## 3. Vérifier la présence du compte Proxmox

Dans le shell de `server238`, afficher les utilisateurs.

```bash
pveum user list
```

Repérer `B300152247@pam` et relever la valeur de la colonne `enable`. La valeur `1` indique que le compte est activé.

**Figure 1** · [Liste des utilisateurs et état du compte](images/figure1.png)

## 4. Vérifier les rôles disponibles

```bash
pveum role list
```

Repérer le rôle `Administrator` dans la liste. La section suivante permet de vérifier quels rôles sont effectivement attribués à mon compte.

**Figures 2 et 3** · [Début de la liste des rôles](images/figure2.png) · [Suite de la liste](images/figure3.png)

## 5. Vérifier les droits de mon compte

```bash
pveum acl list
```

Relever le **rôle**, le **chemin** et la valeur de **propagation** associés à `B300152247@pam`. Si aucun droit direct n’apparaît pour mon compte, vérifier aussi les droits attribués à ses groupes.

| Paramètre | Valeur observée |
|---|---|
| Rôle | À relever |
| Chemin | À relever |
| Propagation | À relever |

**Figure 4** · [Permissions du compte](images/figure4.png)

## 6. Vérifier l’utilisateur Linux

```bash
id B300152247
```

La sortie indique l’UID, le GID et les groupes de l’utilisateur Linux associé au compte PAM.

**UID observé** · À relever sur `server238`

**Figure 5** · [Résultat de la commande `id`](images/figure5.png)

## 7. Tester la connexion Web

J’ai ouvert l’interface Web à l’adresse `https://10.7.236.235:8006` et je me suis connecté avec l’utilisateur `B300152247` dans le domaine **Linux PAM standard authentication**.

Mon compte **`B300152247@pam`** apparaît en haut à droite de l’interface, et le nœud **`server238`** est visible dans l’arborescence. La connexion Web avec mon compte personnel est confirmée.

**Figure 6** · [Interface Proxmox ouverte avec mon compte](images/figure6.png)

## 8. Créer une clé SSH sur Windows

Dans une fenêtre **PowerShell Windows**, générer une clé Ed25519 dédiée au laboratoire.

```powershell
ssh-keygen -t ed25519 -f "$env:USERPROFILE\.ssh\id_ed25519_server238"
```

La commande génère une clé privée `id_ed25519_server238` et une clé publique `id_ed25519_server238.pub`. La clé privée reste sur mon PC. Une phrase de passe peut la protéger.

**Figure 7** · [Génération de la clé Ed25519](images/figure7.png)

## 9. Copier la clé publique vers le serveur

Depuis **PowerShell Windows**, envoyer uniquement le fichier `.pub` vers mon compte sur `server238`.

```powershell
Get-Content "$env:USERPROFILE\.ssh\id_ed25519_server238.pub" | ssh B300152247@10.7.236.235 'umask 077; mkdir -p ~/.ssh && chmod 700 ~/.ssh && tr -d "\r" >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys'
```

La clé publique est ajoutée à `~/.ssh/authorized_keys`. Si le serveur demande le mot de passe du compte à cette étape, le saisir pour autoriser la copie.

**Figure 8** · [Copie de la clé publique vers `server238`](images/figure8.png)

## 10. Tester la connexion SSH avec la clé

```powershell
ssh -i "$env:USERPROFILE\.ssh\id_ed25519_server238" -o IdentitiesOnly=yes -o PreferredAuthentications=publickey B300152247@10.7.236.235
```

Une fois connecté, vérifier le compte et le serveur.

```bash
whoami
hostname
```

Le test est réussi si la connexion aboutit avec la clé, que `whoami` affiche `B300152247` et que `hostname` affiche `server238`. Si j’ai protégé ma clé privée avec une phrase de passe, SSH peut me la demander sur mon PC.

**Figure 9** · [Vérification de la connexion SSH par clé](images/figure9.png)

## 11. Difficultés rencontrées

À compléter avec les difficultés réellement rencontrées pendant les vérifications et les solutions appliquées.

## 12. Résultats

- [x] Connexion Web confirmée avec `B300152247@pam` sur `server238`.
- [ ] Présence et état du compte relevés avec `pveum user list`.
- [ ] Rôle, chemin et propagation relevés avec `pveum acl list`.
- [ ] UID et groupes relevés avec `id B300152247`.
- [ ] Connexion SSH par clé confirmée avec `whoami` et `hostname`.


<img width="1227" height="682" alt="image" src="https://github.com/user-attachments/assets/3ab5b60f-2e56-4309-a445-4f1c6272d5b2" />

