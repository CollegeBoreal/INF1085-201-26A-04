#!/usr/bin/env python3
"""Tests non destructifs du laboratoire CyberLab v2.1 (Python standard).

Exécuter SUR la VM Linux Mint : ./tests/test_cyberlab.py
Le script ne modifie ni UFW, ni Fail2ban, ni les services.
"""

import argparse
import base64
from datetime import datetime, timezone
import getpass
import http.client
import json
from pathlib import Path
import re
import subprocess
import sys

HOST = "127.0.0.1"
PORT = 8080
STATS_PATH = Path("/var/lib/cyberlab/fail2ban.json")
SERVICES = ("ssh", "nginx", "fail2ban", "cyberlab")
RESULTS = {"OK": 0, "ECHEC": 0, "IGNORE": 0}


def check(label, success, note=""):
    status = "OK" if success else "ECHEC"
    RESULTS[status] += 1
    print(f"[{status}] {label}" + (f" — {note}" if note else ""))


def skip(label, note):
    RESULTS["IGNORE"] += 1
    print(f"[IGNORE] {label} — {note}")


def cmd(*args):
    try:
        return subprocess.run(args, text=True, capture_output=True, timeout=8, check=False)
    except (OSError, subprocess.TimeoutExpired):
        return None


def http_get(path, credentials=None):
    connection = http.client.HTTPConnection(HOST, PORT, timeout=5)
    headers = {"Accept": "application/json, text/html"}
    if credentials is not None:
        user, password = credentials
        token = base64.b64encode(f"{user}:{password}".encode()).decode("ascii")
        headers["Authorization"] = f"Basic {token}"
    try:
        connection.request("GET", path, headers=headers)
        response = connection.getresponse()
        return response.status, dict((k.lower(), v) for k, v in response.getheaders()), response.read()
    finally:
        connection.close()


def test_services():
    print("\n== Services systemd ==")
    for name in SERVICES:
        r = cmd("systemctl", "is-active", name)
        if r is None:
            check(name, False, "commande systemctl inaccessible")
        else:
            state = r.stdout.strip()
            check(name, state == "active", state or r.stderr.strip()[:90])
    r = cmd("systemctl", "is-active", "cyberlab-fail2ban-collector.timer")
    check("Timer de collecte Fail2ban", bool(r and r.stdout.strip() == "active"),
          r.stdout.strip() if r else "systemctl inaccessible")


def test_ports():
    print("\n== Écoute réseau ==")
    r = cmd("ss", "-H", "-ltn")
    if r is None or r.returncode != 0:
        skip("Ports", "commande ss indisponible")
        return
    local_addresses = [line.split()[3] for line in r.stdout.splitlines() if len(line.split()) >= 4]
    for port in (8000, 8080):
        expected = f"127.0.0.1:{port}"
        check(f"Port {port} limité à loopback", expected in local_addresses and not any(
              addr.endswith(f":{port}") and addr != expected for addr in local_addresses),
              expected)
    if any(addr in ("0.0.0.0:80", "[::]:80", "*:80") for addr in local_addresses):
        print("[INFO] Nginx écoute aussi sur le port 80 : examiner le site par défaut et UFW.")


def test_collector():
    print("\n== Collecteur Fail2ban ==")
    try:
        payload = json.loads(STATS_PATH.read_text(encoding="utf-8"))
        check("Fichier JSON du collecteur", True, str(STATS_PATH))
        check("Jail sshd", payload.get("jail") == "sshd")
        counters = ("currently_failed", "total_failed", "currently_banned",
                    "total_banned", "maxretry", "findtime", "bantime")
        check("Compteurs Fail2ban", all(type(payload.get(k)) is int and payload[k] >= 0
                                        for k in counters))
        timestamp = datetime.fromisoformat(payload["collected_at"])
        if timestamp.tzinfo is None:
            raise ValueError("horodatage sans fuseau")
        age = max(0, (datetime.now(timezone.utc) - timestamp).total_seconds())
        check("Collecte récente (<= 180 s)", age <= 180, f"{int(age)} secondes")
        return payload
    except (OSError, ValueError, TypeError, KeyError, json.JSONDecodeError) as e:
        check("Fichier JSON du collecteur", False, str(e))
        return None


