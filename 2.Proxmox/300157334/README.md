# 🖥️ Rapport de mise en place et d’installation de Proxmox VE

---

## 👤 Informations de l’étudiant

| Information | Description |
|---|---|
| 👨‍🎓 Nom et prénom | Laala Hamdaoui |
| 🆔 Numéro étudiant | 300157334 |
| 🏫 Établissement | Collège Boréal |
| 📚 Programme | Techniques des systèmes informatiques |
| 💻 Laboratoire | Installation et configuration de Proxmox VE |

<img width="700" alt="Présentation du serveur" src="https://github.com/user-attachments/assets/dca11dde-1110-494c-bf7f-d0251e393757" />

---

## 🎯 1. Objectifs du laboratoire

L’objectif de ce laboratoire est de mettre en place un environnement de virtualisation à l’aide de Proxmox VE sur un serveur physique.

Les principaux objectifs sont :

- Préparer le matériel informatique.
- Effectuer les branchements nécessaires.
- Installer le système Proxmox VE.
- Configurer les paramètres réseau.
- Accéder à l’interface Web d’administration.
- Effectuer des tests pour vérifier le bon fonctionnement du serveur.

---

## 🛠️ 2. Matériel utilisé

| Matériel | Utilisation |
|---|---|
| Serveur physique | Hébergement de Proxmox VE |
| Câble d’alimentation | Alimentation électrique du serveur |
| Câble Ethernet RJ45 | Connexion au réseau |
| Écran | Affichage et suivi de l’installation |
| Clavier | Configuration du serveur |
| Clé USB bootable | Installation de Proxmox VE |
| Ordinateur client | Administration et tests réseau |

---

## 🔌 3. Préparation et branchement du serveur

Avant de commencer l’installation, nous avons préparé le serveur et effectué les branchements suivants :

- Branchement du câble d’alimentation.
- Connexion du câble Ethernet au réseau du laboratoire.
- Branchement de l’écran.
- Connexion du clavier.
- Insertion de la clé USB contenant Proxmox VE.
- Mise sous tension du serveur.

### 📸 Capture : préparation du matériel

<img width="700" alt="Branchement du serveur" src="https://github.com/user-attachments/assets/87d131a3-b41d-4aea-b96b-5f6621eb7236" />

---

## 💿 4. Installation de Proxmox VE

### 4.1. Démarrage de l’installateur

Nous avons démarré le serveur à partir de la clé USB contenant l’image ISO de Proxmox VE.

Les étapes suivies sont :

1. Démarrer le serveur.
2. Accéder au menu de démarrage.
3. Sélectionner la clé USB.
4. Lancer l’installation de Proxmox VE.
5. Accepter les conditions d’utilisation.

### 📸 Capture : démarrage de l’installation

<img width="700" alt="Installation de Proxmox VE" src="https://github.com/user-attachments/assets/ce42434b-2da6-4005-ba16-298912a7038c" />

### 4.2. Configuration du système

Pendant l’installation, nous avons effectué les configurations suivantes :

- Sélection du disque de stockage.
- Configuration du pays et du fuseau horaire.
- Sélection de la langue du clavier.
- Création du mot de passe administrateur root.
- Configuration de l’adresse IP.
- Configuration de la passerelle et du DNS.
- Validation des paramètres.
- Lancement de l’installation.

### 📸 Capture : configuration et installation

<img width="700" alt="Configuration du système Proxmox" src="https://github.com/user-attachments/assets/cdaed6be-c8ce-4501-829f-2eb4b0a71ff4" />

### 4.3. Redémarrage du serveur

Une fois l’installation terminée, nous avons retiré la clé USB et redémarré le serveur afin de démarrer directement sur Proxmox VE.

---

## 🌐 5. Configuration réseau

La configuration réseau permet d’administrer le serveur Proxmox depuis un autre ordinateur connecté au réseau du laboratoire.

Les paramètres réseau comprennent :

| Paramètre | Description |
|---|---|
| Adresse IP | Adresse attribuée au serveur |
| Masque réseau | Identification du sous-réseau |
| Passerelle | Accès aux autres réseaux |
| DNS | Résolution des noms |
| vmbr0 | Interface réseau virtuelle |
| Port 8006 | Accès à l’interface Web Proxmox |

### 📸 Capture : configuration réseau

<img width="700" alt="Connexion réseau Proxmox" src="https://github.com/user-attachments/assets/deaa3558-2d22-4151-97fe-aa4273dcfe73" />

---

## 🧪 6. Tests et vérifications

Cette étape permet de vérifier que l’installation de Proxmox VE et la configuration réseau sont fonctionnelles.

### 🔹 Test 1 : Vérification de la version de Proxmox

Exécuter la commande suivante sur le serveur :

```bash
pveversion
```



---

### 🔹 Test 2 : Vérification de l’adresse IP

```bash
ip -br address
```

Cette commande permet de vérifier les interfaces réseau et les adresses IP attribuées au serveur.

