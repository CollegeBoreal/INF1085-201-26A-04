# 🖥️ Rapport de laboratoire — Installation et configuration de Proxmox VE

## 👤 Informations de l’étudiante

| Information | Description |
|---|---|
| Nom et prénom | Souhila Azzouz |
| Numéro étudiant | 300157736 |
| Établissement | Collège Boréal, campus de Toronto |
| Programme | Techniques des systèmes informatiques |
| Cours | INF1085 — Administration Linux |
| Laboratoire | Installation et configuration de Proxmox VE |

<img width="700" alt="Présentation du serveur physique utilisé pour le laboratoire" src="https://github.com/user-attachments/assets/dca11dde-1110-494c-bf7f-d0251e393757" />

## 🎯 1. Objectifs du laboratoire

L’objectif de ce laboratoire est d’installer Proxmox VE sur un serveur physique et de l’administrer depuis un ordinateur connecté au réseau du laboratoire.

À la fin de l’installation, nous devons pouvoir démarrer le serveur depuis son disque, accéder à son interface Web et vérifier ses ressources avant de créer une première machine virtuelle.

## 🛠️ 2. Matériel utilisé

| Matériel | Utilisation |
|---|---|
| Serveur physique | Héberger Proxmox VE et les futures machines virtuelles |
| Câble d’alimentation | Alimenter le serveur |
| Câble Ethernet RJ45 | Relier le serveur au réseau du laboratoire |
| Écran et clavier | Suivre le démarrage et configurer le serveur |
| Clé USB amorçable | Démarrer l’installateur de Proxmox VE |
| Ordinateur client sous Windows | Tester la connexion et accéder à l’interface Web |

## 🔌 3. Préparation et branchement du serveur

1. Brancher le câble d’alimentation du serveur.
2. Relier le serveur au réseau du laboratoire avec le câble Ethernet.
3. Connecter l’écran et le clavier.
4. Insérer la clé USB contenant l’installateur de Proxmox VE.
5. Mettre le serveur sous tension.

<img width="700" alt="Branchement du serveur avant l’installation" src="https://github.com/user-attachments/assets/87d131a3-b41d-4aea-b96b-5f6621eb7236" />

## 💿 4. Installation de Proxmox VE

### 4.1 Démarrage depuis la clé USB

Au démarrage du serveur, nous avons ouvert le menu de démarrage et sélectionné la clé USB. Une fois l’installateur de Proxmox VE affiché, nous avons lancé l’installation et accepté les conditions d’utilisation.

<img width="700" alt="Démarrage de l’installateur de Proxmox VE" src="https://github.com/user-attachments/assets/ce42434b-2da6-4005-ba16-298912a7038c" />

### 4.2 Configuration du système

1. Sélectionner le disque destiné à recevoir Proxmox VE.
2. Choisir le pays, le fuseau horaire et la disposition du clavier.
3. Définir le mot de passe du compte administrateur `root`.
4. Sélectionner l’interface réseau de gestion.
5. Renseigner l’adresse IP, le préfixe réseau, la passerelle et le serveur DNS.
6. Vérifier le disque et les paramètres réseau dans le récapitulatif.
7. Lancer l’installation.

<img width="700" alt="Configuration du système pendant l’installation" src="https://github.com/user-attachments/assets/cdaed6be-c8ce-4501-829f-2eb4b0a71ff4" />

### 4.3 Redémarrage du serveur

À la fin de l’installation, nous avons retiré la clé USB et redémarré le serveur depuis son disque. La console a ensuite affiché l’adresse HTTPS permettant d’accéder à Proxmox VE depuis le poste client.

## 🌐 5. Configuration réseau

| Paramètre | Rôle dans le laboratoire |
|---|---|
| Adresse IP de gestion | Permet au poste client de joindre le serveur |
| Masque ou préfixe réseau | Détermine le sous-réseau du serveur |
| Passerelle par défaut | Permet au serveur de communiquer avec les autres réseaux |
| Serveur DNS | Traduit les noms de domaine en adresses IP |
| `vmbr0` | Pont réseau Linux qui porte l’adresse IP de gestion dans cette configuration |
| Port TCP `8006` | Port utilisé pour accéder à l’interface Web en HTTPS |

<img width="700" alt="Configuration réseau du serveur Proxmox VE" src="https://github.com/user-attachments/assets/deaa3558-2d22-4151-97fe-aa4273dcfe73" />

## 🧪 6. Tests et vérifications

### Test 1 — Vérifier la version de Proxmox VE

Dans la console du serveur, exécuter la commande suivante.

```bash
pveversion
```

**Résultat attendu** — La ligne affichée commence par `pve-manager/` et indique la version installée.

### Test 2 — Vérifier l’adresse IP du serveur

```bash
ip -br address
```

