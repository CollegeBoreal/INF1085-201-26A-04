"""Enregistrer et suivre les travaux du cours dans SQLite."""

import sqlite3
from contextlib import closing
from datetime import date
from pathlib import Path


class StockageTravaux:
    def __init__(self, chemin: Path):
        self.chemin = chemin
        with closing(sqlite3.connect(self.chemin)) as connexion, connexion:
            connexion.execute("""
                CREATE TABLE IF NOT EXISTS travaux (
                    id INTEGER PRIMARY KEY,
                    titre TEXT NOT NULL CHECK (length(trim(titre)) > 0),
                    date_limite TEXT,
                    statut TEXT NOT NULL DEFAULT 'À faire'
                        CHECK (statut IN ('À faire', 'En cours', 'Terminé'))
                )
            """)

    def ajouter(self, titre: str, date_limite: str | None = None) -> int:
        titre = titre.strip()
        if not titre:
            raise ValueError("Le titre est obligatoire.")
        if date_limite:
            date_limite = date.fromisoformat(date_limite).isoformat()
        else:
            date_limite = None
        with closing(sqlite3.connect(self.chemin)) as connexion, connexion:
            resultat = connexion.execute(
                "INSERT INTO travaux (titre, date_limite) VALUES (?, ?)",
                (titre, date_limite),
            )
            return resultat.lastrowid

    def lister(self) -> list[dict]:
        with closing(sqlite3.connect(self.chemin)) as connexion:
            connexion.row_factory = sqlite3.Row
            return [dict(ligne) for ligne in connexion.execute(
                "SELECT id, titre, date_limite, statut FROM travaux ORDER BY id"
            )]

    def changer_statut(self, identifiant: int, statut: str) -> bool:
        if statut not in ("À faire", "En cours", "Terminé"):
            raise ValueError("Le statut doit être À faire, En cours ou Terminé.")
        with closing(sqlite3.connect(self.chemin)) as connexion, connexion:
            resultat = connexion.execute(
                "UPDATE travaux SET statut = ? WHERE id = ?", (statut, identifiant)
            )
            return resultat.rowcount == 1