**Résultat attendu :** l’interface vmbr0 possède une adresse IP valide et son état est UP.

<!-- Insérer ici une capture du résultat -->

---

### 🔹 Test 3 : Vérification de la table de routage

```bash
ip route
```

Cette commande permet de vérifier la présence de la passerelle par défaut et des routes réseau.

**Résultat attendu :** les routes correspondent à la configuration du laboratoire.

---

### 🔹 Test 4 : Test de communication réseau

Depuis un ordinateur Windows, ouvrir PowerShell et exécuter :

```powershell
ping ADRESSE_IP_PROXMOX
```

Remplacer ADRESSE_IP_PROXMOX par l’adresse IP réelle du serveur.

**Résultat attendu :** réception des réponses du serveur sans perte de paquets, si le trafic ICMP est autorisé.

<!-- Insérer ici une capture du résultat -->

---

### 🔹 Test 5 : Vérification des services Proxmox

Sur le serveur Proxmox, exécuter :

```bash
systemctl is-active pveproxy
systemctl is-active pvedaemon
systemctl is-active pvestatd
```

| Service | Fonction |
|---|---|
| pveproxy | Interface Web d’administration |
| pvedaemon | Gestion des opérations Proxmox |
| pvestatd | Surveillance des ressources |

**Résultat attendu :**

```text
active
active
active
```

<!-- Insérer ici une capture du résultat -->

---

### 🔹 Test 6 : Vérification du port 8006

Depuis PowerShell sur l’ordinateur client :

```powershell
Test-NetConnection -ComputerName ADRESSE_IP_PROXMOX -Port 8006
```

**Résultat attendu :**

```text
TcpTestSucceeded : True
```

Ce test permet de confirmer que le port utilisé par l’interface Web de Proxmox est accessible.

<!-- Insérer ici une capture du résultat -->

---

### 🔹 Test 7 : Accès à l’interface Web

Depuis le navigateur de l’ordinateur client, saisir :

```text
https://10.7.237.240:8006
```

Utiliser ensuite les informations suivantes :

| Paramètre | Valeur |
|---|---|
| Utilisateur | root |
| Mot de passe | Mot de passe défini pendant l’installation |
| Realm | Linux PAM standard authentication |

**Résultat attendu :** connexion réussie au tableau de bord de Proxmox VE.

---

### 🔹 Test 8 : Vérification des ressources matérielles

#### Processeur

```bash
lscpu
```

#### Mémoire RAM

```bash
free -h
```

#### Disques de stockage

```bash
lsblk
```

#### Espace de stockage disponible

```bash
df -h
```

Ces commandes permettent de vérifier que Proxmox reconnaît correctement les ressources matérielles du serveur.

<!-- Insérer ici les captures des résultats -->

---

## 📊 7. Tableau de validation des tests

| N° | Test effectué | État |
|---|---|---|
| 01 | Installation de Proxmox VE | ✅ Réussi |
| 02 | Démarrage du serveur | ✅ Réussi |
| 03 | Vérification de la version | ⏳ À valider |
| 04 | Vérification de l’adresse IP | ⏳ À valider |
| 05 | Vérification du routage | ⏳ À valider |
| 06 | Test Ping | ⏳ À valider |
| 07 | Vérification des services | ⏳ À valider |
| 08 | Vérification du port 8006 | ⏳ À valider |
| 09 | Accès à l’interface Web | ✅ Réussi |
| 10 | Vérification des ressources | ⏳ À valider |

---

## ✅ 8. Résultat obtenu

À la fin de ce laboratoire, Proxmox VE a été installé sur le serveur physique.

Le serveur démarre correctement et son interface Web est accessible depuis un ordinateur connecté au réseau du laboratoire.

L’environnement est prêt pour les prochaines activités :

- Création de machines virtuelles.
- Installation de systèmes d’exploitation.
- Gestion des ressources matérielles.
- Configuration des réseaux virtuels.
- Hébergement de différents services informatiques.

---

## 🎓 9. Compétences acquises

Ce laboratoire nous a permis de développer plusieurs compétences techniques :

- Préparation et câblage d’un serveur physique.
- Installation d’un hyperviseur.
- Configuration des paramètres réseau.
- Utilisation des commandes Linux.
- Administration d’un serveur à distance.
- Vérification et diagnostic des services réseau.

---

## 📝 10. Conclusion

Ce laboratoire nous a permis de comprendre les différentes étapes nécessaires à la mise en place d’un environnement de virtualisation avec Proxmox VE.

Nous avons préparé le serveur physique, effectué les branchements nécessaires, installé le système et configuré son accès réseau.

Cette expérience constitue une base importante pour la création et l’administration de machines virtuelles ainsi que le déploiement de services informatiques.

---

<div align="center">

### 🖥️ Proxmox Virtual Environment

**Réalisé par Laala Hamdaoui — 300157334**

🎓 Collège Boréal | Techniques des systèmes informatiques

</div>
