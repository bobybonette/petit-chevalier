# Petit Chevalier

Jeu d'action-aventure 2D (beat'em up défilant, façon Castle Crashers) fait avec Godot 4.7 (GDScript, rendu GL Compatibility).

- 10 niveaux, 4 classes, forge d'armes et d'armures, 18 types d'ennemis (bestiaire médiéval macabre), parade à l'épée.
- `scripts/` : code du jeu (`bestiary.gd` = créatures, butin et apparitions par décor).
- `web/` : export HTML5 prêt à servir (site statique Render, `publishPath: web`).

## Régénérer la version web
1. Installer Godot 4.7.2 et ses modèles d'export (Éditeur > Gérer les modèles d'exportation).
2. `godot --headless --path . --export-release "Web" web/index.html`

Contrôles : flèches (bouger) · Espace (sauter) · X (attaquer) · C (parer) · E (ramasser) · Q (potion) · Échap (carte).
