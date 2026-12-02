[README.md](https://github.com/user-attachments/files/35754256/README.md)
# Root — Compte administrateur personnel sur Proxmox VE

| Champ | Valeur |
|---|---|
| Étudiant | Chouaib Ait Chouaib |
| Numéro étudiant | 300155045 |
| Cours | INF1085 — Administration Linux, section 04, groupe 3 |
| Serveur Proxmox | `server239` — [10.7.236.239:8006](https://10.7.236.239:8006) |
| Compte Linux sur le serveur | `B300155045` |
| Compte Proxmox | `B300155045@pam` |
| Machine virtuelle | `ubuntu300155045` — ID `300155045` |
| Accès SSH à la VM | `ubuntu@10.7.236.223` |

## Objectif

Créer mon propre compte administrateur sur Proxmox et valider ma connexion SSH par clé au serveur. Le compte personnel permet d’associer mes actions à mon identifiant dans le journal des tâches.

## 1. Administration initiale du serveur

La création du compte Linux et l’attribution du rôle Proxmox se font depuis une session d’administration du nœud `server239`.

![Vérification du compte Linux B300155045 avec id](images/compte-linux.png)

*Figure 1 — Vérification du compte Linux B300155045 avec id.*

## 2. Création de mon compte Linux et de mon compte Proxmox

Commandes de configuration et de vérification utilisées sur le nœud Proxmox :

```bash
adduser B300155045
pveum user add B300155045@pam
pveum user list
```

Le compte `B300155045` sert à la connexion Linux. Le domaine `pam` permet à Proxmox d’utiliser ce compte pour l’authentification Web. J’ai corrigé une erreur de saisie en retirant l’entrée Proxmox `B30015045@pam`.

![Correction de l’identifiant et vérification du compte B300155045@pam](images/compte-proxmox.png)

*Figure 2 — Correction de l’identifiant et vérification du compte B300155045@pam.*

## 3. Attribution du rôle Administrator

```bash
pveum acl modify / --users B300155045@pam --roles Administrator
pveum acl list
```

La liste des ACL confirme que `B300155045@pam` possède le rôle **Administrator** sur le chemin `/`.

## 4. Connexion à l’interface Web

J’ai ouvert l’interface Web de `server239` et je me suis connecté avec l’identifiant `B300155045` dans le domaine **Linux PAM standard authentication**. L’interface affiche `B300155045@pam` en haut à droite.

![Interface Proxmox ouverte avec le compte B300155045@pam](images/interface-proxmox.png)

*Figure 3 — Interface Proxmox ouverte avec le compte B300155045@pam.*

## 5. Connexion SSH avec mon compte personnel

Depuis PowerShell sur mon PC :

```powershell
ssh B300155045@10.7.236.239
```

L’invite `B300155045@server239:~$` confirme que je suis connecté au nœud avec mon compte Linux.

![Connexion SSH au serveur avec le compte personnel](images/ssh-compte-personnel.png)

*Figure 4 — Connexion SSH au serveur avec le compte personnel.*

## 6. Connexion SSH par clé publique

J’ai généré une clé ED25519 sur Windows avec le nom `id_ed25519_boreal`. J’ai ajouté la clé publique `id_ed25519_boreal.pub` au fichier `~/.ssh/authorized_keys` de mon compte `B300155045` sur le serveur.

J’ai vérifié l’authentification depuis PowerShell en précisant la clé :

```powershell
ssh -v -i "$env:USERPROFILE\.ssh\id_ed25519_boreal" B300155045@10.7.236.239
```

La sortie détaillée de SSH a confirmé l’authentification par clé publique (`publickey`).

![Création de la paire ED25519 et première tentative de copie](images/generation-ed25519.png)

*Figure 5 — Création de la paire ED25519 et première tentative de copie.*

![Authentification SSH au serveur confirmée par clé publique](images/ssh-cle-publique.png)

*Figure 6 — Authentification SSH au serveur confirmée par clé publique.*

## 7. Accès à ma VM Ubuntu

Depuis PowerShell, j’ai ouvert une session sur ma VM Ubuntu 24.04.5 LTS avec cette commande :

```powershell
ssh ubuntu@10.7.236.223
```

L’invite `ubuntu@ubuntu300155045:~$` confirme la connexion. J’ai ajouté la clé publique du professeur dans `/home/ubuntu/.ssh/authorized_keys` et vérifié son enregistrement depuis la VM :

```bash
ssh-keygen -lf ~/.ssh/authorized_keys
```

La commande affiche une clé RSA de 2048 bits avec le commentaire `b300098957@ramena`. Le test de connexion avec la clé du professeur reste à confirmer.

![Connexion SSH à la VM Ubuntu à l’adresse 10.7.236.223](images/ssh-vm.png)

*Figure 7 — Connexion SSH à la VM Ubuntu à l’adresse 10.7.236.223.*

![Ajout de la clé publique du professeur dans nano](images/ajout-cle-professeur.png)

*Figure 8 — Ajout de la clé publique du professeur dans nano.*

![Empreinte de la clé du professeur dans authorized_keys](images/verification-cle-professeur.png)

*Figure 9 — Empreinte de la clé du professeur dans authorized_keys.*

## Vérifications

| Vérification | Résultat |
|---|---|
| Compte Proxmox | `B300155045@pam` |
| Droits Proxmox | Rôle **Administrator** sur `/` |
| Interface Web | Connexion confirmée avec mon compte personnel |
| SSH sur `server239` | Authentification par ma clé ED25519 confirmée |
| SSH sur ma VM | Connexion à `ubuntu@10.7.236.223` confirmée |
| Clé du professeur sur la VM | Présence confirmée dans `authorized_keys` |

## Bonnes pratiques retenues

J’utilise mon compte personnel pour les tâches d’administration courantes. Je garde ma clé privée sur mon PC et je réserve le compte `root@pam` aux opérations qui l’exigent.
