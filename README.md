# Laboratoire 4.Root — Comptes et accès Proxmox VE

**Auteur** · Zizou Bouchelkia  
**Numéro étudiant** · 300158052  
**Cours** · INF1085-201-26A-04

## 1. Objectif

Configurer un compte individuel pour administrer Proxmox VE, vérifier ses permissions et tester l’accès SSH par clé. Les commandes ci-dessous décrivent la procédure du laboratoire.

## 2. Environnement

| Élément | Valeur |
|---|---|
| Hyperviseur | Proxmox VE 9.2.2 |
| Nœud | `server1` |
| Adresse du serveur Proxmox | `10.7.236.240` |
| Machine virtuelle | `105 (zizou)` |
| Compte Linux prévu | `B300158052` |
| Compte Web prévu | `B300158052@pam` |

![Shell du nœud server1 et VM 105 (zizou) dans Proxmox](images/proxmox-vm105.webp)

*Figure 1 — La VM 105 (zizou) apparaît dans l’arborescence de server1. Le shell affiché appartient à l’hôte Proxmox et la session visible utilise root@pam.*

## 3. Bonne pratique

Utiliser un compte individuel pour associer les actions à leur auteur. Réserver `root@pam` au dépannage, à la récupération et aux interventions qui exigent ce compte.

## 4. Création du compte Linux

Dans le shell de l’hôte Proxmox, un administrateur autorisé crée le compte Linux et vérifie qu’il existe.

```bash
adduser B300158052
id B300158052
```

## 5. Ajout du compte dans Proxmox

Le domaine PAM utilise le compte Linux créé sur l’hôte. Enregistrer ce compte dans Proxmox, puis vérifier qu’il apparaît dans la liste.

```bash
pveum user add B300158052@pam
pveum user list
```

## 6. Attribution des permissions

Sur l’hôte partagé, un administrateur autorisé attribue le rôle sur le périmètre prévu par le laboratoire. Voici la commande si le rôle `Administrator` est demandé pour la VM 105.

```bash
pveum acl modify /vms/105 --users B300158052@pam --roles Administrator
pveum acl list
```

Le chemin `/vms/105` limite cette attribution à la VM 105. Le chemin `/` de l’exemple du cours étend l’attribution à l’ensemble de Proxmox.

## 7. Connexion à l’interface Web

Ouvrir `https://10.7.236.240:8006`, saisir `B300158052` comme utilisateur et choisir le domaine **Linux PAM**. Dans l’arborescence, vérifier que **server1 → 105 (zizou)** est accessible selon les permissions attribuées.

## 8. Connexion SSH et clé publique

Depuis Git Bash, tester la connexion au serveur Proxmox avec le compte Linux. Générer une clé Ed25519 si aucune clé appropriée n’est déjà disponible.

```bash
ssh B300158052@10.7.236.240
ssh-keygen -t ed25519
ssh-copy-id -i ~/.ssh/id_ed25519.pub B300158052@10.7.236.240
ssh -o PreferredAuthentications=publickey B300158052@10.7.236.240
```

Exécuter les commandes de gestion de la clé depuis le poste client. Si le premier test ouvre une session distante, en sortir avec `exit` avant de continuer. Le serveur reçoit la clé publique et la clé privée reste sur le poste client.

## 9. Vérification de la VM

Depuis le shell autorisé de l’hôte Proxmox, consulter la liste des VM.

```bash
qm list
```

Cette commande affiche les identifiants, les noms et les états des VM. Repérer la ligne de la VM **105**, dont le nom affiché dans l’interface est **zizou**.

## 10. Difficultés et solutions

| Difficulté possible | Vérification ou solution |
|---|---|
| Nom d’utilisateur refusé | Utiliser le préfixe `B` du compte Boréal, comme dans `B300158052`. |
| Permissions insuffisantes | Vérifier le compte, le rôle et le chemin de l’ACL avec `pveum acl list`. |
| Connexion SSH refusée | Vérifier l’adresse de l’hôte, le nom d’utilisateur et la présence de la clé publique dans `~/.ssh/authorized_keys` du compte distant. |

## 11. Bilan du laboratoire

| Travail | Vérification |
|---|---|
| Repérage de la VM 105 (zizou) sur server1 | Visible sur la capture |
| Ouverture du shell de server1 avec root@pam | Visible sur la capture |
| Création du compte Linux et ajout dans Proxmox | À confirmer |
| Attribution du rôle et connexion Web avec le compte individuel | À confirmer |
| Connexion SSH et authentification par clé | À confirmer |

## 12. Conclusion

La capture situe la VM **105 (zizou)** sur **server1** et montre le shell de l’hôte. Le test avec **B300158052@pam** et la connexion SSH par clé permettront de vérifier que le compte individuel fonctionne avec les accès prévus.
