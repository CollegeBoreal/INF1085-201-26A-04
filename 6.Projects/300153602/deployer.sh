#!/bin/sh
set -eu

cd "$(dirname "$0")"
site=/etc/nginx/sites-available/default
snippet=/etc/nginx/snippets/inf1085-api.conf
include='    include /etc/nginx/snippets/inf1085-api.conf;'
web=/var/www/html/inf1085
app=/opt/inf1085-projet
backup=$(mktemp)
cp "$site" "$backup"
trap 'rm -f "$backup"' EXIT

install -d -m 0755 "$app" "$web"
install -m 0644 api.py projets.sql "$app/"
python3 "$app/api.py" --init-db
chmod 0644 "$app/projets.sqlite3"
install -m 0644 inf1085-api.service /etc/systemd/system/
systemctl daemon-reload
systemctl enable inf1085-api
systemctl restart inf1085-api
curl -fs --retry 3 --retry-connrefused http://127.0.0.1:8076/inf1085/api/projets
printf '\n'

install -m 0644 inf1085-api.conf "$snippet"
if ! grep -Fq "$include" "$site"; then
    if [ "$(grep -Ec '^[[:space:]]*root /var/www/html;' "$site")" -ne 1 ]; then
        printf '%s\n' 'Bloc Nginx introuvable de manière univoque.' >&2
        exit 1
    fi
    sed -i '/^[[:space:]]*root \/var\/www\/html;/a\    include /etc/nginx/snippets/inf1085-api.conf;' "$site"
fi
if ! nginx -t || ! systemctl reload nginx; then
    cat "$backup" > "$site"
    nginx -t && systemctl reload nginx
    exit 1
fi
curl -fsS --retry 4 --retry-all-errors http://127.0.0.1/inf1085/api/projets >/dev/null
install -m 0644 index.html "$web/index.html"
systemctl is-active inf1085-api nginx
curl -fsS http://127.0.0.1/inf1085/api/projets
printf '\n'
