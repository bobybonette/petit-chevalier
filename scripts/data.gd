class_name Data
extends RefCounted
## Données du jeu : classes, niveaux, positions sur la carte, histoire.

const CLASSES := {
	"guerrier": {
		"name": "Guerrier", "main": Color("e63946"), "dark": Color("a4161a"), "light": Color("ff9aa0"),
		"range": 110.0, "desc": "Épée et bouclier. Solide et équilibré : parfait pour débuter.",
		"stats": [4, 4, 1, 3],
	},
	"mage": {
		"name": "Mage", "main": Color("3d85f5"), "dark": Color("1b4fb5"), "light": Color("a9ccff"),
		"range": 300.0, "desc": "Bâton magique. Lance des boules de feu à distance, mais reste fragile.",
		"stats": [3, 1, 5, 3],
	},
	"archer": {
		"name": "Archer", "main": Color("3cb44b"), "dark": Color("1f7a2b"), "light": Color("aaf0b0"),
		"range": 380.0, "desc": "Arc rapide. Tire de loin et esquive facilement.",
		"stats": [3, 2, 2, 5],
	},
	"paladin": {
		"name": "Paladin", "main": Color("f59e0b"), "dark": Color("b36b00"), "light": Color("ffd98a"),
		"range": 125.0, "desc": "Marteau sacré. Lent mais dévastateur, très résistant.",
		"stats": [5, 5, 2, 1],
	},
}

const CLASS_ORDER := ["guerrier", "mage", "archer", "paladin"]
const STAT_LABELS := ["Force", "Défense", "Magie", "Vitesse"]

# sky = [haut, bas], hill = [loin, près], ground = [herbe, terre], mood = teinte d'ambiance
# boss : "" (aucun), "captain" ou "alpha" ; len = longueur du niveau en pixels
const LEVELS := [
	{"name": "La Forêt des Gobelins", "sky": [Color("72d0ff"), Color("dff6ff")], "hill": [Color("9bdc7a"), Color("6cc24a")], "ground": [Color("58b947"), Color("8a5a34")], "mood": Color("f2f3ff"), "night": false, "boss": "", "len": 4200.0},
	{"name": "Le Marais Brumeux", "sky": [Color("9fc59a"), Color("e4efd3")], "hill": [Color("8fb26a"), Color("6f9250")], "ground": [Color("6b8f3c"), Color("5a4630")], "mood": Color("dff0d8"), "night": false, "boss": "", "len": 4500.0},
	{"name": "Les Collines Venteuses", "sky": [Color("5bb8ff"), Color("fff3c4")], "hill": [Color("b4e87a"), Color("8bd05e")], "ground": [Color("74c842"), Color("9a6a3a")], "mood": Color("fff6e0"), "night": false, "boss": "", "len": 4800.0},
	{"name": "La Mine Oubliée", "sky": [Color("4a3a5c"), Color("9a7a8a")], "hill": [Color("7e6a78"), Color("5d4b5c")], "ground": [Color("7a6a5a"), Color("4a3a30")], "mood": Color("a89cb8"), "night": true, "boss": "", "len": 5000.0},
	{"name": "Le Pont Maudit", "sky": [Color("6a4a8a"), Color("d98aa8")], "hill": [Color("8a6a9a"), Color("6a4d7a")], "ground": [Color("6a5a7a"), Color("3a2a44")], "mood": Color("b8a8d0"), "night": true, "boss": "captain", "len": 5200.0},
	{"name": "Le Désert Brûlant", "sky": [Color("ffb347"), Color("ffe9b0")], "hill": [Color("f4cf84"), Color("e6b25c")], "ground": [Color("e8b868"), Color("b8803c")], "mood": Color("fff0d0"), "night": false, "boss": "", "len": 5400.0},
	{"name": "La Montagne de Glace", "sky": [Color("a8d8ff"), Color("f0fbff")], "hill": [Color("d9eeff"), Color("b3d7f2")], "ground": [Color("e8f6ff"), Color("9ab8d0")], "mood": Color("e6f2ff"), "night": false, "boss": "", "len": 5600.0},
	{"name": "Le Volcan Rougeoyant", "sky": [Color("7a2a1a"), Color("ff9a4a")], "hill": [Color("5a2a22"), Color("3e1c18")], "ground": [Color("4a3030"), Color("2a1614")], "mood": Color("ffc8a8"), "night": false, "boss": "", "len": 5800.0},
	{"name": "La Route des Corbeaux", "sky": [Color("2a2448"), Color("7a5a88")], "hill": [Color("54466e"), Color("3a2e52")], "ground": [Color("52466a"), Color("2a2038")], "mood": Color("9a90c0"), "night": true, "boss": "", "len": 6000.0},
	{"name": "Le Château du Roi Sombre", "sky": [Color("2a1a3a"), Color("8a2a4a")], "hill": [Color("5a3a6a"), Color("3c2548")], "ground": [Color("4a3a5a"), Color("241a30")], "mood": Color("8a78a8"), "night": true, "boss": "alpha", "len": 6400.0},
]

