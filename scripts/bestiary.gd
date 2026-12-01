class_name Bestiary
## Bestiaire (généré à partir des fiches) : créatures, matériaux, recettes.
## Conversion en jeu : pv x0,4 · atq x0,6 · vitesse 40 + 28 x VIT · xp x0,45 · DEF réduit les dégâts reçus de 1/(1+DEF/40).

const RAR_NAME := {1: "Commun", 2: "Peu commun", 3: "Rare", 4: "Épique", 5: "Légendaire"}
const RAR_COL := {1: Color("b9bcc6"), 2: Color("6fd36f"), 3: Color("5aa9ff"), 4: Color("b07aff"), 5: Color("ffa23a")}

# id : nom, rareté, icône, teinte
const MATS := {
	"gelee": {"name": "Gelée de slime", "rar": 1, "ic": "drop", "col": Color("7bd35a")},
	"epee_rouillee": {"name": "Épée rouillée", "rar": 3, "ic": "blade", "col": Color("9a7a5a")},
	"morceau_fer": {"name": "Morceau de fer", "rar": 2, "ic": "metal", "col": Color("9aa3b5")},
	"potion_mineure": {"name": "Potion mineure", "rar": 3, "ic": "potion", "col": Color("ff6b8a")},
	"potion_soin": {"name": "Potion de soin", "rar": 3, "ic": "potion", "col": Color("ff3b5c")},
	"bois": {"name": "Bois", "rar": 1, "ic": "wood", "col": Color("9a6a3a")},
	"pierre": {"name": "Pierre", "rar": 1, "ic": "stone", "col": Color("9a9aa6")},
	"racine": {"name": "Racine médicinale", "rar": 3, "ic": "herb", "col": Color("b9a06a")},
	"fragment_peau": {"name": "Fragment de peau", "rar": 2, "ic": "cloth", "col": Color("8a9a5a")},
	"herbes": {"name": "Herbes médicinales", "rar": 1, "ic": "herb", "col": Color("6fd36f")},
	"tissu": {"name": "Tissu", "rar": 2, "ic": "cloth", "col": Color("d8d2c0")},
	"potion_toxique": {"name": "Potion toxique", "rar": 3, "ic": "potion", "col": Color("8be05a")},
	"masque_peste": {"name": "Masque de peste", "rar": 4, "ic": "skull", "col": Color("d8c898")},
	"soie": {"name": "Soie d'araignée", "rar": 1, "ic": "web", "col": Color("e8eef5")},
	"crochets": {"name": "Crochets", "rar": 3, "ic": "claw", "col": Color("d8d0b8")},
	"venin": {"name": "Venin", "rar": 2, "ic": "drop", "col": Color("7be05a")},
	"oeuf": {"name": "Œuf d'araignée", "rar": 4, "ic": "egg", "col": Color("c8d8a0")},
	"corne": {"name": "Corne démoniaque", "rar": 2, "ic": "claw", "col": Color("d62828")},
	"peau_demon": {"name": "Peau démoniaque", "rar": 2, "ic": "cloth", "col": Color("b8283a")},
	"ame_demon": {"name": "Âme démoniaque", "rar": 3, "ic": "flame", "col": Color("ff5a3a")},
	"gemme_rouge": {"name": "Gemme rouge", "rar": 4, "ic": "gem", "col": Color("e63946")},
	"os": {"name": "Os", "rar": 1, "ic": "bone", "col": Color("efe6c8")},
	"fleches": {"name": "Flèches", "rar": 1, "ic": "arrow", "col": Color("d9c7a0")},
	"arc_use": {"name": "Arc usé", "rar": 3, "ic": "bow", "col": Color("a8703a")},
	"crane": {"name": "Crâne", "rar": 2, "ic": "skull", "col": Color("efe6c8")},
	"boue": {"name": "Boue magique", "rar": 1, "ic": "drop", "col": Color("6a8a4a")},
	"peau_amphi": {"name": "Peau amphibienne", "rar": 2, "ic": "cloth", "col": Color("4aa88a")},
	"langue": {"name": "Langue de monstre", "rar": 4, "ic": "tongue", "col": Color("e86a8a")},
	"fourrure": {"name": "Fourrure", "rar": 2, "ic": "fur", "col": Color("9a9faf")},
	"croc": {"name": "Croc", "rar": 2, "ic": "claw", "col": Color("efe6c8")},
	"plaque_acier": {"name": "Plaque d'acier", "rar": 3, "ic": "plate", "col": Color("aab4c8")},
	"viande": {"name": "Viande sauvage", "rar": 2, "ic": "meat", "col": Color("e07a6a")},
	"hache_rouillee": {"name": "Hache rouillée", "rar": 2, "ic": "blade", "col": Color("9a7a5a")},
	"tissu_maudit": {"name": "Tissu maudit", "rar": 1, "ic": "cloth", "col": Color("7a4aa8")},
	"fer": {"name": "Fer", "rar": 2, "ic": "metal", "col": Color("8a92a5")},
	"casque_bourreau": {"name": "Casque sans tête", "rar": 4, "ic": "helm", "col": Color("5a4a68")},
	"plumes": {"name": "Plumes", "rar": 1, "ic": "feather", "col": Color("c8b090")},
	"os_aile": {"name": "Os d'aile", "rar": 3, "ic": "bone", "col": Color("e8dcc0")},
	"bec": {"name": "Bec acéré", "rar": 2, "ic": "claw", "col": Color("e8b84a")},
	"plume_doree": {"name": "Plume dorée", "rar": 4, "ic": "feather", "col": Color("ffd23f")},
	"fragment_magique": {"name": "Fragment magique", "rar": 3, "ic": "gem", "col": Color("8ab4ff")},
	"cristal_bleu": {"name": "Cristal bleu", "rar": 4, "ic": "gem", "col": Color("3dc8ff")},
	"coeur_golem": {"name": "Cœur de golem", "rar": 4, "ic": "heart", "col": Color("6a8aff")},
	"cape_noble": {"name": "Cape noble", "rar": 3, "ic": "cloth", "col": Color("8a1a3a")},
	"sang": {"name": "Sang ancien", "rar": 2, "ic": "drop", "col": Color("b8102a")},
	"epee_vampirique": {"name": "Épée vampirique", "rar": 4, "ic": "blade", "col": Color("b8102a")},
	"chair": {"name": "Chair mutante", "rar": 2, "ic": "meat", "col": Color("a8c07a")},
	"potion_mutation": {"name": "Potion de mutation", "rar": 3, "ic": "potion", "col": Color("b88aff")},
	"coeur_anormal": {"name": "Cœur anormal", "rar": 4, "ic": "heart", "col": Color("7a9a4a")},
	"os_dragon": {"name": "Os de dragon", "rar": 3, "ic": "bone", "col": Color("f0e8d0")},
	"ecaille": {"name": "Écaille ancienne", "rar": 4, "ic": "plate", "col": Color("7ad8a0")},
	"dent_dragon": {"name": "Dent de dragon", "rar": 4, "ic": "claw", "col": Color("fff4d0")},
	"coeur_dragon": {"name": "Cœur draconique", "rar": 5, "ic": "heart", "col": Color("ff8a1a")},
	"bois_sacre": {"name": "Bois sacré", "rar": 4, "ic": "wood", "col": Color("d9f0c0")},
	"crane_ancien": {"name": "Crâne ancien", "rar": 4, "ic": "skull", "col": Color("d0c8a0")},
	"fourrure_maudite": {"name": "Fourrure maudite", "rar": 3, "ic": "fur", "col": Color("6a4a8a")},
	"coeur_wendigo": {"name": "Cœur du Wendigo", "rar": 5, "ic": "heart", "col": Color("a0e8ff")},
}