def test_ufw():
    print("\n== Pare-feu ==")
    # sudo -n évite toute demande de mot de passe ou blocage inattendu.
    r = cmd("sudo", "-n", "ufw", "status", "verbose")
    if r is None or r.returncode != 0:
        skip("UFW", "droits insuffisants pour sudo -n ; exécuter sudo ufw status verbose")
        return
    check("UFW activé", "Status: active" in r.stdout)
    check("Refus des entrées par défaut", bool(re.search(r"Default:\s*deny \(incoming\)", r.stdout)))
    check("SSH autorisé (22/tcp)", bool(re.search(r"^22/tcp\s+ALLOW IN\s+", r.stdout, re.M)))


def test_http(collector, user):
    print("\n== Application Web et API ==")
    try:
        status, headers, _ = http_get("/")
    except (OSError, http.client.HTTPException) as e:
        check("Nginx sur 127.0.0.1:8080", False, str(e))
        return
    check("Accès anonyme refusé", status == 401, f"HTTP {status}")
    check("Authentification Basic annoncée", "basic" in headers.get("www-authenticate", "").lower())
    try:
        password = getpass.getpass(f"Mot de passe Web pour {user} (non affiché) : ")
    except (EOFError, KeyboardInterrupt):
        skip("Tests HTTP authentifiés", "saisie du mot de passe annulée")
        return
    credentials = (user, password)
    try:
        status, headers, _ = http_get("/", credentials)
        check("Accès authentifié au dashboard", status == 200, f"HTTP {status}")
        if status != 200:
            return
        expected_headers = {
            "x-content-type-options": "nosniff",
            "x-frame-options": "DENY",
            "cache-control": "no-store",
        }
        for key, value in expected_headers.items():
            check(f"En-tête {key}", headers.get(key, "").lower() == value.lower())
        check("Content-Security-Policy", "default-src" in headers.get("content-security-policy", ""))

        status, _, body = http_get("/healthz", credentials)
        check("API santé /healthz", status == 200 and json.loads(body).get("status") == "ok")
        status, _, body = http_get("/api/status", credentials)
        check("API /api/status", status == 200, f"HTTP {status}")
        if status != 200:
            return
        data = json.loads(body)
        check("Données CPU / RAM / disque", all(isinstance(data.get(k), dict) and
              isinstance(data[k].get("percent"), (int, float)) for k in ("cpu", "ram", "disk")))
        check("Quatre services visibles dans l'API", all(data.get("services", {}).get(k) == "active"
              for k in SERVICES))
        stats = data.get("fail2ban_stats", {})
        check("Fail2ban exposé par l'API", stats.get("available") is True and
              stats.get("stale") is False)
        if collector and stats.get("collected_at") == collector.get("collected_at"):
            keys = ("currently_failed", "total_failed", "currently_banned", "total_banned")
            check("Compteurs API = fichier JSON", all(stats.get(k) == collector.get(k) for k in keys))
        else:
            skip("Synchronisation JSON / API", "collecte renouvelée entre deux vérifications")
    except (OSError, http.client.HTTPException, ValueError, TypeError) as e:
        check("Requêtes authentifiées", False, str(e))


def main():
    parser = argparse.ArgumentParser(description="Tests de validation non destructifs CyberLab v2.1")
    parser.add_argument("--user", default="cyberadmin", help="Utilisateur HTTP Basic (défaut : cyberadmin)")
    args = parser.parse_args()
    print("CyberLab INF1085 — Tests automatisés (VM locale 127.0.0.1)")
    print("Aucune configuration modifiée. Aucun mot de passe enregistré.")
    test_services()
    test_ports()
    collector = test_collector()
    test_ufw()
    test_http(collector, args.user)
    print("\nRésultat : {OK} OK | {ECHEC} échec(s) | {IGNORE} ignoré(s)".format(**RESULTS))
    return 1 if RESULTS["ECHEC"] else 0


if __name__ == "__main__":
    sys.exit(main())
