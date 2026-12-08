


🖥️ Rapport de laboratoire — Installation et configuration de Proxmox VE
Informations de l’étudiante	Détails
Nom et prénom	Souhila Azzouz
Numéro étudiant	300157736
Établissement	Collège Boréal, campus de Toronto
Programme	Techniques des systèmes informatiques
Cours	INF1085 — Administration Linux
Laboratoire	Installation et configuration de Proxmox VE
<img width="700" alt="Présentation du serveur" src="https://github.com/user-attachments/assets/dca11dde-1110-494c-bf7f-d0251e393757" />
1. Objectifs du laboratoire
L’objectif est d’installer Proxmox VE sur un serveur physique, puis de pouvoir l’administrer depuis un autre ordinateur. Pour valider l’installation, il faut distinguer trois vérifications : le serveur démarre, le poste client peut le joindre et l’interface Web permet de se connecter.

2. Matériel utilisé
Matériel	Rôle dans le laboratoire
Serveur physique	Héberger l’hyperviseur Proxmox VE et les futures machines virtuelles
Câble d’alimentation	Alimenter le serveur
Câble Ethernet RJ45	Relier le serveur au réseau du laboratoire
Écran et clavier	Suivre le démarrage et saisir les paramètres d’installation
Clé USB amorçable	Démarrer l’installateur de Proxmox VE
Ordinateur client sous Windows	Tester la connexion et administrer le serveur depuis un navigateur
3. Préparation et branchement du serveur
Avant la mise sous tension, nous avons branché l’alimentation, relié le serveur au réseau par câble Ethernet et connecté l’écran et le clavier. Nous avons ensuite inséré la clé USB d’installation et allumé le serveur.

<img width="700" alt="Branchement du serveur" src="https://github.com/user-attachments/assets/87d131a3-b41d-4aea-b96b-5f6621eb7236" />
4. Installation de Proxmox VE
4.1 Démarrage depuis la clé USB
Dans le menu de démarrage du serveur, nous avons sélectionné la clé USB contenant l’image de Proxmox VE. Nous avons lancé l’installateur, puis accepté les conditions d’utilisation.

<img width="700" alt="Démarrage de l’installateur Proxmox VE" src="https://github.com/user-attachments/assets/ce42434b-2da6-4005-ba16-298912a7038c" />
4.2 Configuration du système
Sélectionner le disque cible destiné à Proxmox VE.
Choisir le pays, le fuseau horaire et la disposition du clavier.
Définir le mot de passe du compte administrateur root.
Sélectionner l’interface réseau de gestion et renseigner l’adresse IP du serveur, le préfixe réseau, la passerelle et le serveur DNS.
Vérifier le disque cible et les paramètres réseau dans le récapitulatif, puis lancer l’installation.
<img width="700" alt="Configuration du système pendant l’installation" src="https://github.com/user-attachments/assets/cdaed6be-c8ce-4501-829f-2eb4b0a71ff4" />
4.3 Premier démarrage
À la fin de l’installation, nous avons retiré la clé USB et redémarré le serveur à partir du disque. La console Proxmox affiche l’adresse à ouvrir depuis le poste client.

5. Configuration réseau
Paramètre	Utilité
Adresse IP de gestion	Identifie le serveur sur le réseau du laboratoire
Préfixe ou masque	Détermine le sous-réseau auquel appartient le serveur
Passerelle par défaut	Permet de joindre les réseaux distants
Serveur DNS	Résout les noms en adresses IP
Pont Linux vmbr0	Relie le réseau virtuel à l’interface physique et porte l’adresse de gestion dans cette configuration
Port TCP 8006	Permet l’accès HTTPS à l’interface d’administration
<img width="700" alt="Configuration réseau du laboratoire" src="https://github.com/user-attachments/assets/deaa3558-2d22-4151-97fe-aa4273dcfe73" />
6. Tests et vérifications
Les sorties décrites ci-dessous servent de critères de réussite. Les résultats consignés dans le rapport figurent à la section 7.

Test 1 — Afficher la version installée
Dans la console du serveur :

