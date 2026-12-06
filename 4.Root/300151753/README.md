# Mon accès administrateur sur Proxmox — Rack 2
 **INF1085 · Laboratoire 4.Root**

**Noureddine Kheloufi · 300151753 **

J’ai fait ce laboratoire sur `server238`, le serveur S35 à l’emplacement U33 du rack 2. Mon objectif était d’utiliser mon compte personnel pour administrer Proxmox VE et me connecter en SSH depuis mon PC avec une clé.

| Élément | Configuration |
|---|---|
| Serveur | `server238` |
| Adresse Proxmox | `https://10.7.236.235:8006` |
| Version | Proxmox VE 9.2.2 |
| Compte Linux | `B300151753` |
| Compte Proxmox | `B300151753@pam` |
| Poste client | Windows avec PowerShell |

## 1. Vérifier mon accès personnel

J’ai ouvert l’interface Web de Proxmox avec mon identifiant `B300151753` en choisissant le domaine **Linux PAM**. J’ai ensuite vérifié mon accès Linux depuis PowerShell.

```powershell
ssh B300151753@10.7.236.235
```

Une fois connecté au serveur, j’ai exécuté cette commande dans la session SSH.

```bash
id
```

Le résultat indique que mon compte Linux `B300151753` existait déjà avec l’UID `1007` et qu’il faisait partie du groupe `users`.

![Vérification de mon compte Linux avec la commande id](images/compte-linux.png)

## 2. Vérifier le compte Proxmox et attribuer le rôle

Pour la configuration, j’ai ouvert le Shell de `server238` avec `root@pam`. J’ai vérifié la présence de mon compte et du rôle demandé.

```bash
pveum user list
pveum role list
```

Mon compte `B300151753@pam` affichait `enable = 1`, ce qui confirme qu’il était activé. Le rôle `Administrator` figurait dans la liste des rôles.

![Mon compte Proxmox avec enable à 1](images/utilisateur-proxmox.png)

![Rôle Administrator dans la liste des rôles](images/roles.png)

La première vérification des autorisations a montré que mon compte avait le rôle `PVEAdmin` sur `/vms/106`. Pour le laboratoire, j’ai ajouté le rôle `Administrator` sur `/`, puis vérifié le résultat.

```bash
pveum acl list | grep -F 'B300151753@pam'
pveum aclmod / -user B300151753@pam -role Administrator
pveum acl list | grep -F 'B300151753@pam'
```

La nouvelle ligne affiche `Administrator` sur `/` pour `B300151753@pam`. La valeur de propagation `1` indique que cette autorisation s’applique aux ressources sous ce chemin.

![Mes autorisations avant et après l’attribution du rôle](images/permissions.png)

## 3. Tester les droits dans l’interface Web

Je suis revenu dans ma session Web personnelle et j’ai actualisé la page. J’ai pu ouvrir le **Shell** de `server238` et me connecter avec `B300151753`. L’invite `B300151753@server238:~$` a confirmé que la session Linux était ouverte.

![Ma session Web Proxmox avec mon compte personnel](images/connexion-web.png)

## 4. Configurer la clé SSH depuis Windows

J’ai créé une paire de clés Ed25519 dans **Windows PowerShell** en gardant l’emplacement proposé.

```powershell
ssh-keygen -t ed25519
```

La commande a créé la clé privée `id_ed25519` et la clé publique `id_ed25519.pub` dans le dossier `.ssh` de mon profil Windows.

![Création de ma paire de clés Ed25519 dans PowerShell](images/creation-cle-ssh.png)

J’ai ensuite ajouté ma clé publique au fichier `~/.ssh/authorized_keys` de mon compte sur le serveur. J’ai saisi le mot de passe de mon compte Linux pour cette opération. Ma clé privée est restée sur mon PC.

```powershell
Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub" | ssh B300151753@10.7.236.235 'umask 077; mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys'
```

## 5. Tester la connexion SSH par clé

Pour vérifier que la connexion utilisait bien ma clé, j’ai limité le test à l’authentification par clé publique et indiqué le fichier de clé à utiliser.

```powershell
ssh -o PreferredAuthentications=publickey -o IdentitiesOnly=yes -i "$env:USERPROFILE\.ssh\id_ed25519" B300151753@10.7.236.235
```

J’ai obtenu l’invite `B300151753@server238:~$` sans saisir le mot de passe du serveur. Le test confirme que la connexion SSH par clé fonctionne depuis mon PC.

![Connexion à server238 avec ma clé SSH](images/ssh-par-cle.png)

## Conclusion

Mon compte Linux existait déjà et mon compte Proxmox était activé. J’ai attribué et vérifié le rôle `Administrator` sur `/`, puis confirmé que je pouvais ouvrir le Shell de Proxmox avec mon compte personnel. J’ai aussi testé avec succès la connexion SSH avec ma clé Ed25519 depuis Windows.

Je peux utiliser mon compte pour les tâches d’administration du laboratoire. Cela permet d’associer mes interventions à mon identifiant et de réserver `root@pam` aux opérations qui nécessitent cet accès.