const CREATURES := {
	"dechu": {"name": "Chevalier déchu", "cat": "commun", "pv": 60, "atq": 15, "def": 10, "vit": 2, "xp0": 20, "hp": 24.0, "dmg": 9.0, "spd": 96.0, "xp": 9,
		"desc": "Ancien soldat ressuscité, épée rouillée et bouclier abîmé.", "beh": "Avance vers le joueur et bloque occasionnellement les attaques.",
		"attacks": [["Coup d'épée", "15 dégâts"], ["Parade", "Bloque 50 % des dégâts pendant 2 secondes"]],
		"loot": [["or", 0.5], ["epee_rouillee", 0.1], ["morceau_fer", 0.25], ["potion_mineure", 0.05]]},
	"troll": {"name": "Troll des forêts", "cat": "commun", "pv": 120, "atq": 25, "def": 20, "vit": 1, "xp0": 35, "hp": 48.0, "dmg": 15.0, "spd": 68.0, "xp": 16,
		"desc": "Créature massive des forêts. Lent, mais extrêmement résistant.", "beh": "Poursuit le joueur et frappe le sol pour infliger des dégâts de zone.",
		"attacks": [["Coup de massue", "25 dégâts"], ["Fracas terrestre", "18 dégâts dans une zone autour de lui"]],
		"loot": [["bois", 0.7], ["pierre", 0.2], ["racine", 0.15], ["fragment_peau", 0.2]]},
	"pestifere": {"name": "Le pestiféré", "cat": "commun", "pv": 50, "atq": 12, "def": 8, "vit": 2, "xp0": 25, "hp": 20.0, "dmg": 7.2, "spd": 96.0, "xp": 11,
		"desc": "Ancien médecin devenu fou après une maladie mystérieuse.", "beh": "Garde ses distances et utilise des attaques toxiques.",
		"attacks": [["Nuage toxique", "8 dégâts par seconde pendant 3 secondes"], ["Coup de cloche", "12 dégâts et ralentissement"]],
		"loot": [["herbes", 0.6], ["tissu", 0.3], ["potion_toxique", 0.15], ["masque_peste", 0.03]]},
	"araignee": {"name": "Araignée des catacombes", "cat": "commun", "pv": 70, "atq": 14, "def": 8, "vit": 4, "xp0": 30, "hp": 28.0, "dmg": 8.4, "spd": 152.0, "xp": 14,
		"desc": "Araignée géante qui habite les vieux donjons.", "beh": "Se déplace rapidement et tente d'immobiliser le joueur.",
		"attacks": [["Morsure", "14 dégâts"], ["Toile", "Immobilisation de 2 secondes"]],
		"loot": [["soie", 0.7], ["crochets", 0.15], ["venin", 0.25], ["oeuf", 0.05]]},
	"demon": {"name": "Démon cornu", "cat": "intermédiaire", "pv": 100, "atq": 22, "def": 15, "vit": 4, "xp0": 50, "hp": 40.0, "dmg": 13.2, "spd": 152.0, "xp": 22,
		"desc": "Petit démon agressif qui protège les portails infernaux.", "beh": "Charge rapidement le joueur et utilise des attaques brutales.",
		"attacks": [["Charge démoniaque", "22 dégâts"], ["Coup de corne", "18 dégâts"]],
		"loot": [["corne", 0.5], ["peau_demon", 0.25], ["ame_demon", 0.1], ["gemme_rouge", 0.03]]},
	"archer": {"name": "Archer squelettique", "cat": "commun", "pv": 50, "atq": 18, "def": 6, "vit": 3, "xp0": 25, "hp": 20.0, "dmg": 10.8, "spd": 124.0, "xp": 11,
		"desc": "Ancien soldat mort qui continue de défendre son royaume.", "beh": "Fuit le joueur et tire des flèches à distance.",
		"attacks": [["Flèche simple", "18 dégâts"], ["Tir multiple", "Trois flèches de 9 dégâts"]],
		"loot": [["os", 0.3], ["fleches", 0.7], ["arc_use", 0.08], ["crane", 0.15]]},
	"rodeur": {"name": "Rôdeur des marécages", "cat": "intermédiaire", "pv": 75, "atq": 16, "def": 10, "vit": 4, "xp0": 40, "hp": 30.0, "dmg": 9.6, "spd": 152.0, "xp": 18,
		"desc": "Créature amphibienne qui chasse dans les marécages.", "beh": "Surgit de l'eau et empoisonne ses victimes.",
		"attacks": [["Griffes", "16 dégâts"], ["Crachat empoisonné", "8 dégâts par seconde pendant 4 secondes"]],
		"loot": [["boue", 0.6], ["peau_amphi", 0.25], ["potion_toxique", 0.15], ["langue", 0.05]]},
	"loup_acier": {"name": "Loup d'acier", "cat": "intermédiaire", "pv": 90, "atq": 20, "def": 12, "vit": 5, "xp0": 45, "hp": 36.0, "dmg": 12.0, "spd": 180.0, "xp": 20,
		"desc": "Prédateur dont le corps est protégé par des plaques métalliques.", "beh": "Attaque en meute et tente de contourner le joueur.",
		"attacks": [["Morsure", "20 dégâts"], ["Charge", "25 dégâts"]],
		"loot": [["fourrure", 0.6], ["croc", 0.3], ["plaque_acier", 0.1], ["viande", 0.4]]},
	"bourreau": {"name": "Bourreau sans tête", "cat": "intermédiaire", "pv": 110, "atq": 24, "def": 16, "vit": 2, "xp0": 55, "hp": 44.0, "dmg": 14.4, "spd": 96.0, "xp": 25,
		"desc": "Ancien bourreau condamné à combattre éternellement.", "beh": "Avance lentement et frappe très fort avec sa hache.",
		"attacks": [["Coup de hache", "24 dégâts"], ["Tourbillon", "20 dégâts sur les ennemis proches"]],
		"loot": [["hache_rouillee", 0.3], ["tissu_maudit", 0.6], ["fer", 0.3], ["casque_bourreau", 0.03]]},
	"harpie": {"name": "Harpie des ruines", "cat": "intermédiaire", "pv": 80, "atq": 17, "def": 10, "vit": 5, "xp0": 45, "hp": 32.0, "dmg": 10.2, "spd": 180.0, "xp": 20,
		"desc": "Créature volante qui habite les tours abandonnées.", "beh": "Plonge sur le joueur et prend de la hauteur pour éviter les attaques.",
		"attacks": [["Griffes plongeantes", "17 dégâts"], ["Rafale de plumes", "12 dégâts"]],
		"loot": [["plumes", 0.7], ["os_aile", 0.15], ["bec", 0.2], ["plume_doree", 0.03]]},
	"golem": {"name": "Golem des anciens", "cat": "élite", "pv": 150, "atq": 28, "def": 25, "vit": 1, "xp0": 100, "hp": 60.0, "dmg": 16.8, "spd": 68.0, "xp": 45,
		"desc": "Gardien de pierre animé par une magie ancienne.", "beh": "Résiste aux attaques physiques et protège les trésors.",
		"attacks": [["Coup de poing", "28 dégâts"], ["Onde de choc", "20 dégâts de zone"]],
		"loot": [["pierre", 0.7], ["fragment_magique", 0.2], ["cristal_bleu", 0.08], ["coeur_golem", 0.02]]},
	"noble": {"name": "Noble sanguinaire", "cat": "élite", "pv": 100, "atq": 20, "def": 14, "vit": 5, "xp0": 110, "hp": 40.0, "dmg": 12.0, "spd": 180.0, "xp": 50,
		"desc": "Vampire aristocratique qui dirige une ancienne famille maudite.", "beh": "Esquive les attaques et récupère de la vie en blessant le joueur.",
		"attacks": [["Coup de lame", "20 dégâts"], ["Drain de vie", "15 dégâts et récupère 10 PV"], ["Téléportation", "Esquive une attaque"]],
		"loot": [["cape_noble", 0.15], ["gemme_rouge", 0.2], ["sang", 0.3], ["epee_vampirique", 0.03]]},
	"abomination": {"name": "Abomination cousue", "cat": "élite", "pv": 130, "atq": 26, "def": 18, "vit": 2, "xp0": 100, "hp": 52.0, "dmg": 15.6, "spd": 96.0, "xp": 45,
		"desc": "Créature assemblée à partir de plusieurs cadavres par un alchimiste.", "beh": "Fonce sur le joueur et frappe avec ses multiples bras.",
		"attacks": [["Double griffure", "13 + 13 dégâts"], ["Coup écrasant", "26 dégâts"], ["Régénération", "Récupère 5 PV par seconde pendant 3 secondes"]],
		"loot": [["tissu_maudit", 0.6], ["chair", 0.3], ["potion_mutation", 0.1], ["coeur_anormal", 0.03]]},
	"dragon": {"name": "Dragon d'ossements", "cat": "boss", "pv": 200, "atq": 35, "def": 20, "vit": 3, "xp0": 300, "hp": 80.0, "dmg": 21.0, "spd": 124.0, "xp": 135,
		"desc": "Dragon mort depuis des siècles, revenu grâce à une magie interdite.", "beh": "Alterne attaques aériennes et attaques de zone.",
		"attacks": [["Souffle de feu", "30 dégâts"], ["Coup de queue", "25 dégâts"], ["Plongeon aérien", "35 dégâts"]],
		"loot": [["os_dragon", 0.3], ["ecaille", 0.2], ["dent_dragon", 0.25], ["coeur_dragon", 0.05]]},
	"wendigo": {"name": "Wendigo ancien", "cat": "boss", "pv": 160, "atq": 30, "def": 18, "vit": 5, "xp0": 275, "hp": 64.0, "dmg": 18.0, "spd": 180.0, "xp": 124,
		"desc": "Créature ancienne qui hante les forêts enneigées.", "beh": "Traque le joueur, disparaît et réapparaît derrière lui.",
		"attacks": [["Charge sauvage", "30 dégâts"], ["Griffes", "20 dégâts"], ["Hurlement", "Étourdit le joueur pendant 1,5 seconde"]],
		"loot": [["bois_sacre", 0.2], ["crane_ancien", 0.15], ["fourrure_maudite", 0.35], ["coeur_wendigo", 0.05]]},
}

