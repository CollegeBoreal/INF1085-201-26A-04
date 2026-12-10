#!/bin/sh
set -eu

cd "$(dirname "$0")"
site=/etc/nginx/sites-available/default
include='    include /etc/nginx/snippets/suivi-tp.conf;'

if ! grep -Fq "$include" "$site"; then
    if [ "$(grep -Ec '^[[:space:]]*root /var/www/html;' "$site")" -ne 1 ]; then
        printf '%s\n' 'Bloc Nginx introuvable de manière univoque.' >&2
        exit 1
    fi
fi

install -d -m 0755 /opt/suivi-tp
install -m 0644 api.py stockage.py index.html /opt/suivi-tp/
install -m 0644 suivi-tp.service /etc/systemd/system/
systemctl daemon-reload
systemctl restart suivi-tp
curl -fs --retry 3 --retry-connrefused http://127.0.0.1:8077/api/travaux >/dev/null

backup=$(mktemp)
cp "$site" "$backup"
trap 'rm -f "$backup"' EXIT
install -m 0644 suivi-tp.conf /etc/nginx/snippets/
if ! grep -Fq "$include" "$site"; then
    sed -i '/^[[:space:]]*root \/var\/www\/html;/a\    include /etc/nginx/snippets/suivi-tp.conf;' "$site"
fi

if ! nginx -t || ! systemctl reload nginx ||
    ! curl -fs --retry 4 --retry-all-errors http://127.0.0.1/suivi-tp/api/travaux >/dev/null; then
    cat "$backup" > "$site"
    nginx -t && systemctl reload nginx
    exit 1
fi

systemctl enable suivi-tp
printf '%s\n' 'Application disponible sur /suivi-tp/.'
