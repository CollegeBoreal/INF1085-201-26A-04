# Laboratoire — Installation de Debian 13 sur Proxmox VE

**Nom : Souhila Azzouz**  
**Numéro étudiant : 300157736**  
**Cours : INF1085 — Administration Linux**  
**Groupe : 4**  
**Établissement : Collège Boréal — Toronto**  


---

## 1. Objectif

L’objectif de ce laboratoire est de créer et de configurer une machine virtuelle Debian 13 avec une interface graphique GNOME sur un serveur Proxmox VE.

Les principales étapes réalisées sont les suivantes.

- Création et démarrage d’une machine virtuelle.
- Installation du système Debian 13.
- Configuration des ressources matérielles.
- Configuration d’une adresse IPv4 statique.
- Installation et activation du service OpenSSH.
- Vérification de la connexion à distance depuis Windows.
- Préparation de l’authentification par clé SSH.

---

## 2. Environnement du laboratoire

| Élément | Valeur |
|---|---|
| Hyperviseur | Proxmox VE 9.2.2 |
| Adresse Web Proxmox | https://10.7.236.240:8006 |
| Nœud | server1 |
| Machine virtuelle | 110 — souhila-desktop |
| Compte Proxmox | B300157736@pam |
| Système invité | Debian GNU/Linux 13 |
| Image ISO | debian-13.7.0-amd64-netinst.iso |
| Processeur virtuel | 2 vCPU |
| Mémoire vive | 4096 Mio (4 Gio) |
| Disque virtuel | 32 Gio |
| Stockage initial | local-lvm |
| Pont réseau | vmbr0 |
| Nom de machine | souhila |
| Compte Debian | souhila |
| Interface réseau | ens18 |
| Adresse IPv4 | 10.7.236.231/23 |
| Serveur DNS configuré | 8.8.8.8 |
| Port SSH | 22 |

Le 13 décembre 2026, j’ai vérifié les ressources de ma machine virtuelle dans l’onglet **Summary** de Proxmox.

La machine virtuelle était en cours d’exécution depuis plus de quatre jours et utilisait 2,22 Gio sur les 4 Gio de mémoire attribués.

![Résumé de la VM 110](images/01-resume-proxmox.webp)

*Figure 1 — Résumé de la VM 110 souhila-desktop avec 2 vCPU, 4 Gio de mémoire et un disque virtuel de 32 Gio.*

---

## 3. Création et démarrage de la machine virtuelle

J’ai accédé au serveur Proxmox depuis Windows PowerShell en utilisant mon compte étudiant.

```powershell
ssh B300157736@10.7.236.240
```

Après la connexion au serveur, j’ai procédé à la création de ma machine virtuelle en configurant les paramètres suivants.

| Paramètre | Configuration |
|---|---|
| VMID | 110 |
| Nom | souhila-desktop |
| Nœud | server1 |
| CPU | 2 cœurs |
| RAM | 4096 Mio |
| Disque | 32 Gio |
| Stockage initial | local-lvm |
| Réseau | vmbr0 |

Après avoir vérifié les paramètres, j’ai confirmé la création de la machine virtuelle avec la réponse `yes`.

Le terminal a affiché les résultats suivants.

```text
Creating VM 110...
VM 110 was created. Starting it...

VM 110 (souhila-desktop): running
```

![Création de la machine virtuelle 110](images/02-creation-vm110.png)

*Figure 2 — Création et démarrage réussis de la machine virtuelle souhila-desktop sur le serveur Proxmox.*

---

## 4. Installation graphique de Debian 13

Après la création de la machine virtuelle, j’ai ouvert la console depuis l’interface Web de Proxmox.

J’ai utilisé l’image ISO suivante pour effectuer l’installation.

```text
debian-13.7.0-amd64-netinst.iso
```

### 4.1 Configuration du système

Pendant l’installation graphique de Debian, j’ai configuré les éléments suivants.

- Le nom de la machine.
- Le compte utilisateur.
- Le mot de passe.
- Le partitionnement du disque.
- L’environnement graphique.
- Les logiciels nécessaires au fonctionnement du système.

### 4.2 Partitionnement du disque

J’ai sélectionné l’option **Guided – use entire disk** pour utiliser le partitionnement assisté du disque virtuel de 32 Gio.

Après l’installation, j’ai vérifié les partitions avec la commande suivante.

```bash
lsblk -o NAME,TYPE,LABEL,MOUNTPOINTS
```

Les périphériques observés sont les suivants.

| Périphérique | Type | Utilisation |
|---|---|---|
| sda | Disque | Disque virtuel principal |
| sda1 | Partition | Système racine `/` |
| sda2 | Partition | Partition étendue |
| sda5 | Partition | Espace d’échange SWAP |
| sr0 | Lecteur virtuel | Image ISO Debian |

### 4.3 Interface graphique

J’ai installé Debian avec un environnement graphique GNOME afin de pouvoir utiliser ma machine virtuelle depuis la console Proxmox et effectuer les configurations à partir du terminal Linux.

