# 6.Projects — Support TI — Lab 105

**Étudiant** — Zineddine Bouchelkia (300158052)  
**Cours** — INF1085-201-26A-04  
**Groupe** — 4

## 1. Présentation du projet

Support TI — Lab 105 est une application web de suivi des interventions informatiques. Elle permet d’enregistrer une intervention, de lui attribuer une catégorie et de suivre son état jusqu’à sa résolution.

Les exemples intégrés reprennent des tâches du laboratoire, comme la vérification de l’accès SSH, du stockage NVMe et de l’accès au site web.

**Lien du projet** — [Ouvrir Support TI — Lab 105](http://10.7.236.232/support-ti/) depuis le réseau du laboratoire.

## 2. Environnement utilisé

| Élément | Configuration |
| --- | --- |
| Hyperviseur | Proxmox VE |
| Nœud | `server1` |
| Machine virtuelle | `105 (zizou)` |
| Système d’exploitation | Debian 13 |
| Adresse IPv4 de la VM | `10.7.236.232/23` |
| Serveur web | Apache |
| Technologies | HTML, CSS et JavaScript |
| Répertoire du projet | `/var/www/support-ti/` |
| Fichier principal | `/var/www/support-ti/index.html` |

## 3. Fonctionnement de l’application

Le formulaire **Nouvelle intervention** permet de saisir un titre et de choisir une catégorie parmi **Réseau**, **Stockage** et **Web**. En cliquant sur **Ajouter**, l’intervention apparaît dans la liste avec le statut **Ouverte**.

Le bouton **Marquer comme résolue** modifie son statut. Le filtre **Statut** permet d’afficher toutes les interventions, uniquement les ouvertes ou uniquement les résolues.

| Technologie | Rôle |
| --- | --- |
| HTML | Structure le formulaire et la liste des interventions |
| CSS | Met en forme la page et organise les éléments à l’écran |
| JavaScript | Gère l’ajout, le filtrage et le changement de statut |
| `localStorage` | Enregistre les interventions dans le navigateur utilisé |

![Page d’accueil de Support TI sur la VM 105](images/support-ti-accueil.webp)

## 4. Déploiement sur la VM

### 4.1. Vérification du réseau

Avant d’installer le projet, j’ai vérifié depuis Windows que le port HTTP de ma VM était accessible.

```powershell
Test-NetConnection 10.7.236.232 -Port 80
```

Le résultat affichait `TcpTestSucceeded : True`. J’ai ensuite ouvert une session SSH sur Debian pour mettre en place le projet.

```powershell
ssh zizou@10.7.236.232
```

### 4.2. Configuration d’Apache

Le fichier `index.html` a été placé dans `/var/www/support-ti/`. La configuration `/etc/apache2/conf-available/support-ti.conf` associe le chemin `/support-ti/` à ce répertoire.

```apache
Alias /support-ti/ /var/www/support-ti/

<Directory /var/www/support-ti>
    Options -Indexes
    AllowOverride None
    DirectoryIndex index.html
    Require all granted
</Directory>
```

J’ai activé la configuration, vérifié sa syntaxe et rechargé Apache.

```bash
sudo a2enconf support-ti
sudo apache2ctl configtest && sudo systemctl reload apache2
```

La commande de vérification a affiché `Syntax OK`. J’ai ensuite ouvert le site dans Chrome sur Windows pour confirmer que la page était accessible depuis mon poste.

## 5. Démonstration et résultats

| Test | Résultat observé |
| --- | --- |
| Accès au port 80 depuis Windows | Le test TCP a réussi |
| Ouverture du site dans Chrome | Le formulaire et la liste des interventions s’affichent |
| Ajout d’une intervention | « Validation du site depuis Windows » apparaît dans la catégorie Web |
| Changement de statut | L’intervention apparaît avec le statut Résolue |

![Intervention « Validation du site depuis Windows » affichée avec le statut Résolue](images/support-ti-intervention-resolue.webp)

### Reproduire le test

1. Ouvrir [Support TI — Lab 105](http://10.7.236.232/support-ti/) depuis le réseau du laboratoire.
2. Saisir un titre, choisir la catégorie **Web**, puis cliquer sur **Ajouter**.
3. Cliquer sur **Marquer comme résolue** à côté de l’intervention créée.
4. Sélectionner **Résolues** dans le filtre pour retrouver l’intervention.
5. Actualiser la page dans le même navigateur pour vérifier que l’intervention reste enregistrée.

Les interventions sont conservées dans le navigateur qui les a créées. L’enseignant peut refaire le test avec sa propre liste.

## 6. Conclusion

La VM 105 héberge une application web accessible depuis mon PC Windows sur le réseau du laboratoire. J’ai vérifié l’accès au site, l’ajout d’une intervention et son passage au statut **Résolue**. Les captures montrent la page d’accueil du projet et le résultat du test.
