# IT Support Manager — Projet Linux

**Cours :** INF1085-201 — Administration Linux (6.Projects)  
**Matricule :** 300157440  
**Date :** 2 décembre 2026  
**Établissement :** Collège Boréal  
**Groupe :** 4

## 1. Objectif

Déployer un service web de documentation et de gestion des incidents informatiques sur une VM Debian avec Nginx. Le site présente aussi les activités du laboratoire INF1085.

## 2. Environnement et architecture

| Paramètre | Valeur |
|---|---|
| Hyperviseur | Proxmox VE 9.2.2 |
| VM | 106 — debian-300157440 |
| Système | Debian 13 |
| Interface | ens18 |
| Adresse IPv4 | 10.7.236.230/23 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 et 1.1.1.1 |
| Serveur web | Nginx 1.26.3 |
| Port HTTP | 80 |
| Stockage VM | nvme-storage |

Lien sur le réseau du laboratoire : [IT Support Manager](http://10.7.236.230/).

```text
PC Windows
  |-- PowerShell (SSH / SCP)
  |-- Chrome (HTTP)
           |
      VM Debian 106 (Proxmox)
           |
      Nginx : port 80
           |
      /var/www/html/index.html
      HTML + CSS + JavaScript
```

## 3. Connexion SSH et correction DNS

```powershell
ssh b300157440@10.7.236.230
```

L'installation de Nginx échouait initialement car les noms des dépôts Debian ne pouvaient pas être résolus. Le ping vers la passerelle et vers 8.8.8.8 fonctionnait, mais aucun DNS n'était configuré.

![Diagnostic DNS](images/01-probleme-dns.png)

```bash
sudo nmcli con mod "Wired connection 1" ipv4.dns "8.8.8.8 1.1.1.1"
sudo nmcli device reapply ens18
cat /etc/resolv.conf
ping -c 4 deb.debian.org
sudo apt update
```

La résolution DNS a été rétablie et `apt update` a réussi.

![Correction DNS](images/02-correction-dns.png)

## 4. Installation et validation de Nginx

```bash
sudo apt install -y nginx
sudo systemctl enable --now nginx
sudo nginx -t
systemctl is-active nginx
systemctl status nginx --no-pager
```

Le service est actif et activé au démarrage. Le test de syntaxe est réussi.

![Service Nginx actif](images/03-nginx-actif.png)

La commande curl étant absente, elle a été installée :

```bash
sudo apt install -y curl
curl -I http://localhost/
```

Résultat : `HTTP/1.1 200 OK` et `Server: nginx`.

![Test HTTP](images/04-test-http.png)

La page par défaut de Nginx s'affiche dans Chrome.

![Page Nginx](images/10-page-nginx.png)

## 5. Déploiement de l'application

Le fichier source [index.html](index.html) contient le HTML, le CSS et le JavaScript.

Depuis PowerShell Windows :

```powershell
cd "C:\proxmox preuve"
scp .\index.html b300157440@10.7.236.230:~/
ssh b300157440@10.7.236.230
```

Sur Debian :

```bash
sudo install -m 0644 ~/index.html /var/www/html/index.html
sudo nginx -t
sudo systemctl reload nginx
curl -I http://localhost/
curl -fsS http://localhost/ | grep -F "Laboratoire INF1085"
```

Le transfert a atteint 100 %. Le fichier de 4 383 octets est servi par Nginx avec le statut HTTP 200. Le titre Laboratoire INF1085 est présent dans la réponse.

![Déploiement et validation](images/05-deploiement.png)

## 6. Interface et fonctionnalités

L'application permet d'ajouter, de résoudre, de rouvrir et de supprimer des tickets, de choisir une catégorie et une priorité, et de consulter les compteurs. Les activités du cours sont présentées dans un tableau.

![Interface](images/06-interface-web.png)

![Activités du cours](images/07-activites.png)

Les tickets sont enregistrés au format JSON dans le LocalStorage du navigateur, sous la clé `inf1085Tickets`. Il n'y a pas de base de données côté serveur ni de synchronisation entre navigateurs.

## 7. Tests fonctionnels

Trois tickets de démonstration ont été ajoutés. La capture avant résolution affiche trois tickets en cours.

![Avant résolution](images/09-tickets-avant-resolution.png)

| Ticket | Catégorie | Priorité | État final |
|---|---|---|---|
| Problème de connexion Internet | Réseau | Normale | En cours |
| Installation de Nginx | Logiciel | Haute | Résolu |
| Disque dur non détecté | Matériel | Haute | En cours |

Le tableau de bord affiche 3 tickets, 2 en cours et 1 résolu. La persistance après actualisation est à confirmer explicitement si nécessaire.

![Résultat final](images/08-test-tickets.png)

## 8. Critères de validation

| Vérification | Résultat observé |
|---|---|
| sudo nginx -t | Syntaxe valide |
| systemctl is-active nginx | active |
| Requête HTTP locale | 200 OK |
| Titre Laboratoire INF1085 | Présent |
| Accès depuis Chrome | Site et tableau des activités affichés |
| Gestion des incidents | Ajout et résolution observés |

## 9. Conclusion

Le service web est déployé sur la VM Debian 106. Le problème DNS a été corrigé, Nginx fonctionne et l'application est accessible depuis le réseau du laboratoire. Les tests HTTP et les captures de gestion des incidents confirment le fonctionnement du projet.
