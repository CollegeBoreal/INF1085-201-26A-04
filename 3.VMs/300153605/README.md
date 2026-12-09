# Création et configuration d'une VM Debian 13 sur Proxmox VE

**Nom et prénom :** Siham Ighmouracene  
**Numéro étudiant :** 300153605  
**Cours :** INF1085 – Administration Linux  
**Établissement :** Collège Boréal – Toronto  
**Groupe :** 3  
**Session :** Automne 2026  

## 1. Objectif du laboratoire

L'objectif de ce laboratoire est de créer une machine
virtuelle Debian 13 sur Proxmox VE, de configurer une
adresse IP statique et de permettre son administration
à distance avec le protocole SSH.

Ce laboratoire permet également de comprendre la
configuration réseau, la résolution DNS et
l'authentification par clé publique SSH.

## 2. Fiche technique

| Paramètre | Configuration |
|---|---|
| Plateforme | Proxmox VE 9.2.2 |
| Serveur Proxmox | server239 |
| Adresse du serveur | 10.7.236.239 |
| Identifiant de la VM | 100 |
| Nom de la VM | SihamIghmouracene |
| Nom d'hôte | debian |
| Système d'exploitation | Debian 13 |
| Compte utilisateur | sihamighmouracene |
| Processeur | 1 vCPU |
| Mémoire RAM | 2 Go |
| Disque virtuel | 20 Go |
| Carte réseau | VirtIO |
| Pont réseau | vmbr0 |
| Interface réseau | ens18 |
| Adresse IP statique finale | 10.7.236.219/23 |
| Masque réseau | 255.255.254.0 |
| Passerelle | 10.7.237.1 |
| DNS principal | 8.8.8.8 |
| DNS secondaire | 8.8.4.4 |
| Port SSH | 22 |

## 3. Création de la machine virtuelle

Je me suis connectée à l'interface Web du serveur
Proxmox de mon groupe :

https://10.7.236.239:8006

J'ai créé ma machine virtuelle avec l'identifiant 100
et configuré les ressources matérielles nécessaires
pour installer Debian 13.

![Configuration matérielle](images/01-materiel.png)

*Figure 1 : Configuration matérielle de ma machine virtuelle.*

## 4. Installation de Debian 13

### 4.1. Démarrage de l'installation

J'ai sélectionné l'image ISO de Debian 13 :

`debian-13.7.0-amd64-netinst.iso`

J'ai ensuite démarré la machine virtuelle pour
commencer l'installation du système.

![Installateur Debian](images/02-installateur.png)

*Figure 2 : Démarrage de l'installation de Debian 13.*

### 4.2. Configuration de la langue

Pendant l'installation, j'ai configuré les paramètres
de langue et du clavier.

![Configuration de la langue](images/03-langue.png)

*Figure 3 : Configuration des paramètres linguistiques.*

### 4.3. Partitionnement du disque

J'ai configuré le disque virtuel de 20 Go pour
préparer l'espace nécessaire à l'installation
du système Debian.

![Partitionnement du disque](images/04-partitionnement.png)

*Figure 4 : Partitionnement du disque virtuel.*

### 4.4. Fin de l'installation

Après l'installation, j'ai démarré Debian et vérifié
que ma machine virtuelle était bien en fonctionnement
dans Proxmox.

![Résumé de la VM](images/05-resume.png)

*Figure 5 : Résumé de la machine virtuelle dans Proxmox.*

## 5. Première connexion SSH

Après l'installation de Debian, j'ai utilisé
Windows PowerShell pour accéder à ma machine
virtuelle à distance.

À cette étape, l'adresse IP était attribuée
automatiquement par DHCP.

```powershell
ssh sihamighmouracene@10.7.237.149
```

La connexion SSH a réussi et j'ai pu accéder
au terminal Debian depuis mon ordinateur.

![Première connexion SSH](images/06-connexion-ssh.png)

*Figure 6 : Première connexion SSH avec l'ancienne adresse DHCP.*

> Cette capture présente la configuration initiale.
> L'adresse IP a ensuite été corrigée.

## 6. Configuration réseau initiale

J'ai utilisé les commandes suivantes pour vérifier
les interfaces réseau et la passerelle :

```bash
ip a
ip route
```

La machine virtuelle utilisait initialement
les paramètres suivants :

| Paramètre | Configuration initiale |
|---|---|
| Interface | ens18 |
| Adresse IP | 10.7.237.149/23 |
| Passerelle | 10.7.237.1 |
| Attribution | DHCP |

![Configuration DHCP initiale](images/07-dhcp.png)

*Figure 7 : Ancienne configuration réseau attribuée par DHCP.*

Cette configuration permettait la connexion au réseau,
mais l'adresse IP ne correspondait pas à celle indiquée
dans le tableau de participation du professeur.

Il était donc nécessaire de configurer une adresse
IP statique.

## 7. Configuration de l'accès SSH

Pour préparer l'accès du professeur, j'ai également
créé un compte utilisateur ubuntu.

```bash
sudo useradd -m -s /bin/bash ubuntu
```

J'ai créé le dossier SSH avec les permissions
nécessaires.