**Résultat attendu** — La ligne `vmbr0` affiche l’état `UP`, ainsi que l’adresse IP de gestion et son préfixe. Cette adresse doit correspondre à celle configurée pendant l’installation.

### Test 3 — Vérifier la table de routage

```bash
ip route
```

**Résultat attendu** — La table contient une route vers le sous-réseau local. La ligne `default via` indique l’adresse de la passerelle par défaut.

### Test 4 — Tester la communication depuis Windows

Sur le poste client, ouvrir PowerShell et exécuter les deux lignes suivantes. À l’invite, saisir l’adresse IP affichée sur la console Proxmox.

```powershell
$ipProxmox = Read-Host "Adresse IP du serveur Proxmox"
ping $ipProxmox
```

**Résultat attendu** — Si le trafic ICMP est autorisé, le serveur répond. Le bilan du ping indique le nombre de paquets envoyés, reçus et perdus.

### Test 5 — Vérifier les services Proxmox

Dans la console du serveur, vérifier les trois services.

```bash
systemctl is-active pveproxy
systemctl is-active pvedaemon
systemctl is-active pvestatd
```

| Service | Fonction | Résultat attendu |
|---|---|---|
| `pveproxy` | Fournit l’accès HTTPS à l’interface Web et à l’API | `active` |
| `pvedaemon` | Exécute les opérations d’administration | `active` |
| `pvestatd` | Collecte les informations sur l’état des ressources | `active` |

### Test 6 — Vérifier l’accès au port TCP 8006

Dans la même fenêtre PowerShell qu’au test 4, exécuter la commande suivante.

```powershell
Test-NetConnection -ComputerName $ipProxmox -Port 8006
```

**Résultat attendu** — La sortie affiche `TcpTestSucceeded : True`. Le poste client peut donc établir une connexion TCP sur le port de l’interface Web.

### Test 7 — Accéder à l’interface Web

Depuis le navigateur de l’ordinateur client, ouvrir l’adresse HTTPS affichée sur la console du serveur. L’adresse indiquée dans le rapport de référence est la suivante.

```text
https://10.7.237.240:8006
```

| Champ | Valeur |
|---|---|
| Utilisateur | `root` |
| Mot de passe | Celui défini pendant l’installation |
| Domaine d’authentification (`Realm`) | `Linux PAM standard authentication` |

**Résultat attendu** — Après la connexion, le tableau de bord s’ouvre et le serveur apparaît dans l’arborescence à gauche.

### Test 8 — Vérifier les ressources matérielles

Exécuter les commandes suivantes sur le serveur.

| Commande | Information à relever |
|---|---|
| `lscpu` | Modèle du processeur et nombre de processeurs logiques |
| `free -h` | Mémoire totale et mémoire disponible |
| `lsblk` | Disques et volumes détectés, avec leur taille |
| `df -h` | Espace utilisé et disponible sur les systèmes de fichiers montés |

## 📊 7. Tableau de validation

| N° | Vérification | État consigné |
|---|---|---|
| 01 | Installation de Proxmox VE | ✅ Réussie |
| 02 | Démarrage du serveur depuis son disque | ✅ Réussi |
| 03 | Version de Proxmox VE | ⏳ À valider |
| 04 | Adresse IP de gestion sur `vmbr0` | ⏳ À valider |
| 05 | Table de routage et passerelle par défaut | ⏳ À valider |
| 06 | Communication par ping depuis Windows | ⏳ À valider |
| 07 | État des services Proxmox | ⏳ À valider |
| 08 | Accès au port TCP 8006 depuis PowerShell | ⏳ À valider |
| 09 | Connexion à l’interface Web | ✅ Réussie |
| 10 | Processeur, mémoire et stockage | ⏳ À valider |

## 📋 8. Résultat obtenu

Proxmox VE est installé sur le serveur physique. Le serveur démarre depuis son disque et son interface Web est accessible depuis un ordinateur du laboratoire. Les sorties de commandes restent à relever pour compléter les vérifications marquées « À valider ».

## 🎓 9. Compétences acquises

Ce laboratoire m’a permis de suivre l’installation d’un hyperviseur, du branchement du serveur jusqu’à la connexion au tableau de bord. J’ai appris à distinguer deux vérifications réseau : `ping` sert à vérifier si le serveur répond aux requêtes ICMP, tandis que `Test-NetConnection` permet de tester précisément le port TCP `8006` utilisé par Proxmox.

## 📝 10. Conclusion

L’installation et l’accès au tableau de bord constituent la première étape de la mise en place de l’environnement de virtualisation. Avant de créer une machine virtuelle, les commandes `free -h` et `df -h` permettront de relever la mémoire et l’espace disque disponibles pour choisir les ressources à lui attribuer.

---

**Rapport réalisé par Souhila Azzouz — 300157736**  
Collège Boréal, campus de Toronto  
Techniques des systèmes informatiques · INF1085 — Administration Linux