# butin des créatures déjà présentes (matériaux)
const OLD_LOOT := {
	"slime": [["or", 0.3], ["gelee", 0.4]],
	"wolf": [["fourrure", 0.5], ["croc", 0.25], ["viande", 0.35], ["or", 0.2]],
	"knight": [["morceau_fer", 0.4], ["tissu", 0.3], ["plaque_acier", 0.06], ["or", 0.5]],
	"goblin": [["bois", 0.4], ["tissu", 0.3], ["morceau_fer", 0.2], ["or", 0.6]],
	"orc": [["fragment_peau", 0.35], ["os", 0.4], ["fer", 0.25], ["or", 0.6]],
	"captain": [["plaque_acier", 0.5], ["gemme_rouge", 0.25], ["or", 1.0]],
	"alpha": [["fourrure", 0.8], ["croc", 0.6], ["or", 1.0]],
}

# ---- recettes de la forge --------------------------------------------------
# armes : l'arme est ajoutée à l'armurerie (Data.WEAPONS) ; armures : +DEF (une seule portée) ; potions : consommables
const RECIPES := {
	"dague_gobelin": {"type": "arme", "gold": 40, "cost": {"os": 3, "tissu": 2}},
	"gourdin_gobelin": {"type": "arme", "gold": 40, "cost": {"bois": 4, "morceau_fer": 2}},
	"baton_chaman": {"type": "arme", "gold": 40, "cost": {"bois": 3, "herbes": 3}},
	"arc_gobelin": {"type": "arme", "gold": 40, "cost": {"bois": 3, "fleches": 3}},
	"epee_noire": {"type": "arme", "gold": 80, "cost": {"fer": 4, "tissu_maudit": 2}},
	"masse_noire": {"type": "arme", "gold": 80, "cost": {"fer": 4, "plaque_acier": 1}},
	"baton_obsidienne": {"type": "arme", "gold": 90, "cost": {"pierre": 3, "fragment_magique": 1}},
	"arc_ebene": {"type": "arme", "gold": 90, "cost": {"bois": 3, "tissu_maudit": 2, "os": 3}},
	"arc_croc": {"type": "arme", "gold": 70, "cost": {"croc": 3, "bois": 2}},
	"baton_lune": {"type": "arme", "gold": 80, "cost": {"croc": 2, "fragment_magique": 1}},
	"hache_orc": {"type": "arme", "gold": 120, "cost": {"fer": 5, "bois": 3, "fragment_peau": 2}},
	"massue_orc": {"type": "arme", "gold": 120, "cost": {"bois": 6, "pierre": 4, "fragment_peau": 2}},
	"totem_orc": {"type": "arme", "gold": 130, "cost": {"bois": 4, "fragment_magique": 2, "os": 3}},
	"arc_os": {"type": "arme", "gold": 120, "cost": {"os": 8, "soie": 3}},
}
const ARMORS := {
	"cuir": {"name": "Armure de cuir", "def": 2, "gold": 60, "cost": {"fourrure": 4, "tissu": 3}, "col": Color("a8794a"), "desc": "Souple et légère."},
	"fer": {"name": "Armure de fer", "def": 4, "gold": 120, "cost": {"fer": 6, "plaque_acier": 2, "tissu": 2}, "col": Color("aab4c8"), "desc": "Solide, forgée avec des plaques d'acier."},
	"demon": {"name": "Armure démoniaque", "def": 6, "gold": 250, "cost": {"peau_demon": 4, "corne": 3, "gemme_rouge": 1}, "col": Color("b8283a"), "desc": "Tiède au toucher. Elle murmure."},
	"golem": {"name": "Armure de pierre vive", "def": 8, "gold": 350, "cost": {"pierre": 10, "fragment_magique": 4, "cristal_bleu": 2}, "col": Color("8ab4ff"), "desc": "Des runes bleues courent sur la pierre."},
}
const POTIONS := {
	"potion_soin": {"gold": 25, "cost": {"herbes": 3, "racine": 1}, "heal": 0.6},
}
const POTION_HEAL := {"potion_mineure": 0.25, "potion_soin": 0.6}