```bash
sudo install -d -m 700 -o ubuntu -g ubuntu /home/ubuntu/.ssh
```

J'ai ensuite copié le fichier des clés autorisées.

```bash
sudo install -m 600 -o ubuntu -g ubuntu ~/.ssh/authorized_keys /home/ubuntu/.ssh/authorized_keys
```

![Configuration de la clé SSH](images/08-cle-ssh.png)

*Figure 8 : Configuration initiale de la clé publique et des permissions SSH.*

Le tableau du professeur indique cependant une
connexion avec le compte sihamighmouracene.

J'ai donc également vérifié la présence d'une clé
publique et les permissions SSH directement dans
mon compte personnel lors des vérifications finales.

## 8. Premiers tests de connectivité

Avant la correction de l'adresse IP, j'ai effectué
des tests pour vérifier le fonctionnement du réseau.

```bash
ping -c 4 google.com
```

J'ai également vérifié le service SSH.

```bash
sudo systemctl is-active ssh
sudo systemctl is-enabled ssh
sudo ss -tlnp | grep :22
```

![Premiers tests réseau](images/09-tests.png)

*Figure 9 : Tests réalisés avant la correction de l'adresse IP.*

## 9. Correction de l'adresse IP

### 9.1. Identification du problème

Le professeur a signalé que l'adresse IP de ma
machine virtuelle était incorrecte.

Ma machine utilisait une adresse dynamique
attribuée par DHCP au lieu de l'adresse statique
indiquée dans le tableau de participation.

| Paramètre | Ancienne configuration | Nouvelle configuration |
|---|---|---|
| Adresse IP | 10.7.237.149/23 | 10.7.236.219/23 |
| Attribution | DHCP | Statique |
| Interface | ens18 | ens18 |
| Passerelle | 10.7.237.1 | 10.7.237.1 |

### 9.2. Vérification de la nouvelle adresse

Avant de modifier la configuration, j'ai effectué
un test avec la nouvelle adresse IP.

```bash
ping -c 4 10.7.236.219
```

Aucune réponse n'a été reçue.

Ce test ne garantit pas que l'adresse est libre,
mais cette adresse correspond à celle indiquée
dans le tableau du professeur.

### 9.3. Sauvegarde de la configuration réseau

Avant de modifier le fichier de configuration,
j'ai créé une copie de sauvegarde.

```bash
sudo cp /etc/network/interfaces /etc/network/interfaces.bak
```

Cette sauvegarde permet de conserver la configuration
initiale en cas de problème.

### 9.4. Configuration de l'adresse IP statique

J'ai ouvert le fichier de configuration réseau :

```bash
sudo nano /etc/network/interfaces
```

J'ai remplacé la configuration DHCP :

```text
allow-hotplug ens18
iface ens18 inet dhcp
```

Par la configuration statique suivante :

```text
auto ens18
iface ens18 inet static
    address 10.7.236.219/23
    gateway 10.7.237.1
    dns-nameservers 8.8.8.8
```

J'ai enregistré le fichier et vérifié son contenu :

```bash
cat /etc/network/interfaces
```

![Configuration IP statique](images/10-ip-statique.png)

*Figure 10 : Configuration de la nouvelle adresse IP statique.*

### 9.5. Test temporaire de la nouvelle adresse

Pour éviter de perdre ma connexion SSH pendant
la modification du réseau, j'ai ajouté temporairement
la nouvelle adresse IP.

```bash
sudo ip addr add 10.7.236.219/23 dev ens18
```

J'ai vérifié les adresses présentes sur l'interface :

```bash
ip -br a
```

Les deux adresses IP étaient temporairement
présentes sur l'interface ens18.

J'ai ouvert un deuxième terminal PowerShell
pour tester la nouvelle adresse.

```powershell
ssh sihamighmouracene@10.7.236.219
```

La connexion a réussi.

J'ai également testé la connectivité avec
la nouvelle adresse IP.

```bash
ping -I 10.7.236.219 -c 4 google.com
```

Résultat : 4 paquets reçus et 0 % de perte.

### 9.6. Application définitive de la configuration

J'ai vérifié les nouveaux paramètres réseau :

```bash
sudo ifquery ens18
```

J'ai ensuite redémarré ma machine virtuelle.

```bash
sudo reboot
```

Après le redémarrage, je me suis reconnectée
depuis PowerShell avec la nouvelle adresse IP.

```powershell
ssh sihamighmouracene@10.7.236.219
```

J'ai vérifié la configuration réseau.

```bash
ip -br a
ip route
```

L'interface ens18 utilise maintenant uniquement
l'adresse IPv4 statique 10.7.236.219/23.

L'ancienne adresse DHCP n'est plus présente.

## 10. Correction du DNS

### 10.1. Identification du problème

Après le redémarrage, la connexion SSH fonctionnait,
mais la résolution des noms de domaine ne
fonctionnait plus.

La commande suivante retournait une erreur :

```bash
ping -c 4 google.com
```

Message obtenu :

```text
Échec temporaire dans la résolution du nom
```

### 10.2. Diagnostic

