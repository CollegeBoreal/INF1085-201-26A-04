#!/bin/bash
# Déploiement du site Nginx + PHP-FPM + SQLite sur la VM 104 (à lancer en root)
set -e
L=/home/salma/salma-logs; mkdir -p $L; exec > >(tee $L/6-projet.txt) 2>&1

echo '$ apt-get install -y nginx php-fpm php-sqlite3 sqlite3 curl'
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq nginx php-fpm php-sqlite3 sqlite3 curl

PHPV=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')
SOCK="/run/php/php${PHPV}-fpm.sock"
echo "Version PHP détectée : $PHPV (socket $SOCK)"

echo '$ install index.php -> /var/www/html/'
install -m 0644 /home/salma/projet/index.php /var/www/html/index.php
rm -f /var/www/html/index.nginx-debian.html

echo '$ init-db.sh (création de la base SQLite)'
bash /home/salma/projet/init-db.sh

echo '$ configuration Nginx (bloc PHP + index.php)'
cat > /etc/nginx/sites-available/default <<NGINX
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    root /var/www/html;
    index index.php index.html;
    server_name _;

    location / {
        try_files \$uri \$uri/ =404;
    }

    location ~ \.php\$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:${SOCK};
    }
}
NGINX

echo '$ nginx -t'; nginx -t
echo '$ systemctl enable --now php${PHPV}-fpm nginx'
systemctl enable --now "php${PHPV}-fpm"
systemctl enable --now nginx
systemctl restart nginx "php${PHPV}-fpm"

echo '$ systemctl is-active nginx / php-fpm'
systemctl is-active nginx
systemctl is-active "php${PHPV}-fpm"

echo '$ curl http://localhost/'
curl -s -o /dev/null -w 'HTTP %{http_code}\n' http://localhost/
curl -fsS http://localhost/ | grep -o '<title>.*</title>'
curl -fsS http://localhost/ | grep -o 'Agafa n Lezzayer[^<]*'

echo '$ ss -ltnp'; ss -ltnp | grep ':80 '
echo '$ sqlite3 kabylie.db "SELECT * FROM akal;"'
sqlite3 /var/www/html/kabylie.db "SELECT * FROM akal;"
echo '$ ip -br address'; ip -br address

chown -R salma:salma $L
echo PROJET-OK
