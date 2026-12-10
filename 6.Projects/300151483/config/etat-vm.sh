#!/bin/bash
# Projet INF1085 - 300151483 : page d'état de la VM, régénérée chaque minute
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
cat > "$OUT.tmp" <<HTML
<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8">
<meta http-equiv="refresh" content="60">
<title>État de $HOTE</title>
<style>
body{font-family:system-ui,Arial,sans-serif;background:#f4f6f9;color:#1d2530;margin:0;padding:32px}
h1{color:#0b4f9c;margin-top:0}
table{border-collapse:collapse;background:#fff;min-width:520px}
td,th{border:1px solid #d5dbe4;padding:8px 12px;text-align:left}
th{width:200px;background:#e8f0fb}
.ok{color:#1e8449;font-weight:bold}.ko{color:#c0392b;font-weight:bold}
.petit{color:#4a5566;font-size:13px;margin-top:14px}
</style></head><body>
<h1>État de la VM $HOTE</h1>
<table>
<tr><th>Nom d'hôte</th><td>$HOTE</td></tr>
<tr><th>Adresse IP</th><td>$IP</td></tr>
<tr><th>Système</th><td>$OS</td></tr>
<tr><th>Noyau</th><td>$NOYAU</td></tr>
<tr><th>Temps de fonctionnement</th><td>$UPTIME</td></tr>
<tr><th>Charge (1, 5, 15 min)</th><td>$CHARGE</td></tr>
<tr><th>Mémoire (utilisée / totale)</th><td>$MEM</td></tr>
<tr><th>Disque racine</th><td>$DISQUE</td></tr>
<tr><th>Service nginx</th><td class="$( [ "$NGINX" = active ] && echo ok || echo ko )">$NGINX</td></tr>
<tr><th>Service ssh</th><td class="$( [ "$SSH" = active ] && echo ok || echo ko )">$SSH</td></tr>
<tr><th>Métriques Node Exporter</th><td class="$( [ "$NODE" = active ] && echo ok || echo ko )">$NODE (port 9100)</td></tr>
</table>
<p class="petit">Page générée le $DATE par un timer systemd (etat-vm.timer), rafraîchie chaque minute.</p>
</body></html>
HTML
mv "$OUT.tmp" "$OUT"
