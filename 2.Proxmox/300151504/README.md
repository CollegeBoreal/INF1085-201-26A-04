# Rapport de mise en place et d'installation de Proxmox VE

**Étudiant :** Nassim Idir  
**Numéro étudiant :** 300151504  
**Cours :** INF1085 – Administration Linux  
**Travail 2 :** Proxmox VE

---

## 1. Présentation

Ce laboratoire consiste à préparer un serveur physique et à installer Proxmox VE pour mettre en place un environnement de virtualisation.

## 2. Démarrage de l'installation

Nous avons démarré le serveur depuis une clé USB contenant l'image ISO de Proxmox VE, puis sélectionné l'installation graphique dans le menu GRUB.

![Démarrage de Proxmox](https://github.com/user-attachments/assets/b6ffba00-2f6b-4412-8abf-de03e095ad62)

*Figure 1 — Démarrage de l'installateur Proxmox VE.*

## 3. Création du mot de passe administrateur

Nous avons configuré le mot de passe du compte `root` ainsi que l'adresse courriel destinée aux notifications du serveur.

![Configuration du compte administrateur](https://github.com/user-attachments/assets/11253589-42ea-49a5-ba05-e77149971eec)

*Figure 2 — Configuration du compte administrateur.*

## 4. Configuration du réseau

![Configuration réseau](https://github.com/user-attachments/assets/b68138cd-07cc-4ec5-82c8-771f454f1911)

*Figure 3 — Paramètres réseau de Proxmox VE.*

| Paramètre | Valeur |
|---|---|
| Hostname | `server1.labinfo.local` |
| Adresse IP | `192.168.100.2/24` |
| Passerelle | `192.168.100.1` |
| Serveur DNS | `192.168.100.1` |

## 5. Installation de Proxmox VE

Les étapes réalisées sont les suivantes :

- Démarrage de l'installateur.
- Sélection du disque.
- Configuration du système.
- Configuration du compte administrateur.
- Configuration du réseau.
- Installation de Proxmox VE.
- Redémarrage du serveur.

## 6. Connexion réseau

L'administration du serveur s'effectue depuis un navigateur à l'adresse suivante :

`https://192.168.100.2:8006`

## 7. Résultat

- [x] Installation terminée.
- [x] Réseau configuré.
- [x] Compte administrateur configuré.
- [x] Interface Web accessible.

## 8. Conclusion

Ce laboratoire nous a permis de comprendre l'installation et la configuration de Proxmox VE. Le serveur est désormais prêt à accueillir des machines virtuelles.

---

**Réalisé par Nassim Idir — 300151504**
