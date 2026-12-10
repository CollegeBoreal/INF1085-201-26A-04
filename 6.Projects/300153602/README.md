# Projet 6 — Suivi des TP

**Meriem Abdedou · 300153602 · INF1085 Administration Linux**

Suivi des TP permet d’ajouter un travail, de lui attribuer une date limite facultative et de suivre son avancement. La page affiche les travaux enregistrés dans SQLite. Un changement de statut reste visible après actualisation.

## Démonstration sur la VM 107

1. Ouvrir [Suivi des TP](http://10.7.236.218/suivi-tp/) depuis le réseau du laboratoire ou le VPN du collège.
2. Ajouter un travail et, si nécessaire, une date limite. Le travail apparaît avec le statut **À faire**.
3. Changer son statut en **Terminé**, puis actualiser la page. Le statut reste enregistré.
4. Ouvrir [les données de l’API](http://10.7.236.218/suivi-tp/api/travaux) pour voir le travail et son statut dans la réponse JSON.

![Interface Suivi des TP sur la VM 107](images/suivi-tp-interface.jpg)

![Réponse JSON montrant le statut enregistré](images/suivi-tp-api.jpg)

## Fonctionnement

| Fichier | Rôle |
| --- | --- |
| `index.html` | Formulaire, liste et mise à jour des statuts dans le navigateur |
| `api.py` | API Python qui lit et modifie les travaux |
| `stockage.py` | Création de la table SQLite, insertion et mise à jour des données |
| `suivi-tp.conf` | Nginx relaie les requêtes sous `/suivi-tp/` vers le service Python local |
| `suivi-tp.service` et `deployer.sh` | Installation du service et démarrage automatique sur Kali |

| Action | Requête |
| --- | --- |
| Lire les travaux | `GET /suivi-tp/api/travaux` |
| Ajouter un travail | `POST /suivi-tp/api/travaux` |
| Changer un statut | `PATCH /suivi-tp/api/travaux/ID` |

Sur la VM, SQLite conserve les données dans `/var/lib/suivi-tp/travaux.sqlite3`. Le service initialise la table au premier démarrage.

## Installation

Sur la VM Kali 107, depuis le dossier qui contient les fichiers du projet, lancer `sudo sh deployer.sh`. Le déploiement utilise Python 3, Nginx et systemd. Pour un essai local avec Python 3, lancer `python api.py` puis ouvrir [la page locale](http://127.0.0.1:8080/).

## Vérifications réalisées

Sur la VM 107, Nginx et le service `suivi-tp` étaient actifs. L’API a répondu avec le statut HTTP 200. Dans le navigateur, le travail **Démonstration — TP Storage** est resté **Terminé** après actualisation.
