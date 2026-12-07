-- Documentation uniquement : ne pas relancer sur la base existante.
-- Remplacer le mot de passe d'exemple avant toute nouvelle installation.
CREATE DATABASE moodle CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'moodleuser'@'localhost' IDENTIFIED BY 'REMPLACER_PAR_UN_MOT_DE_PASSE_FORT';
GRANT ALL PRIVILEGES ON moodle.* TO 'moodleuser'@'localhost';
SHOW DATABASES LIKE 'moodle';
SHOW GRANTS FOR 'moodleuser'@'localhost';
