# 3.VMs — Machine virtuelle Debian sur Proxmox

**Étudiant** — Zineddine Bouchelkia (300158052)  
**Cours** — INF1085-201-26A-04, groupe 4

## 1. Identification de ma VM

| Élément | Valeur vérifiée |
| --- | --- |
| Nœud Proxmox | `server1` |
| Machine virtuelle | `105 (zizou)` |
| Système invité | Debian 13 avec le bureau Xfce |
| Nom d’hôte et compte Debian | `zizou` |
| Ressources | 2 vCPU et 2 Gio de RAM |
| Interface réseau Debian | `ens18` |
| Pont Proxmox | `vmbr0` |
| Adresse IPv4 fixe | `10.7.236.232/23` |

J’ai ouvert la console noVNC de la VM 105 depuis l’interface Proxmox à l’adresse `https://10.7.236.240:8006`.

## 2. Configuration réseau et dépannage

Le profil `Wired connection 1` était en mode automatique. Son activation échouait lors de l’obtention d’une adresse IPv4. J’ai enregistré l’adresse fixe attribuée à ma VM dans NetworkManager, puis activé le profil depuis Debian.

```bash
sudo nmcli connection modify "Wired connection 1" ipv4.method manual ipv4.addresses 10.7.236.232/23
sudo nmcli connection up "Wired connection 1"
ip -br -4 addr show dev ens18
```
![VM 105 zizou dans Proxmox](images/vm105-proxmox.png)

L’interface `ens18` affichait `UP` avec l’adresse `10.7.236.232/23`. L’hôte Proxmox ne pouvait toutefois pas joindre la VM. La vérification sur `server1` a montré que le port virtuel `fwpr105p0` n’était pas rattaché à `vmbr0`. Après un arrêt complet suivi d’un démarrage de la VM 105, le test du port SSH depuis mon PC Windows a réussi.

## 3. Validation de l’accès SSH

Depuis PowerShell sur mon PC Windows, j’ai exécuté les commandes suivantes.

```powershell
Test-NetConnection 10.7.236.232 -Port 22
ssh zizou@10.7.236.232
```

Le test a affiché `TcpTestSucceeded : True`. La connexion avec mon mot de passe a ouvert une session Debian avec l’invite `zizou@zizou:~$`.

![Adresse fixe de la VM 105 sur ens18](images/vm105-ip.png)

![Connexion SSH réussie depuis Windows](images/vm105-ssh.png)

## 4. Vérification de la clé publique de l’enseignant

Dans ma session SSH sur la VM, j’ai exécuté la commande suivante.

```bash
ssh-keygen -lf ~/.ssh/authorized_keys
```

L’empreinte présente dans le fichier `authorized_keys` du compte `zizou` correspond à celle de la clé publique fournie par l’enseignant.

```text
SHA256:QjsnIAs7R7me0iGwUyFxHcoD4mLZZGfChh3OSCcDTVE
```

L’enseignant peut vérifier l’authentification avec sa clé depuis le réseau du laboratoire en utilisant `ssh zizou@10.7.236.232`.

![Empreinte de la clé publique du professeur](images/vm105-cle-prof.png)
