# 🥣 Projects - Page d'état de ma VM avec Nginx, systemd et supervision

| Champ | Valeur |
|-------|--------|
| Nom | Arnauld Tchumno |
| Numéro étudiant | 300151483 |
| Groupe | 1️⃣ |
| Machine virtuelle | `b300151483` sur `10.7.236.209/23` |
| Système | Ubuntu 26.04.1 LTS, noyau 7.0.0 |
| Adresse du projet | http://10.7.236.209 (réseau du collège uniquement) |
| Métriques | http://10.7.236.209:9100/metrics (réseau du collège uniquement) |
| Gestionnaire de comptes | http://10.7.236.209/gestion/ (réseau du collège, identifiant `prof`) |
| Date | 10 décembre 2026 |

## 🎯 Objectif

Créer un projet sur ma machine virtuelle : un **tableau de bord web** qui affiche l'état de la VM, servi par Nginx, régénéré chaque minute par un timer systemd. Je l'ai ensuite complété par une **supervision** : Prometheus Node Exporter publie les métriques, et le pare-feu limite l'accès au réseau du collège.

Ce projet réutilise :
- la VM et son IP fixe (3.VMs) ;
- le stockage du disque (5.Storage) ;
- l'administration Linux : paquets, services, scripts Bash, `systemd`, pare-feu (RAC 1, 2 et 3).

## Architecture

```text
Navigateur (réseau du collège)
   │ HTTP:80 ─────────► nginx ──► /var/www/html/index.html
   │ HTTP:9100 ───────► prometheus-node-exporter (métriques)
                              ▲
                              │ réécrite chaque minute
etat-vm.timer ──(60 s)──► etat-vm.service ──► /usr/local/bin/etat-vm.sh
Pare-feu ufw : 22 ouvert ; 80 et 9100 seulement depuis 10.7.236.0/23
```

## 1. Constat de départ

En reprenant la VM, j'ai constaté qu'elle ne correspondait plus à la description de mon premier rendu : le système était **Ubuntu 26.04** (et non Debian 13), **nginx n'était pas installé**, et le répertoire `/var/www/html` n'existait pas. J'ai donc tout reconstruit proprement, en documentant chaque étape.

## 2. Installation des paquets

```bash
sudo apt-get update
sudo apt-get install -y nginx prometheus-node-exporter ufw
systemctl is-active nginx prometheus-node-exporter
```

Résultat : `active` pour les deux services.

## 3. Le script de génération

`/usr/local/bin/etat-vm.sh` (copie dans [`config/etat-vm.sh`](config/etat-vm.sh)) lit l'état du système et écrit la page HTML :

| Commande | Information affichée |
|----------|----------------------|
| `ip -4 -o addr show scope global` | adresse IP et masque |
| `/etc/os-release`, `uname -r` | distribution et noyau |
| `uptime -p`, `/proc/loadavg` | temps de fonctionnement et charge |
| `free -h` | mémoire utilisée / totale |
| `df -h /` | espace disque utilisé |
| `systemctl is-active` | état de nginx, ssh et Node Exporter |

Le script écrit d'abord dans `index.html.tmp`, puis fait un `mv` : un visiteur ne voit jamais une page à moitié écrite. La page n'utilise pas de rafraîchissement automatique du navigateur : il interromprait la lecture (WCAG 2.2.1). Le contenu est mis à jour par le timer ; l'utilisateur recharge la page quand il le souhaite.

## 4. Automatisation avec systemd

Au lieu de `cron`, j'utilise un **timer systemd** : les exécutions sont visibles dans `journalctl`, et `systemctl list-timers` montre la prochaine exécution.

- [`config/etat-vm.service`](config/etat-vm.service) : `Type=oneshot`, lance le script.
- [`config/etat-vm.timer`](config/etat-vm.timer) : `OnBootSec=30s` et `OnUnitActiveSec=60s`.

```bash
sudo install -m 755 etat-vm.sh /usr/local/bin/etat-vm.sh
sudo install -m 644 etat-vm.service etat-vm.timer /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now etat-vm.timer
```

