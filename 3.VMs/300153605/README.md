# Création et configuration d'une VM Debian 13 sur Proxmox VE

**Étudiante :** Siham Ighmouracene  
**Numéro étudiant :** 300153605  
**Cours :** INF1085 – Administration Linux  
**Groupe :** 3  

## 1. Objectif du laboratoire

L'objectif de ce laboratoire est de créer une machine virtuelle
Debian 13 sur Proxmox VE, de configurer une adresse IP statique
et de permettre l'administration à distance avec SSH.

## 2. Environnement de travail

| Paramètre | Configuration |
|---|---|
| Plateforme | Proxmox VE 9.2.2 |
| Serveur | server239 |
| Adresse du serveur | 10.7.236.239 |
| Identifiant de la VM | 100 |
| Nom de la VM | SihamIghmouracene |
| Nom d'hôte | debian |
| Système d'exploitation | Debian 13 |
| Utilisateur | sihamighmouracene |
| Processeur | 1 vCPU |
| Mémoire RAM | 2 Go |
| Disque virtuel | 20 Go |
| Carte réseau | VirtIO |
| Pont réseau | vmbr0 |
| Interface réseau | ens18 |
| Adresse IP statique | 10.7.236.219/23 |
| Masque réseau | 255.255.254.0 |
| Passerelle | 10.7.237.1 |
| DNS principal | 8.8.8.8 |
| DNS secondaire | 8.8.4.4 |
| Port SSH | 22 |

## 3. Création de la machine virtuelle

Je me suis connectée au serveur Proxmox de mon groupe :

https://10.7.236.239:8006

J'ai créé la machine virtuelle 100 avec les ressources
nécessaires pour installer Debian 13.

![Configuration matérielle](images/01-materiel.png)

## 4. Installation de Debian 13

J'ai utilisé l'image ISO de Debian 13 pour installer
le système d'exploitation.

Pendant l'installation, j'ai configuré :

- La langue et le clavier.
- Le compte utilisateur.
- Le partitionnement du disque.
- Les paramètres réseau.
- Le système Debian 13.

![Installation de Debian](images/02-installateur.png)

Après l'installation, j'ai vérifié que la machine virtuelle
était en fonctionnement dans Proxmox.

![Résumé de la VM](images/05-resume.png)

## 5. Configuration de l'adresse IP statique

Au départ, ma machine virtuelle utilisait une adresse
attribuée automatiquement par DHCP :

`10.7.237.149/23`

Cette adresse ne correspondait pas à celle indiquée
dans le tableau du professeur.

J'ai donc configuré l'adresse IP statique suivante :

`10.7.236.219/23`

### 5.1. Sauvegarde de la configuration

Avant de modifier le réseau, j'ai sauvegardé le fichier
de configuration.

```bash
sudo cp /etc/network/interfaces /etc/network/interfaces.bak
```

### 5.2. Modification du fichier réseau

```bash
sudo nano /etc/network/interfaces
```

J'ai remplacé la configuration DHCP par la configuration
statique suivante :

```text
auto ens18
iface ens18 inet static
    address 10.7.236.219/23
    gateway 10.7.237.1
    dns-nameservers 8.8.8.8
```

J'ai vérifié le contenu du fichier avec :

```bash
cat /etc/network/interfaces
```

![Configuration IP statique](images/10-ip-statique.png)

### 5.3. Test de la nouvelle adresse

Avant de redémarrer la machine virtuelle, j'ai ajouté
temporairement la nouvelle adresse IP pour vérifier
la connexion SSH.

```bash
sudo ip addr add 10.7.236.219/23 dev ens18
```

J'ai ensuite testé la connexion depuis PowerShell.

```powershell
ssh sihamighmouracene@10.7.236.219
```

La connexion a réussi.

### 5.4. Application définitive

J'ai redémarré la machine virtuelle :

```bash
sudo reboot
```

Après le redémarrage, j'ai vérifié les paramètres réseau :

```bash
ip -br a
ip route
```

La machine virtuelle utilise maintenant uniquement
l'adresse IPv4 statique 10.7.236.219/23 sur ens18.

L'ancienne adresse DHCP a été supprimée.

## 6. Configuration du DNS