const NODES: Array[Vector2] = [
	Vector2(100, 440), Vector2(215, 395), Vector2(160, 295), Vector2(270, 225), Vector2(400, 285),
	Vector2(500, 390), Vector2(630, 415), Vector2(740, 335), Vector2(680, 228), Vector2(830, 160),
]
const ARMORY_POS := Vector2(545, 175)

const STORY: Array[String] = [
	"Au royaume de Pommevert, la paix régnait depuis mille ans. Chaque matin, la princesse Élodie saluait son peuple depuis sa tour.",
	"Mais une nuit de Lune Rouge, le Roi Sombre et ses monstres ont envahi le château… et enlevé la princesse !",
	"Tous les chevaliers du royaume ont pris la fuite. Tous, sauf un : le plus petit d'entre eux. Toi.",
	"Armé de courage (et d'une très grande arme), pars sauver la princesse ! Mais d'abord, choisis ta voie.",
]

# [id de l'action, libellé]
const ACTIONS := [
	["left", "Gauche"], ["right", "Droite"], ["up", "Haut"], ["down", "Bas"], ["jump", "Sauter"],
	["attack", "Attaquer"], ["parry", "Parer"], ["potion", "Potion"], ["special", "Spécial"], ["alt", "Attaque alt."], ["pick", "Ramasser"], ["confirm", "Valider"], ["back", "Retour / Pause"],
]


# ---- ennemis : hp, vitesse, dégâts, xp de base (multipliés selon le niveau)
const ENEMIES := {
	"slime": {"name": "Slime", "hp": 6.0, "spd": 55.0, "dmg": 4.0, "xp": 4},
	"wolf": {"name": "Loup", "hp": 10.0, "spd": 150.0, "dmg": 7.0, "xp": 8},
	"knight": {"name": "Soldat noir", "hp": 24.0, "spd": 70.0, "dmg": 12.0, "xp": 16},
	"goblin": {"name": "Gobelin", "hp": 14.0, "spd": 120.0, "dmg": 6.0, "xp": 10},
	"orc": {"name": "Orc", "hp": 70.0, "spd": 62.0, "dmg": 20.0, "xp": 45},
	"captain": {"name": "Capitaine Noir", "hp": 150.0, "spd": 85.0, "dmg": 20.0, "xp": 120},
	"alpha": {"name": "Alpha, loup géant", "hp": 140.0, "spd": 130.0, "dmg": 18.0, "xp": 160},
}