## 5. Pare-feu

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp comment ssh
sudo ufw allow from 10.7.236.0/23 to any port 80 proto tcp comment http-college
sudo ufw allow from 10.7.236.0/23 to any port 9100 proto tcp comment node-exporter-college
sudo ufw --force enable
```

J'ai ouvert le SSH à tous pour ne pas me couper l'accès pendant la configuration. Le web et les métriques ne sont accessibles que depuis le réseau du collège. J'ai vérifié que la restriction fonctionne : depuis un réseau extérieur, les ports 80 et 9100 ne répondent pas.

## 6. Vérifications

![Vérifications sur la VM](images/04-verifications-vm.png)

*Figure 1 : état des services, règles du pare-feu, prochaine exécution du timer, et métriques Node Exporter (`node_load1`).*

![Page d'état finale](images/03-page-etat-vm-finale.png)

*Figure 2 : la page générée par le script sur la VM (rendu navigateur). Elle indique l'IP, Ubuntu 26.04.1, le noyau, la mémoire (512 Mio utilisés sur 3,3 Gio), le disque (3,2 Go sur 9,8 Go) et l'état des trois services.*

Ancienne capture (premier rendu, sur Debian 13) : [`images/01-page-etat-vm.jpg`](images/01-page-etat-vm.jpg).

## 🛠️ Problèmes rencontrés

| Problème | Cause | Solution |
|----------|-------|----------|
| `nginx: command not found` | nginx absent de la VM reconstruite | Installation avec `apt-get install nginx` |
| Page inaccessible depuis l'extérieur | Le pare-feu n'autorise le web que depuis le collège | Comportement voulu ; tester depuis le réseau du collège |
| `nginx` introuvable dans le `PATH` | Binaire dans `/usr/sbin` | `sudo nginx -v` |
| Heure en UTC | Image cloud en UTC par défaut | Non corrigé : l'heure UTC est indiquée sur la page |

## 🚀 Améliorations possibles

- Passer en HTTPS avec un certificat auto-signé.
- Ajouter Prometheus et Grafana sur une autre VM pour garder l'historique et déclencher des alertes (disque > 90 %, service arrêté).
- Restreindre aussi SSH au réseau du collège, une fois l'accès par clé confirmé.

## ✅ Bilan

- [x] Projet créé sur ma VM (`b300151483`, `10.7.236.209`)
- [x] Nginx installé et actif
- [x] Script Bash qui collecte l'état du système
- [x] Mise à jour automatique chaque minute par un timer systemd
- [x] Supervision avec Node Exporter (port 9100)
- [x] Pare-feu ufw : accès web et métriques limités au réseau du collège
- [x] Captures et fichiers de configuration dans le dépôt
- [x] Accessibilité vérifiée : `lang="fr"`, titre, `<caption>`, `<th scope="row">`, texte en plus de la couleur, contrastes d'au moins 7:1 (vert 9,1 ; rouge 9,3 ; texte 13,5), aucun rafraîchissement automatique

## Limites connues

- La capture a été prise en local à partir du HTML généré sur la VM, car le port 80 n'est accessible que depuis le réseau du collège.
- Le SSH reste ouvert à tous, par choix pour ne pas perdre l'accès pendant la configuration ; à restreindre ensuite.

## 7. Gestionnaire de comptes et services

Application web (`gestion-comptes/`) : elle crée et supprime des comptes et des groupes Linux, gère les membres, crée des dossiers partagés accessibles au seul groupe, redémarre les services, et affiche le journal des actions.

- Adresse : http://10.7.236.209/gestion/ (réseau du collège), identifiant `prof`.
- Le serveur n'est pas accessible depuis l'extérieur ; pour une vérification à distance, un tunnel SSH vers le port 80 suffit.
- Sécurité : l'application tourne sous un compte sans shell (`gcomptes`). Les actions système passent par un seul script (`gc-action`), seule commande autorisée en sudo, qui valide chaque nom. Le compte administrateur ne peut pas être supprimé, et nginx ni ssh ne peuvent pas être arrêtés depuis l'interface.
- Limites : pas de jeton CSRF (la protection repose sur le mot de passe Nginx et le réseau), comptes créés sans mot de passe, pas de sauvegarde des données.


## 8. Accès au gestionnaire

- Adresse : http://10.7.236.209/gestion/ (réseau du collège uniquement)
- - Identifiant : prof
  - - Mot de passe : transmis séparément au professeur, il n'est pas publié dans ce dépôt.
    - - Compte de test créé pendant la démonstration : etudiant1 (groupe finance). Il peut être supprimé depuis l'interface.
      - 
