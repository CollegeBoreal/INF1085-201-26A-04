# Secure IT Monitoring

## 1. Accès aux applications

| Application | Lien |
|---|---|
| Site web principal | [Accéder au site](https://10.7.236.225:8443) |
| Portainer | [Administration Docker](https://10.7.236.225:9443) |
| Uptime Kuma | [Supervision des services](https://10.7.236.225:3001/status/secure-it-monitoring) |
| Simulateur de panne | [Lancer une simulation](https://10.7.236.225:5000) |
| Historique SQLite | [Consulter les incidents](https://10.7.236.225:5000/historique) |

Les interfaces sont accessibles depuis le réseau scolaire autorisé. Portainer nécessite une authentification administrateur.

Les connexions HTTPS utilisent des certificats signés par une autorité de certification locale.

## 2. Présentation du projet

**Déploiement, sécurisation et supervision d'une infrastructure informatique sous Linux.**

Ce projet consiste à mettre en place une infrastructure capable de surveiller la disponibilité des services informatiques, de détecter les incidents, d'envoyer des notifications automatiques et de conserver un historique des événements.

- **Établissement :** Collège Boréal
- **Cours :** INF1085 — Administration Linux
- **Matricule :** 300155884
- **Système :** Ubuntu Server 24.04 LTS
- **Hyperviseur :** Proxmox VE
- **Adresse IP :** 10.7.236.225

## 3. Technologies utilisées

| Technologie | Fonction |
|---|---|
| Proxmox VE | Virtualisation |
| Ubuntu Server | Système d'exploitation |
| Docker | Conteneurisation |
| Portainer | Administration des conteneurs |
| Nginx | Serveur web et proxy HTTPS |
| Uptime Kuma | Supervision des services |
| Python, Flask et Gunicorn | Application de simulation |
| SQLite | Stockage des événements |
| SMTP Gmail | Notifications automatiques |
| OpenSSL | Certificats TLS |
| SSH, UFW et Fail2ban | Sécurisation |
| Bash, Cron et systemd | Automatisation |

## 4. Démonstration interactive

Le simulateur permet de tester le fonctionnement de la supervision sans interrompre les applications principales.

1. Accéder au simulateur.
2. Cliquer sur « Arrêter le service de test ».
3. Observer le passage du service à DOWN dans Uptime Kuma.
4. Une notification d'alerte est envoyée automatiquement.
5. Cliquer sur « Rétablir le service ».
6. Observer le retour à UP et l'envoi d'une notification de résolution.
7. Consulter les événements dans l'historique SQLite.

Un rétablissement automatique intervient après 120 secondes.

## 5. Sécurisation

Les mesures de sécurité mises en place comprennent :

- Authentification SSH par clé.
- Désactivation de la connexion SSH par mot de passe et de l'accès root direct.
- Filtrage des connexions avec UFW.
- Protection SSH avec Fail2ban.
- Chiffrement HTTPS avec TLS 1.2 et TLS 1.3.
- Restriction des interfaces aux réseaux autorisés.
- Consultation indirecte et en lecture seule des événements SQLite.

## 6. Sauvegarde et automatisation

Un script Bash réalise quotidiennement une sauvegarde des données, des applications et des configurations.

Les archives sont protégées par des permissions restrictives et leur intégrité est vérifiée avec SHA-256.

Les services systemd assurent le démarrage automatique du simulateur et l'export des événements SQLite toutes les 30 secondes.

## 7. Résultats des tests

| Test | Résultat |
|---|---|
| Disponibilité des cinq interfaces HTTPS | Réussi — HTTP 200 |
| Détection d'une panne simulée | Réussi — HTTP 503 |
| Notification d'indisponibilité | Reçue |
| Notification de rétablissement | Reçue |
| Enregistrement des incidents SQLite | Réussi |
| Export automatique des événements | Réussi |
| Sauvegarde et vérification SHA-256 | Réussi |
| Redémarrage automatique des conteneurs | Réussi |
| Redémarrage automatique du simulateur | Réussi |
| Services systemd en échec | 0 |

## 8. Captures d'écran

### Administration des conteneurs — Portainer

![Portainer](images/01_dashboard_portainer.png)

### Site web principal — Nginx

![Nginx](images/02_site_web_nginx.png)

### Tableau de supervision — Uptime Kuma

![Uptime Kuma](images/03_supervision_uptime_kuma.png)

### Interface de simulation

![Simulateur](images/04_interface_simulateur.png)

### Détection d'une panne

![Panne DOWN](images/05_detection_panne_down.png)

### Notification d'alerte

![Alerte DOWN](images/06_notification_alerte_down.png)

### Notification de rétablissement

![Resolution UP](images/07_notification_resolution_up.png)

### Historique des incidents — SQLite

![Historique SQLite](images/08_historique_sqlite.png)

### Validation après redémarrage

![Validation finale](images/09_validation_redemarrage.png)

## 9. Limites et perspectives

La supervision est hébergée sur la même machine virtuelle que les applications. Une supervision externe serait nécessaire pour détecter une indisponibilité complète de la VM.

Les sauvegardes sont actuellement conservées localement. Une sauvegarde externe et chiffrée constituerait une amélioration supplémentaire.

L'accès depuis le poste du professeur et la reconnaissance du certificat TLS local restent à confirmer.

## 10. Conclusion

Ce projet démontre la mise en place d'une infrastructure Linux intégrant la virtualisation, la conteneurisation, la sécurité, la supervision et l'automatisation.

Les tests réalisés ont permis de valider la détection des incidents, l'envoi des notifications, la conservation des événements et le redémarrage automatique des services.

**Secure IT Monitoring — Collège Boréal — 2026**