# ---- armes : cls = classe qui peut l'utiliser, dmg = dégâts de base, rng = portée,
# spd = durée d'un coup (plus petit = plus rapide), tier 3 = légendaire (halo)
const WEAPONS := {
	"epee_fer": {"name": "Épée de fer", "cls": "guerrier", "dmg": 3.0, "rng": 110.0, "spd": 0.38, "col": Color("e8eef5"), "tier": 1, "start": true, "desc": "Fiable et équilibrée.", "src": "Départ"},
	"rapiere": {"name": "Rapière vive", "cls": "guerrier", "dmg": 2.0, "rng": 125.0, "spd": 0.26, "col": Color("cfe6ff"), "tier": 1, "start": true, "desc": "Légère : frappe très vite, mais moins fort.", "src": "Départ"},
	"epee_noire": {"name": "Épée noire", "cls": "guerrier", "dmg": 5.0, "rng": 115.0, "spd": 0.36, "col": Color("5a4a78"), "tier": 2, "start": false, "desc": "L'arme des soldats du Roi Sombre.", "src": "Forge"},
	"epee_flamme": {"name": "Lame de flamme", "cls": "guerrier", "dmg": 7.0, "rng": 120.0, "spd": 0.34, "col": Color("ff8a2a"), "tier": 3, "start": false, "desc": "Une lame qui brûle d'elle-même.", "src": "Capitaine Noir"},
	"epee_royale": {"name": "Épée royale", "cls": "guerrier", "dmg": 10.0, "rng": 125.0, "spd": 0.32, "col": Color("ffe066"), "tier": 3, "start": false, "desc": "Forgée pour un roi, offerte à un héros.", "src": "Alpha"},
	"marteau": {"name": "Marteau de fer", "cls": "paladin", "dmg": 4.0, "rng": 125.0, "spd": 0.55, "col": Color("d3dae4"), "tier": 1, "start": true, "desc": "Lourd : chaque coup compte.", "src": "Départ"},
	"masse": {"name": "Masse d'écuyer", "cls": "paladin", "dmg": 3.0, "rng": 115.0, "spd": 0.42, "col": Color("c9b08a"), "tier": 1, "start": true, "desc": "Plus rapide qu'un marteau.", "src": "Départ"},
	"masse_noire": {"name": "Masse noire", "cls": "paladin", "dmg": 7.0, "rng": 125.0, "spd": 0.52, "col": Color("5a4a78"), "tier": 2, "start": false, "desc": "Arrachée à un soldat du Roi Sombre.", "src": "Forge"},
	"marteau_sacre": {"name": "Marteau sacré", "cls": "paladin", "dmg": 10.0, "rng": 135.0, "spd": 0.5, "col": Color("ffd98a"), "tier": 3, "start": false, "desc": "Il brille de lumière sacrée.", "src": "Capitaine Noir"},
	"marteau_roi": {"name": "Marteau du roi", "cls": "paladin", "dmg": 14.0, "rng": 140.0, "spd": 0.48, "col": Color("ffe066"), "tier": 3, "start": false, "desc": "Un coup, une légende.", "src": "Alpha"},
	"baton": {"name": "Bâton de noisetier", "cls": "mage", "dmg": 2.0, "rng": 300.0, "spd": 0.4, "col": Color("a9ccff"), "tier": 1, "start": true, "desc": "Une boule de magie simple.", "src": "Départ"},
	"baton_givre": {"name": "Bâton de givre", "cls": "mage", "dmg": 3.0, "rng": 320.0, "spd": 0.44, "col": Color("b8f0ff"), "tier": 1, "start": true, "desc": "Magie glacée, portée généreuse.", "src": "Départ"},
	"baton_lune": {"name": "Bâton de lune", "cls": "mage", "dmg": 4.0, "rng": 330.0, "spd": 0.34, "col": Color("c9a0ff"), "tier": 2, "start": false, "desc": "Il murmure quand les loups hurlent.", "src": "Loups (rare)"},
	"sceptre_braise": {"name": "Sceptre de braise", "cls": "mage", "dmg": 7.0, "rng": 340.0, "spd": 0.36, "col": Color("ff7a2a"), "tier": 3, "start": false, "desc": "Chaud au toucher.", "src": "Capitaine Noir"},
	"sceptre_astral": {"name": "Sceptre astral", "cls": "mage", "dmg": 10.0, "rng": 360.0, "spd": 0.34, "col": Color("ffe066"), "tier": 3, "start": false, "desc": "Une étoile dans un bâton.", "src": "Alpha"},
	"arc_court": {"name": "Arc court", "cls": "archer", "dmg": 2.0, "rng": 380.0, "spd": 0.3, "col": Color("a8703a"), "tier": 1, "start": true, "desc": "Rapide, idéal pour harceler.", "src": "Départ"},
	"arc_long": {"name": "Arc long", "cls": "archer", "dmg": 3.0, "rng": 470.0, "spd": 0.5, "col": Color("8a5a2a"), "tier": 1, "start": true, "desc": "Longue portée, tir plus lent.", "src": "Départ"},
	"arc_croc": {"name": "Arc de croc", "cls": "archer", "dmg": 4.0, "rng": 410.0, "spd": 0.32, "col": Color("e8e0c8"), "tier": 2, "start": false, "desc": "Sculpté dans une dent de loup.", "src": "Loups (rare)"},
	"arc_ombre": {"name": "Arc d'ombre", "cls": "archer", "dmg": 7.0, "rng": 430.0, "spd": 0.3, "col": Color("7a4aa8"), "tier": 3, "start": false, "desc": "Ses flèches ne font aucun bruit.", "src": "Capitaine Noir"},
	"arc_elfique": {"name": "Arc elfique", "cls": "archer", "dmg": 10.0, "rng": 460.0, "spd": 0.28, "col": Color("aaf0b0"), "tier": 3, "start": false, "desc": "Léger comme une plume.", "src": "Alpha"},
	"baton_obsidienne": {"name": "Bâton d'obsidienne", "cls": "mage", "dmg": 5.0, "rng": 320.0, "spd": 0.4, "col": Color("5a4a78"), "tier": 2, "start": false, "desc": "Volé à un sorcier du Roi Sombre.", "src": "Forge"},
	"dague_gobelin": {"name": "Dague de gobelin", "cls": "guerrier", "dmg": 2.5, "rng": 100.0, "spd": 0.22, "col": Color("9fd35a"), "tier": 1, "start": false, "desc": "Courte et vicieuse : frappe à toute vitesse.", "src": "Gobelins"},
	"gourdin_gobelin": {"name": "Gourdin clouté", "cls": "paladin", "dmg": 4.0, "rng": 115.0, "spd": 0.46, "col": Color("a8794a"), "tier": 1, "start": false, "desc": "Un morceau de bois et beaucoup de clous.", "src": "Gobelins"},
	"baton_chaman": {"name": "Bâton de chaman", "cls": "mage", "dmg": 3.0, "rng": 310.0, "spd": 0.3, "col": Color("7be08a"), "tier": 1, "start": false, "desc": "Des étincelles vertes, tirées vite.", "src": "Gobelins"},
	"arc_gobelin": {"name": "Arc de fortune", "cls": "archer", "dmg": 3.0, "rng": 400.0, "spd": 0.26, "col": Color("b08a4a"), "tier": 1, "start": false, "desc": "Bricolé, mais il tire droit.", "src": "Gobelins"},
	"hache_orc": {"name": "Hache d'orc", "cls": "guerrier", "dmg": 8.0, "rng": 118.0, "spd": 0.5, "col": Color("8a8f98"), "tier": 2, "start": false, "desc": "Lourde et brutale : peu de coups, de gros dégâts.", "src": "Forge"},
	"massue_orc": {"name": "Massue d'orc", "cls": "paladin", "dmg": 10.0, "rng": 130.0, "spd": 0.62, "col": Color("7a5a3a"), "tier": 2, "start": false, "desc": "Il faut deux mains humaines pour la lever.", "src": "Forge"},
	"totem_orc": {"name": "Totem d'orc", "cls": "mage", "dmg": 6.0, "rng": 320.0, "spd": 0.42, "col": Color("e0782a"), "tier": 2, "start": false, "desc": "Magie rugueuse, venue des clans orcs.", "src": "Forge"},
	"arc_os": {"name": "Arc d'os", "cls": "archer", "dmg": 6.0, "rng": 440.0, "spd": 0.36, "col": Color("efe6c8"), "tier": 2, "start": false, "desc": "Sculpté dans les os d'une bête.", "src": "Forge"},
	"arc_ebene": {"name": "Arc d'ébène", "cls": "archer", "dmg": 5.0, "rng": 420.0, "spd": 0.34, "col": Color("5a4a78"), "tier": 2, "start": false, "desc": "Un arc d'éclaireur noir.", "src": "Forge"},
}
const WEAPON_ORDER := [
	"epee_fer", "rapiere", "dague_gobelin", "epee_noire", "hache_orc", "epee_flamme", "epee_royale",
	"marteau", "masse", "gourdin_gobelin", "masse_noire", "massue_orc", "marteau_sacre", "marteau_roi",
	"baton", "baton_givre", "baton_chaman", "baton_lune", "baton_obsidienne", "totem_orc", "sceptre_braise", "sceptre_astral",
	"arc_court", "arc_long", "arc_gobelin", "arc_croc", "arc_ebene", "arc_os", "arc_ombre", "arc_elfique",
]
# ---- butin : les ennemis lâchent des matériaux (voir bestiary.gd), les armes se forgent à l'armurerie.
#      Seuls les boss lâchent une arme garantie (BOSS_LOOT).
const RARITY_NAME := {1: "Commune", 2: "Rare", 3: "Légendaire"}
const RARITY_COL := {1: Color("e8eef5"), 2: Color("6ec8ff"), 3: Color("ffd23f")}
# arme garantie des boss : [classe -> id]
const BOSS_LOOT := {
	"captain": {"guerrier": "epee_flamme", "paladin": "marteau_sacre", "mage": "sceptre_braise", "archer": "arc_ombre"},
	"alpha": {"guerrier": "epee_royale", "paladin": "marteau_roi", "mage": "sceptre_astral", "archer": "arc_elfique"},
}

const ATTRS := [
	["vie", "Vie", "+15 points de vie"],
	["force", "Force", "Dégâts de mêlée"],
	["defense", "Défense", "Réduit les dégâts reçus"],
	["magie", "Magie", "Dégâts des sorts"],
	["vitesse", "Vitesse", "Déplacement et tir"],
]
