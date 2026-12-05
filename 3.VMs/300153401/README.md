# TP3 — Machine virtuelle Debian 13

Matricule : 300153401 — Groupe 2

## Environnement

| Paramètre | Valeur |
|---|---|
| Serveur Proxmox | 10.7.236.235 |
| VM | 102 (YOUNES) |
| Système | Debian GNU/Linux 13 |
| Utilisateur | younes |
| Interface | ens18 |
| Disque virtuel | 32 Gio |

## Installation

La VM a été installée à partir de Debian 13 avec partitionnement guidé du disque, système de fichiers ext4, partition swap et chargeur GRUB. Le service SSH permet l'administration distante depuis PowerShell.

### Configuration matérielle

![Configuration VM](images/installation-01-materiel.png)

### Installation de Debian 13

![Installateur Debian](images/installation-02-installateur.png)

### Partitionnement du disque

![Partitionnement](images/installation-03-partitionnement.png)

![Confirmation des partitions](images/installation-04-confirmation-partitions.png)

### Installation de GRUB

![GRUB](images/installation-05-grub.png)

### Fin de l'installation

![Installation terminée](images/installation-06-installation-terminee.png)

### Premier démarrage

![Premier démarrage](images/installation-07-premier-demarrage.png)

## Configuration réseau

L'adresse DHCP initiale était `10.7.237.39/23`. La passerelle relevée avec `ip route` était `10.7.237.1`. Avant la modification, une sauvegarde a été effectuée :

```bash
sudo cp /etc/network/interfaces /etc/network/interfaces.bak
```

L'adresse attribuée dans le tableau du groupe 2 est `10.7.236.217`. Les tests ping et ARP n'ont détecté aucune réponse à cette adresse avant son attribution.

Configuration enregistrée dans `/etc/network/interfaces` :

```text
source /etc/network/interfaces.d/*

auto lo
iface lo inet loopback

auto ens18
iface ens18 inet static
    address 10.7.236.217/23
    gateway 10.7.237.1
    dns-nameservers 10.7.237.3 8.8.8.8
```

Après redémarrage, `ip -br a` confirme l'adresse statique et l'état UP de l'interface. Le fonctionnement de la résolution DNS n'a pas été testé séparément.

![Adresse IP statique](images/03-ip-statique.png)

## Connexion SSH

Depuis PowerShell :

```powershell
ssh younes@10.7.236.217
```

La connexion par mot de passe a réussi après le redémarrage.

![Connexion SSH](images/04-connexion-ssh.png)

## Clé publique du professeur

La clé RSA publique du README officiel a été ajoutée au fichier `~/.ssh/authorized_keys`. Les permissions ont été configurées avec `chmod 700 ~/.ssh` et `chmod 600 ~/.ssh/authorized_keys`.

```bash
ls -ld ~/.ssh ~/.ssh/authorized_keys
ssh-keygen -lf ~/.ssh/authorized_keys
systemctl is-active ssh
```

Résultats : permissions 700 et 600, clé RSA 2048 bits `b300098957@ramena`, service SSH actif. L'authentification avec la clé privée du professeur reste à confirmer par celui-ci. Le compte utilisé est `younes`, contrairement au nom `ubuntu` indiqué dans le tableau de participation.

![Vérification de la clé et du service SSH](images/05-cle-ssh-professeur.png)

## Références

- [Consignes et clé publique du professeur](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/3.VMs/README.md)
- [Participation du groupe 2](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/3.VMs/.scripts/Participation-group2.md)

## Correction et validation DNS

Les DNS 10.7.237.3 et 8.8.8.8 ont ete configures dans /etc/resolv.conf. La resolution DNS, l'adresse IP statique et la connexion SSH ont ete validees apres redemarrage.

![Validation DNS](images/06-verification-reseau-dns.png)

