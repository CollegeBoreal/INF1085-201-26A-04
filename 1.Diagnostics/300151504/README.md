# INF1085 – Administration Linux

## Travail 1 — Diagnostic matériel et dépannage

**Étudiant :** Nassim Idir  
**Numéro étudiant :** 300151504  
**Serveur :** HP ProLiant DL360 G6

## 1. Introduction

Le laboratoire porte sur la recherche d'une panne de démarrage, le contrôle des composants du serveur et la validation de son fonctionnement avec Proxmox VE.

## 2. Inspection du matériel

Ouverture du châssis et repérage des processeurs, des emplacements mémoire et des ventilateurs.

![Vue interne du serveur](https://github.com/user-attachments/assets/5554cc80-df92-4897-a395-72c773bf9dec)

*Figure 1 — Vue interne et sockets des processeurs.*

## 3. Vérification des processeurs

Retrait, inspection des contacts et remontage des processeurs dans leurs sockets respectifs (Processor 1 et Processor 2).

![Processeur installé](https://github.com/user-attachments/assets/2821acaf-60b5-45a7-8027-53584006310f)

*Figure 2 — Processeur dans son socket.*

![Processeur retiré](https://github.com/user-attachments/assets/4159be66-2469-4538-8f32-2884a83064b6)

*Figure 3 — Inspection du processeur retiré.*

## 4. Installation des dissipateurs thermiques

Remontage des dissipateurs pour assurer le refroidissement des processeurs.

![Dissipateurs](https://github.com/user-attachments/assets/d6dd21c5-7bb3-481e-b28f-a5180b72191a)

*Figure 4 — Dissipateurs remontés.*

## 5. Vérification de la mémoire RAM

Contrôle des barrettes et de leur disposition dans les emplacements DIMM. Un test progressif des barrettes permet d'isoler une éventuelle défaillance.

![Mémoire RAM](https://github.com/user-attachments/assets/ed2457af-e6a4-42ee-aff0-db00e5a06951)

*Figure 5 — Barrettes de mémoire.*

## 6. Composants retirés pendant le diagnostic

Retrait temporaire des disques et de certaines barrettes afin d'isoler les composants lors des essais de démarrage.

![Disques et mémoire](https://github.com/user-attachments/assets/bb12bc21-a606-4ff2-85e3-c0c4c76d279e)

*Figure 6 — Composants retirés.*

## 7. Démarrage et POST

Le serveur commence la calibration électrique et thermique (`Power and Thermal Calibration in Progress`). Le POST vérifie le matériel avant le chargement du système.

![Démarrage du serveur](https://github.com/user-attachments/assets/c7bfeec7-673e-4861-9473-f646a1668090)

*Figure 7 — Calibration au démarrage.*

## 8. Diagnostic de la mémoire avec le BIOS

L'utilitaire BIOS Memory Diagnostic reconnaît des barrettes de 16 Go et affiche 65 536 MB (64 Go) de mémoire configurée. Le test est encore en cours sur la capture.

![Diagnostic mémoire](https://github.com/user-attachments/assets/dcc7ecf2-1d36-4a39-a506-28deb7b4d997)

*Figure 8 — Test mémoire dans le BIOS.*

## 9. Vérification finale du matériel

| Composant | Résultat |
|---|---|
| Processeur 1 | Fonctionnel |
| Processeur 2 | Installé et contrôlé |
| Sockets | Contrôlés |
| RAM | 64 Go détectés |
| Disques | Contrôlés et remontés |
| Ventilateurs | Fonctionnels |
| POST | Réussi |
| BIOS | Accessible |

## 10. Installation et démarrage de Proxmox VE

![Console Proxmox](https://github.com/user-attachments/assets/d9d05c3e-1e72-47cd-9c99-fff5d9b313a6)

*Figure 9 — Console de Proxmox VE.*

- Adresse d'administration : `https://192.168.100.2:8006/`
- Invite de commande : `root@server1:~#`

## 11. Préparation du stockage RAID 5

Avant l'installation, le contrôleur HP Smart Array P410i a été utilisé pour regrouper trois disques SAS de 146,8 Go dans un volume RAID 5 d'environ 293,56 Go.

![Configuration RAID 5](https://github.com/user-attachments/assets/241f6118-a928-4373-8596-d35a9b722c0a)

*Figure 10 — Sélection des disques et création du RAID 5.*

## 12. Validation du serveur

Le démarrage de Proxmox confirme le fonctionnement général du matériel et du système. Les composants contrôlés comprennent les processeurs, la mémoire, le stockage, le réseau et le refroidissement.

## 13. Résultats obtenus

- Inspection et remontage du matériel.
- Contrôle des processeurs et des barrettes de mémoire.
- Diagnostic BIOS et démarrage POST réussis.
- Préparation du stockage RAID 5.
- Démarrage de Proxmox et accès au compte root.

## 14. Conclusion

Le diagnostic progressif des composants a permis de remettre le serveur en service. Le système Proxmox VE démarre et le serveur est prêt à servir de plateforme de virtualisation.
