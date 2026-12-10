 3. VMs – Création et configuration de ma machine virtuelle

Étudiante : Fairouz Sadoun  
Numéro étudiant : 300155881  
Cours : INF1085 – Administration Linux  
Date : 2 décembre 2026

 1. Création de ma machine virtuelle dans Proxmox

J'ai créé ma machine virtuelle dans Proxmox sur le serveur `server239`. J'ai utilisé les paramètres suivants :

| Paramètre | Configuration |
|---|---|
| ID de la VM | 300155881 |
| Nom de la VM | ubuntu-300155881 |
| Système | Ubuntu Server 24.04 LTS |
| Mémoire vive | 2 Gio |
| Processeur | 2 cœurs |
| Disque virtuel | 20 Gio |
| Pont réseau | vmbr0 |

 Configuration des ressources

J'ai sélectionné l'image ISO Ubuntu Server 24.04.5 LTS, le contrôleur VirtIO SCSI single, un disque SCSI de 20 Gio sur local-lvm, deux cœurs et 2048 Mio de mémoire. J'ai utilisé le pont vmbr0 avec le modèle VirtIO.

![Choix de l'image ISO](images/2-choix-ubuntu.png)

![Configuration du système](images/3-system.png)

![Disque virtuel](images/04-disque.png)

![Configuration du processeur](images/5-cpu.png)

![Configuration de la mémoire](images/06-Memory.png)

![Configuration du réseau](images/07-network.png)

J'ai vérifié le récapitulatif avant de terminer la création de ma VM avec mon identifiant étudiant.

![Résumé de la création de ma VM](images/08-resume-vm.png)

 2. Installation d'Ubuntu Server

J'ai installé Ubuntu Server à partir de l'image ISO. J'ai configuré le clavier, le réseau et le stockage, puis j'ai créé mon compte personnel `fairouzsadoun`. Pendant l'installation, j'ai sélectionné OpenSSH Server pour permettre la connexion à distance.

 Réseau et stockage pendant l'installation

Pendant l'installation, j'ai obtenu une adresse IP temporaire par DHCP (10.7.236.155/23). J'ai vérifié le miroir canadien Ubuntu, puis choisi le stockage guidé avec LVM. La partition racine utilise 10 Gio et la partition /boot environ 1,771 Gio.

![Réseau DHCP](images/11-reseau-dhcp.png)

![Test du miroir Ubuntu](images/12-test-miroir.png)

![Stockage guidé](images/13-stockage.png)

![Partitionnement du disque](images/14-partitionnement.png)

 Création du compte et installation SSH

![Création de mon utilisateur](images/15-creation-utilisateur.png)

![Installation du serveur SSH](images/16-configuration-ssh.png)

![Installation d'Ubuntu](images/17-installation-ubuntu.png)

![Installation des mises à jour pendant la procédure](images/18-mise-a-jour.png)

Après l'installation, j'ai redémarré ma machine et retiré l'image ISO du lecteur virtuel.

![Installation terminée](images/03-installation-terminee.jpg)

 3. Vérification du réseau et du service SSH

Au départ, ma machine recevait son adresse IP automatiquement par DHCP. J'ai vérifié l'interface réseau, la route par défaut et la connectivité avec les commandes suivantes :

```bash
ip -br a
ip route
ping -c 4 8.8.8.8
ping -c 4 google.com
```

J'ai obtenu des réponses aux deux tests ping, sans perte de paquets. J'ai ensuite démarré le service SSH et vérifié son état.

```bash
sudo systemctl start ssh
sudo systemctl status ssh
```

Le serveur SSH était actif et écoutait sur le port 22.

Après l'installation, j'ai obtenu l'adresse DHCP 10.7.236.162/23 et la passerelle 10.7.237.1.

![Adresse IP initiale et passerelle](images/23-verification-paserelle.png)

![Tests de connectivité et DNS](images/25-verification-dns.png)

![Service SSH actif](images/26-service-ssh-actif.png)

4. Connexion SSH depuis Windows

J'ai utilisé PowerShell pour me connecter à ma machine virtuelle avec mon compte personnel. J'ai également généré une paire de clés ED25519 sur Windows, puis ajouté ma clé publique au fichier `~/.ssh/authorized_keys` sur Ubuntu. J'ai testé la connexion avec ma clé personnelle.

![Première connexion SSH à Proxmox depuis PowerShell](images/27--connexion-ssh-proxmox.png)

J'ai généré ma clé personnelle avec la commande suivante :

```powershell
ssh-keygen -t ed25519 -C "ubuntu-300155881" -f "$env:USERPROFILE\.ssh\inf1085_300155881"
```

![Génération de ma clé personnelle sous Windows](<images/generationcle(1).png>)

![Connexion SSH avec ma clé personnelle](images/05-connexion-cle.jpg)

J'ai ajouté la clé publique RSA du professeur et supprimé le doublon. J'ai vérifié les deux empreintes dans mon fichier de clés autorisées.

![Vérification des clés sur mon compte personnel](images/30-verification-cles-ssh.png)

5. Configuration de l'adresse IP fixe

J'ai configuré l'adresse IP fixe attribuée à mon numéro étudiant à l'aide de Netplan.

| Paramètre réseau | Valeur |
|---|---|
| Interface | ens18 |
| Adresse IP | 10.7.236.224/23 |
| Masque | 255.255.254.0 |
| Passerelle | 10.7.237.1 |
| DNS | 10.7.237.3, 10.7.237.62, 10.7.236.7, 8.8.8.8 |

Voici la configuration que j'ai utilisée :

```yaml
network:
  version: 2
  ethernets:
    ens18:
      dhcp4: false
      addresses:
        - 10.7.236.224/23
      routes:
        - to: default
          via: 10.7.237.1
      nameservers:
        addresses: [10.7.237.3, 10.7.237.62, 10.7.236.7, 8.8.8.8]
```

![Configuration Netplan](images/06-netplan.jpg)

J'ai vérifié la configuration et accepté les nouveaux paramètres.

```bash
sudo chmod 600 /etc/netplan/*.yaml
sudo netplan generate
sudo netplan try
ip -br a
ping -c 4 8.8.8.8
ping -c 4 google.com
```

J'ai obtenu l'adresse `10.7.236.224/23` sur l'interface `ens18`. Les deux tests ping ont donné quatre réponses et 0 % de perte de paquets.

![Application réussie de l'adresse IP fixe](images/32-ip-statique.png)

![Tests réseau après le changement d'adresse IP](images/07-tests-reseau.jpg)

 6. Configuration de l'accès SSH du professeur

Pour respecter l'identifiant demandé, j'ai créé le compte `ubuntu` sans mot de passe utilisable pour la connexion. J'ai conservé mon compte personnel et installé les deux clés publiques autorisées dans le compte `ubuntu` : ma clé ED25519 et la clé RSA du professeur.

```bash
sudo adduser --disabled-password ubuntu
sudo install -d -m 700 -o ubuntu -g ubuntu /home/ubuntu/.ssh
sudo install -m 600 -o ubuntu -g ubuntu ~/.ssh/authorized_keys /home/ubuntu/.ssh/authorized_keys
sudo ssh-keygen -lf /home/ubuntu/.ssh/authorized_keys
```

J'ai vérifié que les deux clés sont présentes dans le fichier `authorized_keys`, dont la clé RSA du professeur identifiée par `b300098957@ramena`. Je n'ai pas utilisé la clé privée du professeur.

![Vérification des deux clés autorisées](images/08-cles-autorisees.jpg)

## 7. Vérification finale

Depuis PowerShell, j'ai testé la connexion SSH avec mon compte `ubuntu`, ma clé personnelle et la nouvelle adresse IP.

```powershell
ssh -i "$env:USERPROFILE\.ssh\inf1085_300155881" -o PreferredAuthentications=publickey -o PasswordAuthentication=no ubuntu@10.7.236.224
```

Une fois connectée, j'ai exécuté :

```bash
whoami
hostname
ip -br a
```

J'ai obtenu les résultats suivants :

| Vérification | Résultat |
|---|---|
| Utilisateur | ubuntu |
| Nom de la machine | ubuntu-300155881 |
| Adresse IP | 10.7.236.224/23 |
| Interface | ens18 – UP |

![Connexion SSH finale et vérification de mon identité](images/09-verification-finale.jpg)

 Conclusion

J'ai réussi à créer et à configurer ma machine virtuelle Ubuntu dans Proxmox. J'ai mis en place une adresse IP fixe, vérifié l'accès à Internet et la résolution DNS, puis configuré les clés SSH. J'ai confirmé que je peux me connecter à distance avec le compte `ubuntu` et ma clé personnelle. La clé publique du professeur est également installée pour permettre son accès.

Adresse de connexion :** `ubuntu@10.7.236.224`