pveversion
Relever la version affichée à la suite de pve-manager/.

Test 2 — Vérifier l’adresse IP
ip -br address
Repérer la ligne vmbr0. Vérifier que son état est UP et que son adresse IP et son préfixe correspondent aux paramètres choisis pendant l’installation.

Test 3 — Vérifier la table de routage
ip route
Repérer la route du sous-réseau local. Sur la ligne commençant par default via, comparer l’adresse de la passerelle avec celle prévue pour le laboratoire.

Test 4 — Tester la communication depuis Windows
Dans PowerShell, saisir l’adresse affichée sur la console du serveur :

$ipProxmox = Read-Host "Adresse IP du serveur Proxmox"
ping $ipProxmox
Si le réseau autorise le trafic ICMP, le poste client doit recevoir les réponses du serveur. Le bilan du ping indique le nombre de paquets perdus.

Test 5 — Vérifier les services Proxmox
Sur le serveur :

systemctl is-active pveproxy
systemctl is-active pvedaemon
systemctl is-active pvestatd
Service	Fonction	Résultat attendu
pveproxy	Donne accès à l’interface Web et à l’API HTTPS	active
pvedaemon	Exécute les opérations d’administration	active
pvestatd	Collecte les informations sur l’état des ressources	active
Test 6 — Vérifier le port TCP 8006
Dans la même fenêtre PowerShell qu’au test 4 :

Test-NetConnection -ComputerName $ipProxmox -Port 8006
La valeur attendue est TcpTestSucceeded : True. Elle confirme que le poste client peut ouvrir une connexion TCP sur le port de l’interface Web.

Test 7 — Ouvrir l’interface Web
Depuis le navigateur du poste client, ouvrir l’URL HTTPS affichée sur la console. L’adresse indiquée dans le rapport de référence est https://10.7.237.240:8006.

Champ de connexion	Valeur à utiliser
Utilisateur	root
Mot de passe	Celui défini pendant l’installation
Domaine d’authentification (Realm)	Linux PAM standard authentication
Après la connexion, vérifier que le nœud du serveur apparaît dans le tableau de bord Proxmox VE.

Test 8 — Vérifier les ressources matérielles
Commande sur le serveur	Observation à relever
lscpu	Modèle de processeur et nombre de processeurs logiques
free -h	Quantité de mémoire totale et disponible
lsblk	Disques et volumes reconnus, avec leurs tailles
df -h	Espace utilisé et disponible sur les systèmes de fichiers montés
7. Tableau de validation
Vérification	État consigné
Installation de Proxmox VE	✅ Réussie
Démarrage du serveur depuis le disque	✅ Réussi
Version de Proxmox VE	⏳ À valider
Adresse IP de gestion	⏳ À valider
Table de routage	⏳ À valider
Communication par ping	⏳ À valider
Services Proxmox	⏳ À valider
Port TCP 8006 depuis PowerShell	⏳ À valider
Accès à l’interface Web	✅ Réussi
Ressources matérielles	⏳ À valider
8. Résultat obtenu
Le serveur démarre sur Proxmox VE et son interface d’administration est accessible depuis le réseau du laboratoire. Les tests encore marqués « À valider » pourront être documentés avec les sorties de commandes correspondantes.

9. Compétences acquises
Ce laboratoire m’a permis de suivre l’installation d’un hyperviseur depuis le branchement du serveur jusqu’à la connexion à son interface Web. J’ai appris à distinguer le rôle de l’adresse IP de gestion, de la passerelle et du port TCP 8006. Je peux aussi choisir la commande adaptée pour examiner l’état d’une interface, d’un service ou d’un disque.

10. Conclusion
L’accès au tableau de bord depuis le poste Windows permet désormais d’administrer le serveur à distance. Pour la prochaine activité, la vérification de la mémoire et de l’espace disque disponibles aidera à choisir les ressources à attribuer à une première machine virtuelle.

Souhila Azzouz — 300157736
Collège Boréal, campus de Toronto · Techniques des systèmes informatiques


non i