---

## 5. Ouverture de la session GNOME

Après le démarrage de Debian, j’ai accédé à ma machine virtuelle depuis la console noVNC de Proxmox.

L’écran de connexion affichait mon nom complet, **Souhila Azzouz**.

![Écran de connexion Debian](images/03-session-debian.webp)

*Figure 3 — Écran de connexion de Souhila Azzouz sur la machine virtuelle Debian 13.*

Après avoir ouvert ma session, j’ai accédé au bureau GNOME et au terminal Linux pour effectuer les vérifications du système et du réseau.

![Console Debian de la VM 110](images/04-console-vm110.webp)

*Figure 4 — Console de la VM 110 avec le terminal Debian, les informations du réseau et les messages du service SSH.*

---

## 6. Configuration et vérification du réseau

J’ai configuré une adresse IPv4 statique pour ma machine virtuelle afin de pouvoir y accéder à distance.

### 6.1 Paramètres réseau

| Paramètre | Valeur |
|---|---|
| Interface réseau | ens18 |
| État de l’interface | UP |
| Adresse IPv4 | 10.7.236.231 |
| Préfixe | /23 |
| Masque de sous-réseau | 255.255.254.0 |
| Adresse réseau | 10.7.236.0 |
| Adresse de diffusion | 10.7.237.255 |
| Passerelle configurée | 10.7.237.1 |
| DNS configuré | 8.8.8.8 |

### 6.2 Vérification de l’adresse IP

Dans le terminal Debian, j’ai exécuté la commande suivante.

```bash
ip a
```

Le résultat obtenu confirme que l’interface réseau `ens18` est active.

```text
ens18: <BROADCAST,MULTICAST,UP,LOWER_UP>

inet 10.7.236.231/23
brd 10.7.237.255
```

![Adresse IP de la VM Debian](images/05-adresse-ip.webp)

*Figure 5 — Vérification de l’adresse IPv4 10.7.236.231/23 sur l’interface ens18.*

Les vérifications effectuées les 9 et 13 décembre 2026 montrent que la machine virtuelle conserve la même adresse IPv4.

### 6.3 Test de connectivité réseau

Pour vérifier la communication avec la passerelle, j’ai exécuté les commandes suivantes.

```bash
ping -c 4 10.7.237.1
```

```bash
ip route get 10.7.237.1
```

```bash
ip neigh show 10.7.237.1
```

Le premier test a retourné le message suivant.

```text
Destination Host Unreachable
```

La commande `ip route get` a confirmé que Debian utilisait l’interface `ens18` avec l’adresse source `10.7.236.231`.

La table des voisins affichait l’état `FAILED`, indiquant que la machine virtuelle n’avait pas obtenu l’adresse MAC de la passerelle.

J’ai ensuite poursuivi les vérifications en testant directement l’accès SSH à ma machine virtuelle depuis Windows.

---

## 7. Installation et vérification du service SSH

Le service OpenSSH permet d’administrer ma machine virtuelle à distance depuis un autre ordinateur.

Les commandes permettant d’installer et d’activer le service sont les suivantes.

```bash
sudo apt update
sudo apt install openssh-server -y
sudo systemctl enable ssh
sudo systemctl start ssh
```

J’ai vérifié l’état du service avec la commande suivante.

```bash
systemctl status ssh
```

Le terminal a affiché les informations suivantes.

```text
ssh.service - OpenBSD Secure Shell server

Loaded: loaded
Active: active (running)
```

![État du service OpenSSH](images/06-service-ssh.webp)

*Figure 6 — Service OpenSSH actif et configuré pour démarrer automatiquement sur Debian 13.*

### Résultats de la vérification

| Élément | Résultat |
|---|---|
| Service | OpenSSH |
| État | active (running) |
| Démarrage automatique | enabled |
| Port | 22 |
| Écoute IPv4 | 0.0.0.0 |
| Écoute IPv6 | :: |

Le service SSH est actif et disponible pour les connexions à distance.

---

## 8. Test de connexion SSH depuis Windows

Depuis Windows PowerShell, j’ai exécuté la commande suivante pour accéder directement à ma machine virtuelle Debian.

```powershell
ssh souhila@10.7.236.231
```

Après avoir saisi mon mot de passe, j’ai obtenu une connexion à distance.

```text
Linux souhila 6.12.121+deb13-amd64

souhila@souhila:~$
```

![Connexion SSH depuis Windows](images/07-connexion-windows.png)

*Figure 7 — Connexion SSH réussie depuis Windows PowerShell vers la machine virtuelle Debian 13.*

Cette vérification confirme les éléments suivants.

- La machine virtuelle est accessible depuis mon ordinateur Windows.
- Le service SSH fonctionne correctement.
- L’authentification de mon compte utilisateur est réussie.
- Je peux administrer Debian à distance.

---

## 9. Configuration de l’authentification par clé SSH

### 9.1 Création de ma clé SSH

