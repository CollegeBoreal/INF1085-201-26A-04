# 6.Projects — Service web de documentation avec Nginx

**Chouaib Ait Chouaib — 300155045**  
INF1085 — Administration Linux, section 04, groupe 3

## Objectif

Déployer un mini-site interne qui présente les six activités du cours INF1085.

| Élément | Valeur |
|---|---|
| VM | `ubuntu300155045` (ID `300155045`) |
| Système | Ubuntu 24.04.5 LTS |
| Serveur web | Nginx |
| Adresse sur le réseau du laboratoire | [http://10.7.236.223/](http://10.7.236.223/) |
| Page source | [index.html](index.html) |

## Installation et déploiement

Depuis le terminal de la VM, dans le dossier qui contient `index.html`, j’ai installé Nginx et copié la page dans son répertoire web.

```bash
sudo apt update
sudo apt install -y nginx
sudo install -m 0644 index.html /var/www/html/index.html
sudo nginx -t
sudo systemctl enable --now nginx
```

## Vérifications

| Test | Résultat observé |
|---|---|
| `sudo nginx -t` | `syntax is ok` et `test is successful` |
| `systemctl is-active nginx` | `active` |
| Requête HTTP locale avec `curl` | La réponse contient `<h1>Laboratoire INF1085</h1>` |
| Ouverture dans Chrome depuis mon PC | Le titre et les six activités s’affichent à l’adresse de la VM |

```bash
systemctl is-active nginx
curl -fsS http://localhost/ | grep -F '<h1>Laboratoire INF1085</h1>'
```

<img width="957" height="1135" alt="tests-nginx" src="https://github.com/user-attachments/assets/37573a1f-3f45-49e9-99d1-97c3113ee058" />


<img width="957" height="1088" alt="site-navigateur" src="https://github.com/user-attachments/assets/60247301-b347-4b7e-97ae-1b594e46216c" />



