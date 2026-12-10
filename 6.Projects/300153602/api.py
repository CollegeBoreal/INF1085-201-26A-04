"""API HTTP locale pour le suivi des travaux."""

import argparse
import json
import re
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from stockage import StockageTravaux


class ApiTravaux(BaseHTTPRequestHandler):
    def repondre(self, statut, contenu):
        corps = json.dumps(contenu, ensure_ascii=False).encode("utf-8")
        self.send_response(statut)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(corps)))
        self.end_headers()
        self.wfile.write(corps)

    def lire_json(self):
        taille = int(self.headers.get("Content-Length", "0"))
        if not 0 < taille <= 4096:
            raise ValueError("Le corps JSON doit contenir entre 1 et 4096 octets.")
        donnees = json.loads(self.rfile.read(taille))
        if not isinstance(donnees, dict):
            raise ValueError("Le corps doit être un objet JSON.")
        return donnees

    def do_GET(self):
        if self.path == "/":
            corps = Path(__file__).with_name("index.html").read_bytes()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(corps)))
            self.end_headers()
            self.wfile.write(corps)
        elif self.path == "/api/travaux":
            self.repondre(200, self.server.stockage.lister())
        else:
            self.repondre(404, {"erreur": "Ce chemin n’existe pas."})

    def do_POST(self):
        if self.path != "/api/travaux":
            self.repondre(404, {"erreur": "Ce chemin n’existe pas."})
            return
        try:
            donnees = self.lire_json()
            titre = donnees.get("titre")
            date_limite = donnees.get("date_limite")
            if not isinstance(titre, str) or (
                date_limite is not None and not isinstance(date_limite, str)
            ):
                raise ValueError("Indique un titre et, au besoin, une date AAAA-MM-JJ.")
            identifiant = self.server.stockage.ajouter(titre, date_limite)
        except ValueError as erreur:
            self.repondre(400, {"erreur": str(erreur)})
            return
        self.repondre(201, {"id": identifiant, "statut": "À faire"})

    def do_PATCH(self):
        route = re.fullmatch(r"/api/travaux/([1-9][0-9]{0,17})", self.path)
        if route is None:
            self.repondre(404, {"erreur": "Ce chemin n’existe pas."})
            return
        try:
            statut = self.lire_json().get("statut")
            identifiant = int(route.group(1))
            modifie = self.server.stockage.changer_statut(identifiant, statut)
        except ValueError as erreur:
            self.repondre(400, {"erreur": str(erreur)})
            return
        if modifie:
            self.repondre(200, {"id": identifiant, "statut": statut})
        else:
            self.repondre(404, {"erreur": "Travail introuvable."})


def creer_serveur(chemin, port=8080):
    stockage = StockageTravaux(chemin)
    serveur = ThreadingHTTPServer(("127.0.0.1", port), ApiTravaux)
    serveur.stockage = stockage
    return serveur


if __name__ == "__main__":
    options = argparse.ArgumentParser(description=__doc__)
    options.add_argument("--port", type=int, default=8080)
    options.add_argument("--base", type=Path, default=Path("travaux.sqlite3"))
    args = options.parse_args()
    with creer_serveur(args.base, args.port) as serveur:
        print(f"API disponible sur http://127.0.0.1:{args.port}/api/travaux", flush=True)
        serveur.serve_forever()
