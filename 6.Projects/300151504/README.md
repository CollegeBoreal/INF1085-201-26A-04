# Gestion d'un parc informatique avec GLPI

**Étudiant :** Nassim Idir  
**Numéro étudiant :** 300151504  
**Cours :** INF1085 — Linux  
**Établissement :** Collège Boréal  
**Date :** 7–8 décembre 2026

---

## 1. Présentation du projet

Mon projet consiste à mettre en place une plateforme de gestion de parc informatique sur une machine virtuelle Debian hébergée dans Proxmox.

GLPI (Gestionnaire Libre de Parc Informatique) permet de centraliser la gestion des équipements informatiques, des utilisateurs et des demandes d'assistance.

J'ai choisi ce projet pour mettre en pratique mes connaissances en administration Linux, en configuration réseau, en installation de services web et en gestion de bases de données.

## 2. Architecture et environnement

| Élément | Configuration |
|---|---|
| Hyperviseur | Proxmox VE |
| Serveur | server238 |
| Machine virtuelle | 100 (Nassimidir) |
| Système d'exploitation | Debian 13.7 (trixie) |
| Interface réseau | ens18 |
| Adresse IPv4 | 10.7.236.210/23 |
| Masque de sous-réseau | 255.255.254.0 |
| Passerelle | 10.7.237.1 |
| DNS | 8.8.8.8 |
| Serveur web | Apache2 |
| Base de données | MariaDB 11.8.9 |
| Langage | PHP 8.4.28 |
| Application | GLPI |

### Architecture du projet

```mermaid
flowchart TD
    A[Navigateur Windows] -->|HTTP| C
    subgraph B[VM Debian - 10.7.236.210]
        C[Apache2] --> D[
