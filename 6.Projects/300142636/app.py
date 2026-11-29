"""CyberLab INF1085 - tableau de bord de supervision Linux (lecture seule).

Application Flask conçue pour être exécutée par Gunicorn sur 127.0.0.1:8000,
avec Nginx en proxy inverse sur 127.0.0.1:8080.
Ne jamais exécuter cette application en tant que root.
"""

from datetime import datetime, timezone
from pathlib import Path
import json
import platform
import socket
import subprocess

from flask import Flask, jsonify, render_template
import psutil

app = Flask(__name__)

SERVICES = ("ssh", "nginx", "fail2ban", "cyberlab")
SYSTEMCTL = "/usr/bin/systemctl"
UFW_CONF = Path("/etc/ufw/ufw.conf")
FAIL2BAN_STATS_FILE = Path("/var/lib/cyberlab/fail2ban.json")


def service_status(name: str) -> str:
    """Interroge exclusivement les services figurant dans la liste blanche."""
    if name not in SERVICES:
        return "unknown"
    try:
        result = subprocess.run(
            [SYSTEMCTL, "is-active", name],
            capture_output=True,
            text=True,
            timeout=3,
            check=False,
        )
        status = result.stdout.strip().lower()
        if status in {"active", "inactive", "failed", "activating", "deactivating"}:
            return status
        return "unknown"
    except (OSError, subprocess.TimeoutExpired):
        return "unknown"


def ufw_configuration() -> str:
    """Lit l'indicateur UFW activé du fichier de configuration, pas les règles actives.

    Ce signal ne prouve pas à lui seul que le filtrage est appliqué.
    Pour vérifier le pare-feu en détail, lancer `sudo ufw status verbose`.
    """
    try:
        for line in UFW_CONF.read_text(encoding="utf-8").splitlines():
            line = line.strip()
            if line.startswith("ENABLED="):
                return "enabled" if line.partition("=")[2].strip().lower() == "yes" else "disabled"
    except (OSError, UnicodeError):
        return "unknown"
    return "unknown"


def get_private_ipv4() -> str:
    """Renvoie une adresse IPv4 non-loopback, sans requête réseau."""
    try:
        addresses = psutil.net_if_addrs()
        interfaces = sorted(addresses, key=lambda x: (x != "ens18", x))
        for interface in interfaces:
            if interface == "lo":
                continue
            for addr in addresses[interface]:
                if addr.family == socket.AF_INET and not addr.address.startswith("127."):
                    return addr.address
    except (OSError, ValueError):
        pass
    return "Non disponible"


def os_name() -> str:
    try:
        for line in Path("/etc/os-release").read_text(encoding="utf-8").splitlines():
            if line.startswith("PRETTY_NAME="):
                return line.partition("=")[2].strip().strip('"')
    except (OSError, UnicodeError):
        pass
    return "Linux"


def gib(value: int) -> float:
    return round(value / (1024 ** 3), 1)




def fail2ban_statistics() -> dict:
    """Lit un instantane de collecte, sans droits root et sans appeler fail2ban-client.

    Les compteurs sont ceux de la periode suivie par Fail2ban, non un historique
    permanent. Le collecteur privilégié et son timer sont configurés separement.
    """
    try:
        payload = json.loads(FAIL2BAN_STATS_FILE.read_text(encoding="utf-8"))
        if payload.get("jail") != "sshd":
            raise ValueError("unexpected jail")
        counters = ("currently_failed", "total_failed", "currently_banned", "total_banned",
                    "maxretry", "findtime", "bantime")
        data = {}
        for key in counters:
            value = payload[key]
            if type(value) is not int or value < 0:
                raise ValueError("invalid counter")
            data[key] = value
        collected_at = datetime.fromisoformat(payload["collected_at"])
        if collected_at.tzinfo is None:
            raise ValueError("timestamp requires timezone")
        age = max(0, int((datetime.now(timezone.utc) - collected_at).total_seconds()))
        return {"available": True, "jail": "sshd", "collected_at": collected_at.isoformat(),
                "age_seconds": age, "stale": age > 180, **data}
    except (OSError, UnicodeError, ValueError, KeyError, TypeError, json.JSONDecodeError):
        return {"available": False, "stale": True}

@app.after_request
def secure_response(response):
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["Referrer-Policy"] = "no-referrer"
    response.headers["Cache-Control"] = "no-store"
    response.headers["Content-Security-Policy"] = (
        "default-src 'self'; script-src 'self'; style-src 'self'; "
        "img-src 'self' data:; connect-src 'self'; object-src 'none'; "
        "base-uri 'self'; frame-ancestors 'none'; form-action 'none'"
    )
    return response


@app.get("/")
def dashboard():
    return render_template("index.html")


@app.get("/healthz")
def healthcheck():
    return jsonify({"status": "ok"})


@app.get("/api/status")
def api_status():
    memory = psutil.virtual_memory()
    disk = psutil.disk_usage("/")
    net = psutil.net_io_counters()
    uptime = max(0, int(datetime.now(timezone.utc).timestamp() - psutil.boot_time()))
    services = {name: service_status(name) for name in SERVICES}

    return jsonify({
        "hostname": socket.gethostname(),
        "os": os_name(),
        "kernel": platform.release(),
        "ip": get_private_ipv4(),
        "uptime_seconds": uptime,
        "cpu": {
            "percent": round(psutil.cpu_percent(interval=0.1), 1),
            "logical_cores": psutil.cpu_count(logical=True) or 0,
        },
        "ram": {
            "percent": round(memory.percent, 1),
            "used_gib": gib(memory.used),
            "total_gib": gib(memory.total),
        },
        "disk": {
            "percent": round(disk.percent, 1),
            "used_gib": gib(disk.used),
            "total_gib": gib(disk.total),
        },
        "network": {
            "sent_gib": gib(net.bytes_sent),
            "received_gib": gib(net.bytes_recv),
        },
        "services": services,
        "ufw_configuration": ufw_configuration(),
        "fail2ban_stats": fail2ban_statistics(),
        "timestamp": datetime.now(timezone.utc).isoformat(),
    })


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=False)
