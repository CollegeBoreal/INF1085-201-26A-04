"""Gestionnaire de comptes et permissions Linux (projet INF1085, 300151483).

L'application tourne sous l'utilisateur non privilégié 'gcomptes'. Les seules
actions système passent par /usr/local/sbin/gc-action, autorisé par sudoers.
L'accès web est protégé par HTTP Basic dans Nginx.
"""
import os
import subprocess
import grp
import pwd
from flask import Flask, request, redirect, render_template, flash

LOG = "/var/log/gestion-comptes.log"
PARTAGES = "/srv/partages"
ACTIONS = {"creer-utilisateur", "supprimer-utilisateur", "creer-groupe",
           "supprimer-groupe", "ajouter-membre", "retirer-membre", "creer-partage", "service"}

app = Flask(__name__)
app.secret_key = os.environ.get("GC_SECRET", "a-changer")


def lancer(*args):
    r = subprocess.run(["sudo", "-n", "/usr/local/sbin/gc-action", *args],
                       capture_output=True, text=True, timeout=20)
    return r.returncode == 0, (r.stdout + r.stderr).strip()


SERVICES = ["nginx", "ssh", "prometheus-node-exporter", "etat-vm.timer"]


def services():
    out = []
    for s in SERVICES:
        r = subprocess.run(["systemctl", "is-active", s], capture_output=True, text=True)
        out.append((s, r.stdout.strip() or "inconnu"))
    return out


def utilisateurs():
    return sorted((p for p in pwd.getpwall() if 1000 <= p.pw_uid < 60000
                   and p.pw_shell not in ("/usr/sbin/nologin", "/bin/false")),
                  key=lambda p: p.pw_name)


def groupes():
    return sorted((g for g in grp.getgrall() if 1000 <= g.gr_gid < 60000),
                  key=lambda g: g.gr_name)


def journal(n=15):
    try:
        with open(LOG, encoding="utf-8") as f:
            return f.readlines()[-n:]
    except OSError:
        return []


def partages():
    try:
        return sorted(os.listdir(PARTAGES))
    except OSError:
        return []


@app.get("/")
def index():
    return render_template("index.html", users=utilisateurs(), groups=groupes(),
                           shares=partages(), log=journal(), services=services())


@app.post("/action")
def action():
    a = request.form.get("action", "")
    if a not in ACTIONS:
        flash("Action refusée.", "erreur")
        return redirect("./")
    args = [a] + [request.form.get(k, "").strip() for k in ("nom", "groupe") if request.form.get(k)]
    if a == "service":
        args = [a, request.form.get("nom", ""), request.form.get("verbe", "")]
    if a in ("ajouter-membre", "retirer-membre"):
        args = [a, request.form.get("nom", "").strip(), request.form.get("groupe", "").strip()]
    ok, msg = lancer(*args)
    flash(msg, "ok" if ok else "erreur")
    return redirect("./")


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5001)
