BEGIN;
CREATE TABLE IF NOT EXISTS projets (
    id INTEGER PRIMARY KEY,
    activite TEXT NOT NULL,
    objectif TEXT NOT NULL
);
INSERT OR IGNORE INTO projets VALUES
    (1, 'Diagnostic', 'Isoler une cause possible d’échec au démarrage.'),
    (2, 'Virtualisation', 'Installer et vérifier une VM Linux.'),
    (3, 'Administration', 'Gérer les comptes et contrôler leurs accès.'),
    (4, 'Stockage', 'Vérifier les disques et les volumes de la VM.');
COMMIT;