Après le changement d'adresse IP, la connexion Internet
fonctionnait, mais la résolution des noms de domaine
ne fonctionnait plus.

J'ai vérifié la connexion Internet :

```bash
ping -c 4 8.8.8.8
```

J'ai obtenu une perte de paquets de 0 %.

J'ai ensuite vérifié le fichier DNS :

```bash
cat /etc/resolv.conf
```

Aucun serveur DNS n'était configuré dans ce fichier.

J'ai ajouté les serveurs DNS suivants :

```bash
sudo nano /etc/resolv.conf
```

```text
nameserver 8.8.8.8
nameserver 8.8.4.4
```

Pour conserver cette configuration après redémarrage,
j'ai également ajouté ces serveurs dans :

```bash
sudo nano /etc/resolv.conf.head
```

J'ai redémarré la machine virtuelle et vérifié
que la résolution DNS fonctionnait correctement.

```bash
ping -c 4 google.com
```

Résultat : 4 paquets reçus et 0 % de perte.

![Correction du DNS](images/11-dns.png)

## 7. Connexion SSH

Pour administrer ma machine virtuelle à distance,
j'utilise PowerShell avec la commande suivante :

```powershell
ssh sihamighmouracene@10.7.236.219
```

J'ai vérifié que le service SSH était actif :

```bash
systemctl is-active ssh
```

Résultat :

```text
active
```

## 8. Vérification de la clé publique SSH

J'ai vérifié la présence d'une clé publique dans
le fichier authorized_keys de mon compte utilisateur.

```bash
ssh-keygen -lf ~/.ssh/authorized_keys
```

Le résultat confirme la présence d'une clé RSA de 2048 bits.

J'ai également vérifié les permissions :

```bash
ls -ld ~/.ssh
ls -l ~/.ssh/authorized_keys
```

| Élément | Permissions |
|---|---|
| Dossier .ssh | 700 |
| Fichier authorized_keys | 600 |
| Propriétaire | sihamighmouracene |
| Type de clé | RSA 2048 bits |

La clé est présente et les permissions sont correctes.
La correspondance de cette clé avec celle du professeur
reste à confirmer.

## 9. Vérifications finales

Les vérifications suivantes ont été réalisées après
le redémarrage de la machine virtuelle.

```bash
ip -br a
ip route
ping -c 4 google.com
systemctl is-active ssh
ssh-keygen -lf ~/.ssh/authorized_keys
ls -ld ~/.ssh
ls -l ~/.ssh/authorized_keys
```

![Vérifications finales](images/12-verification-finale.png)

| Vérification | Résultat |
|---|---|
| Machine virtuelle Debian 13 | ✅ Fonctionnelle |
| Adresse IP 10.7.236.219/23 | ✅ Correcte |
| Configuration IP statique | ✅ Validée |
| Ancienne adresse DHCP | ✅ Supprimée |
| Passerelle 10.7.237.1 | ✅ Correcte |
| Résolution DNS | ✅ Fonctionnelle |
| Connexion Internet | ✅ 0 % de perte |
| Connexion SSH | ✅ Réussie |
| Service SSH | ✅ Actif |
| Clé publique RSA | ✅ Présente |
| Permissions SSH | ✅ Correctes |

## 10. Difficultés rencontrées et solutions

| Difficulté | Solution |
|---|---|
| Mauvaise adresse IP | Configuration de l'adresse statique 10.7.236.219/23 |
| Adresse attribuée par DHCP | Modification du fichier /etc/network/interfaces |
| Difficulté à utiliser la console Proxmox | Connexion SSH depuis PowerShell |
| Problème de résolution DNS | Configuration des serveurs DNS |
| Perte du DNS après changement d'IP | Configuration du fichier /etc/resolv.conf.head |

## 11. Conclusion

Ce laboratoire m'a permis d'apprendre à créer et à
configurer une machine virtuelle Debian 13 sur Proxmox VE.

J'ai corrigé la configuration réseau en utilisant
l'adresse IP statique 10.7.236.219/23.

J'ai également résolu le problème DNS et vérifié
la connexion Internet, le service SSH et les permissions
du fichier authorized_keys.

Après redémarrage, ma machine virtuelle conserve
son adresse IP statique et reste accessible à distance.
