#!/bin/bash
# Projet INF1085 - 300151483 : page d'état de la VM, régénérée chaque minute par etat-vm.timer
OUT=/var/www/html/index.html
HOTE=$(hostname)
IP=$(ip -4 -o addr show scope global | awk '{print $4}' | head -1)
OS=$(. /etc/os-release; echo "$PRETTY_NAME")
NOYAU=$(uname -r)
UPTIME=$(uptime -p)
CHARGE=$(cut -d' ' -f1-3 /proc/loadavg)
MEM=$(free -h | awk '/^Mem/{print $3" / "$2}')
DISQUE=$(df -h / | awk 'NR==2{print $3" / "$2" ("$5")"}')
NGINX=$(systemctl is-active nginx)
SSH=$(systemctl is-active ssh)
NODE=$(systemctl is-active prometheus-node-exporter)
DATE=$(date '+%Y-%m-%d %H:%M:%S %Z')
etat() { if [ "$1" = active ]; then echo "<span class=\"ok\">Actif</span>"; else echo "<span class=\"ko\">Inactif ($1)</span>"; fi; }
cat > "$OUT.tmp" <<HTML
<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>État de la VM $HOTE</title>
<style>
body{font-family:system-ui,Arial,sans-serif;background:#f4f6f9;color:#1d2530;margin:0;padding:32px;line-height:1.5}
h1{color:#0b4f9c;margin-top:0;font-size:1.6rem}
table{border-collapse:collapse;background:#fff;min-width:320px;max-width:100%}
caption{text-align:left;font-weight:bold;margin-bottom:8px}
td,th{border:1px solid #9aa5b5;padding:8px 12px;text-align:left;vertical-align:top}
th{width:220px;background:#e8f0fb}
.ok{color:#14532d;font-weight:bold}
.ko{color:#8b1a10;font-weight:bold}
.petit{color:#3d4756;font-size:14px;margin-top:14px}
:focus-visible{outline:3px solid #0b4f9c;outline-offset:2px}
</style>
</head>
<body>
<main>
<h1>État de la VM $HOTE</h1>
<table>
<caption>Informations système et état des services</caption>
<tr><th scope="row">Nom d'hôte</th><td>$HOTE</td></tr>
<tr><th scope="row">Adresse IP</th><td>$IP</td></tr>
<tr><th scope="row">Système</th><td>$OS</td></tr>
<tr><th scope="row">Noyau</th><td>$NOYAU</td></tr>
<tr><th scope="row">Temps de fonctionnement</th><td>$UPTIME</td></tr>
<tr><th scope="row">Charge (1, 5, 15 min)</th><td>$CHARGE</td></tr>
<tr><th scope="row">Mémoire (utilisée / totale)</th><td>$MEM</td></tr>
<tr><th scope="row">Disque racine (utilisé / total)</th><td>$DISQUE</td></tr>
<tr><th scope="row">Service nginx</th><td>$(etat "$NGINX")</td></tr>
<tr><th scope="row">Service ssh</th><td>$(etat "$SSH")</td></tr>
<tr><th scope="row">Métriques Node Exporter (port 9100)</th><td>$(etat "$NODE")</td></tr>
</table>
<p class="petit">Page générée le $DATE par le timer systemd etat-vm.timer, mise à jour chaque minute. Rechargez la page pour voir la version la plus récente.</p>
</main>
</body>
</html>
HTML
mv "$OUT.tmp" "$OUT"