Depuis Windows PowerShell, j’ai généré une paire de clés SSH avec la commande suivante.

```powershell
ssh-keygen -t ed25519
```

Les deux fichiers générés sont les suivants.

| Fichier | Description |
|---|---|
| id_ed25519 | Clé privée |
| id_ed25519.pub | Clé publique |

J’ai ensuite transféré ma clé publique vers mon compte sur le serveur Proxmox.

### 9.2 Configuration des permissions

Les commandes suivantes permettent de préparer le répertoire des clés SSH.

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
```

Le fichier contenant les clés publiques autorisées est le suivant.

```text
~/.ssh/authorized_keys
```

Les permissions du fichier sont configurées avec la commande suivante.

```bash
chmod 600 ~/.ssh/authorized_keys
```

### 9.3 Clé publique du professeur

L’ajout d’une clé publique a été effectué depuis une session ouverte sur le serveur `server1` avec mon compte étudiant `B300157736`.

Pour permettre au professeur de se connecter directement à ma machine virtuelle Debian, sa clé publique doit également être présente dans le fichier suivant.

```text
/home/souhila/.ssh/authorized_keys
```

La commande suivante permet de vérifier les empreintes des clés enregistrées dans la machine virtuelle.

```bash
ssh-keygen -lf /home/souhila/.ssh/authorized_keys
```

La connexion du professeur avec sa propre clé SSH reste à confirmer pour le compte suivant.

```bash
ssh souhila@10.7.236.231
```

---

## 10. Accès au serveur Proxmox et à la machine virtuelle

Pendant ce laboratoire, j’ai utilisé deux environnements distincts.

| Élément | Serveur Proxmox | Machine virtuelle |
|---|---|---|
| Nom | server1 | souhila |
| Adresse IP | 10.7.236.240 | 10.7.236.231 |
| Utilisateur | B300157736 | souhila |
| Système | Proxmox VE | Debian 13 |
| Fonction | Gestion des VM | Administration Linux |

### Connexion au serveur Proxmox

```powershell
ssh B300157736@10.7.236.240
```

Invite de commande obtenue.

```text
B300157736@server1:~$
```

### Connexion à la machine virtuelle Debian

```powershell
ssh souhila@10.7.236.231
```

Invite de commande obtenue.

```text
souhila@souhila:~$
```

Cette étape m’a permis de comprendre la différence entre le serveur physique qui héberge les machines virtuelles et le système d’exploitation installé dans ma propre machine virtuelle.

---

## 11. Bilan du laboratoire

| Critère de vérification | Résultat |
|---|---|
| 🥉 Création de la machine virtuelle | ✅ Réalisée |
| Démarrage de la VM 110 | ✅ Réussi |
| Installation de Debian 13 | ✅ Réalisée |
| Installation de l’interface graphique GNOME | ✅ Réalisée |
| Configuration de 2 vCPU | ✅ Confirmée |
| Configuration de 4 Gio de RAM | ✅ Confirmée |
| Configuration du disque de 32 Gio | ✅ Confirmée |
| 🥈 Adresse IP assignée | ✅ 10.7.236.231/23 |
| Interface réseau ens18 | ✅ Active |
| Installation du serveur OpenSSH | ✅ Réalisée |
| Activation automatique du service SSH | ✅ Confirmée |
| Connexion SSH depuis Windows | ✅ Réussie |
| 🥇 Accès par la clé SSH du professeur | ⏳ À confirmer |

---

## 12. Conclusion

Ce laboratoire m’a permis de mettre en pratique les notions de virtualisation et d’administration Linux étudiées dans le cours INF1085.

J’ai créé et configuré une machine virtuelle Debian 13 sur Proxmox VE avec une interface graphique GNOME, deux processeurs virtuels, 4 Gio de mémoire vive et un disque virtuel de 32 Gio.

J’ai également configuré l’adresse IPv4 statique `10.7.236.231/23`, vérifié le fonctionnement de l’interface réseau et activé le service OpenSSH.

Malgré les difficultés rencontrées pendant les premiers tests de connectivité, j’ai réussi à établir une connexion SSH depuis Windows PowerShell vers ma machine virtuelle.

Ce travail m’a permis de développer mes compétences en administration Linux, en gestion des machines virtuelles, en configuration réseau et en accès à distance par SSH.

La dernière vérification concerne l’accès direct du professeur à ma machine virtuelle avec sa clé publique SSH.

---

## Références du cours

- [Collège Boréal — INF1085 — Laboratoire 3.VMs](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/3.VMs)
- [Groupe 4 — Critères de participation](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/3.VMs/.scripts/Participation-group4.md)
- [Configuration des clés SSH — X.Linux/3.keys](https://github.com/CollegeBoreal/INF1085-201-26A-04/tree/main/X.Linux/3.keys)

---

**Réalisé par Souhila Azzouz**  
**Numéro étudiant : 300157736**  
**INF1085 — Administration Linux**  
**Collège Boréal — Automne 2026**
