# Déploiement d'une VM Debian 13 sur Proxmox VE

**Étudiante** — Salma Baali  
**Numéro étudiant** — 300158383  
**Cours** — INF1085 – Administration Linux  
**Vérifications** — 1er décembre 2026

## 1. Introduction et objectifs

Ce laboratoire porte sur la création d'une machine virtuelle dans Proxmox VE. J'ai installé Debian 13 « trixie » dans la VM 104 (`salma`) du nœud `server1`. J'ai ensuite donné à la VM une adresse IP fixe du laboratoire et activé l'accès SSH par clé publique pour le professeur.

## 2. Environnement

| **Élément**        | **Valeur**                                   |
|--------------------|----------------------------------------------|
| Hyperviseur        | Proxmox VE 9.2.2                             |
| Nœud               | `server1` — `https://10.7.236.240:8006`      |
| Machine virtuelle  | `104 — salma`                                |
| Système invité     | Debian GNU/Linux 13 « trixie », bureau GNOME |
| Interface réseau   | `ens18`                                      |
| Adresse IP         | `10.7.236.234/23` (configuration manuelle)   |
| Passerelle         | `10.7.237.1`                                 |
| Compte SSH         | `salma@10.7.236.234`                         |

## 3. Notions de base

| **Notion**          | **Rôle**                                                                              |
|---------------------|---------------------------------------------------------------------------------------|
| Hyperviseur         | Logiciel qui exécute plusieurs machines virtuelles sur un même serveur physique.     |
| VM                  | Ordinateur virtuel avec son propre processeur, sa mémoire, son disque et sa carte réseau. |
| Console noVNC       | Écran de la VM affiché dans l'interface web de Proxmox.                               |
| Adresse IP statique | Adresse fixe : la VM garde la même adresse à chaque démarrage.                       |
| SSH par clé         | Connexion à distance sans mot de passe, avec une clé publique dans `authorized_keys`. |

## Partie A – Installation de Debian 13

### 4. Écran de connexion

Debian 13 « trixie » est installé sur la VM 104. À la fin de l'installation, l'écran de connexion affiche l'utilisateur `salma`.

![Capture 1 · Écran de connexion Debian 13 de la VM 104](images/01-debian-ecran-connexion.png)

Capture 1 · Écran de connexion Debian 13 de la VM 104

### 5. Bureau GNOME

Après la connexion, le bureau GNOME affiche le message « Bienvenue dans Debian GNU/Linux 13 (trixie) ».

![Capture 2 · Bureau GNOME et message de bienvenue dans la console Proxmox](images/02-debian-bienvenue.png)

Capture 2 · Bureau GNOME et message de bienvenue dans la console Proxmox

## Partie B – Réseau et accès SSH

### 6. Adresse IP fixe

L'adresse de la VM est fixée dans NetworkManager, sur la connexion `Wired connection 1` de l'interface `ens18`.

```bash
nmcli con mod "Wired connection 1" ipv4.method manual \
  ipv4.addresses 10.7.236.234/23 ipv4.gateway 10.7.237.1 ipv4.dns "8.8.8.8 1.1.1.1"
nmcli con up "Wired connection 1"
ip -br address
```

Le serveur DNS `192.168.100.1` ne répondait pas depuis la VM. J'ai donc utilisé `8.8.8.8` et `1.1.1.1` pour que `apt` puisse résoudre les noms de domaine.

### 7. Service SSH et clé du professeur

La clé publique du professeur est ajoutée dans `~/.ssh/authorized_keys`, et le service `ssh` est actif.

```bash
systemctl is-active ssh
ssh-keygen -lf ~/.ssh/authorized_keys
```

![Capture 3 · IP fixe 10.7.236.234/23, service ssh actif et clé du professeur](images/03-reseau-ssh-vm104.png)

Capture 3 · IP fixe 10.7.236.234/23, service ssh actif et clé du professeur

### 8. Test depuis le serveur Proxmox

Depuis le shell de `server1`, la VM répond au ping et le port 22 est ouvert.

```bash
ping -c2 10.7.236.234
nc -zv -w3 10.7.236.234 22
```

![Capture 4 · Ping et port SSH 22 ouverts depuis server1](images/04-test-depuis-server1.png)

Capture 4 · Ping et port SSH 22 ouverts depuis server1

## 9. Vérifications

| **Commande**                    | **Élément à vérifier**                       | **Résultat**                     |
|---------------------------------|----------------------------------------------|----------------------------------|
| `ip -br address`                | `ens18` a l'adresse du labo                  | `10.7.236.234/23` UP             |
| `nmcli … ipv4.method`           | L'adresse est fixe                           | `manual`                         |
| `systemctl is-active ssh`       | Le serveur SSH fonctionne                    | `active`                         |
| `ssh-keygen -lf authorized_keys`| La clé du professeur est présente            | `b300098957@ramena (RSA)`        |
| `nc -zv 10.7.236.234 22`        | Le port SSH est joignable depuis le réseau   | `22 (ssh) open`                  |

## 10. Problèmes rencontrés

| **Problème**                                     | **Cause**                                    | **Solution**                                   |
|--------------------------------------------------|----------------------------------------------|------------------------------------------------|
| Vérification SSH du professeur en échec (29 nov.) | Mauvaise adresse IP et clé absente           | IP fixée à `10.7.236.234/23`, clé ajoutée      |
| Pas de résolution de noms dans la VM             | Le DNS `192.168.100.1` ne répond pas         | DNS `8.8.8.8` et `1.1.1.1` dans NetworkManager |

## 11. Conclusion

La VM `104 — salma` fonctionne sous Debian 13 sur le nœud `server1`. Elle a l'adresse fixe `10.7.236.234/23`, le service SSH est actif et la clé du professeur permet la connexion `salma@10.7.236.234`. Le test depuis `server1` confirme que la VM est joignable sur le réseau du laboratoire.
