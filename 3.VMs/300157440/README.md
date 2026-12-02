# Installation et configuration d’une VM Debian 13 sur Proxmox VE

**Matricule :** 300157440  
**Date de mise à jour :** 2 décembre 2026

## 1. Objectif

Configurer une machine virtuelle Debian avec une interface graphique, une adresse IP statique et un accès distant SSH depuis Windows PowerShell.

## 2. Configuration constatée

| Paramètre | Valeur |
|---|---|
| Nom de la VM | debian-300157440 |
| ID | 106 |
| Hyperviseur | Proxmox VE 9.2.2 |
| Système | Debian GNU/Linux 13 |
| Utilisateur | b300157440 |
| Interface réseau | ens18 |
| IPv4 | 10.7.236.230/23 |
| Masque | 255.255.254.0 |
| Passerelle | 10.7.237.1 |
| Attribution | Statique (manual) |

## 3. Démarrage et interface graphique

La VM Debian est démarrée sur le serveur server1 et son interface graphique est accessible depuis la console Proxmox.

![Interface graphique Debian](images/01-interface-graphique.png)

## 4. Configuration de l’adresse IP statique

Depuis la session SSH, j’ai remplacé l’adresse DHCP par l’adresse statique attribuée par le professeur.

```bash
sudo -i
nmcli con mod "Wired connection 1" ipv4.addresses 10.7.236.230/23 ipv4.gateway 10.7.237.1 ipv4.method manual
nmcli con up "Wired connection 1"
```

La connexion SSH a été interrompue lors du changement d’adresse, comme prévu.

![Configuration IP](images/02-configuration-ip.png)

## 5. Connexion distante depuis Windows

```powershell
ssh b300157440@10.7.236.230
```

La connexion SSH avec la nouvelle adresse a réussi. La clé d’hôte correspond à celle déjà connue pour cette VM.

```bash
ip a
ip route
```

![Connexion SSH et nouvelle adresse](images/03-connexion-ssh.png)

## 6. Vérification du réseau

```bash
ping -c 4 10.7.237.1
nmcli -g ipv4.method connection show "Wired connection 1"
```

Le ping a reçu 4 réponses sur 4, avec 0 % de perte. Le mode `manual` confirme la configuration statique.

![Vérification réseau](images/04-verification-reseau.png)

## 7. Installation de la clé publique du professeur

Depuis le compte `b300157440`, j’ai créé le fichier des clés autorisées et ajouté la clé publique fournie par le professeur.

```bash
mkdir -p ~/.ssh
touch ~/.ssh/authorized_keys
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
nano ~/.ssh/authorized_keys
ls -l ~/.ssh/authorized_keys
ssh-keygen -lf ~/.ssh/authorized_keys
```

Le fichier appartient à mon utilisateur et possède les permissions 600. La vérification affiche une clé RSA de 2048 bits identifiée par `b300098957@ramena`.

![Vérification de la clé publique](images/05-cle-professeur.png)

## 8. Conclusion

La VM Debian fonctionne avec son interface graphique et son adresse IP statique `10.7.236.230/23`. La connexion SSH depuis Windows PowerShell et la connectivité vers la passerelle ont été vérifiées. La clé publique du professeur est installée dans le compte `b300157440`. Son accès par clé reste à confirmer par un test du professeur.
