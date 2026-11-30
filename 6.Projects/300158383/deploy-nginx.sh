#!/bin/bash
# Déploiement du site Nginx sur la VM 104 (à lancer en root)
set -e
L=/home/salma/salma-logs; mkdir -p $L; exec > >(tee $L/6-projet.txt) 2>&1
echo '$ apt-get install -y nginx curl'; apt-get update -qq; DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nginx curl
echo '$ install -m 0644 index.html /var/www/html/index.html'; install -m 0644 /home/salma/projet/index.html /var/www/html/index.html
echo '$ nginx -t'; nginx -t
echo '$ systemctl enable --now nginx'; systemctl enable --now nginx
echo '$ systemctl is-active nginx'; systemctl is-active nginx
echo '$ curl http://localhost/'; curl -s -o /dev/null -w 'HTTP %{http_code}\n' http://localhost/
curl -fsS http://localhost/ | grep -o '<title>.*</title>'
echo '$ ss -ltnp'; ss -ltnp | grep ':80 '
echo '$ ip -br address'; ip -br address
chown -R salma:salma $L; echo PROJET-OK
