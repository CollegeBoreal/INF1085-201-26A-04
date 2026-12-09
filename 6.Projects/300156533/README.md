# 🚀💻 Déploiement d'une application Flutter Web
⚡ Projet INF1085 | Collège Boréal
👨‍💻 Étudiant : Abderraouf Moulla
🎓 Programme : Techniques des systèmes informatiques
📚 Cours : INF1085
📅 Date : Décembre 2026
🐧 Machine virtuelle : Linux
🌐 Serveur Web : Nginx
🖥️ Adresse IP : 10.7.236.226

# 🎯 1. Présentation du projet
Ce projet consiste à déployer une application Flutter Web sur une machine virtuelle Linux à l'aide du serveur Nginx.

L'objectif est de rendre l'application accessible depuis un navigateur Web sur le réseau du laboratoire.

# 🚀 Objectifs
💻 Compiler une application Flutter pour le Web.
🔐 Se connecter à Linux avec SSH.
📂 Transférer les fichiers avec SCP.
🌐 Déployer l'application sur Nginx.
✅ Vérifier le fonctionnement de l'application.
# 🛠️ 2. Technologies utilisées
⚙️ Technologie	💡 Utilisation
Flutter / Dart	Développement Web
Visual Studio Code	Éditeur de code
PowerShell	Exécution des commandes
Linux	Machine virtuelle
SSH / SCP	Connexion et transfert
Nginx	Serveur Web
Firefox	Tests de l'application
# 📂 3. Structure du projet
L'application Flutter est organisée de manière modulaire :
``

lib/
├── main.dart
├── models/
├── services/
├── screens/
└── widgets/
📌 Le fichier main.dart représente le point d'entrée principal de l'application.

Les autres dossiers permettent d'organiser les données, les services et les interfaces.
![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/6.Projects/300156533/images/Capture%20d'%C3%A9cran%202026-12-08%20130146.png?raw=true)

# ⚡ 4. Compilation Flutter Web
La compilation a été effectuée depuis Windows PowerShell.

💻 Commande utilisée
flutter build web
📁 Dossier généré

``
build/web/
├── assets/
├── canvaskit/
├── icons/
├── flutter.js
├── flutter_bootstrap.js
├── main.dart.js
├── index.html
├── manifest.json
└── version.json
✅ Compilation terminée avec succès !

![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/6.Projects/300156533/images/Capture%20d'%C3%A9cran%202026-12-08%20130204.png?raw=true)

# 🔐 5. Connexion et transfert SSH / SCP
🖥️ Connexion à la machine virtuelle
ssh abderraouf@10.7.236.226
✅ Connexion SSH établie avec succès.

📂 Transfert des fichiers
Depuis le dossier build dans PowerShell :

scp -r web abderraouf@10.7.236.226:/home/abderraouf/site/
✅ Les fichiers Flutter ont été transférés vers la machine virtuelle Linux.

![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/6.Projects/300156533/images/Capture%20d'%C3%A9cran%202026-12-08%20130227.png?raw=true)

# 🌐 6. Déploiement sur Nginx
Les fichiers ont été copiés dans le répertoire Web du serveur Nginx.

💻 Commande
sudo cp -r ~/site/web/* /var/www/html/
🔍 Vérification des fichiers
ls /var/www/html
✅ Les fichiers Flutter sont présents dans le répertoire Web.

# ⚙️ 7. Configuration et validation Nginx
🔍 Tester la configuration
sudo nginx -t
✅ Résultat
syntax is ok
test is successful
🚀 Vérifier le service
systemctl is-active nginx
Résultat :

active
🔄 Redémarrer Nginx
sudo systemctl restart nginx
✅ Le serveur Nginx fonctionne correctement !

# 🌍 8. Validation de l'application
Après le déploiement, l'application a été testée depuis un navigateur Web.

🖥️ Accès local
🔗 http://localhost

🌐 Accès réseau
🔗 http://10.7.236.226

✅ Tests effectués
✅ Serveur Nginx accessible.
✅ Ressources Flutter chargées.
✅ Interface utilisateur fonctionnelle.
✅ Application accessible sur le réseau.
🎉 Déploiement réalisé avec succès !

![images alt](https://github.com/CollegeBoreal/INF1085-201-26A-04/blob/main/6.Projects/300156533/images/Capture%20d'%C3%A9cran%202026-12-08%20130245.png?raw=true)

![images alt]()

# 🏆 10. Conclusion
Ce projet m'a permis de développer mes compétences en Flutter Web, administration Linux et déploiement Web.

J'ai appris à compiler une application Flutter, à utiliser SSH et SCP pour transférer les fichiers et à configurer un serveur Nginx.

Les différentes vérifications ont confirmé le bon fonctionnement du serveur et de l'application.

🚀 L'application Flutter Web est maintenant déployée et accessible sur le réseau du laboratoire !

💻⚡ Projet réalisé par Abderraouf Moulla
🎓 Collège Boréal | INF1085

# 🚀 Flutter Web • Linux • Nginx • SSH 🚀.
