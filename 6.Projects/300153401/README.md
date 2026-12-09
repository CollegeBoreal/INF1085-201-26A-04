# TP6 — Projet Linux : IT Support

**Étudiant :** 300153401 — Younes  
**Cours :** INF1085  
**Environnement :** Debian 13, Proxmox, VM 102

## Objectif

Déployer un tableau de bord de gestion des incidents informatiques sur une machine virtuelle Linux avec Nginx.

## Installation et configuration

```bash
sudo apt update
sudo apt install nginx -y
sudo apt install curl -y
sudo nginx -v
sudo nginx -t
systemctl is-active nginx
```

![Validation Nginx](images/01-validation-nginx.png)

```bash
curl -I http://localhost
```

![Test HTTP](images/02-test-http.png)

La page par défaut de Nginx est accessible depuis le réseau de la VM.

![Page Nginx](images/03-page-nginx.png)

## Développement de l’application

```bash
sudo mkdir -p /var/www/html/css /var/www/html/js
```

Une première page personnalisée permet de vérifier le déploiement.

![Page personnalisée](images/04-page-personnalisee.png)

Le code source est organisé dans le dossier `html` : `index.html` pour l’interface, `css/style.css` pour la présentation et `js/app.js` pour la logique des incidents.

![Tableau de bord](images/05-tableau-de-bord.png)

## Vérification du serveur

```bash
sudo nginx -t
systemctl is-active nginx
curl -I http://localhost
curl -I http://localhost/css/style.css
curl -I http://localhost/js/app.js
```

Le service est actif et les trois ressources retournent HTTP 200 OK.

![Vérification](images/06-verification-nginx.png)

## Démonstration

Trois incidents de démonstration sont initialisés : connexion Internet indisponible, imprimante non détectée et erreur de mise à jour Windows.

![Compteurs initiaux](images/07-incidents-demonstration.png)

![Liste des incidents](images/08-liste-incidents.png)

Après résolution des trois incidents, le tableau de bord indique trois incidents au total, zéro en cours et trois résolus.

![Incidents résolus](images/09-incidents-resolus.png)

## Fonctionnalités et limites

L’application prévoit l’ajout, la résolution et la suppression des incidents ainsi que le calcul des compteurs. Les données sont stockées dans le navigateur avec `localStorage`, sans base de données serveur. L’affichage des incidents et leur résolution ont été vérifiés ; l’ajout et la suppression restent à tester. Le site utilise HTTP sur le réseau local.

## Conclusion

Le projet est déployé sur la VM Debian avec Nginx. Les ressources web sont accessibles et la démonstration confirme le fonctionnement des compteurs et de la résolution des incidents.
