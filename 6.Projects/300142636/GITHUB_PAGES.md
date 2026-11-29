# Publication d'une démo de CyberLab sur GitHub Pages

**Compte GitHub :** `Murtada-Nmd`  
**Dépôt personnel recommandé :** `cyberlab-demo`  
**URL souhaitée après mise en ligne :** `https://murtada-nmd.github.io/cyberlab-demo/`

> Cette adresse n'est **pas** encore en ligne : il faut créer le dépôt et activer GitHub Pages.

## Étapes

1. Ouvrir https://github.com/new et créer un **dépôt public** nommé `cyberlab-demo` sur le compte `Murtada-Nmd`. Cocher « Add a README file » pour initialiser `main`.
2. Transférer le dossier **`docs/`** fourni dans le ZIP à la **racine du dépôt** (`docs/index.html`, `docs/style.css`, `docs/app.js`, `.nojekyll`). En cas de transfert via navigateur, vérifier que les chemins sont corrects.
3. Ouvrir **Settings → Pages** dans ce nouveau dépôt (droits Admin requis).
4. Dans **Build and deployment**, choisir **Deploy from a branch**, branche **main**, répertoire **/docs** puis **Save**.
5. Lorsque la publication est terminée et que Pages affiche l'adresse, ouvrir `https://murtada-nmd.github.io/cyberlab-demo/`.
6. Dans le README du dépôt du cours, ajouter ce lien (déjà préparé dans le README fourni) :

```markdown
[🌐 Voir la démo CyberLab](https://murtada-nmd.github.io/cyberlab-demo/)
```

**Ne pas exposer la vraie VM** : l'application Flask sur `127.0.0.1:8000` et Nginx sur `127.0.0.1:8080` ne sont accessibles que sur le poste/la VM ou via tunnel SSH, et une simple redirection GitHub ne change pas cela. Publier la vraie application nécessiterait un hébergement avec backend, des contrôles d'accès robustes, HTTPS et la suppression des données sensibles de supervision.
