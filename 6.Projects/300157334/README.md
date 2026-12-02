# 🎓 Student Manager — Projet Linux

> Application Web de gestion des travaux étudiants, hébergée sur Debian avec Nginx.

**🐧 Debian | 🌐 Nginx | 🖥️ Proxmox | 💻 JavaScript**

---

## 👤 Informations générales

| Information | Détails |
|---|---|
| Étudiant | Laala Hamdaoui |
| Numéro étudiant | 300157334 |
| Cours | INF1085-201 – Administration Linux |
| Établissement | Collège Boréal |
| Groupe | 4 |
| Date | 2 décembre 2026 |
| Adresse IP | 10.7.236.229 |
| Serveur Web | Nginx |

🔗 **Lien du projet :** http://10.7.236.229

---
**nom de la base de donnee**
  **  ** **student.db**************

Enregistrée directement sur ta machine virtuelle Debian, dans le fichier :
/var/lib/student-manager/student.db


## 🎯 1. Présentation du projet

Mon projet consiste à développer et héberger une application Web appelée **Student Manager** sur une machine virtuelle Debian.

Cette application permet aux étudiants de gérer leurs travaux scolaires et de suivre leurs échéances.

### Fonctionnalités

- 📝 Ajouter des travaux scolaires.
- 📚 Sélectionner parmi cinq modules.
- 📅 Définir des dates limites.
- ✅ Marquer les travaux comme terminés.
- 🗑️ Supprimer des travaux.
- 📊 Consulter les statistiques.
- 💾 Sauvegarder automatiquement les données dans le navigateur.

---

## 🏗️ 2. Architecture du projet

```text
Ordinateur Windows
        │
        ├── PowerShell / SSH
        └── Navigateur Web / HTTP
                    │
                    ▼
              Proxmox VE
                    │
              VM Debian
            10.7.236.229
                    │
              Nginx : 80
                    │
             Student Manager
          HTML / CSS / JavaScript
```

---

## ⚙️ 3. Configuration de la machine virtuelle

### Connexion SSH

```bash
ssh laala2000@10.7.236.229
```

### Configuration réseau

| Paramètre | Valeur |
|---|---|
| Interface | ens18 |
| Adresse IP | 10.7.236.229/23 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 / 1.1.1.1 |

```bash
ip -br address
ip route
```

📸 **Capture 01 — Connexion SSH et configuration réseau**

<img width="442" height="406" alt="Capture d’écran 2026-12-02 111642" src="https://github.com/user-attachments/assets/da251b6a-f240-4653-b6c6-a3e67a4f3585" />


---

## 🌐 4. Installation de Nginx

Installation du serveur Web :

```bash
sudo apt update
sudo apt install -y nginx
```

Activation du service :

```bash
sudo systemctl enable --now nginx
```

Vérification :

```bash
systemctl status nginx
```

Le service Nginx est actif : **active (running)**.

📸 **Capture 02 — Serveur Nginx actif**



---

## 💻 5. Développement de l'application

J'ai créé mon application dans le répertoire Web de Nginx.

```bash
sudo nano /var/www/html/index.html
```

### Technologies utilisées

| Technologie | Utilisation |
|---|---|
| HTML | Structure du site |
| CSS | Design moderne et thème sombre |
| JavaScript | Fonctionnalités interactives |
| LocalStorage | Sauvegarde des travaux |
| Nginx | Hébergement du site |
| Proxmox | Virtualisation |

L'application dispose d'une interface moderne avec un tableau de bord, un formulaire d'ajout et une liste des travaux.

📸 **Capture 03 — Code source de l'application**



📸 **Capture 04 — Interface Student Manager**



---

## 💾 6. Gestion des données

Les travaux sont sauvegardés au format JSON grâce à `localStorage`.

```javascript
localStorage.setItem(
    "studentTasks",
    JSON.stringify(tasks)
);
```

Cette méthode permet de conserver les travaux après l'actualisation ou la fermeture du navigateur.

Le stockage est local au navigateur et ne nécessite pas de base de données côté serveur.

📸 **Capture 05 — Gestion des travaux étudiants**



---

## 🔧 7. Problèmes rencontrés et solutions

| Problème | Solution |
|---|---|
| Mot de passe Debian oublié | Réinitialisation depuis Proxmox |
| Connexion Internet inaccessible | Diagnostic réseau
