"""API HTTP locale du portfolio INF1085."""
import json
import sqlite3
from contextlib import closing
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

DATABASE = Path(__file__).resolve().with_name("projets.sqlite3")
SEED = Path(__file__).resolve().with_name("projets.sql")


class ProjectsHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != "/inf1085/api/projets":
            self.send_error(404)
            return
        try:
            with closing(sqlite3.connect(DATABASE.as_uri() + "?mode=ro", uri=True)) as db:
                db.row_factory = sqlite3.Row
                rows = db.execute("SELECT id, activite, objectif FROM projets ORDER BY id")
                payload = json.dumps([dict(row) for row in rows], ensure_ascii=False)
        except sqlite3.Error as error:
            self.log_error("SQLite: %s", error)
            self.send_error(503, "Base de donnees indisponible")
            return
        body = payload.encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


def main():
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--init-db", action="store_true")
    parser.add_argument("--port", type=int, default=8076)
    args = parser.parse_args()
    if args.init_db:
        with closing(sqlite3.connect(DATABASE)) as db:
            db.executescript(SEED.read_text(encoding="utf-8"))
        return
    with ThreadingHTTPServer(("127.0.0.1", args.port), ProjectsHandler) as server:
        server.serve_forever()


if __name__ == "__main__":
    main()
