# Installation et vérification de Kali Linux sur Proxmox

**Meriem Abdedou — 300153602**  
**Collège Boréal — INF1085 Administration Linux, section 04, groupe 2**  
**Laboratoire 3.VMs — 3 décembre 2026**

## Objectif

J’ai installé Kali Linux sur une machine virtuelle Proxmox, configuré son adresse IPv4 fixe et vérifié l’accès SSH par clé depuis Windows. J’ai aussi préparé le compte utilisé par le professeur pour vérifier la VM.

## Configuration de ma VM

| Élément | Valeur |
| --- | --- |
| Serveur Proxmox | `server238`, `10.7.236.235:8006`, Proxmox VE 9.2.2 |
| Identifiant de la VM | `107` |
| Nom d’hôte | `kali` |
| Image d’installation | `kali-linux-2026.2-installer-amd64.iso` |
| Bureau | Xfce |
| Processeur et mémoire | 1 socket, 1 cœur, 2 Gio |
| Disque | 32 Gio sur `local-lvm`, contrôleur VirtIO SCSI single |
| Réseau | Carte VirtIO, pont `vmbr0`, interface `eth0` dans Kali |
| Adresse IPv4 fixe | `10.7.236.218/23` |
| Passerelle et DNS IPv4 | `10.7.237.1` et `8.8.8.8` |

![Configuration matérielle de la VM 107](images/image(20261203-181535).png)

## 1. Installation de Kali

J’ai démarré sur l’ISO Kali et utilisé le partitionnement assisté sur le disque virtuel `/dev/sda`. L’installateur a créé une partition racine en ext4 et une partition swap. J’ai conservé le bureau Xfce et installé GRUB sur le disque virtuel. Une fois l’installation terminée, j’ai retiré l’ISO et démarré sur le disque.

J’ai ensuite retrouvé mon identifiant `me` et réinitialisé son mot de passe. La connexion au compte `me` a été confirmée dans la console texte de Kali.

## 2. Vérification du réseau et passage à l’IP fixe

Au premier démarrage, `eth0` utilisait l’adresse DHCP `10.7.237.168/23`. Le test vers `10.7.237.1` a donné deux réponses sur deux et la commande `getent hosts kali.org` a retourné des adresses IPv6.

![Test de la passerelle et de la résolution DNS en DHCP](images/image(20261203-212700).png)

J’ai ensuite configuré l’adresse attribuée à mon numéro étudiant, `10.7.236.218/23`, sur le profil NetworkManager `Wired connection 1`. J’ai réactivé le profil et vérifié que la nouvelle adresse apparaissait sur `eth0`.

## 3. Connexion SSH par clé depuis Windows

J’ai activé le service SSH dans Kali avec `sudo systemctl enable --now ssh`. J’ai créé une paire Ed25519 dans Windows PowerShell, puis ajouté la clé publique `kali-107.pub` au fichier `~/.ssh/authorized_keys` de mon compte `me`.

Après le passage à l’adresse statique, PowerShell a reconnu la même empreinte de clé d’hôte. J’ai ouvert une session SSH à `me@10.7.236.218` avec ma clé personnelle, sans saisir le mot de passe du compte. La commande `ip -br -4 addr` a confirmé l’adresse fixe sur `eth0`.

![Connexion SSH par clé et vérification de l’adresse fixe](images/image(20261203-225307).png)

## 4. Accès pour le professeur

J’ai créé le compte `ubuntu` indiqué dans la fiche du groupe 2. J’ai ajouté la clé publique du professeur dans `/home/ubuntu/.ssh/authorized_keys` et appliqué les permissions `700` au dossier `.ssh` et `600` au fichier.

La commande suivante a affiché l’empreinte de la clé RSA de 2 048 bits avec le commentaire `b300098957@ramena`.

```bash
sudo ssh-keygen -lf /home/ubuntu/.ssh/authorized_keys
```

![Vérification de la clé publique du professeur](images/image(20261203-230247).png)

L’accès prévu pour le professeur est `ubuntu@10.7.236.218`. La connexion avec sa clé privée reste à vérifier par le professeur.

## Rapport complet

[Rapport Word avec les captures](Rapport_Kali_Proxmox_Meriem_Abdedou.docx)