J'ai testé directement une adresse IP publique.

```bash
ping -c 4 8.8.8.8
```

Résultat : 4 paquets reçus et 0 % de perte.

Cela confirme que la connexion Internet fonctionnait
et que le problème concernait la résolution DNS.

J'ai vérifié le contenu du fichier :

```bash
cat /etc/resolv.conf
```

Le fichier ne contenait aucun serveur DNS.

### 10.3. Correction du fichier DNS

J'ai ouvert le fichier suivant :

```bash
sudo nano /etc/resolv.conf
```

J'ai ajouté les deux serveurs DNS :

```text
nameserver 8.8.8.8
nameserver 8.8.4.4
```

J'ai ensuite effectué un nouveau test.

```bash
ping -c 4 google.com
```

Le test a réussi avec 0 % de perte de paquets.

![Correction du DNS](images/11-dns.png)

*Figure 11 : Diagnostic et correction du problème DNS.*

### 10.4. Configuration permanente du DNS

Pour conserver les serveurs DNS après le redémarrage,
j'ai modifié le fichier suivant :

```bash
sudo nano /etc/resolv.conf.head
```

J'ai ajouté :

```text
nameserver 8.8.8.8
nameserver 8.8.4.4
```

J'ai redémarré la machine virtuelle et vérifié
que la résolution DNS fonctionnait toujours.

## 11. Vérification finale du service SSH

L'accès distant à ma machine virtuelle se fait
maintenant avec la commande suivante :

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

### 11.1. Vérification de la clé publique

J'ai vérifié la présence d'une clé publique dans
le fichier authorized_keys de mon compte personnel.

```bash
ssh-keygen -lf ~/.ssh/authorized_keys
```

Le résultat indique la présence d'une clé
RSA de 2048 bits.

### 11.2. Vérification des permissions SSH

```bash
ls -ld ~/.ssh
ls -l ~/.ssh/authorized_keys
```

Les permissions obtenues sont les suivantes :

| Élément | Résultat |
|---|---|
| Dossier .ssh | 700 |
| Fichier authorized_keys | 600 |
| Propriétaire | sihamighmouracene |
| Type de clé | RSA 2048 bits |

Les permissions sont correctes et une clé publique
est présente dans mon compte personnel.

La correspondance exacte de cette clé avec celle
du professeur reste à confirmer.

## 12. Validation finale après redémarrage

J'ai effectué les vérifications finales suivantes :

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

*Figure 12 : Validation finale de l'adresse IP statique, du réseau, du DNS et du service SSH.*

### Résultats obtenus

| Vérification | Résultat |
|---|---|
| Installation de Debian 13 | ✅ Réussie |
| Machine virtuelle sur server239 | ✅ Fonctionnelle |
| Adresse IP statique 10.7.236.219/23 | ✅ Correcte |
| Ancienne adresse DHCP | ✅ Supprimée |
| Masque réseau /23 | ✅ Correct |
| Passerelle 10.7.237.1 | ✅ Correcte |
| Résolution DNS | ✅ Fonctionnelle |
| Connexion Internet | ✅ 0 % de perte |
| Connexion SSH depuis PowerShell | ✅ Réussie |
| Service SSH | ✅ Actif |
| Clé publique RSA | ✅ Présente |
| Permissions du dossier SSH | ✅ Correctes |
| Permissions du fichier authorized_keys | ✅ Correctes |
| Configuration conservée après redémarrage | ✅ Validée |
| Identification de la clé du professeur | À confirmer |

## 13. Difficultés rencontrées et solutions

| Difficulté rencontrée | Solution apportée |
|---|---|
| Mauvaise adresse IP | Configuration de l'adresse 10.7.236.219/23 |
| Adresse attribuée par DHCP | Configuration d'une adresse statique |
| Mot de passe sudo refusé | Vérification de la saisie du mot de passe |
| Difficulté à écrire dans la console Proxmox | Utilisation de Windows PowerShell |
| Risque de perdre la connexion SSH | Test temporaire de la nouvelle adresse IP |
| Problème de résolution DNS | Ajout des serveurs DNS |
| Conservation du DNS après redémarrage | Configuration du fichier /etc/resolv.conf.head |
| Vérification des accès SSH | Contrôle des clés publiques et des permissions |

## 14. Conclusion

Ce laboratoire m'a permis d'apprendre à créer,
installer et administrer une machine virtuelle
Debian 13 sur Proxmox VE.

J'ai appris à configurer une adresse IP statique,
à vérifier la connectivité réseau et à résoudre
un problème de configuration DNS.

J'ai également utilisé le protocole SSH pour
administrer ma machine virtuelle à distance
depuis Windows PowerShell.

Après la remarque du professeur, j'ai corrigé
mon adresse IP en utilisant l'adresse statique
10.7.236.219/23.

Les vérifications finales après redémarrage
confirment que la configuration réseau est
fonctionnelle, que le DNS fonctionne et que
ma machine virtuelle reste accessible par SSH.

Ce laboratoire m'a permis d'améliorer mes
compétences en administration Linux,
en virtualisation et en dépannage réseau.