static func mat_name(id: String) -> String:
	if id == "or":
		return "Pièces d'or"
	return str(MATS[id]["name"])


static func mat_col(id: String) -> Color:
	return RAR_COL[int(MATS[id]["rar"])]


## butin d'un type d'ennemi (liste de [id, chance]) : créatures du bestiaire ou anciennes créatures
static func loot_of(kind: String) -> Array:
	if CREATURES.has(kind):
		return CREATURES[kind]["loot"]
	return OLD_LOOT.get(kind, [])


static func tier_of(kind: String) -> int:
	if CREATURES.has(kind):
		match str(CREATURES[kind]["cat"]):
			"intermédiaire": return 2
			"élite": return 4
			"boss": return 8
		return 1
	match kind:
		"orc", "knight": return 2
		"captain", "alpha": return 8
	return 1


# ---- apparition des créatures selon le décor et la progression ---------------------------------
# Coût de menace de chaque créature : une vague dispose d'un budget qui grandit avec le niveau
# de la zone et la progression dans le niveau ; on le dépense en tirant dans la liste du décor.
const COST := {
	"slime": 1.0, "goblin": 1.0, "wolf": 1.5, "knight": 2.5, "orc": 3.5,
	"dechu": 1.5, "pestifere": 1.3, "araignee": 1.4, "archer": 1.2, "troll": 3.5,
	"rodeur": 2.2, "loup_acier": 2.4, "demon": 2.5, "harpie": 2.4, "bourreau": 3.0,
	"golem": 4.5, "noble": 4.0, "abomination": 4.5,
}
const ELITES := ["troll", "golem", "noble", "abomination", "orc"]

