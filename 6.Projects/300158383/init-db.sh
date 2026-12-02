#!/bin/bash
# Crée la base SQLite /var/www/html/kabylie.db avec la table "akal"
set -e
DB=/var/www/html/kabylie.db
sqlite3 "$DB" <<'SQL'
CREATE TABLE IF NOT EXISTS akal (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    tazult TEXT NOT NULL,
    isalli TEXT NOT NULL
);
DELETE FROM akal;
INSERT INTO akal (tazult, isalli) VALUES
    ('Amkan', 'Agafa n Lezzayer, rrif n yill Agrakal'),
    ('Idurar', 'Jerjer, Lalla Xedduja'),
    ('Timdinin', 'Tizi Wezzu, Bgayet, Tubiret');
SQL
chown www-data:www-data "$DB"
chmod 664 "$DB"
echo "Base créée :"
sqlite3 "$DB" "SELECT * FROM akal;"