# [créature, poids, progression minimale dans le niveau (0 = début, 1 = fin)]
const SPAWN := [
	# 1. Forêt des Gobelins : leçon de base
	[["slime", 5, 0.0], ["goblin", 5, 0.0], ["wolf", 3, 0.35]],
	# 2. Marais brumeux : poison et toiles
	[["slime", 2, 0.0], ["goblin", 3, 0.0], ["rodeur", 4, 0.0], ["pestifere", 3, 0.2], ["araignee", 3, 0.3], ["wolf", 1, 0.4]],
	# 3. Collines venteuses : ciel et distance, premiers brutes
	[["goblin", 4, 0.0], ["wolf", 3, 0.0], ["harpie", 4, 0.15], ["archer", 3, 0.2], ["troll", 2, 0.6], ["orc", 1, 0.75]],
	# 4. Mine oubliée : obscurité, toiles, pierre
	[["araignee", 4, 0.0], ["archer", 3, 0.0], ["goblin", 2, 0.0], ["orc", 2, 0.4], ["golem", 2, 0.65]],
	# 5. Pont maudit : les morts du royaume (boss : Capitaine noir)
	[["dechu", 5, 0.0], ["archer", 3, 0.0], ["knight", 3, 0.2], ["pestifere", 2, 0.3], ["harpie", 2, 0.4]],
	# 6. Désert brûlant : charges et ailes
	[["harpie", 4, 0.0], ["demon", 4, 0.1], ["loup_acier", 3, 0.2], ["bourreau", 3, 0.4], ["orc", 2, 0.5]],
	# 7. Montagne de glace : meutes et géants
	[["loup_acier", 5, 0.0], ["archer", 2, 0.0], ["harpie", 2, 0.2], ["troll", 3, 0.35], ["golem", 3, 0.5]],
	# 8. Volcan : démons et mastodontes
	[["demon", 5, 0.0], ["bourreau", 3, 0.1], ["orc", 3, 0.3], ["golem", 2, 0.4], ["abomination", 2, 0.6]],
	# 9. Route des corbeaux : l'aristocratie maudite
	[["dechu", 3, 0.0], ["harpie", 4, 0.0], ["pestifere", 2, 0.1], ["noble", 3, 0.35], ["abomination", 2, 0.5], ["bourreau", 2, 0.4]],
	# 10. Château du Roi Sombre : tout le monde (boss : Alpha)
	[["knight", 3, 0.0], ["dechu", 3, 0.0], ["archer", 2, 0.0], ["demon", 2, 0.2], ["bourreau", 2, 0.3], ["noble", 3, 0.4], ["abomination", 2, 0.5], ["golem", 2, 0.6]],
]
