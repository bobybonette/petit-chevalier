extends Node2D
## Niveau long en défilement latéral avec profondeur : on avance vers la droite,
## on peut aussi monter/descendre sur le sol. Vagues d'ennemis, mini-boss, butin.

const GY_MIN := 392.0
const GY_MAX := 500.0
const HORIZON := 372.0
const PERIOD := 1920.0


class Ent extends RefCounted:
	var kind := "slime"
	var x := 0.0
	var y := 484.0
	var hp := 1.0
	var maxhp := 1.0
	var spd := 60.0
	var dmg := 5.0
	var xp := 1
	var face := -1.0
	var flash := 0.0
	var ph := 0.0
	var state := "walk"
	var st := 0.0
	var st0 := 0.1
	var cd := 0.5
	var vx := 0.0
	var stun := 0.0
	var def := 0.0
	var dealt := false
	var boss := false
	var shown := 0.0
	var atk := ""
	var ang := -0.25
	var pose := 0.0
	var phase := 0
	var combo := 0
	var dead := false
	var aux := 0.0            # facteur spécial (garde, charge, téléportation…)
	var alt := 0.0            # altitude (harpie)
	var tx := 0.0
	var cnt := 0
	var t1 := 0.0
	var t2 := 0.0


class Drop extends RefCounted:
	var kind := "weapon"      # weapon, apple, mat, gold
	var id := ""
	var n := 1
	var h := 0.0              # hauteur (chute après la mort de l'ennemi)
	var vh := 0.0
	var dx := 0.0             # glissement horizontal
	var x := 0.0
	var y := 484.0
	var t := 0.0


class Proj extends RefCounted:
	var x := 0.0
	var y := 484.0
	var h := 54.0
	var vx := 0.0
	var life := 0.5
	var c := "mage"
	var dmg := 1.0
	var col := Color.WHITE
	var vy := 0.0
	var trail := false
	var boom := false
	var ret := false
	var out_t := 0.5
	var age := 0.0
	var stun := false
	var pierce := 0
	var hit: Array = []


class EProj extends RefCounted:
	var kind := "arrow"       # arrow, feather, web, spit
	var x := 0.0
	var y := 484.0
	var h := 56.0
	var vx := 0.0
	var vy := 0.0
	var vh := 0.0
	var life := 1.5
	var dmg := 5.0
	var fx := ""


class Wave extends RefCounted:
	var x := 0.0
	var kinds: Array = []
	var boss := false


class Prop extends RefCounted:
	var kind := "rock"
	var x := 0.0
	var y := 440.0
	var s := 1.0


class Pop extends RefCounted:
	var txt := ""
	var x := 0.0
	var y := 0.0
	var t := 0.0
	var col := Color.WHITE
	var size := 22


var idx := 0
var cls := "guerrier"
var K: Dictionary
var W: Dictionary
var pal: Dictionary
var L := 4200.0
var t := 0.0

# héros
var px := 160.0
var gy := 484.0
var jh := 0.0
var vy := 0.0
var face := 1.0
var atk := 0.0
var swung := false
var sq := Vector2.ONE
var was_air := false
var dust_t := 0.0
var hp := 100.0
var hpmax := 100.0
var hp_show := 100.0
var inv := 0.0
var potion_cd := 0.0
var spec_cd := 0.0
var alt_mode := false
var alt_cd := 0.0
var alt_buf := false
var alt2_t := -1.0
var weapon_out := false
var slashes: Array = []
const ALT := {
	"guerrier": {"name": "Lancer d'épée", "cd": 2.4, "swing": 0.85},
	"paladin": {"name": "Lancer de masse", "cd": 3.2, "swing": 1.05},
	"mage": {"name": "Coup de bâton", "cd": 0.55, "swing": 0.32},
	"archer": {"name": "Coup de dague", "cd": 0.45, "swing": 0.28},
}
var cast_t := -1.0
var cast_dur := 0.0
var cast_fx := 0.0
var cast_x := 0.0
var cast_y := 0.0
var cast_cls := ""
var cast_stage := 0
var cast_hits: Array = []
var flash_a := 0.0
var flash_col := Color.WHITE
var punch := 0.0
var spec_fx := 0.0
var special_buf := false
var click_buf := false
var mouse_down := false
var mouse_ms := -99999
const SPEC := {
	"guerrier": {"name": "Tourbillon", "cd": 8.0},
	"mage": {"name": "Nova de feu", "cd": 9.0},
	"archer": {"name": "Volée", "cd": 7.0},
	"paladin": {"name": "Onde sacrée", "cd": 12.0},
}
var combo_n := 0
var combo_t := 0.0
var max_combo := 0
var intro_t := 4.2
var cam_look := 0.0
var vig_tex: GradientTexture2D
var ghosts: Array = []
var loot_log := {}
var gold_got := 0
var draw_k := 1.0
var poison_t := 0.0
var poison_dps := 0.0
var poison_acc := 0.0
var slow_t := 0.0
var root_t := 0.0
var stun_t := 0.0
var dbg_i := 0
var guard := false          # garde levée (touche Parer maintenue)
var guard_k := 0.0          # 0..1 pour la pose
var parry_t := 0.0          # temps depuis le début de la garde
var parry_cd := 0.0
var parry_fx := 0.0         # éclat de parade parfaite
var counter_t := 0.0        # contre-attaque renforcée après une parade parfaite
const PARRY_WINDOW := 0.2
var hkb := 0.0

# monde
var enemies: Array[Ent] = []
var drops: Array[Drop] = []
var projs: Array[Proj] = []
var eprojs: Array[EProj] = []
var zones: Array = []
var pops: Array[Pop] = []
var props: Array[Prop] = []
var rings: Array = []
var waves: Array[Wave] = []
var wave_i := 0
var active: Wave = null
var lock_min := 50.0
var lock_max := 9999.0
var kills := 0
var xp_gain := 0
var weapons_found: Array = []
var boss_ref: Ent = null
var boss_dead := false
var done := 0          # 0 jeu, 1 victoire, 2 sortie, -1 défaite
var done_t := 0.0
var go_t := 0.0
var toast_t := 0.0
var pts_before := 0

var cam: Camera2D
var actors: Node2D
var light: PointLight2D
var cloud_layer: ParallaxLayer
var ambient: CPUParticles2D
var modals: Modals
var hud: Control
var banner: Label
var sub_banner: Label
var hint_label: Label
var toast: Label
var defeat_box: Control
var gear: Control
var gear_hover := false


func _ready() -> void:
	Game.touch.in_level = true
	idx = clampi(Game.pending_level, 0, Data.LEVELS.size() - 1)
	cls = Game.cls if Game.cls != "" else "guerrier"
	K = Data.CLASSES[cls]
	W = Game.weapon()
	pal = Data.LEVELS[idx]
	L = float(pal["len"])
	pts_before = Game.points_free()
	hpmax = float(Game.max_hp())
	hp = hpmax
	hp_show = hp
	gy = (GY_MIN + GY_MAX) * 0.5
	lock_max = L - 50.0
	_build_sky()
	_build_parallax()
	_build_ground()
	_build_props()
	_build_foreground()

	var mood := CanvasModulate.new()
	mood.color = pal["mood"]
	add_child(mood)

	actors = Node2D.new()
	actors.draw.connect(_draw_actors)
	add_child(actors)

	# lumière du héros : un halo chaud qui le suit
	light = PointLight2D.new()
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(0, 0, 0, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	light.texture = tex
	light.texture_scale = 2.6 if pal["night"] else 1.8
	light.energy = 1.0 if pal["night"] else 0.2
	light.color = Color(1.0, 0.85, 0.6)
	add_child(light)

	cam = Camera2D.new()
	cam.position = Vector2(px, 270)
	cam.limit_left = 0
	cam.limit_right = int(L)
	cam.limit_top = 0
	cam.limit_bottom = 540
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 9.0
	add_child(cam)
	cam.make_current()

	if idx == 0 and not Game.cuts_seen.has("kidnap"):
		Cutscene.play.call_deferred(self, "kidnap", 0, func():
			Game.cuts_seen.append("kidnap")
			Game.save_game())
	_build_ambient()
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gr.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.62)])
	vig_tex = GradientTexture2D.new()
	vig_tex.gradient = gr
	vig_tex.fill = GradientTexture2D.FILL_RADIAL
	vig_tex.fill_from = Vector2(0.5, 0.5)
	vig_tex.fill_to = Vector2(1.0, 0.5)
	vig_tex.width = 128
	vig_tex.height = 128
	_build_hud()
	modals = Modals.new()
	add_child(modals)
	_make_waves()
	var nm: String = pal["name"]
	_toast("Niveau %d — %s" % [idx + 1, nm], Color("ffd23f"))


# ================================================================ décor
func _build_sky() -> void:
	var cl := CanvasLayer.new()
	cl.layer = -20
	add_child(cl)
	var n := Node2D.new()
	n.draw.connect(func():
		Gfx.sky(n, Rect2(0, 0, 960, 540), pal["sky"][0], pal["sky"][1])
		if idx == 9:
			Gfx.blob(n, Vector2(740, 120), 56, 56, Color("d62828"), 5.0)
		elif idx == 7:
			Gfx.blob(n, Vector2(760, 130), 50, 50, Color("ffb347"), 5.0)
		elif pal["night"]:
			Gfx.blob(n, Vector2(740, 110), 40, 40, Color("f2eed8"), 5.0)
		else:
			Gfx.sun(n, Vector2(790, 100), 36.0, 0.0))
	cl.add_child(n)


func _add_layer(scale_x: float, drawer: Callable) -> ParallaxLayer:
	var pl := ParallaxLayer.new()
	pl.motion_scale = Vector2(scale_x, 1.0)
	pl.motion_mirroring = Vector2(PERIOD, 0.0)
	$ParallaxBackground.add_child(pl)
	var n := Node2D.new()
	n.draw.connect(drawer.bind(n))
	pl.add_child(n)
	return pl


func _leaf_color() -> Color:
	match idx:
		5: return Color("c9a050")
		6: return Color("dff2ff")
		7: return Color("7a3a2a")
	if pal["night"]:
		return Color("5a4a7a")
	return Color("4fb84a")


func _build_parallax() -> void:
	var pb := ParallaxBackground.new()
	pb.name = "ParallaxBackground"
	pb.layer = -10
	add_child(pb)
	var sky_b: Color = pal["sky"][1]
	var hill0: Color = pal["hill"][0]
	var hill1: Color = pal["hill"][1]
	cloud_layer = _add_layer(0.12, func(n: Node2D):
		if not pal["night"]:
			for i in range(6):
				Gfx.cloud(n, Vector2(80.0 + i * 330.0, 60.0 + (i % 3) * 38.0), 0.8 + (i % 2) * 0.3))
	# chaîne de montagnes lointaine, bleutée (perspective atmosphérique)
	_add_layer(0.18, func(n: Node2D):
		var rc: Color = hill0.lerp(sky_b, 0.5)
		if idx == 7:
			rc = Color("6a2a2e")
		elif idx == 6:
			rc = Color("c4dcf0")
		var rh := 210.0 if (idx >= 5 and idx <= 7) else 170.0
		Gfx.ridge(n, 0.0, PERIOD, 318.0, rh, rc, float(idx) * 1.7 + 0.5))
	_add_layer(0.28, func(n: Node2D):
		Gfx.hills(n, 0, PERIOD, 340, 24, hill0, 2, float(idx), 545))
	if idx == 0 or idx == 2:
		_add_layer(0.33, func(n: Node2D):
			Gfx.lake(n, 760.0, 1200.0, 338.0, 30.0, Color("4fb0ec")))
	# forêt de pins lointaine
	if idx != 5 and idx != 7:
		_add_layer(0.42, func(n: Node2D):
			var fc: Color = hill1.darkened(0.45).lerp(sky_b, 0.15)
			Gfx.forest_row(n, 0.0, PERIOD, 372.0, 150.0, fc, idx + 3))
	_add_layer(0.55, func(n: Node2D):
		Gfx.hills(n, 0, PERIOD, 368, 16, hill1, 3, float(idx) + 2.0, 545)
		var haze: Color = sky_b
		Gfx.vgrad(n, Rect2(0, 310, PERIOD, 70), Color(haze, 0.0), Color(haze, 0.5))
		if idx == 7:
			Gfx.lava(n, 0.0, PERIOD, 350.0, 24.0))
	# grands arbres et chalet au premier plan lointain
	_add_layer(0.8, func(n: Node2D):
		var rng := RandomNumberGenerator.new()
		rng.seed = 7 + idx
		var leaf := _leaf_color()
		if idx == 0:
			Gfx.cabin(n, Vector2(1000.0, HORIZON + 10.0), 0.95)
		for i in range(8):
			var x := 90.0 + float(i) * 240.0 + rng.randf_range(-40.0, 40.0)
			if idx == 0 and absf(x - 1000.0) < 190.0:
				continue
			Gfx.tree_any(n, Vector2(x, HORIZON + 10.0), 0.8 + rng.randf() * 0.35, idx, leaf, i + idx * 10))


func _build_ground() -> void:
	var n := Node2D.new()
	n.z_index = -1
	n.draw.connect(func():
		var g0: Color = pal["ground"][0]
		var g1: Color = pal["ground"][1]
		Gfx.vgrad(n, Rect2(0, HORIZON, L, 540.0 - HORIZON), g0.lightened(0.14), g0.darkened(0.14))
		var rng := RandomNumberGenerator.new()
		rng.seed = 100 + idx
		# plaques d'herbe plus claires / plus sombres
		for i in range(int(L / 110.0)):
			var px2 := rng.randf_range(0.0, L)
			var py2 := rng.randf_range(HORIZON + 10.0, 530.0)
			var pk := 0.5 + 0.9 * (py2 - HORIZON) / (540.0 - HORIZON)
			var pc := Color(1, 1, 1, 0.07) if i % 2 == 0 else Color(0, 0, 0, 0.08)
			n.draw_colored_polygon(Gfx.ellipse_pts(Vector2(px2, py2), (60.0 + rng.randf() * 80.0) * pk, (14.0 + rng.randf() * 10.0) * pk, 18), pc)
		# chemin sinueux de terre
		var top := PackedVector2Array()
		var bot := PackedVector2Array()
		var steps := int(L / 60.0) + 2
		for i in range(steps):
			var x := float(i) * 60.0
			var wob := sin(x * 0.0042 + float(idx)) * 20.0 + sin(x * 0.011) * 9.0
			top.append(Vector2(x, 432.0 + wob))
			bot.append(Vector2(x, 500.0 + wob * 0.6 + 26.0))
		var poly := PackedVector2Array(top)
		var rb := PackedVector2Array(bot)
		rb.reverse()
		poly.append_array(rb)
		n.draw_colored_polygon(poly, g1.lightened(0.05))
		n.draw_polyline(top, Color(0.17, 0.1, 0.08, 0.55), 4.0, true)
		n.draw_polyline(bot, Color(0.17, 0.1, 0.08, 0.35), 4.0, true)
		# cailloux du chemin
		for i in range(int(L / 90.0)):
			var sx := rng.randf_range(0.0, L)
			var wob2 := sin(sx * 0.0042 + float(idx)) * 20.0 + sin(sx * 0.011) * 9.0
			var sy := 440.0 + wob2 + rng.randf() * 70.0
			var sk := 0.6 + 0.8 * (sy - HORIZON) / (540.0 - HORIZON)
			Gfx.blob(n, Vector2(sx, sy), (9.0 + rng.randf() * 7.0) * sk, 4.5 * sk, g1.lightened(0.28), 2.5)
		n.draw_line(Vector2(0, HORIZON), Vector2(L, HORIZON), Gfx.INK, 6.0)
		var gc: Color = g0.darkened(0.25)
		for i in range(int(L / 26.0)):
			var x := rng.randf_range(0, L)
			var y := rng.randf_range(HORIZON + 12.0, 536.0)
			var k := 0.6 + 0.9 * (y - HORIZON) / (540.0 - HORIZON)
			for b in range(3):
				n.draw_line(Vector2(x + b * 5.0 * k, y), Vector2(x + b * 5.0 * k + (b - 1) * 4.0 * k, y - (8.0 + rng.randf() * 7.0) * k), gc, 3.0 * k)
		if idx != 5 and idx != 7:
			# tapis de fleurs colorées
			var cols := [Color("5fe0d8"), Color("ffe066"), Color("ff8ac0"), Color("b9a0ff"), Color("ff6a5a")]
			for i in range(int(L / 220.0)):
				var cx := rng.randf_range(0, L)
				var cy := rng.randf_range(HORIZON + 24.0, 520.0)
				var ck := 0.55 + 0.7 * (cy - HORIZON) / (540.0 - HORIZON)
				var cc: Color = cols[i % 5]
				for q in range(7):
					Gfx.flower(n, Vector2(cx + rng.randf_range(-46.0, 46.0) * ck, cy + rng.randf_range(-10.0, 12.0) * ck), ck, cc)
		if idx == 7:
			# fissures de lave
			for i in range(int(L / 240.0)):
				var zx := rng.randf_range(0, L)
				var zy := rng.randf_range(HORIZON + 30.0, 520.0)
				var zp := PackedVector2Array()
				for q in range(6):
					zp.append(Vector2(zx + float(q) * 24.0, zy + rng.randf_range(-9.0, 9.0)))
				n.draw_polyline(zp, Color(1.0, 0.45, 0.1, 0.35), 9.0, true)
				n.draw_polyline(zp, Color("ff7a1a"), 4.0, true)
				n.draw_polyline(zp, Color("ffe066"), 1.6, true)
		# arrivée
		var fx2 := L - 200.0
		n.draw_line(Vector2(fx2, 456), Vector2(fx2, 340), Gfx.INK, 9.0)
		n.draw_line(Vector2(fx2, 456), Vector2(fx2, 340), Color("e8eef5"), 4.0)
		Gfx.shape(n, PackedVector2Array([Vector2(fx2 + 3, 342), Vector2(fx2 + 62, 356), Vector2(fx2 + 3, 372)]), Color("e63946"), 4.0)
		if idx == 9:
			Gfx.castle(n, Vector2(L - 90, HORIZON + 14.0), 0.55, 0.0, true, false))
	add_child(n)


func _build_props() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + idx
	# grands arbres au fond de la zone de jeu : on peut passer devant ou derrière
	var x := 300.0
	while x < L - 260.0:
		var p := Prop.new()
		p.kind = "tree"
		p.x = x
		p.y = GY_MIN - 8.0 + rng.randf() * 26.0
		p.s = 1.35 + rng.randf() * 0.4
		props.append(p)
		x += rng.randf_range(320.0, 560.0)
	for i in range(int(L / 150.0)):
		var p := Prop.new()
		p.kind = "rock" if rng.randf() < 0.55 else "bush"
		p.x = rng.randf_range(120.0, L - 160.0)
		p.y = rng.randf_range(GY_MIN, GY_MAX + 6.0)
		p.s = 0.7 + rng.randf() * 0.7
		props.append(p)
	for i in range(int(L / 700.0)):
		var p := Prop.new()
		p.kind = "stump"
		p.x = rng.randf_range(300.0, L - 300.0)
		p.y = rng.randf_range(GY_MIN + 10.0, GY_MAX)
		p.s = 0.9 + rng.randf() * 0.3
		props.append(p)


func _build_foreground() -> void:
	var pb := ParallaxBackground.new()
	pb.layer = 3
	add_child(pb)
	var pl := ParallaxLayer.new()
	pl.motion_scale = Vector2(1.4, 1.0)
	pl.motion_mirroring = Vector2(PERIOD, 0.0)
	pb.add_child(pl)
	var n := Node2D.new()
	n.draw.connect(func():
		var rng := RandomNumberGenerator.new()
		rng.seed = 55 + idx
		var pc: Color = _leaf_color().darkened(0.5)
		if idx == 7:
			pc = Color("2a1a1a")
		for i in range(9):
			Gfx.plant(n, 60.0 + float(i) * 215.0 + rng.randf_range(-40.0, 40.0), 556.0, 0.7 + rng.randf() * 0.5, pc, i + idx)
		if idx != 5 and idx != 6 and idx != 7:
			Gfx.canopy(n, 0.0, PERIOD, _leaf_color().darkened(0.55), idx))
	pl.add_child(n)


# ambiance par décor : [quantité, couleur, direction, étalement, vitesse min/max, gravité, taille min/max, durée]
const AMBIENCE := [
	[50, Color(0.75, 0.95, 0.45, 0.8), Vector2(0.3, -1), 70.0, 8.0, 24.0, Vector2(0, 14), 2.0, 4.0, 7.0],      # forêt : pollen et feuilles
	[46, Color(0.85, 1.0, 0.7, 0.55), Vector2(1, -0.2), 100.0, 5.0, 16.0, Vector2(0, -2), 5.0, 11.0, 9.0],     # marais : brume
	[40, Color(1, 1, 1, 0.8), Vector2(1, -0.15), 25.0, 60.0, 140.0, Vector2(0, 4), 2.0, 4.0, 6.0],            # collines : graines au vent
	[70, Color(0.9, 0.8, 0.6, 0.55), Vector2(0, -1), 180.0, 4.0, 14.0, Vector2(0, 2), 1.5, 3.0, 8.0],          # mine : poussière
	[56, Color(0.75, 0.5, 1.0, 0.8), Vector2(0, -1), 80.0, 10.0, 30.0, Vector2(0, -6), 2.5, 5.0, 7.0],        # pont : esprits
	[80, Color(1.0, 0.85, 0.55, 0.7), Vector2(1, 0.1), 15.0, 120.0, 260.0, Vector2(0, 6), 1.5, 3.0, 5.0],     # désert : sable
	[110, Color(1, 1, 1, 0.95), Vector2(0.25, 1), 30.0, 25.0, 60.0, Vector2(0, 8), 2.5, 5.0, 8.0],            # glace : neige
	[70, Color(1.0, 0.55, 0.2, 0.95), Vector2(0, -1), 40.0, 30.0, 70.0, Vector2(0, -14), 2.0, 4.5, 5.0],      # volcan : braises
	[40, Color(0.15, 0.1, 0.25, 0.8), Vector2(-1, 0.1), 20.0, 90.0, 170.0, Vector2(0, 0), 4.0, 7.0, 6.0],     # corbeaux : plumes noires
	[60, Color(1.0, 0.45, 0.35, 0.8), Vector2(0, -1), 60.0, 10.0, 34.0, Vector2(0, -10), 1.5, 3.5, 6.0],      # château : étincelles
]


func _build_ambient() -> void:
	ambient = CPUParticles2D.new()
	ambient.position = Vector2(px, 300)
	var a: Array = AMBIENCE[mini(idx, AMBIENCE.size() - 1)]
	var scale_n := 0.55 if Game.touch.enabled else 1.0
	ambient.amount = int(float(a[0]) * scale_n)
	ambient.lifetime = float(a[9])
	ambient.preprocess = float(a[9])
	ambient.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	ambient.emission_rect_extents = Vector2(540, 190)
	ambient.direction = a[2]
	ambient.spread = float(a[3])
	ambient.gravity = a[6]
	ambient.initial_velocity_min = float(a[4])
	ambient.initial_velocity_max = float(a[5])
	ambient.scale_amount_min = float(a[7])
	ambient.scale_amount_max = float(a[8])
	ambient.color = a[1]
	ambient.z_index = 5
	add_child(ambient)


# ================================================================ interface
func _build_hud() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	hud = Control.new()
	hud.size = Vector2(960, 540)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(_draw_hud)
	ui.add_child(hud)
	var portrait := Control.new()
	portrait.position = Vector2(20, 76)
	portrait.size = Vector2(72, 72)
	portrait.clip_contents = true
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.draw.connect(func():
		portrait.draw_rect(Rect2(0, 0, 72, 72), Color("5aa0d8"))
		Gfx.knight(portrait, Vector2(34, 118), 0.95, cls, t, 1.0, false, 0.0, Vector2.ONE, false, W)
		portrait.draw_rect(Rect2(0, 0, 72, 72), Gfx.INK, false, 9.0)
		portrait.queue_redraw())
	ui.add_child(portrait)
	var back := Game.make_button("< Carte", 20)
	back.position = Vector2(20, 18)
	back.pressed.connect(_leave)
	ui.add_child(back)
	var title := Game.make_label("Niveau %d — %s" % [idx + 1, pal["name"]], 22, Color.WHITE, true)
	title.position = Vector2(0, 14)
	title.size = Vector2(960, 30)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(title)
	hint_label = Game.make_label("", 15, Color.WHITE, true)
	hint_label.position = Vector2(0, 514)
	hint_label.size = Vector2(960, 24)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui.add_child(hint_label)
	toast = Game.make_label("", 26, Color("ffd23f"), true)
	toast.position = Vector2(0, 128)
	toast.size = Vector2(960, 36)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.visible = false
	ui.add_child(toast)
	banner = Game.make_label("NIVEAU TERMINÉ !", 64, Color("ffd23f"), true)
	banner.position = Vector2(0, 190)
	banner.size = Vector2(960, 80)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.pivot_offset = Vector2(480, 40)
	banner.visible = false
	ui.add_child(banner)
	sub_banner = Game.make_label("", 22, Color.WHITE, true)
	sub_banner.position = Vector2(0, 280)
	sub_banner.size = Vector2(960, 70)
	sub_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_banner.visible = false
	ui.add_child(sub_banner)
	# écran de défaite
	defeat_box = Control.new()
	defeat_box.size = Vector2(960, 540)
	defeat_box.visible = false
	ui.add_child(defeat_box)
	var dl := Game.make_label("VAINCU…", 64, Color("ff6b6b"), true)
	dl.position = Vector2(0, 170)
	dl.size = Vector2(960, 80)
	dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	defeat_box.add_child(dl)
	var retry := Game.make_button("Réessayer", 26, Color("3da83a"))
	retry.position = Vector2(270, 290)
	retry.pressed.connect(func():
		Game.sfx("click")
		Game.goto("res://scenes/level.tscn"))
	defeat_box.add_child(retry)
	var to_map := Game.make_button("Retour à la carte", 26, Color("c9833a"))
	to_map.position = Vector2(500, 290)
	to_map.pressed.connect(func():
		Game.sfx("click")
		Game.save_game()
		Game.last_level = idx
		Game.goto("res://scenes/map.tscn"))
	defeat_box.add_child(to_map)
	gear = Control.new()
	gear.position = Vector2(880, 20)
	gear.size = Vector2(60, 60)
	gear.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	gear.draw.connect(_draw_gear)
	gear.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not Game.modal_open:
			Game.sfx("click")
			modals.open_settings())
	gear.mouse_entered.connect(func(): gear_hover = true)
	gear.mouse_exited.connect(func(): gear_hover = false)
	ui.add_child(gear)


func _toast(msg: String, col: Color = Color("ffd23f")) -> void:
	toast.text = msg
	toast.add_theme_color_override("font_color", col)
	toast.visible = true
	toast_t = 2.8


func _leave() -> void:
	if Game.modal_open or done == 2:
		return
	Game.sfx("click")
	Game.last_level = idx
	Game.save_game()
	Game.goto("res://scenes/map.tscn")


# ================================================================ effets
func _burst(pos: Vector2, col: Color, n: int, speed: float = 260.0, grav: float = 900.0) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.amount = n
	p.lifetime = 0.7
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.gravity = Vector2(0, grav)
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.scale_amount_min = 3.0
	p.scale_amount_max = 7.0
	p.color = col
	p.z_index = 10
	add_child(p)
	p.emitting = true
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)


func _hit_stop(dur: float = 0.06) -> void:
	Engine.time_scale = 0.12
	get_tree().create_timer(dur, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)


func _exit_tree() -> void:
	Game.touch.in_level = false
	Game.save_game()
	Engine.time_scale = 1.0
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _squash(v: Vector2) -> void:
	sq = v
	var tw := create_tween()
	tw.tween_property(self, "sq", Vector2.ONE, 0.22).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _pop(txt: String, x: float, y: float, col: Color = Color.WHITE, size: int = 22) -> void:
	var p := Pop.new()
	p.txt = txt
	p.x = x
	p.y = y
	p.col = col
	p.size = size
	pops.append(p)


func _ring(x: float, y: float, r: float, col: Color) -> void:
	rings.append({"x": x, "y": y, "r": 10.0, "max": r, "col": col})


const ACTOR_K := 0.8


func _depth_scale(y: float) -> float:
	return 0.78 + 0.34 * clampf((y - GY_MIN) / (GY_MAX - GY_MIN), 0.0, 1.0)


# ================================================================ vagues
func _make_waves() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242 + idx * 17
	var boss_kind: String = pal["boss"]
	var end_x := L - (1500.0 if boss_kind != "" else 800.0)
	var n := 5 + int(idx / 2.0)
	var table: Array = Bestiary.SPAWN[mini(idx, Bestiary.SPAWN.size() - 1)]
	for i in range(n):
		var w := Wave.new()
		var frac := float(i) / float(maxi(1, n - 1))
		w.x = lerpf(850.0, end_x, frac)
		# budget de menace : croît avec la zone et la progression dans le niveau
		var budget := 3.2 + float(idx) * 1.0 + frac * (2.5 + float(idx) * 0.3)
		var cap := mini(7, 2 + int(frac * 2.0) + int(idx / 3.0) + (rng.randi() % 2))
		var elites_max := 1 if idx < 7 else 2
		var elites := 0
		var tries := 0
		while w.kinds.size() < cap and tries < 30 and budget > 0.9:
			tries += 1
			var pool: Array = []
			var tw := 0.0
			for ent in table:
				var kd: String = ent[0]
				if frac < float(ent[2]):
					continue
				if Bestiary.ELITES.has(kd) and elites >= elites_max:
					continue
				if float(Bestiary.COST[kd]) > budget + 0.6:
					continue
				pool.append(ent)
				tw += float(ent[1])
			if pool.is_empty():
				break
			var roll := rng.randf() * tw
			var chosen: String = pool[0][0]
			for ent in pool:
				roll -= float(ent[1])
				if roll <= 0.0:
					chosen = ent[0]
					break
			if Bestiary.ELITES.has(chosen):
				elites += 1
			budget -= float(Bestiary.COST[chosen])
			w.kinds.append(chosen)
		if w.kinds.size() < 2:
			w.kinds.append(str(table[0][0]))
		if idx == 0 and i == 0:
			w.kinds = ["slime", "slime"]
		if idx == 0 and i == 2:
			w.kinds = ["slime", "wolf", "wolf"]
		if idx == 0 and i == n - 1:
			w.kinds = ["wolf", "slime", "goblin"]
		waves.append(w)
	if boss_kind != "":
		var b := Wave.new()
		b.x = L - 1250.0
		b.kinds = [boss_kind]
		b.boss = true
		waves.append(b)


func _kind_info(kind: String) -> Dictionary:
	return Data.ENEMIES[kind] if Data.ENEMIES.has(kind) else Bestiary.CREATURES[kind]


func _make(kind: String, x: float, y: float) -> Ent:
	var d: Dictionary = _kind_info(kind)
	var e := Ent.new()
	e.kind = kind
	e.x = clampf(x, 60.0, L - 60.0)
	e.y = clampf(y, GY_MIN, GY_MAX)
	e.maxhp = float(d["hp"]) * (1.0 + float(idx) * 0.12)
	e.hp = e.maxhp
	e.spd = float(d["spd"])
	e.dmg = float(d["dmg"]) * (1.0 + float(idx) * 0.08)
	e.xp = int(float(d["xp"]) * (1.0 + float(idx) * 0.1))
	e.boss = kind == "captain" or kind == "alpha" or kind == "dragon" or kind == "wendigo"
	e.def = float(d.get("def", 0.0))
	e.ph = randf() * 6.0
	e.cd = randf_range(0.5, 1.2)
	e.face = -1.0 if e.x > px else 1.0
	enemies.append(e)
	return e


func _trigger_wave(w: Wave) -> void:
	active = w
	if w.boss:
		lock_min = px - 340.0
		lock_max = px + 340.0
		var bn: String = _kind_info(str(w.kinds[0]))["name"]
		boss_ref = _make(str(w.kinds[0]), px + 560.0, gy)
		_toast("MINI-BOSS : %s !" % bn, Color("ff6b6b"))
		Game.shake = 14.0
		return
	lock_min = maxf(50.0, px - 480.0)
	lock_max = w.x + 260.0
	var i := 0
	for k in w.kinds:
		var side := 1.0
		if wave_i % 3 == 0 and px > 900.0 and i % 2 == 1:
			side = -1.0
		var ex := px + side * (540.0 + float(i) * 70.0 + randf() * 70.0)
		_make(str(k), ex, randf_range(GY_MIN, GY_MAX))
		i += 1


# ================================================================ combat
func _hurt(e: Ent, dmg: float, kb: float = 1.0) -> void:
	if e.dead:
		return
	if e.kind == "noble" and e.aux > 0.5:
		_pop("Esquive", e.x, e.y - 130.0, Color("c8b0ff"), 20)
		return
	combo_n += 1
	combo_t = 2.4
	if combo_n > max_combo:
		max_combo = combo_n
	if combo_n % 10 == 0:
		var bonus_g := combo_n / 2
		Game.gold += bonus_g
		gold_got += bonus_g
		_pop("COMBO x%d  +%d or" % [combo_n, bonus_g], px, gy - 200.0 - jh, Color("ffd23f"), 26)
		Game.sfx("win")
	dmg = maxf(1.0, dmg / (1.0 + e.def / 40.0))
	if e.kind == "dechu" and e.t1 > 0.0:
		dmg = maxf(1.0, dmg * 0.5)
		_pop("Paré", e.x, e.y - 130.0, Color("9fd3ff"), 18)
	e.hp -= dmg
	e.flash = 0.12
	e.shown = 2.5
	if not e.boss and not (e.kind in HEAVY):
		e.stun = 0.22
		e.vx = face * 260.0 * kb
		if e.state == "windup":
			e.state = "walk"
			e.pose = 0.0
	elif e.kind in HEAVY:
		e.x += face * (10.0 if e.kind == "knight" else 5.0)
	Game.sfx("hit")
	Game.shake = 7.0
	_pop(str(int(round(dmg))), e.x + randf_range(-14, 14), e.y - 80.0 * (1.7 if e.boss else 1.0), Color("ffe066"), 24)
	var bc: Color = BLOOD.get(e.kind, Color("7bd35a") if (e.kind == "slime" or e.kind == "goblin" or e.kind == "orc") else (Color("c9ccd8") if e.kind == "wolf" or e.kind == "alpha" else Color("a67aff")))
	_burst(Vector2(e.x, e.y - 34.0), bc, 8)
	if e.hp <= 0.0:
		_kill(e)
	else:
		_hit_stop(0.05)


func _kill(e: Ent) -> void:
	e.dead = true
	kills += 1
	xp_gain += e.xp
	ghosts.append({"kind": e.kind, "x": e.x, "y": e.y, "face": e.face, "ang": e.ang, "t": 0.0})
	var cpos := Vector2(e.x, e.y - 34.0)
	var col := Color("b8f59a") if e.kind == "slime" else Color("e0e4f0")
	_burst(cpos, col, 22, 340.0)
	_burst(cpos, Color("ffe066"), 10, 200.0, 300.0)
	Game.sfx("pop")
	Game.shake = 12.0 if not e.boss else 22.0
	_hit_stop(0.1 if not e.boss else 0.3)
	_pop("+%d XP" % e.xp, e.x, e.y - 100.0, Color("8be9ff"), 20)
	if Game.add_xp(e.xp):
		var lv := Game.hero_level()
		hpmax = float(Game.max_hp())
		hp = hpmax
		_toast("NIVEAU %d ! Vie max +10" % lv, Color("8be9ff"))
		_burst(Vector2(px, gy - 70.0), Color("8be9ff"), 30, 380.0, 400.0)
		Game.sfx("win")
	# butin
	if e.boss:
		boss_dead = true
		var table: Dictionary = Data.BOSS_LOOT[e.kind]
		_drop_weapon(str(table[cls]), e.x, e.y)
		_loot_enemy(e)
		for en in enemies:
			if en != e and not en.dead:
				en.hp = 0.0
				en.dead = true
				_burst(Vector2(en.x, en.y - 34.0), Color("e0e4f0"), 14, 280.0)
		return
	_loot_enemy(e)
	if randf() < 0.1:
		var a := Drop.new()
		a.kind = "apple"
		a.x = e.x
		a.y = e.y
		drops.append(a)


## Butin : chaque ligne de la fiche est un jet indépendant (plusieurs objets possibles, ou aucun).
func _loot_enemy(e: Ent) -> void:
	var tier := Bestiary.tier_of(e.kind)
	for entry in Bestiary.loot_of(e.kind):
		var id := str(entry[0])
		var chance: float = float(entry[1])
		if id != "or" and tier >= 4 and int(Bestiary.MATS[id]["rar"]) >= 3:
			chance *= 1.5            # les élites laissent plus souvent des ressources rares
		if randf() >= chance:
			continue
		var d := Drop.new()
		d.x = e.x + randf_range(-30.0, 30.0)
		d.y = clampf(e.y + randf_range(-10.0, 10.0), GY_MIN, GY_MAX)
		d.h = 30.0 + randf() * 20.0
		d.vh = 260.0 + randf() * 160.0
		d.dx = randf_range(-90.0, 90.0)
		if id == "or":
			d.kind = "gold"
			d.n = int(round(float(randi_range(4, 9)) * float(mini(tier, 4)) * (1.0 + float(idx) * 0.08)))
		else:
			d.kind = "mat"
			d.id = id
			d.n = 2 if (chance >= 0.5 and randf() < 0.3) else 1
		drops.append(d)


func _drink_potion() -> void:
	if potion_cd > 0.0 or hp >= hpmax or done != 0:
		return
	var use := ""
	if Game.mat_count("potion_mineure") > 0 and (hp > hpmax * 0.4 or Game.mat_count("potion_soin") == 0):
		use = "potion_mineure"
	elif Game.mat_count("potion_soin") > 0:
		use = "potion_soin"
	if use == "":
		_pop("Aucune potion", px, gy - 140.0 - jh, Color("a9a7b3"), 20)
		potion_cd = 0.5
		return
	Game.add_mat(use, -1)
	var amt: float = hpmax * float(Bestiary.POTION_HEAL[use])
	hp = minf(hpmax, hp + amt)
	potion_cd = 0.6
	_pop("+%d" % int(amt), px, gy - 140.0 - jh, Color("7bff8a"), 26)
	_burst(Vector2(px, gy - 70.0 - jh), Color("7bff8a"), 14, 260.0, 300.0)
	Game.sfx("win")


func _drop_weapon(id: String, x: float, y: float) -> void:
	var d := Drop.new()
	d.kind = "weapon"
	d.id = id
	d.x = x + randf_range(-20, 20)
	d.y = y
	drops.append(d)
	var tr_: int = int(Data.WEAPONS[id]["tier"])
	_toast("%s a lâché : %s (%s) !" % ["Le boss" if tr_ == 3 else "Un ennemi", Data.WEAPONS[id]["name"], Data.RARITY_NAME[tr_]], Data.RARITY_COL[tr_])


func _hit_hero(raw: float, from_x: float, fx: String = "") -> void:
	if inv > 0.0 or done != 0 or (cast_t >= 0.0 and cast_t < cast_dur):
		return
	var dmg := maxf(1.0, round(raw * 10.0 / (10.0 + float(Game.stat_total("defense")))))
	if guard and jh < 30.0 and (from_x - px) * face > -10.0:
		if parry_t < PARRY_WINDOW:
			_perfect_parry(from_x)
			return
		dmg = maxf(1.0, round(dmg * 0.25))
		hp -= dmg
		inv = 0.45
		hkb = signf(px - from_x) * 140.0
		Game.sfx("click")
		Game.shake = 4.0
		_pop("Bloqué -%d" % int(dmg), px, gy - 150.0 - jh, Color("9fd3ff"), 22)
		_burst(Vector2(px + face * 34.0, gy - 66.0 - jh), Color("cfe8ff"), 8, 220.0)
		if hp <= 0.0:
			hp = 0.0
			done = -1
			done_t = 0.0
			Game.sfx("no")
			_hit_stop(0.2)
			defeat_box.visible = true
		return
	hp -= dmg
	inv = 0.9
	combo_n = 0
	_status(fx, raw)
	hkb = signf(px - from_x) * 380.0
	Game.sfx("no")
	Game.shake = 11.0
	_pop("-%d" % int(dmg), px, gy - 140.0 - jh, Color("ff6b6b"), 26)
	_burst(Vector2(px, gy - 60.0 - jh), Color("ff5a5a"), 12, 300.0)
	if hp <= 0.0:
		hp = 0.0
		done = -1
		done_t = 0.0
		Game.sfx("no")
		_hit_stop(0.2)
		defeat_box.visible = true
	else:
		_hit_stop(0.07)


func _status(fx: String, raw: float) -> void:
	match fx:
		"poison":
			poison_t = 4.0
			poison_dps = maxf(poison_dps, maxf(1.5, raw * 0.45))
			_pop("Empoisonné !", px, gy - 175.0 - jh, Color("a8ff6a"), 20)
		"slow":
			slow_t = 2.5
			_pop("Ralenti !", px, gy - 175.0 - jh, Color("9fd3ff"), 20)
		"root":
			root_t = 2.0
			_pop("Emprisonné !", px, gy - 175.0 - jh, Color("e8e8f0"), 20)
		"stun":
			stun_t = 1.4
			_pop("Étourdi !", px, gy - 175.0 - jh, Color("ffe066"), 20)


func _perfect_parry(from_x: float) -> void:
	inv = 0.4
	parry_fx = 0.3
	counter_t = 1.6
	hkb = signf(px - from_x) * 60.0
	Game.sfx("hit")
	Game.shake = 8.0
	_pop("PARADE !", px, gy - 160.0 - jh, Color("ffd23f"), 30)
	_burst(Vector2(px + face * 36.0, gy - 70.0 - jh), Color("ffe9a0"), 18, 380.0)
	_burst(Vector2(px + face * 36.0, gy - 70.0 - jh), Color.WHITE, 8, 240.0)
	var best: Ent = null
	var bd := 90.0
	for e in enemies:
		if e.dead:
			continue
		var dd := absf(e.x - from_x) + absf(e.y - gy) * 0.5
		if dd < bd:
			bd = dd
			best = e
	if best != null:
		best.stun = 0.75 if best.boss else 1.1
		best.vx = signf(best.x - px) * (90.0 if best.boss else 260.0)
		best.state = "recover"
		best.st = 0.6
		best.pose = 0.0
		best.cd = 1.0
		best.flash = 0.1
	_hit_stop(0.12)


func _attack_hit() -> void:
	var dmg: float = float(W["dmg"]) * (1.0 + Game.power() * 0.12)
	if counter_t > 0.0:
		dmg *= 1.8
		counter_t = 0.0
		_pop("CONTRE !", px + face * 40.0, gy - 120.0 - jh, Color("ff9f43"), 24)
	if alt_mode:
		_alt_hit(dmg)
		return
	var rng_w: float = float(W["rng"])
	if cls == "mage" or cls == "archer":
		var pr := Proj.new()
		pr.x = px + face * 36.0
		pr.y = gy
		pr.h = 54.0 + jh
		pr.vx = face * (780.0 if cls == "mage" else 920.0)
		pr.life = rng_w / absf(pr.vx)
		pr.c = cls
		pr.dmg = dmg
		if not Game.touch.enabled and Time.get_ticks_msec() - mouse_ms < 2500:
			var m := get_global_mouse_position()
			var tt := maxf(absf(m.x - px), 140.0) / absf(pr.vx)
			pr.vy = clampf((clampf(m.y + 40.0, GY_MIN, GY_MAX) - gy) / tt, -320.0, 320.0)
		pr.col = W["col"]
		projs.append(pr)
		return
	for e in enemies:
		if e.dead:
			continue
		var dx := (e.x - px) * face
		var reach := rng_w + (30.0 if e.boss else 0.0)
		if dx > -14.0 and dx < reach and absf(e.y - gy) < 34.0 and not (e.alt > 50.0 and jh < e.alt - 40.0):
			_hurt(e, dmg)


func _alt_hit(dmg: float) -> void:
	match cls:
		"guerrier", "paladin":
			var pr := Proj.new()
			var is_g := cls == "guerrier"
			pr.x = px + face * 30.0
			pr.y = gy
			pr.h = 56.0 + jh
			pr.vx = face * (640.0 if is_g else 500.0)
			pr.life = 3.5
			pr.c = cls
			pr.dmg = dmg * (1.7 if is_g else 1.9)
			pr.col = W["col"]
			pr.boom = true
			pr.out_t = 0.46 if is_g else 0.42
			pr.pierce = 99
			pr.stun = not is_g
			if not Game.touch.enabled and Time.get_ticks_msec() - mouse_ms < 2500:
				var m := get_global_mouse_position()
				pr.vy = clampf((clampf(m.y + 40.0, GY_MIN, GY_MAX) - gy) / pr.out_t, -260.0, 260.0)
			projs.append(pr)
			Game.shake = 4.0
		"mage":
			_alt_hit_melee(dmg * 0.95, 110.0, 280.0)
		"archer":
			_alt_hit_melee(dmg * 0.6, 95.0, 0.0)
			alt2_t = 0.11


func _alt_hit_melee(dmg: float, reach: float, knock: float) -> void:
	var col := Color("9fd0ff") if cls == "mage" else Color("d9f7c0")
	slashes.append({"x": px, "y": gy - jh, "face": face, "t": 0.0, "col": col, "r": reach})
	var any := false
	for e in enemies:
		if e.dead:
			continue
		var dx := (e.x - px) * face
		if dx > -20.0 and dx < reach + (30.0 if e.boss else 0.0) and absf(e.y - gy) < 42.0 and not (e.alt > 50.0 and jh < e.alt - 40.0):
			any = true
			_hurt(e, dmg, 1.1)
			if knock > 0.0 and not e.boss:
				e.vx = face * knock
			_burst(Vector2(e.x, e.y - 50.0), col, 6, 300.0, 200.0)
	if any:
		_hit_stop(0.03)


func _draw_slashes(c: Node2D) -> void:
	for s in slashes:
		var k := float(s["t"]) / 0.2
		var fc: float = s["face"]
		var ctr := Vector2(float(s["x"]) + fc * 10.0, float(s["y"]) - 62.0)
		var rr: float = float(s["r"]) * (0.7 + 0.35 * _eo(k))
		var col: Color = s["col"]
		var pts := PackedVector2Array()
		for i in range(13):
			var a := -1.0 + 2.0 * float(i) / 12.0
			pts.append(ctr + Vector2(cos(a) * rr * fc, sin(a) * rr * 0.75))
		c.draw_polyline(pts, Color(col, 0.55 * (1.0 - k)), 22.0 * (1.0 - k) + 4.0, true)
		c.draw_polyline(pts, Color(1, 1, 1, 0.95 * (1.0 - k)), 7.0 * (1.0 - k) + 1.5, true)


func _sm(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


func _eo(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return 1.0 - pow(1.0 - x, 3.0)


func _special() -> void:
	var info: Dictionary = SPEC[cls]
	spec_cd = float(info["cd"])
	cast_cls = cls
	cast_t = 0.0
	cast_x = px
	cast_y = gy
	cast_hits = []
	cast_stage = 0
	var durs := {"guerrier": [0.7, 1.0], "mage": [0.8, 1.6], "archer": [0.62, 1.0], "paladin": [0.95, 1.75]}
	cast_dur = float(durs[cls][0])
	cast_fx = float(durs[cls][1])
	atk = 0.0
	guard = false
	hkb = 0.0
	Game.sfx("swing")
	_pop(str(info["name"]) + " !", px, gy - 190.0 - jh, Color("ffd23f"), 26)


func _base_dmg() -> float:
	return float(W["dmg"]) * (1.0 + Game.power() * 0.12)


func _flash(col: Color, a: float) -> void:
	flash_col = col
	flash_a = a


func _cast_step(delta: float) -> void:
	var T := cast_t
	match cast_cls:
		"guerrier":
			var hit_at := [0.15, 0.32, 0.5]
			while cast_stage < 3 and T >= float(hit_at[cast_stage]):
				_spin_hit(cast_stage == 2)
				cast_stage += 1
			if T < 0.66 and randf() < delta * 36.0:
				_burst(Vector2(px + randf_range(-90.0, 90.0), gy - 2.0), Color(0.93, 0.85, 0.65, 0.8), 2, 100.0, -20.0)
		"mage":
			if T < 0.5 and randf() < delta * 20.0:
				_burst(Vector2(px + randf_range(-110.0, 110.0), gy - 4.0), Color(0.6, 0.85, 1.0, 0.9), 1, 40.0, -240.0)
			if cast_stage == 0 and T >= 0.5:
				cast_stage = 1
				_release_nova()
		"archer":
			while cast_stage < 5 and T >= 0.3 + float(cast_stage) * 0.06:
				_fire_volley(cast_stage)
				cast_stage += 1
		"paladin":
			if T > 0.3 and T < 1.3 and randf() < delta * 24.0:
				_burst(Vector2(px + randf_range(-70.0, 70.0), gy - 4.0), Color(1.0, 0.92, 0.5, 0.9), 1, 30.0, -300.0)
			if cast_stage == 0 and T >= 0.5:
				cast_stage = 1
				_release_holy()


func _spin_hit(final: bool) -> void:
	var dmg := _base_dmg() * (1.15 if final else 0.7)
	Game.sfx("swing")
	Game.shake = 7.0 if not final else 12.0
	_ring(px, gy, 150.0, Color("ffb070"))
	var any := false
	for e in enemies:
		if not e.dead and absf(e.x - px) < 150.0 + (30.0 if e.boss else 0.0) and absf(e.y - gy) < 70.0:
			any = true
			if final:
				e.vx = signf(e.x - px) * 420.0
			_hurt(e, dmg, 2.0 if final else 0.5)
			_burst(Vector2(e.x, e.y - 50.0), Color("ffd9a0"), 8, 360.0, 200.0)
	if any:
		_hit_stop(0.04)
	if final:
		_flash(Color(1.0, 0.8, 0.5), 0.25)
		punch = 1.0


func _release_nova() -> void:
	var base := _base_dmg()
	Game.sfx("win")
	Game.shake = 18.0
	punch = 1.0
	_flash(Color(0.85, 0.93, 1.0), 0.4)
	_hit_stop(0.08)
	_burst(Vector2(px, gy - 60.0), Color("ffb347"), 46, 640.0, 120.0)
	_burst(Vector2(px, gy - 60.0), Color("fff2a8"), 24, 420.0, 40.0)
	for e in enemies:
		if not e.dead and absf(e.x - px) < 240.0 and absf(e.y - gy) < 95.0:
			cast_hits.append(Vector2(e.x, e.y))
			_hurt(e, base * 2.0, 1.4)
			if not e.boss:
				e.stun = 1.0


func _fire_volley(i: int) -> void:
	var rng_w: float = float(W["rng"])
	var pr := Proj.new()
	pr.x = px + face * 40.0
	pr.y = clampf(gy + float(i - 2) * 6.0, GY_MIN, GY_MAX)
	pr.h = 66.0 + jh
	pr.vx = face * 960.0
	pr.vy = float(i - 2) * 80.0
	pr.life = rng_w / 960.0
	pr.c = "archer"
	pr.dmg = _base_dmg() * 0.9
	pr.col = W["col"]
	pr.trail = true
	pr.pierce = 1
	projs.append(pr)
	Game.sfx("swing")
	Game.shake = 3.0
	_burst(Vector2(px + face * 40.0, gy - 70.0), Color("b8ff9a"), 5, 260.0, 60.0)
	if i == 0:
		_ring(px, gy, 110.0, Color("9aff7a"))


func _release_holy() -> void:
	Game.sfx("win")
	Game.shake = 14.0
	punch = 0.8
	_flash(Color(1.0, 0.92, 0.55), 0.35)
	_hit_stop(0.07)
	var amt := hpmax * 0.18
	hp = minf(hpmax, hp + amt)
	_pop("+%d" % int(amt), px, gy - 150.0 - jh, Color("7bff8a"), 26)
	_burst(Vector2(px, gy - 80.0), Color("ffe27a"), 40, 460.0, 160.0)
	_burst(Vector2(px, gy - 80.0), Color("7bff8a"), 16, 220.0, -120.0)
	var base := _base_dmg()
	for e in enemies:
		if not e.dead and absf(e.x - px) < 220.0 and absf(e.y - gy) < 95.0:
			e.vx = signf(e.x - px) * 540.0
			_hurt(e, base * 1.1, 2.2)
			if not e.boss:
				e.stun = 0.8


func _cast_pose() -> Array:
	var T := cast_t
	var a := 0.0
	var sqv := Vector2.ONE
	var f := face
	var l := 0.0
	match cast_cls:
		"guerrier":
			var u := clampf(T / 0.62, 0.0, 1.0)
			var ang := TAU * 3.0 * (1.0 - pow(1.0 - u, 2.0))
			var cx := cos(ang)
			sqv = Vector2(maxf(absf(cx), 0.3), 1.0)
			f = face * (1.0 if cx >= 0.0 else -1.0)
			a = 0.5 if T < 0.66 else 0.0
			l = 14.0 * sin(PI * u)
		"mage":
			l = 30.0 * _sm(T / 0.45)
			if T > 0.62:
				l *= clampf(1.0 - (T - 0.62) / 0.23, 0.0, 1.0)
			a = 0.1 if T < 0.5 else (0.45 if T < 0.75 else 0.0)
		"archer":
			a = 0.1 if T < 0.3 else (0.5 if T < 0.6 else 0.0)
		"paladin":
			l = 12.0 * _sm(T / 0.4)
			if T > 0.55:
				l *= clampf(1.0 - (T - 0.55) / 0.3, 0.0, 1.0)
			a = 0.1 if T < 0.5 else (0.5 if T < 0.85 else 0.0)
	return [a, sqv, f, l]


# ---------------------------------------------------------------- effets visuels des capacités
func _ell(c: Node2D, ctr: Vector2, rx: float, ry: float, col: Color, w: float, a0: float = 0.0, a1: float = TAU, n: int = 36) -> void:
	var pts := PackedVector2Array()
	for i in range(n + 1):
		var a := a0 + (a1 - a0) * float(i) / float(n)
		pts.append(ctr + Vector2(cos(a) * rx, sin(a) * ry))
	c.draw_polyline(pts, col, w, true)


func _star4(c: Node2D, p: Vector2, r: float, col: Color, ysq: float = 1.0, rot: float = 0.0) -> void:
	var raw := [Vector2(0, -r), Vector2(r * 0.22, -r * 0.22), Vector2(r, 0), Vector2(r * 0.22, r * 0.22), Vector2(0, r), Vector2(-r * 0.22, r * 0.22), Vector2(-r, 0), Vector2(-r * 0.22, -r * 0.22)]
	var pts := PackedVector2Array()
	for v in raw:
		var q: Vector2 = (v as Vector2).rotated(rot)
		pts.append(p + Vector2(q.x, q.y * ysq))
	c.draw_colored_polygon(pts, col)


func _glow(c: Node2D, p: Vector2, r: float, col: Color) -> void:
	for i in range(5):
		c.draw_circle(p, r * (1.0 - float(i) * 0.18), Color(col, col.a * 0.22))


func _feather(c: Node2D, base: Vector2, dir: Vector2, L: float, W2: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var ang := dir.angle()
	for i in range(14):
		var a := TAU * float(i) / 14.0
		var v := Vector2((cos(a) * 0.5 + 0.5) * L, sin(a) * W2 * (1.0 - 0.35 * (cos(a) * 0.5 + 0.5)))
		pts.append(base + v.rotated(ang))
	c.draw_colored_polygon(pts, col)
	c.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.45, 0.4, 0.3, col.a), 2.0, true)


func _draw_cast(c: Node2D, layer: int) -> void:
	if cast_t < 0.0:
		return
	var T := cast_t
	var ds := _depth_scale(gy) * ACTOR_K
	match cast_cls:
		"guerrier": _fx_spin(c, layer, T, ds)
		"mage": _fx_nova(c, layer, T, ds)
		"archer": _fx_volley(c, layer, T, ds)
		"paladin": _fx_holy(c, layer, T, ds)


func _fx_spin(c: Node2D, layer: int, T: float, ds: float) -> void:
	var lift: float = _cast_pose()[3]
	var B := Vector2(px, gy - 58.0 * ds - lift)
	var u := clampf(T / 0.62, 0.0, 1.0)
	var ang := TAU * 3.0 * (1.0 - pow(1.0 - u, 2.0))
	var fade := 1.0 if T < 0.62 else maxf(0.0, 1.0 - (T - 0.62) / 0.22)
	if fade > 0.0:
		for k in range(2):
			var head := ang + float(k) * PI
			var n := 20
			var prev := B + Vector2(cos(head) * 112.0 * ds, sin(head) * 36.0 * ds)
			for i in range(1, n + 1):
				var f := float(i) / float(n)
				var a := head - 2.1 * f
				var p2 := B + Vector2(cos(a) * 112.0 * ds, sin(a) * 36.0 * ds)
				var front := sin(a) > 0.0
				if (layer == 1) == front:
					var al := pow(1.0 - f, 1.6) * fade
					c.draw_line(prev, p2, Color(1.0, 0.45, 0.12, al * 0.6), (46.0 * (1.0 - f) + 8.0) * ds, true)
					c.draw_line(prev, p2, Color(1.0, 0.8, 0.35, al * 0.9), (30.0 * (1.0 - f) + 4.0) * ds, true)
					c.draw_line(prev, p2, Color(1.0, 1.0, 0.92, al), (15.0 * (1.0 - f) + 2.0) * ds, true)
				prev = p2
			if layer == 1:
				var tip := B + Vector2(cos(head) * 112.0 * ds, sin(head) * 36.0 * ds)
				_star4(c, tip, 26.0 * fade, Color(1, 1, 0.9, fade), 1.0, head * 2.0)
	if layer == 0:
		if fade > 0.0:
			c.draw_colored_polygon(Gfx.ellipse_pts(B, 118.0 * ds, 40.0 * ds, 30), Color(1.0, 0.6, 0.2, 0.2 * fade))
		var gc := Vector2(px, gy)
		if fade > 0.0:
			for j in range(3):
				var a0 := ang * 0.6 + float(j) * TAU / 3.0
				_ell(c, gc, (84.0 + 14.0 * float(j)) * ds, (24.0 + 4.0 * float(j)) * ds, Color(0.95, 0.85, 0.6, 0.5 * fade), 5.0, a0, a0 + 1.3, 10)
		var tr := (T - 0.5) / 0.5
		if tr > 0.0 and tr < 1.0:
			var r := 175.0 * _eo(tr) * ds
			var gc2 := Vector2(cast_x, cast_y)
			_ell(c, gc2, r, r * 0.3, Color(1.0, 0.6, 0.25, 1.0 - tr), 14.0 * (1.0 - tr) + 2.0, 0.0, TAU, 40)
			_ell(c, gc2, r, r * 0.3, Color(1.0, 1.0, 0.85, 1.0 - tr), 5.0 * (1.0 - tr) + 1.0, 0.0, TAU, 40)
	else:
		for ht in [0.15, 0.32, 0.5]:
			var d := T - float(ht)
			if d >= 0.0 and d < 0.14:
				var k := d / 0.14
				_star4(c, B, 90.0 * (1.0 - k * 0.4), Color(1.0, 0.95, 0.75, 1.0 - k), 0.8, ang)
				for q in range(10):
					var qa := float(q) * TAU / 10.0 + float(ht) * 9.0
					var qd := Vector2(cos(qa), sin(qa) * 0.6)
					c.draw_line(B + qd * (40.0 + k * 40.0), B + qd * (70.0 + k * 90.0), Color(1.0, 0.85, 0.5, 1.0 - k), 3.0, true)


func _fx_nova(c: Node2D, layer: int, T: float, ds: float) -> void:
	var C := Vector2(cast_x, cast_y)
	var lift: float = _cast_pose()[3]
	var O := Vector2(px + face * 26.0 * ds, gy - 100.0 * ds - lift)
	var ca := _sm(T / 0.3) * (1.0 if T < 0.9 else clampf(1.0 - (T - 0.9) / 0.5, 0.0, 1.0))
	if layer == 0 and ca > 0.0:
		var R := 175.0 * ds * (0.6 + 0.4 * _sm(T / 0.35))
		var rot := T * 2.2
		c.draw_colored_polygon(Gfx.ellipse_pts(C, R, R * 0.32, 36), Color(0.3, 0.5, 1.0, 0.3 * ca))
		_ell(c, C, R, R * 0.32, Color(0.4, 0.7, 1.0, ca * 0.5), 16.0)
		_ell(c, C, R, R * 0.32, Color(0.75, 0.92, 1.0, ca), 6.0)
		_ell(c, C, R * 0.82, R * 0.26, Color(0.9, 0.97, 1.0, ca * 0.9), 4.0)
		var hpt: Array = []
		for k in range(6):
			var a := rot + float(k) * TAU / 6.0
			hpt.append(C + Vector2(cos(a) * R * 0.82, sin(a) * R * 0.26))
		for k in range(6):
			c.draw_line(hpt[k], hpt[(k + 2) % 6], Color(0.8, 0.95, 1.0, ca), 4.5, true)
		for k in range(10):
			var a := -rot * 1.3 + float(k) * TAU / 10.0
			_star4(c, C + Vector2(cos(a) * R * 0.92, sin(a) * R * 0.3), 11.0 * ds, Color(1, 1, 1, ca), 0.5)
	if layer == 1 and T < 0.62:
		if T < 0.5:
			for i in range(18):
				var ph := fposmod(T * 1.7 + float(i) * 0.0556, 1.0)
				var a := float(i) * 2.4 + T * 5.0
				var r := (1.0 - ph) * 150.0 * ds
				var mp := O + Vector2(cos(a) * r, sin(a) * r * 0.6)
				var mp2 := O + Vector2(cos(a - 0.3) * (r + 10.0), sin(a - 0.3) * (r + 10.0) * 0.6)
				c.draw_line(mp2, mp, Color(0.6, 0.85, 1.0, ph * 0.7), 2.0 + 2.0 * ph, true)
				c.draw_circle(mp, 2.0 + 3.0 * ph, Color(1, 1, 1, ph))
			var u := T / 0.5
			var orr := 4.0 + 22.0 * pow(u, 1.5)
			_glow(c, O, orr * 1.8, Color(0.5, 0.75, 1.0, 0.8))
			c.draw_circle(O, orr, Color(0.75, 0.9, 1.0))
			c.draw_circle(O, orr * 0.55, Color.WHITE)
			_star4(c, O, orr * 2.2, Color(1, 1, 1, 0.8 * u), 1.0, T * 4.0)
		else:
			var k := (T - 0.5) / 0.12
			_glow(c, O, 40.0 + 80.0 * k, Color(1.0, 0.95, 0.8, 0.9 * (1.0 - k)))
	if T >= 0.5:
		var tr := T - 0.5
		var k := clampf(tr / 0.42, 0.0, 1.0)
		var r := 300.0 * _eo(k)
		var al := clampf(1.0 - tr / 0.6, 0.0, 1.0)
		if layer == 0 and al > 0.0:
			c.draw_colored_polygon(Gfx.ellipse_pts(C + Vector2(0, -r * 0.1), r * 0.9, r * 0.5, 36), Color(1.0, 0.55, 0.15, 0.5 * al))
			_ell(c, C, r, r * 0.32, Color(1.0, 0.45, 0.1, al * 0.7), 34.0 * (1.0 - k) + 6.0)
			_ell(c, C, r, r * 0.32, Color(1.0, 0.85, 0.3, al), 18.0 * (1.0 - k) + 4.0)
			_ell(c, C, r, r * 0.32, Color(1, 1, 1, al), 4.0 * (1.0 - k) + 1.5)
		if layer == 1:
			var pk := clampf(tr / 0.55, 0.0, 1.0)
			if pk < 1.0:
				var P0 := C + Vector2(0, -14)
				var r1 := 30.0 + 290.0 * _eo(clampf(tr / 0.35, 0.0, 1.0))
				for i in range(14):
					var a := float(i) * TAU / 14.0 + 0.2
					var dir := Vector2(cos(a), sin(a) * 0.55)
					var perp := Vector2(-dir.y, dir.x).normalized() * 26.0 * (1.0 - pk)
					var base := P0 + dir * 30.0
					var tip := P0 + dir * r1
					var col := Color(1.0, 0.55, 0.15, 0.85 * (1.0 - pk)) if i % 2 == 0 else Color(1.0, 0.9, 0.35, 0.85 * (1.0 - pk))
					c.draw_colored_polygon(PackedVector2Array([base + perp, tip, base - perp]), col)
				for i in range(20):
					var a := float(i) * TAU / 20.0
					var dir := Vector2(cos(a), sin(a) * 0.6)
					c.draw_line(P0 + dir * (50.0 + 80.0 * k), P0 + dir * (90.0 + 250.0 * k), Color(1, 1, 1, 0.6 * (1.0 - pk)), 2.5, true)
			for hp in cast_hits:
				var kk := clampf(tr / 0.8, 0.0, 1.0)
				if kk < 1.0:
					var hh := 200.0 * sin(PI * pow(kk, 0.7))
					var ww := 40.0 * (1.0 - kk * 0.5)
					var wob := sin(t * 40.0) * 5.0
					var hv: Vector2 = hp
					for layer_i in range(3):
						var sc := 1.0 - float(layer_i) * 0.3
						var cols: Array = [Color(1.0, 0.45, 0.1, 0.8), Color(1.0, 0.8, 0.25, 0.9), Color(1.0, 1.0, 0.9, 0.95)]
						var colf: Color = cols[layer_i]
						c.draw_colored_polygon(PackedVector2Array([hv + Vector2(-ww * sc, 0), hv + Vector2(-ww * 0.6 * sc, -hh * 0.5 * sc), hv + Vector2(wob * sc, -hh * sc), hv + Vector2(ww * 0.6 * sc, -hh * 0.5 * sc), hv + Vector2(ww * sc, 0)]), colf)


func _fx_volley(c: Node2D, layer: int, T: float, ds: float) -> void:
	var Bp := Vector2(px + face * 34.0 * ds, gy - 78.0 * ds)
	var C := Vector2(cast_x, cast_y)
	var ca := _sm(T / 0.2) * (1.0 - _sm((T - 0.6) / 0.35))
	if layer == 0 and ca > 0.0:
		var R := 105.0 * ds
		c.draw_colored_polygon(Gfx.ellipse_pts(C, R, R * 0.32, 28), Color(0.4, 1.0, 0.45, 0.26 * ca))
		_ell(c, C, R, R * 0.32, Color(0.5, 1.0, 0.5, ca * 0.5), 12.0)
		_ell(c, C, R, R * 0.32, Color(0.7, 1.0, 0.65, ca), 5.0)
		_ell(c, C, R * 0.6, R * 0.19, Color(0.85, 1.0, 0.8, ca * 0.8), 2.5)
		for k in range(3):
			var a := T * 4.0 + float(k) * TAU / 3.0
			_star4(c, C + Vector2(cos(a) * R, sin(a) * R * 0.32), 6.0, Color(1, 1, 1, ca), 0.6)
	if layer == 1:
		if T < 0.3:
			var inn := clampf(T / 0.1, 0.0, 1.0)
			for i in range(12):
				var a := float(i) * 0.5236 + 0.2
				var ph := fposmod(T * 3.4 + float(i) * 0.083, 1.0)
				var r0 := (1.0 - ph) * 170.0 + 18.0
				var dir := Vector2(cos(a), sin(a) * 0.8)
				c.draw_line(Bp + dir * r0, Bp + dir * (r0 + 28.0), Color(0.7, 1.0, 0.6, ph * inn), 2.5, true)
			_glow(c, Bp, 28.0 + 8.0 * sin(T * 40.0) + 50.0 * T, Color(0.6, 1.0, 0.5, 0.85))
			_star4(c, Bp, 14.0 + 70.0 * T, Color(0.9, 1.0, 0.85, 0.9), 1.0, T * 6.0)
		if T > 0.3 and T < 0.8:
			var ck := (T - 0.3) / 0.5
			for i in range(5):
				var dv := Vector2(face * 960.0, float(i - 2) * 80.0).normalized()
				var ln := 460.0 * _eo(ck * 1.4)
				var st := Bp + dv * (40.0 + 300.0 * ck)
				var en := Bp + dv * maxf(ln, 60.0)
				if st.distance_to(Bp) < en.distance_to(Bp):
					c.draw_line(st, en, Color(0.55, 1.0, 0.45, 0.35 * (1.0 - ck)), 14.0 * (1.0 - ck) + 3.0, true)
					c.draw_line(st, en, Color(0.95, 1.0, 0.85, 0.8 * (1.0 - ck)), 4.0 * (1.0 - ck) + 1.0, true)
		for i in range(5):
			var ti := 0.3 + float(i) * 0.06
			var d := T - ti
			if d >= 0.0 and d < 0.2:
				var k := d / 0.2
				_star4(c, Bp + Vector2(face * 12.0, 0), 64.0 * (1.0 - k), Color(0.9, 1.0, 0.8, 1.0 - k), 0.55, 0.0)
				c.draw_arc(Bp, 10.0 + 44.0 * k, 0.0, TAU, 20, Color(0.7, 1.0, 0.6, 1.0 - k), 3.0 * (1.0 - k) + 1.0, true)


func _fx_holy(c: Node2D, layer: int, T: float, ds: float) -> void:
	var C := Vector2(cast_x, cast_y)
	var lift: float = _cast_pose()[3]
	var ca := _sm(T / 0.3) * (1.0 if T < 1.1 else clampf(1.0 - (T - 1.1) / 0.5, 0.0, 1.0))
	var beam := _sm((T - 0.25) / 0.25) * (1.0 - _sm((T - 0.9) / 0.35))
	var wa := _sm((T - 0.35) / 0.25) * (1.0 - _sm((T - 1.1) / 0.3))
	if layer == 0:
		if ca > 0.0:
			var R := 170.0 * ds * (0.6 + 0.4 * _sm(T / 0.35))
			var rot := T * 1.4
			c.draw_colored_polygon(Gfx.ellipse_pts(C, R, R * 0.32, 36), Color(1.0, 0.85, 0.3, 0.32 * ca))
			_ell(c, C, R, R * 0.32, Color(1.0, 0.8, 0.3, ca * 0.5), 16.0)
			_ell(c, C, R, R * 0.32, Color(1.0, 0.92, 0.55, ca), 6.0)
			_ell(c, C, R * 0.78, R * 0.25, Color(1.0, 0.97, 0.75, ca * 0.8), 3.0)
			c.draw_line(C + Vector2(-R * 0.78, 0), C + Vector2(R * 0.78, 0), Color(1.0, 0.95, 0.6, ca * 0.8), 3.0, true)
			c.draw_line(C + Vector2(0, -R * 0.25), C + Vector2(0, R * 0.25), Color(1.0, 0.95, 0.6, ca * 0.8), 3.0, true)
			for k in range(8):
				var a := rot + float(k) * TAU / 8.0
				var pp := C + Vector2(cos(a) * R * 0.9, sin(a) * R * 0.29)
				c.draw_rect(Rect2(pp + Vector2(-2.5, -8), Vector2(5, 16)), Color(1, 1, 0.85, ca))
				c.draw_rect(Rect2(pp + Vector2(-8, -2.5), Vector2(16, 5)), Color(1, 1, 0.85, ca))
		if beam > 0.0:
			var bw := 120.0 * ds * beam
			var top := gy - 520.0
			c.draw_rect(Rect2(px - bw * 0.5, top, bw, gy - top), Color(1.0, 0.9, 0.5, 0.3))
			c.draw_rect(Rect2(px - bw * 0.32, top, bw * 0.64, gy - top), Color(1.0, 0.95, 0.65, 0.4))
			c.draw_rect(Rect2(px - bw * 0.14, top, bw * 0.28, gy - top), Color(1, 1, 1, 0.8))
			c.draw_colored_polygon(Gfx.ellipse_pts(Vector2(px, gy), bw * 0.9, bw * 0.28, 24), Color(1.0, 0.95, 0.6, 0.45))
		if wa > 0.0:
			var flap := 0.85 + 0.15 * sin(T * 9.0)
			for side in [-1.0, 1.0]:
				var sh := Vector2(px + float(side) * 8.0 * ds, gy - 100.0 * ds - lift)
				for i in range(5):
					var phi := -PI / 2.0 + float(side) * (0.4 + float(i) * 0.32 * flap)
					var L := (140.0 - float(i) * 16.0) * ds * (0.5 + 0.5 * wa)
					_feather(c, sh, Vector2(cos(phi), sin(phi)), L, 19.0 * ds, Color(1.0, 0.99, 0.95, 0.92 * wa))
	else:
		if T > 0.2:
			var ha := _sm((T - 0.2) / 0.3) * (1.0 - _sm((T - 1.2) / 0.4))
			var H := Vector2(px, gy - 152.0 * ds - lift)
			_ell(c, H, 34.0 * ds, 11.0 * ds, Color(1.0, 0.85, 0.3, 0.55 * ha), 14.0)
			_ell(c, H, 34.0 * ds, 11.0 * ds, Color(1.0, 0.97, 0.7, ha), 6.0)
		if T > 0.25 and T < 1.45:
			for i in range(22):
				var ph := fposmod(T * 0.9 + float(i) * 0.045, 1.0)
				var ox := sin(float(i) * 7.3) * 58.0 * ds + sin(T * 3.0 + float(i)) * 6.0
				var p := Vector2(px + ox, gy - ph * 270.0 * ds)
				_star4(c, p, (3.0 + 4.0 * sin(ph * PI)) * ds, Color(1.0, 0.95, 0.6, sin(ph * PI) * clampf(beam + 0.2, 0.0, 1.0)))
		if T >= 0.5:
			var tr := T - 0.5
			var k := clampf(tr / 0.5, 0.0, 1.0)
			var al := clampf(1.0 - tr / 0.7, 0.0, 1.0)
			if al > 0.0:
				for ri in range(2):
					var r := (235.0 - float(ri) * 70.0) * _eo(clampf(tr / (0.5 + float(ri) * 0.1), 0.0, 1.0)) * ds
					_ell(c, C, r, r * 0.3, Color(1.0, 0.88, 0.4, al * 0.55), 16.0 * (1.0 - k) + 3.0)
					_ell(c, C, r, r * 0.3, Color(1, 1, 0.9, al), 5.0 * (1.0 - k) + 1.5)
				var rr := 235.0 * _eo(k) * ds
				for q in range(10):
					var a := float(q) * TAU / 10.0 + tr * 0.8
					var pp := C + Vector2(cos(a) * rr, sin(a) * rr * 0.3 - 8.0)
					c.draw_rect(Rect2(pp + Vector2(-4, -15), Vector2(8, 30)), Color(1, 1, 0.85, al))
					c.draw_rect(Rect2(pp + Vector2(-15, -4), Vector2(30, 8)), Color(1, 1, 0.85, al))
			var hk := clampf(tr / 0.9, 0.0, 1.0)
			if hk < 1.0:
				for q in range(7):
					var qa := float(q) * 0.9
					var qp := Vector2(px + sin(qa * 3.0) * 38.0 * ds, gy - 30.0 * ds - hk * 150.0 * ds - float(q) * 5.0)
					var gcol := Color(0.45, 1.0, 0.55, 1.0 - hk)
					c.draw_rect(Rect2(qp + Vector2(-2.5, -8), Vector2(5, 16)), gcol)
					c.draw_rect(Rect2(qp + Vector2(-8, -2.5), Vector2(16, 5)), gcol)


func _hit_r(e: Ent) -> float:
	if e.boss:
		return 70.0
	if e.kind == "orc" or e.kind == "troll" or e.kind == "golem" or e.kind == "abomination" or e.kind == "bourreau":
		return 58.0
	if e.kind == "araignee":
		return 50.0
	return 44.0 if e.kind == "wolf" else (34.0 if e.kind == "goblin" else 36.0)


# ================================================================ boucle
func _process(delta: float) -> void:
	t += delta
	Game.shake = maxf(0.0, Game.shake - delta * 30.0)
	if not Game.modal_open:
		_update(delta)
	actors.queue_redraw()
	hud.queue_redraw()
	gear.queue_redraw()
	cam_look = lerpf(cam_look, face * 70.0, 1.6 * delta)
	cam.position = Vector2(px + cam_look, 270)
	cam.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * Game.shake
	cam.zoom = Vector2.ONE * (1.0 + 0.045 * _sm(punch))
	light.position = Vector2(px, gy - 62.0 - jh)
	ambient.position.x = px
	cloud_layer.motion_offset.x -= delta * 6.0
	if toast.visible:
		toast_t -= delta
		toast.modulate.a = clampf(toast_t / 0.6, 0.0, 1.0)
		if toast_t <= 0.0:
			toast.visible = false
	hint_label.visible = not Game.touch.enabled
	hint_label.text = "%s%s%s%s bouger · %s saut · clic g. attaque · %s parer · clic d./%s spécial · %s/Maj+clic alt." % [Game.key_label("left"), Game.key_label("right"), Game.key_label("up"), Game.key_label("down"), Game.key_label("jump"), Game.key_label("parry"), Game.key_label("special"), Game.key_label("alt")]


func _update(delta: float) -> void:
	if Game.pressed("back"):
		_leave()
		return
	hp_show = move_toward(hp_show, hp, 90.0 * delta)
	combo_t = maxf(0.0, combo_t - delta)
	for sl in slashes:
		sl["t"] = float(sl["t"]) + delta
	slashes = slashes.filter(func(sl): return float(sl["t"]) < 0.2)
	if combo_t <= 0.0:
		combo_n = 0
	intro_t = maxf(0.0, intro_t - delta)
	for g in ghosts:
		g["t"] = float(g["t"]) + delta
	ghosts = ghosts.filter(func(g): return float(g["t"]) < 0.42)
	inv = maxf(0.0, inv - delta)
	go_t += delta
	var casting := cast_t >= 0.0 and cast_t < cast_dur
	var alive_ctl := done == 0 and stun_t <= 0.0 and not casting
	flash_a = maxf(0.0, flash_a - delta * 2.2)
	punch = maxf(0.0, punch - delta * 3.2)
	if cast_t >= 0.0:
		if done != 0:
			cast_t = -1.0
		else:
			cast_t += delta
			_cast_step(delta)
			if cast_t >= cast_fx:
				cast_t = -1.0
	Game.touch.in_level = done == 0
	_update_status(delta)
	var mv := 0.0
	var mz := 0.0
	if alive_ctl:
		if Game.held("left"):
			mv -= 1.0
		if Game.held("right"):
			mv += 1.0
		if Game.held("up"):
			mz -= 1.0
		if Game.held("down"):
			mz += 1.0
	parry_cd = maxf(0.0, parry_cd - delta)
	potion_cd = maxf(0.0, potion_cd - delta)
	if Game.pressed("potion") and alive_ctl:
		_drink_potion()
	parry_fx = maxf(0.0, parry_fx - delta)
	counter_t = maxf(0.0, counter_t - delta)
	if alive_ctl and Game.held("parry") and atk == 0.0 and jh == 0.0 and parry_cd <= 0.0:
		if not guard:
			guard = true
			parry_t = 0.0
			Game.sfx("swing")
		else:
			parry_t += delta
	elif guard:
		guard = false
		parry_cd = 0.3
	guard_k = move_toward(guard_k, 1.0 if guard else 0.0, 9.0 * delta)
	var sp: float = float(Game.stat_total("vitesse")) * 40.0 + 170.0
	if guard:
		sp *= 0.4
	if slow_t > 0.0:
		sp *= 0.55
	if root_t > 0.0:
		sp = 0.0
	px += mv * sp * delta + hkb * delta
	hkb = move_toward(hkb, 0.0, 1500.0 * delta)
	gy = clampf(gy + mz * sp * 0.62 * delta, GY_MIN, GY_MAX)
	if mv != 0.0 and not guard:
		face = mv
	var mouse_on := not Game.touch.enabled and Time.get_ticks_msec() - mouse_ms < 2500
	if mouse_on and not guard and alive_ctl:
		var aim_x := get_global_mouse_position().x
		if absf(aim_x - px) > 16.0:
			face = signf(aim_x - px)
	px = clampf(px, lock_min, minf(lock_max, L - 50.0))
	if (mv != 0.0 or mz != 0.0) and jh == 0.0 and alive_ctl:
		dust_t -= delta
		if dust_t <= 0.0:
			dust_t = 0.16
			_burst(Vector2(px - face * 14.0, gy - 2.0), Color(0.9, 0.85, 0.7, 0.8), 3, 60.0, -40.0)
	# saut
	if Game.pressed("jump") and jh == 0.0 and alive_ctl and root_t <= 0.0:
		vy = 640.0
		Game.sfx("jump")
		_squash(Vector2(0.8, 1.25))
		_burst(Vector2(px, gy - 2.0), Color(0.9, 0.85, 0.7, 0.8), 6, 120.0, -60.0)
	if jh > 0.0 or vy > 0.0:
		vy -= 1800.0 * delta
		jh += vy * delta
		was_air = true
		if jh <= 0.0:
			jh = 0.0
			vy = 0.0
	if was_air and jh == 0.0:
		was_air = false
		_squash(Vector2(1.3, 0.72))
		_burst(Vector2(px, gy - 2.0), Color(0.9, 0.85, 0.7, 0.8), 8, 150.0, -80.0)
	# attaque
	var swing_t: float = float(W["spd"]) * (1.0 - 0.025 * float(Game.stat_total("vitesse")))
	spec_cd = maxf(0.0, spec_cd - delta)
	spec_fx = maxf(0.0, spec_fx - delta)
	Game.touch.spec_ratio = spec_cd / float(SPEC[cls]["cd"])
	var want_spec := Game.pressed("special") or special_buf
	special_buf = false
	if want_spec and alive_ctl and not guard and spec_cd <= 0.0 and jh == 0.0:
		_special()
	var want_atk := Game.pressed("attack") or click_buf or (mouse_down and not Game.touch.enabled)
	click_buf = false
	var want_alt := Game.pressed("alt") or alt_buf
	alt_buf = false
	alt_cd = maxf(0.0, alt_cd - delta)
	weapon_out = projs.any(func(pp): return pp.boom)
	var thrower := cls == "guerrier" or cls == "paladin"
	if want_alt and atk == 0.0 and alive_ctl and not guard and alt_cd <= 0.0 and not (thrower and weapon_out):
		atk = 0.001
		swung = false
		alt_mode = true
		alt_cd = float(ALT[cls]["cd"])
		Game.sfx("swing")
	elif want_atk and atk == 0.0 and alive_ctl and not guard and not (thrower and weapon_out):
		atk = 0.001
		swung = false
		alt_mode = false
		Game.sfx("swing")
	if alt2_t >= 0.0:
		alt2_t -= delta
		if alt2_t < 0.0:
			_alt_hit_melee(_base_dmg() * 0.6, 95.0, 0.0)
	if atk > 0.0:
		if alt_mode:
			swing_t = float(ALT[cls]["swing"])
		atk += delta / swing_t
		if not swung and atk > 0.45:
			swung = true
			_attack_hit()
		if atk >= 1.0:
			atk = 0.0
			alt_mode = false
	# projectiles
	for p in projs:
		if p.boom:
			p.age += delta
			if not p.ret and p.age >= p.out_t:
				p.ret = true
				p.hit.clear()
				p.vy = 0.0
				Game.sfx("swing")
			if p.ret:
				var dxp := px - p.x
				p.vx = signf(dxp) * 780.0
				p.y = move_toward(p.y, gy, 500.0 * delta)
				if absf(dxp) < 36.0:
					p.life = 0.0
					Game.sfx("pop")
					_burst(Vector2(px, gy - 70.0), Color(p.col, 0.9), 8, 200.0, 100.0)
		p.x += p.vx * delta
		p.y = clampf(p.y + p.vy * delta, GY_MIN, GY_MAX)
		p.life -= delta
		for e in enemies:
			if not e.dead and absf(e.x - p.x) < _hit_r(e) and absf(e.y - p.y) < 34.0 and not (e.alt > 70.0 and p.h < e.alt * 0.5):
				if p.hit.has(e):
					continue
				_hurt(e, p.dmg, 0.8 if p.boom else 0.6)
				if p.boom and not e.boss:
					e.vx = signf(p.vx) * 220.0
					if p.stun:
						e.stun = 0.7
				if p.pierce > 0:
					p.pierce -= 1
					p.hit.append(e)
					if not p.boom:
						p.dmg *= 0.8
					_burst(Vector2(p.x, p.y - p.h), Color("b8ff9a"), 6, 200.0, 100.0)
				else:
					p.life = 0.0
					break
	_update_eprojs(delta)
	var keep_p: Array[Proj] = []
	for p in projs:
		if p.life > 0.0:
			keep_p.append(p)
	projs = keep_p
	# vagues
	if active == null and wave_i < waves.size() and px >= waves[wave_i].x and done == 0:
		var w := waves[wave_i]
		wave_i += 1
		_trigger_wave(w)
	if active != null:
		var alive_any := false
		for e in enemies:
			if not e.dead:
				alive_any = true
		if not alive_any:
			active = null
			lock_min = 50.0
			lock_max = L - 50.0
			go_t = 0.0
			if not boss_dead:
				_toast("Zone libérée ! Avance vers la droite >>", Color("8be9ff"))
	# ennemis
	for e in enemies:
		if not e.dead:
			_ai(e, delta)
	var keep_e: Array[Ent] = []
	for e in enemies:
		if not e.dead:
			keep_e.append(e)
	enemies = keep_e
	# butin et pommes
	for dr in drops:
		dr.t += delta
		var near := absf(dr.x - px) < 60.0 and absf(dr.y - gy) < 40.0
		if dr.kind == "apple" and near and alive_ctl:
			hp = minf(hpmax, hp + hpmax * 0.25)
			_pop("+%d" % int(hpmax * 0.25), px, gy - 130.0, Color("7bff8a"), 24)
			Game.sfx("pop")
			dr.kind = "gone"
		elif dr.kind == "weapon" and near and alive_ctl and Game.pressed("pick"):
			_pick(dr)
		elif dr.kind == "mat" or dr.kind == "gold":
			if dr.h > 0.0 or dr.vh > 0.0:
				dr.vh -= 1300.0 * delta
				dr.h = maxf(0.0, dr.h + dr.vh * delta)
				dr.x += dr.dx * delta
				if dr.h <= 0.0:
					dr.vh = 0.0
					dr.dx = 0.0
			var dd := Vector2(px - dr.x, gy - dr.y)
			if dr.t > 0.5 and alive_ctl and dd.length() < 170.0:
				dr.x += dd.x * minf(1.0, 6.0 * delta)
				dr.y += dd.y * minf(1.0, 6.0 * delta)
			if dr.t > 0.35 and alive_ctl and absf(dr.x - px) < 46.0 and absf(dr.y - gy) < 36.0:
				_collect(dr)
	var keep_d: Array[Drop] = []
	for dr in drops:
		if dr.kind != "gone":
			keep_d.append(dr)
	drops = keep_d
	# pop-ups
	for p in pops:
		p.t += delta
	var keep_o: Array[Pop] = []
	for p in pops:
		if p.t < 1.0:
			keep_o.append(p)
	pops = keep_o
	for r in rings:
		r["r"] = float(r["r"]) + delta * 520.0
	rings = rings.filter(func(r): return float(r["r"]) < float(r["max"]))
	# fin de niveau
	if done == 0:
		var boss_lvl: bool = pal["boss"] != ""
		if boss_lvl and boss_dead and boss_ref != null:
			_finish()
		elif not boss_lvl and wave_i >= waves.size() and active == null and px > L - 320.0:
			_finish()
	if done == 1:
		done_t += delta
		if done_t > 3.4:
			done = 2
			Game.last_level = idx
			Game.save_game()
			Game.goto("res://scenes/map.tscn")


func _collect(dr: Drop) -> void:
	if dr.kind == "gold":
		Game.gold += dr.n
		gold_got += dr.n
		_pop("+%d or" % dr.n, px, gy - 150.0 - jh, Color("ffd23f"), 20)
		Game.sfx("pop")
	else:
		Game.add_mat(dr.id, dr.n)
		loot_log[dr.id] = int(loot_log.get(dr.id, 0)) + dr.n
		var col := Bestiary.mat_col(dr.id)
		_pop("+%d %s" % [dr.n, Bestiary.mat_name(dr.id)], px, gy - 150.0 - jh, col, 19)
		Game.sfx("pop")
	dr.kind = "gone"


func _pick(dr: Drop) -> void:
	var id := dr.id
	var wn: String = Data.WEAPONS[id]["name"]
	if Game.add_weapon(id):
		weapons_found.append(id)
		_toast("Nouvelle arme : %s ! (ajoutée à l'armurerie)" % wn, Color("ffd23f"))
		Game.sfx("win")
		_burst(Vector2(px, gy - 80.0 - jh), Color("ffd23f"), 26, 360.0, 400.0)
	else:
		Game.add_xp(10)
		_toast("%s : déjà dans l'armurerie (+10 XP)" % wn, Color("8be9ff"))
		Game.sfx("pop")
	dr.kind = "gone"


func _finish() -> void:
	var ak := Cutscene.ambush_kind(idx)
	if ak != "" and not Game.done_levels.has(idx) and done == 0:
		done = 3
		Cutscene.play(self, "ambush", idx, func(): _finish_real())
		return
	_finish_real()


func _finish_real() -> void:
	done = 1
	done_t = 0.0
	Game.sfx("win")
	var first := not Game.done_levels.has(idx)
	if first:
		Game.done_levels.append(idx)
	Game.unlocked = maxi(Game.unlocked, mini(Data.LEVELS.size(), idx + 2))
	var gained := Game.points_free() - pts_before
	if gained > 0:
		Game.new_points = true
	Game.save_game()
	banner.visible = true
	sub_banner.visible = true
	var lines := "Monstres vaincus : %d   ·   XP gagnée : %d" % [kills, xp_gain]
	lines += "\nMeilleur combo : x%d   ·   Or : +%d" % [max_combo, gold_got]
	if not loot_log.is_empty():
		var parts: Array = []
		for k in loot_log:
			parts.append("%d %s" % [loot_log[k], Bestiary.mat_name(str(k))])
		lines += "\nButin : " + ", ".join(parts)
	if gained > 0:
		lines += "\n* Tu as gagné un point d'attribut ! (sur la carte)"
	if idx == Data.LEVELS.size() - 1:
		lines += "\nFin du prototype : la princesse sera sauvée dans la suite !"
	sub_banner.text = lines
	banner.scale = Vector2(0.2, 0.2)
	var tw := create_tween()
	tw.tween_property(banner, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_burst(Vector2(px, gy - 90.0), Color("ffd23f"), 40, 420.0, 500.0)


# ================================================================ intelligence artificielle
func _walk(e: Ent, d: float, stop: float, mul: float = 1.0) -> void:
	var dx := px - e.x
	var dy := gy - e.y
	if absf(dx) > 6.0:
		e.face = signf(dx)
	if absf(dx) > stop:
		e.x += signf(dx) * e.spd * mul * d
	elif absf(dx) < stop - 26.0:
		e.x -= signf(dx) * e.spd * 0.5 * d
	var step := e.spd * 0.6 * d
	e.y = clampf(e.y + clampf(dy, -step, step), GY_MIN, GY_MAX)


func _face_hero(e: Ent) -> void:
	var dx := px - e.x
	if absf(dx) > 6.0:
		e.face = signf(dx)


func _ai(e: Ent, d: float) -> void:
	e.flash = maxf(0.0, e.flash - d)
	e.shown = maxf(0.0, e.shown - d)
	e.cd = maxf(0.0, e.cd - d)
	if e.stun > 0.0:
		e.stun -= d
		e.x += e.vx * d
		e.vx = move_toward(e.vx, 0.0, 1400.0 * d)
		return
	if done != 0:
		return
	match e.kind:
		"slime": _ai_slime(e, d)
		"wolf": _ai_wolf(e, d)
		"knight": _ai_knight(e, d)
		"goblin": _ai_goblin(e, d)
		"orc": _ai_orc(e, d)
		"dechu": _ai_dechu(e, d)
		"troll": _ai_troll(e, d)
		"pestifere": _ai_pestifere(e, d)
		"araignee": _ai_araignee(e, d)
		"demon": _ai_demon(e, d)
		"archer": _ai_archer(e, d)
		"rodeur": _ai_rodeur(e, d)
		"loup_acier": _ai_loup_acier(e, d)
		"bourreau": _ai_bourreau(e, d)
		"harpie": _ai_harpie(e, d)
		"golem": _ai_golem(e, d)
		"noble": _ai_noble(e, d)
		"abomination": _ai_abomination(e, d)
		"captain": _ai_captain(e, d)
		"alpha": _ai_alpha(e, d)
	e.x = clampf(e.x, 40.0, L - 40.0)


func _ai_slime(e: Ent, d: float) -> void:
	_walk(e, d, 30.0)
	if e.cd <= 0.0 and absf(px - e.x) < 48.0 and absf(gy - e.y) < 22.0 and jh < 30.0:
		_hit_hero(e.dmg, e.x)
		e.cd = 1.2


func _ai_wolf(e: Ent, d: float) -> void:
	var dx := px - e.x
	match e.state:
		"walk":
			_walk(e, d, 70.0)
			if e.cd <= 0.0 and absf(dx) < 330.0 and absf(gy - e.y) < 50.0:
				e.state = "windup"
				e.st = 0.42
				e.st0 = 0.42
		"windup":
			_face_hero(e)
			e.pose = 1.0 - e.st / e.st0
			e.y += clampf(gy - e.y, -60.0 * d, 60.0 * d)
			e.st -= d
			if e.st <= 0.0:
				e.state = "strike"
				e.st = 0.3
				e.vx = e.face * 560.0
				e.dealt = false
				e.pose = 0.0
				Game.sfx("swing")
		"strike":
			e.x += e.vx * d
			if not e.dealt and absf(px - e.x) < 46.0 and absf(gy - e.y) < 30.0 and jh < 48.0:
				_hit_hero(e.dmg, e.x)
				e.dealt = true
			e.st -= d
			if e.st <= 0.0:
				e.state = "recover"
				e.st = 0.55
				e.vx = 0.0
		"recover":
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				e.cd = randf_range(0.8, 1.6)


func _ai_knight(e: Ent, d: float) -> void:
	match e.state:
		"walk":
			e.ang = lerpf(e.ang, -0.25, 8.0 * d)
			_walk(e, d, 78.0)
			if e.cd <= 0.0 and absf(px - e.x) < 118.0 and absf(gy - e.y) < 26.0:
				e.state = "windup"
				e.st = 0.55
				e.st0 = 0.55
		"windup":
			_face_hero(e)
			e.ang = lerpf(-0.25, -1.9, 1.0 - e.st / e.st0)
			e.st -= d
			if e.st <= 0.0:
				e.state = "strike"
				e.st = 0.22
				e.st0 = 0.22
				e.dealt = false
				Game.sfx("swing")
		"strike":
			e.ang = lerpf(-1.9, 1.1, 1.0 - e.st / e.st0)
			var fx := (px - e.x) * e.face
			if not e.dealt and fx > -14.0 and fx < 118.0 and absf(gy - e.y) < 30.0 and jh < 52.0:
				_hit_hero(e.dmg, e.x)
				e.dealt = true
			e.st -= d
			if e.st <= 0.0:
				e.state = "recover"
				e.st = 0.7
		"recover":
			e.ang = lerpf(e.ang, -0.25, 5.0 * d)
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				e.cd = randf_range(0.7, 1.4)


func _ai_goblin(e: Ent, d: float) -> void:
	match e.state:
		"walk":
			e.ang = lerpf(e.ang, -0.25, 8.0 * d)
			_walk(e, d, 62.0, 1.15)
			e.y = clampf(e.y + sin(t * 3.0 + e.ph) * 26.0 * d, GY_MIN, GY_MAX)
			if e.cd <= 0.0 and absf(px - e.x) < 88.0 and absf(gy - e.y) < 24.0:
				e.state = "windup"
				e.st = 0.26
				e.st0 = 0.26
		"windup":
			_face_hero(e)
			e.ang = lerpf(-0.25, -1.5, 1.0 - e.st / e.st0)
			e.st -= d
			if e.st <= 0.0:
				e.state = "strike"
				e.st = 0.16
				e.st0 = 0.16
				e.dealt = false
				e.vx = e.face * 240.0
				Game.sfx("swing")
		"strike":
			e.ang = lerpf(-1.5, 1.0, 1.0 - e.st / e.st0)
			e.x += e.vx * d
			var fx := (px - e.x) * e.face
			if not e.dealt and fx > -14.0 and fx < 74.0 and absf(gy - e.y) < 28.0 and jh < 50.0:
				_hit_hero(e.dmg, e.x)
				e.dealt = true
			e.st -= d
			if e.st <= 0.0:
				e.state = "recover"
				e.st = 0.55
				e.vx = 0.0
		"recover":
			e.ang = lerpf(e.ang, -0.25, 6.0 * d)
			e.x -= e.face * 120.0 * d
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				e.cd = randf_range(0.5, 1.1)


func _ai_orc(e: Ent, d: float) -> void:
	match e.state:
		"walk":
			e.ang = lerpf(e.ang, -0.25, 6.0 * d)
			_walk(e, d, 100.0)
			if e.cd <= 0.0 and absf(px - e.x) < 158.0 and absf(gy - e.y) < 28.0:
				e.state = "windup"
				e.st = 0.85
				e.st0 = 0.85
		"windup":
			_face_hero(e)
			e.ang = lerpf(-0.25, -2.2, 1.0 - e.st / e.st0)
			e.st -= d
			if e.st <= 0.0:
				e.state = "strike"
				e.st = 0.24
				e.st0 = 0.24
				e.dealt = false
				Game.sfx("swing")
		"strike":
			e.ang = lerpf(-2.2, 1.2, 1.0 - e.st / e.st0)
			var fx := (px - e.x) * e.face
			if not e.dealt and e.st < e.st0 * 0.6:
				_ring(e.x + e.face * 110.0, e.y, 90.0, Color("d9b070"))
				Game.shake = maxf(Game.shake, 10.0)
				_burst(Vector2(e.x + e.face * 110.0, e.y - 6.0), Color(0.85, 0.75, 0.55, 0.9), 10, 220.0)
				if fx > -14.0 and fx < 158.0 and absf(gy - e.y) < 30.0 and jh < 52.0:
					_hit_hero(e.dmg, e.x)
				e.dealt = true
			e.st -= d
			if e.st <= 0.0:
				e.state = "recover"
				e.st = 1.0
		"recover":
			e.ang = lerpf(e.ang, -0.25, 4.0 * d)
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				e.cd = randf_range(0.9, 1.7)


# ================================================================ bestiaire : IA des créatures
const HEAVY := ["knight", "orc", "troll", "golem", "abomination", "bourreau", "dechu"]
const BLOOD := {"pestifere": Color("a8ff6a"), "rodeur": Color("8be05a"), "araignee": Color("b86ae0"), "troll": Color("8a7a52"), "golem": Color("aab0bc"), "loup_acier": Color("cfd6e0"), "dechu": Color("e8dfc0"), "archer": Color("e8dfc0"), "demon": Color("ff6a3a"), "bourreau": Color("c01830"), "harpie": Color("c8a878"), "noble": Color("b8102a"), "abomination": Color("a0788a")}
const NEW_KINDS := ["dechu", "troll", "pestifere", "araignee", "demon", "archer", "rodeur", "loup_acier", "bourreau", "harpie", "golem", "noble", "abomination"]

# paramètres du cycle de mêlée générique
const MELEE := {
	"dechu": {"stop": 78.0, "trig": 112.0, "wind": 0.5, "strike": 0.22, "rec": 0.7, "a0": -1.8, "a1": 1.1, "reach": 112.0, "cd": [0.8, 1.5]},
	"troll": {"stop": 96.0, "trig": 150.0, "wind": 0.85, "strike": 0.25, "rec": 1.0, "a0": -2.2, "a1": 1.2, "reach": 130.0, "slam": 120.0, "cd": [0.9, 1.7]},
	"araignee": {"stop": 46.0, "trig": 76.0, "wind": 0.22, "strike": 0.14, "rec": 0.4, "a0": -1.2, "a1": 1.0, "reach": 84.0, "cd": [0.4, 1.0], "mul": 1.3},
	"demon": {"stop": 70.0, "trig": 96.0, "wind": 0.28, "strike": 0.16, "rec": 0.45, "a0": -1.4, "a1": 1.0, "reach": 96.0, "cd": [0.5, 1.1], "mul": 1.1},
	"rodeur": {"stop": 64.0, "trig": 92.0, "wind": 0.3, "strike": 0.16, "rec": 0.5, "a0": -1.5, "a1": 1.0, "reach": 92.0, "cd": [0.6, 1.2], "mul": 1.1},
	"bourreau": {"stop": 104.0, "trig": 150.0, "wind": 0.8, "strike": 0.24, "rec": 0.9, "a0": -2.3, "a1": 1.2, "reach": 150.0, "cd": [0.8, 1.6]},
	"golem": {"stop": 100.0, "trig": 150.0, "wind": 0.9, "strike": 0.26, "rec": 1.1, "a0": -2.1, "a1": 1.1, "reach": 142.0, "cd": [0.9, 1.8]},
	"noble": {"stop": 80.0, "trig": 112.0, "wind": 0.3, "strike": 0.14, "rec": 0.45, "a0": -1.4, "a1": 1.2, "reach": 118.0, "cd": [0.5, 1.1], "mul": 1.2, "leech": 0.06},
	"abomination": {"stop": 92.0, "trig": 136.0, "wind": 0.5, "strike": 0.34, "rec": 0.8, "a0": -2.0, "a1": 1.2, "reach": 126.0, "cd": [0.7, 1.4], "hits": [0.25, 0.7]},
}


func _kite_clamp(e: Ent) -> void:
	# les tireurs ne fuient pas hors de portée de la zone verrouillée
	if active != null:
		e.x = clampf(e.x, lock_min - 90.0, lock_max + 90.0)


func _front_hit(e: Ent, reach: float, tol: float = 30.0) -> bool:
	var fx := (px - e.x) * e.face
	return fx > -14.0 and fx < reach and absf(gy - e.y) < tol and jh < 52.0


func _melee(e: Ent, d: float, p: Dictionary) -> void:
	match e.state:
		"walk":
			e.ang = lerpf(e.ang, -0.25, 8.0 * d)
			_walk(e, d, float(p["stop"]), float(p.get("mul", 1.0)))
			if e.cd <= 0.0 and absf(px - e.x) < float(p["trig"]) and absf(gy - e.y) < 28.0:
				e.state = "windup"
				e.st = float(p["wind"])
				e.st0 = e.st
		"windup":
			_face_hero(e)
			e.ang = lerpf(-0.25, float(p["a0"]), 1.0 - e.st / e.st0)
			e.st -= d
			if e.st <= 0.0:
				e.state = "strike"
				e.st = float(p["strike"])
				e.st0 = e.st
				e.combo = 0
				e.dealt = false
				Game.sfx("swing")
		"strike":
			var k := 1.0 - e.st / e.st0
			e.ang = lerpf(float(p["a0"]), float(p["a1"]), k)
			var hits: Array = p.get("hits", [0.35])
			if e.combo < hits.size() and k >= float(hits[e.combo]):
				e.combo += 1
				var mult: float = 1.0 if hits.size() == 1 else 0.6
				if p.has("slam"):
					var sr := float(p["slam"])
					var cx: float = e.x + e.face * sr * 0.75
					_ring(cx, e.y, sr, Color("d9b070"))
					_burst(Vector2(cx, e.y - 6.0), Color(0.85, 0.75, 0.55, 0.9), 10, 220.0)
					Game.shake = maxf(Game.shake, 9.0)
					if absf(px - cx) < sr and absf(gy - e.y) < 34.0 and jh < 52.0:
						_hit_hero(e.dmg, e.x)
				elif _front_hit(e, float(p["reach"])):
					var before := hp
					_hit_hero(e.dmg * mult, e.x, str(p.get("fx", "")))
					if hp < before and p.has("leech"):
						e.hp = minf(e.maxhp, e.hp + e.maxhp * float(p["leech"]))
						_pop("+PV", e.x, e.y - 130.0, Color("ff4d6d"), 20)
			e.st -= d
			if e.st <= 0.0:
				e.state = "recover"
				e.st = float(p["rec"])
		"recover":
			e.ang = lerpf(e.ang, -0.25, 5.0 * d)
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				var cdr: Array = p["cd"]
				e.cd = randf_range(float(cdr[0]), float(cdr[1]))


func _eproj(e: Ent, kind: String, dmg: float, spd: float, h: float, fx: String, dy_off: float = 0.0, life: float = 1.8) -> void:
	var pr := EProj.new()
	pr.kind = kind
	pr.x = e.x + e.face * 36.0
	pr.y = e.y
	pr.h = h
	pr.dmg = dmg
	pr.fx = fx
	var dist := maxf(60.0, absf(px - pr.x))
	pr.vx = e.face * spd
	pr.vy = clampf((gy - e.y) / (dist / spd), -140.0, 140.0) + dy_off
	pr.life = life
	eprojs.append(pr)


func _ai_dechu(e: Ent, d: float) -> void:
	e.t1 = maxf(0.0, e.t1 - d)      # garde active
	e.t2 = maxf(0.0, e.t2 - d)      # recharge de garde
	if e.state == "walk" and e.t1 <= 0.0 and e.t2 <= 0.0 and atk > 0.0 and absf(px - e.x) < 150.0 and randf() < 0.04:
		e.t1 = 1.6
		e.t2 = 4.0
	e.aux = move_toward(e.aux, 1.0 if e.t1 > 0.0 else 0.0, 8.0 * d)
	if e.t1 > 0.0 and e.state == "walk":
		_face_hero(e)
		return
	_melee(e, d, MELEE["dechu"])


func _ai_troll(e: Ent, d: float) -> void:
	_melee(e, d, MELEE["troll"])


func _ai_golem(e: Ent, d: float) -> void:
	# alterne coup de poing et onde de choc (on l'esquive en sautant)
	match e.state:
		"wave":
			_face_hero(e)
			e.aux = clampf(1.0 - e.st / e.st0, 0.0, 1.0)
			e.st -= d
			if e.st <= 0.0:
				e.aux = 0.0
				_ring(e.x, e.y, 210.0, Color("5ad0ff"))
				_ring(e.x, e.y, 150.0, Color("e0e8ff"))
				_burst(Vector2(e.x, e.y - 4.0), Color("aab0bc"), 18, 320.0)
				Game.shake = maxf(Game.shake, 16.0)
				Game.sfx("pop")
				if absf(px - e.x) < 210.0 and absf(gy - e.y) < 42.0 and jh < 60.0:
					_hit_hero(e.dmg * 0.8, e.x)
				e.state = "recover"
				e.st = 1.3
		_:
			e.aux = move_toward(e.aux, 0.0, 6.0 * d)
			if e.state == "walk" and e.cd <= 0.0 and e.cnt % 3 == 2 and absf(px - e.x) < 220.0:
				e.cnt += 1
				e.state = "wave"
				e.st = 1.0
				e.st0 = 1.0
				return
			var was := e.state
			_melee(e, d, MELEE["golem"])
			if was == "windup" and e.state == "strike":
				e.cnt += 1


func _ai_pestifere(e: Ent, d: float) -> void:
	var dx := px - e.x
	var dist := absf(dx)
	match e.state:
		"walk":
			_face_hero(e)
			e.ang = lerpf(e.ang, -0.25, 8.0 * d)
			e.aux = move_toward(e.aux, 0.0, 4.0 * d)
			if dist < 230.0:
				e.x -= signf(dx) * e.spd * 0.95 * d
			elif dist > 340.0:
				e.x += signf(dx) * e.spd * d
			_kite_clamp(e)
			e.y = clampf(e.y + clampf(gy - e.y, -e.spd * 0.4 * d, e.spd * 0.4 * d), GY_MIN, GY_MAX)
			if e.cd <= 0.0:
				if dist < 100.0 and absf(gy - e.y) < 30.0:
					e.state = "bell"
					e.st = 0.4
					e.st0 = 0.4
				elif dist < 480.0:
					e.state = "cast"
					e.st = 0.7
					e.st0 = 0.7
		"bell":
			_face_hero(e)
			var k := 1.0 - e.st / e.st0
			e.ang = lerpf(-1.4, 1.1, k)
			e.st -= d
			if e.st <= 0.0:
				if _front_hit(e, 110.0):
					_hit_hero(e.dmg * 1.4, e.x, "slow")
				Game.sfx("swing")
				e.state = "recover"
				e.st = 0.5
		"cast":
			_face_hero(e)
			e.aux = 1.0 - e.st / e.st0
			e.ang = lerpf(-0.25, -1.0, e.aux)
			e.st -= d
			if e.st <= 0.0:
				var z := {"x": px, "y": gy, "r": 82.0, "life": 3.6, "max": 3.6, "dps": maxf(2.0, e.dmg * 0.7)}
				zones.append(z)
				_burst(Vector2(px, gy - 20.0), Color(0.5, 0.95, 0.35, 0.8), 14, 160.0, -40.0)
				Game.sfx("pop")
				e.state = "recover"
				e.st = 0.6
		"recover":
			e.aux = move_toward(e.aux, 0.0, 4.0 * d)
			e.ang = lerpf(e.ang, -0.25, 6.0 * d)
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				e.cd = randf_range(2.0, 3.4)


func _ai_araignee(e: Ent, d: float) -> void:
	var dist := absf(px - e.x)
	if e.state == "walk" and e.cd <= 0.0 and dist > 190.0 and dist < 480.0 and absf(gy - e.y) < 40.0 and randf() < 0.5 and e.cnt % 2 == 0:
		e.state = "shoot"
		e.st = 0.5
		e.st0 = 0.5
		e.cnt += 1
	if e.state == "shoot":
		_face_hero(e)
		e.aux = 1.0 - e.st / e.st0
		e.st -= d
		if e.st <= 0.0:
			_eproj(e, "web", e.dmg * 0.3, 430.0, 40.0, "root", 0.0, 1.4)
			Game.sfx("swing")
			e.aux = 0.0
			e.state = "recover"
			e.st = 0.45
		return
	if e.state == "recover" and e.aux > 0.0:
		e.aux = 0.0
	if e.state == "walk":
		e.y += sin(t * 5.0 + e.ph) * 30.0 * d
		e.y = clampf(e.y, GY_MIN, GY_MAX)
	var was := e.state
	_melee(e, d, MELEE["araignee"])
	if was == "recover" and e.state == "walk":
		e.cnt += 1


func _ai_demon(e: Ent, d: float) -> void:
	var dist := absf(px - e.x)
	match e.state:
		"dwind":
			_face_hero(e)
			e.ang = lerpf(-0.25, -1.6, 1.0 - e.st / e.st0)
			e.st -= d
			if e.st <= 0.0:
				e.state = "dcharge"
				e.st = 0.55
				e.vx = e.face * 640.0
				e.dealt = false
				Game.sfx("swing")
		"dcharge":
			e.aux = 1.0
			e.x += e.vx * d
			e.ang = 0.6
			if not e.dealt and absf(px - e.x) < 52.0 and absf(gy - e.y) < 32.0 and jh < 52.0:
				_hit_hero(e.dmg * 1.5, e.x)
				e.dealt = true
				e.vx *= 0.3
			e.st -= d
			if e.st <= 0.0:
				e.aux = 0.0
				e.state = "recover"
				e.st = 0.8
				e.vx = 0.0
		_:
			e.aux = move_toward(e.aux, 0.0, 8.0 * d)
			if e.state == "walk" and e.cd <= 0.0 and dist > 210.0 and dist < 540.0 and absf(gy - e.y) < 44.0:
				e.state = "dwind"
				e.st = 0.5
				e.st0 = 0.5
				return
			_melee(e, d, MELEE["demon"])


func _ai_archer(e: Ent, d: float) -> void:
	var dx := px - e.x
	var dist := absf(dx)
	match e.state:
		"walk":
			_face_hero(e)
			e.ang = lerpf(e.ang, 0.0, 8.0 * d)
			if dist < 210.0:
				e.x -= signf(dx) * e.spd * d
			elif dist > 420.0:
				e.x += signf(dx) * e.spd * 0.8 * d
			_kite_clamp(e)
			e.y = clampf(e.y + clampf(gy - e.y, -e.spd * 0.5 * d, e.spd * 0.5 * d), GY_MIN, GY_MAX)
			if e.cd <= 0.0 and dist < 560.0 and absf(gy - e.y) < 54.0:
				e.state = "aim"
				e.st = 0.75
				e.st0 = 0.75
		"aim":
			_face_hero(e)
			e.ang = 1.0 - e.st / e.st0
			e.st -= d
			if e.st <= 0.0:
				var multi := randf() < 0.34
				if multi:
					for o in [-26.0, 0.0, 26.0]:
						_eproj(e, "arrow", e.dmg * 0.55, 560.0, 62.0, "", o, 1.6)
				else:
					_eproj(e, "arrow", e.dmg * 1.4, 620.0, 62.0, "", 0.0, 1.6)
				Game.sfx("swing")
				e.state = "recover"
				e.st = 0.4
		"recover":
			e.ang = lerpf(e.ang, 0.0, 8.0 * d)
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				e.cd = randf_range(1.6, 2.6)


func _ai_rodeur(e: Ent, d: float) -> void:
	var dist := absf(px - e.x)
	if e.state == "spit":
		_face_hero(e)
		e.aux = 1.0 - e.st / e.st0
		e.st -= d
		if e.st <= 0.0:
			_eproj(e, "spit", e.dmg * 0.6, 340.0, 56.0, "poison", 0.0, 1.5)
			e.aux = 0.0
			e.state = "recover"
			e.st = 0.5
		return
	e.aux = move_toward(e.aux, 0.0, 6.0 * d)
	if e.state == "walk" and e.cd <= 0.0 and dist > 130.0 and dist < 340.0 and absf(gy - e.y) < 36.0 and randf() < 0.4:
		e.state = "spit"
		e.st = 0.55
		e.st0 = 0.55
		return
	var p: Dictionary = MELEE["rodeur"].duplicate()
	p["fx"] = "poison" if randf() < 0.3 else ""
	_melee(e, d, p)


func _ai_loup_acier(e: Ent, d: float) -> void:
	# contourne le héros en meute avant de bondir
	if e.state == "walk":
		var side := signf(sin(e.ph * 7.0))
		var want := px + side * 190.0 - e.x
		if absf(px - e.x) < 300.0 and absf(want) > 30.0 and e.cd > 0.4:
			e.x += signf(want) * e.spd * d
			e.face = signf(px - e.x) if absf(px - e.x) > 6.0 else e.face
			e.y = clampf(e.y + clampf(gy - e.y, -e.spd * 0.5 * d, e.spd * 0.5 * d), GY_MIN, GY_MAX)
			return
	_ai_wolf(e, d)


func _ai_bourreau(e: Ent, d: float) -> void:
	if e.state == "spin":
		e.aux = 1.0
		_face_hero(e)
		e.x += signf(px - e.x) * e.spd * 0.9 * d
		e.ang = -0.25
		e.st -= d
		e.tx -= d
		if e.tx <= 0.0:
			e.tx = 0.32
			_ring(e.x, e.y, 110.0, Color("e8e8f0"))
			Game.sfx("swing")
			if absf(px - e.x) < 118.0 and absf(gy - e.y) < 36.0 and jh < 52.0:
				_hit_hero(e.dmg * 0.8, e.x)
		if e.st <= 0.0:
			e.aux = 0.0
			e.state = "recover"
			e.st = 1.0
		return
	e.aux = move_toward(e.aux, 0.0, 8.0 * d)
	if e.state == "walk" and e.cd <= 0.0 and e.cnt % 3 == 2 and absf(px - e.x) < 170.0:
		e.cnt += 1
		e.state = "spin"
		e.st = 1.3
		e.tx = 0.2
		return
	var was := e.state
	_melee(e, d, MELEE["bourreau"])
	if was == "windup" and e.state == "strike":
		e.cnt += 1


func _ai_harpie(e: Ent, d: float) -> void:
	var dist := absf(px - e.x)
	match e.state:
		"walk":
			# vole en cercle au-dessus du héros
			e.alt = move_toward(e.alt, 100.0, 140.0 * d)
			var tgt := px + sin(t * 0.9 + e.ph) * 230.0
			e.x += clampf(tgt - e.x, -e.spd * d, e.spd * d)
			e.y = clampf(e.y + clampf(gy - e.y, -e.spd * 0.5 * d, e.spd * 0.5 * d), GY_MIN, GY_MAX)
			_face_hero(e)
			e.ang = lerpf(e.ang, -0.25, 6.0 * d)
			if e.cd <= 0.0 and e.alt > 80.0 and dist < 420.0:
				if randf() < 0.4:
					e.state = "feathers"
					e.st = 0.5
					e.st0 = 0.5
				else:
					e.state = "tele"
					e.st = 0.55
					e.st0 = 0.55
					e.tx = px
		"feathers":
			_face_hero(e)
			e.st -= d
			if e.st <= 0.0:
				for o in [-34.0, 0.0, 34.0]:
					var pr_dir := signf(px - e.x)
					var f := EProj.new()
					f.kind = "feather"
					f.x = e.x + pr_dir * 30.0
					f.y = e.y
					f.h = 100.0
					f.dmg = e.dmg * 0.7
					f.vx = pr_dir * 380.0
					f.vy = clampf((gy - e.y) / (maxf(60.0, absf(px - f.x)) / 380.0), -140.0, 140.0) + o
					f.vh = -(100.0 - 48.0) / (maxf(60.0, absf(px - f.x)) / 380.0)
					f.life = 1.6
					eprojs.append(f)
				Game.sfx("swing")
				e.state = "walk"
				e.cd = randf_range(1.8, 3.0)
		"tele":
			_face_hero(e)
			e.alt = move_toward(e.alt, 120.0, 100.0 * d)
			e.ang = lerpf(-0.25, -0.9, 1.0 - e.st / e.st0)
			e.st -= d
			if e.st <= 0.0:
				e.state = "dive"
				e.st = 0.5
				e.st0 = 0.5
				e.tx = px
				e.dealt = false
				Game.sfx("swing")
		"dive":
			var k := 1.0 - e.st / e.st0
			e.alt = lerpf(120.0, 0.0, k)
			e.ang = lerpf(-0.25, 1.0, k)
			e.x += clampf(e.tx - e.x, -620.0 * d, 620.0 * d)
			e.y = clampf(e.y + clampf(gy - e.y, -300.0 * d, 300.0 * d), GY_MIN, GY_MAX)
			if not e.dealt and e.alt < 40.0 and absf(px - e.x) < 62.0 and absf(gy - e.y) < 34.0 and jh < 70.0:
				_hit_hero(e.dmg * 1.1, e.x)
				e.dealt = true
			e.st -= d
			if e.st <= 0.0:
				e.alt = 0.0
				e.state = "recover"
				e.st = 0.9
		"recover":
			e.alt = 0.0
			e.ang = lerpf(e.ang, -0.25, 6.0 * d)
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				e.cd = randf_range(1.2, 2.2)


func _ai_noble(e: Ent, d: float) -> void:
	e.t1 = maxf(0.0, e.t1 - d)
	match e.state:
		"tele":
			e.aux = clampf(e.aux + d * 4.0, 0.0, 1.0)
			e.st -= d
			if e.st <= 0.0:
				var side := -signf(e.x - px)
				if side == 0.0:
					side = 1.0
				e.x = clampf(px + side * 150.0, 80.0, L - 80.0)
				e.y = clampf(gy + randf_range(-30.0, 30.0), GY_MIN, GY_MAX)
				_face_hero(e)
				_burst(Vector2(e.x, e.y - 50.0), Color(0.4, 0.0, 0.2, 0.9), 14, 200.0)
				e.state = "reappear"
				e.st = 0.3
		"reappear":
			e.aux = clampf(e.aux - d * 4.0, 0.0, 1.0)
			e.st -= d
			if e.st <= 0.0:
				e.aux = 0.0
				e.state = "walk"
				e.cd = 0.15
		_:
			e.aux = move_toward(e.aux, 0.0, 6.0 * d)
			if e.state == "walk" and e.t1 <= 0.0 and atk > 0.0 and absf(px - e.x) < 140.0 and randf() < 0.06:
				e.state = "tele"
				e.st = 0.28
				e.t1 = 3.2
				return
			_melee(e, d, MELEE["noble"])


func _ai_abomination(e: Ent, d: float) -> void:
	if e.state == "regen":
		e.aux = 1.0
		e.hp = minf(e.maxhp, e.hp + e.maxhp * 0.045 * d / 0.5)
		if int(t * 6.0) % 2 == 0:
			_burst(Vector2(e.x, e.y - 60.0), Color(0.5, 1.0, 0.4, 0.7), 1, 90.0, -120.0)
		e.st -= d
		if e.st <= 0.0:
			e.aux = 0.0
			e.state = "walk"
			e.cd = 0.4
		return
	e.aux = move_toward(e.aux, 0.0, 4.0 * d)
	if e.state == "walk" and e.t2 == 0.0 and e.hp < e.maxhp * 0.5:
		e.t2 = 1.0
		e.state = "regen"
		e.st = 3.0
		_pop("Régénération !", e.x, e.y - 190.0, Color("8bff7a"), 22)
		return
	_melee(e, d, MELEE["abomination"])


func _update_status(delta: float) -> void:
	stun_t = maxf(0.0, stun_t - delta)
	slow_t = maxf(0.0, slow_t - delta)
	root_t = maxf(0.0, root_t - delta)
	if poison_t > 0.0 and done == 0:
		poison_t -= delta
		poison_acc += poison_dps * delta
		hp -= poison_dps * delta
		if poison_acc >= 3.0:
			_pop("-%d" % int(poison_acc), px, gy - 140.0 - jh, Color("a8ff6a"), 20)
			_burst(Vector2(px, gy - 70.0 - jh), Color(0.5, 0.95, 0.35, 0.8), 4, 100.0, -60.0)
			poison_acc = 0.0
		if hp <= 0.0:
			hp = 0.0
			done = -1
			done_t = 0.0
			Game.sfx("no")
			_hit_stop(0.2)
			defeat_box.visible = true
	elif poison_t <= 0.0:
		poison_dps = 0.0
		poison_acc = 0.0
	# nuages toxiques au sol
	for z in zones:
		z["life"] = float(z["life"]) - delta
		if absf(px - float(z["x"])) < float(z["r"]) and absf(gy - float(z["y"])) < 30.0 and jh < 40.0 and done == 0:
			poison_t = maxf(poison_t, 1.0)
			poison_dps = maxf(poison_dps, float(z["dps"]))
	zones = zones.filter(func(z): return float(z["life"]) > 0.0)


func _update_eprojs(delta: float) -> void:
	for pr in eprojs:
		pr.x += pr.vx * delta
		pr.y += pr.vy * delta
		pr.h += pr.vh * delta
		pr.life -= delta
		if done == 0 and absf(pr.x - px) < 24.0 and absf(pr.y - gy) < 28.0 and jh < pr.h + 14.0 and jh > pr.h - 130.0:
			_hit_hero(pr.dmg, pr.x - signf(pr.vx) * 20.0, pr.fx)
			pr.life = 0.0
			_burst(Vector2(pr.x, pr.y - pr.h), Color("e8e8f0") if pr.kind != "spit" else Color("a8ff6a"), 6, 160.0)
	var keep: Array[EProj] = []
	for pr in eprojs:
		if pr.life > 0.0:
			keep.append(pr)
	eprojs = keep


func _input(event: InputEvent) -> void:
	if not Game.touch.enabled and not Game.modal_open and done == 0:
		if event is InputEventMouseMotion:
			mouse_ms = Time.get_ticks_msec()
		elif event is InputEventMouseButton:
			var over_ui := false
			var mp: Vector2 = get_viewport().get_mouse_position()
			if mp.y < 120.0 and (mp.x < 230.0 or mp.x > 780.0):
				over_ui = true
			if event.button_index == MOUSE_BUTTON_MIDDLE and event.pressed:
				alt_buf = true
			elif event.button_index == MOUSE_BUTTON_LEFT and event.pressed and event.shift_pressed and not over_ui:
				alt_buf = true
			elif event.button_index == MOUSE_BUTTON_LEFT:
				if event.pressed and not over_ui:
					click_buf = true
					mouse_down = true
					mouse_ms = Time.get_ticks_msec()
				elif not event.pressed:
					mouse_down = false
			elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
				special_buf = true
				mouse_ms = Time.get_ticks_msec()
	# outil de test (éditeur seulement) : N fait apparaître la créature suivante du bestiaire
	if OS.has_feature("editor") and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_N:
		var k: String = NEW_KINDS[dbg_i % NEW_KINDS.size()]
		dbg_i += 1
		_make(k, px + 380.0 + float(dbg_i % 4) * 90.0, gy + float((dbg_i % 3) - 1) * 20.0)
		_toast("Test : %s" % Bestiary.CREATURES[k]["name"], Color("ffd23f"))


func _ai_captain(e: Ent, d: float) -> void:
	# deuxième phase : il appelle des soldats
	if e.phase == 0 and e.hp < e.maxhp * 0.5:
		e.phase = 1
		_toast("« Soldats, à moi ! »", Color("ff6b6b"))
		Game.shake = 16.0
		_make("knight", px + 520.0, GY_MIN + 6.0)
		_make("knight", px - 520.0, GY_MAX - 6.0)
	var dx := px - e.x
	var haste := 0.65 if e.phase > 0 else 1.0
	match e.state:
		"walk":
			e.ang = lerpf(e.ang, -0.25, 8.0 * d)
			_walk(e, d, 105.0)
			if e.cd <= 0.0 and absf(gy - e.y) < 60.0:
				e.atk = ""
				if absf(dx) < 175.0:
					e.atk = "slash" if randf() < 0.6 else "slam"
				elif absf(dx) < 460.0:
					e.atk = "charge"
				if e.atk != "":
					e.state = "windup"
					e.st0 = {"slash": 0.6, "slam": 0.85, "charge": 0.65}[e.atk] * haste
					e.st = e.st0
		"windup":
			if e.atk != "charge":
				_face_hero(e)
			var k := 1.0 - e.st / e.st0
			e.ang = lerpf(-0.25, -2.8 if e.atk == "slam" else (-1.2 if e.atk == "charge" else -1.9), k)
			if e.atk == "charge":
				e.y += clampf(gy - e.y, -70.0 * d, 70.0 * d)
			e.st -= d
			if e.st <= 0.0:
				e.state = "strike"
				e.dealt = false
				Game.sfx("swing")
				match e.atk:
					"slash":
						e.st = 0.22
						e.st0 = 0.22
					"slam":
						e.st = 0.3
						e.st0 = 0.3
					_:
						e.st = 0.6
						e.st0 = 0.6
						e.vx = e.face * 500.0
		"strike":
			match e.atk:
				"slash":
					e.ang = lerpf(-1.9, 1.1, 1.0 - e.st / e.st0)
					var fx := (px - e.x) * e.face
					if not e.dealt and fx > -16.0 and fx < 165.0 and absf(gy - e.y) < 36.0 and jh < 56.0:
						_hit_hero(e.dmg, e.x)
						e.dealt = true
				"slam":
					e.ang = 1.4
					if not e.dealt:
						e.dealt = true
						var sx := e.x + e.face * 80.0
						_ring(sx, e.y, 230.0, Color("ff8a4a"))
						Game.shake = 18.0
						_burst(Vector2(sx, e.y - 4.0), Color("d9c7a0"), 22, 380.0, 700.0)
						if absf(px - sx) < 210.0 and absf(gy - e.y) < 60.0 and jh < 46.0:
							_hit_hero(e.dmg * 1.15, sx)
				_:
					e.ang = -1.2
					e.x += e.vx * d
					if not e.dealt and absf(px - e.x) < 78.0 and absf(gy - e.y) < 36.0 and jh < 52.0:
						_hit_hero(e.dmg, e.x)
						e.dealt = true
			e.st -= d
			if e.st <= 0.0:
				e.state = "recover"
				e.st = (1.0 if e.atk == "slam" else 0.75) * haste
				e.vx = 0.0
		"recover":
			e.ang = lerpf(e.ang, -0.25, 4.0 * d)
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				e.cd = randf_range(0.5, 1.1) * haste


func _ai_alpha(e: Ent, d: float) -> void:
	var dx := px - e.x
	match e.state:
		"walk":
			_walk(e, d, 80.0)
			var r := e.hp / e.maxhp
			if (r < 0.66 and e.phase < 1) or (r < 0.33 and e.phase < 2):
				e.phase += 1
				e.state = "howl"
				e.st = 1.2
				e.pose = 0.0
				_toast("AROUUUUU !", Color("ff6b6b"))
				Game.shake = 16.0
				_ring(e.x, e.y, 340.0, Color("c9a0ff"))
				_make("wolf", px + 540.0, gy)
				_make("wolf", px - 540.0, gy)
			elif e.cd <= 0.0 and absf(dx) < 420.0 and absf(gy - e.y) < 50.0:
				e.state = "windup"
				e.st = 0.5 if e.phase < 2 else 0.35
				e.st0 = e.st
				e.combo = 0
		"howl":
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				e.cd = 0.9
		"windup":
			_face_hero(e)
			e.pose = 1.0 - e.st / e.st0
			e.y += clampf(gy - e.y, -80.0 * d, 80.0 * d)
			e.st -= d
			if e.st <= 0.0:
				e.state = "strike"
				e.st = 0.4
				e.vx = e.face * 690.0
				e.dealt = false
				e.pose = 0.0
				Game.sfx("swing")
		"strike":
			e.x += e.vx * d
			if not e.dealt and absf(px - e.x) < 86.0 and absf(gy - e.y) < 38.0 and jh < 52.0:
				_hit_hero(e.dmg, e.x)
				e.dealt = true
			e.st -= d
			if e.st <= 0.0:
				e.vx = 0.0
				if e.phase >= 1 and e.combo < 1:
					e.combo += 1
					e.state = "windup"
					e.st = 0.25
					e.st0 = 0.25
				else:
					e.state = "recover"
					e.st = 0.7
		"recover":
			e.st -= d
			if e.st <= 0.0:
				e.state = "walk"
				e.cd = randf_range(0.7, 1.3)


# ================================================================ dessin
func _draw_actors() -> void:
	var c := actors
	for z in zones:
		_draw_zone(c, z)
	var items: Array = []
	items.append([gy, 0, null])
	for pr in props:
		if absf(pr.x - px) < 640.0:
			items.append([pr.y, 4, pr])
	for e in enemies:
		items.append([e.y, 1, e])
	for dr in drops:
		items.append([dr.y, 2, dr])
	for p in projs:
		items.append([p.y + 0.5, 3, p])
	for ep in eprojs:
		items.append([ep.y + 0.5, 5, ep])
	items.sort_custom(func(a: Array, b: Array): return float(a[0]) < float(b[0]))
	_draw_cast(c, 0)
	for it in items:
		match int(it[1]):
			0: _draw_hero(c)
			1: _draw_enemy(c, it[2] as Ent)
			2: _draw_drop(c, it[2] as Drop)
			3: _draw_proj(c, it[2] as Proj)
			5: _draw_eproj(c, it[2] as EProj)
			4: _draw_prop(c, it[2] as Prop)
	_draw_cast(c, 1)
	_draw_slashes(c)
	for g in ghosts:
		var gk := float(g["t"]) / 0.42
		var ge := Ent.new()
		ge.kind = str(g["kind"])
		ge.x = float(g["x"])
		ge.y = float(g["y"])
		ge.face = float(g["face"])
		ge.ang = float(g["ang"])
		ge.flash = 1.0
		ge.shown = 0.0
		draw_k = 1.0 - gk * 0.85
		_draw_enemy(c, ge)
		draw_k = 1.0
		c.draw_arc(Vector2(ge.x, ge.y - 40.0), 20.0 + gk * 60.0, 0.0, TAU, 24, Color(1, 1, 1, 1.0 - gk), 4.0 * (1.0 - gk) + 1.0)
	for r in rings:
		var rr := float(r["r"])
		var a := clampf(1.0 - rr / float(r["max"]), 0.0, 1.0)
		var col: Color = r["col"]
		var pts := Gfx.ellipse_pts(Vector2(float(r["x"]), float(r["y"])), rr, rr * 0.3, 32)
		c.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(col, a), 8.0, true)
	for p in pops:
		var u := p.t
		Gfx.ctext(c, p.txt, p.x, p.y - u * 46.0, p.size, Color(p.col, clampf(2.0 - u * 2.0, 0.0, 1.0)))


func _draw_prop(c: Node2D, pr: Prop) -> void:
	var ds := _depth_scale(pr.y)
	var pos := Vector2(pr.x, pr.y)
	match pr.kind:
		"tree": Gfx.tree_any(c, pos, pr.s * ds, idx, _leaf_color(), int(pr.x))
		"rock": Gfx.rock(c, pos, pr.s * ds, (pal["ground"][1] as Color).lightened(0.35))
		"bush": Gfx.bush(c, pos, pr.s * ds, _leaf_color())
		"stump": Gfx.stump(c, pos, pr.s * ds)


func _draw_hero(c: Node2D) -> void:
	var ds := _depth_scale(gy) * ACTOR_K
	var sh := clampf(1.0 - jh / 260.0, 0.35, 1.0) * ds
	c.draw_colored_polygon(Gfx.ellipse_pts(Vector2(px, gy), 30.0 * sh, 7.0 * sh), Color(0, 0, 0, 0.28))
	if inv > 0.0 and int(t * 18.0) % 2 == 0:
		return
	var moving := (Game.held("left") or Game.held("right") or Game.held("up") or Game.held("down")) and done == 0 and not Game.modal_open
	var d_atk := atk
	var d_sq := sq
	var d_face := face
	var lift := 0.0
	if cast_t >= 0.0 and cast_t < cast_fx:
		var cp := _cast_pose()
		d_atk = float(cp[0])
		var cs: Vector2 = cp[1]
		d_sq = Vector2(sq.x * cs.x, sq.y * cs.y)
		d_face = float(cp[2])
		lift = float(cp[3])
	var wpx: Dictionary = W
	if weapon_out and (cls == "guerrier" or cls == "paladin"):
		wpx = W.duplicate()
		wpx["hide"] = true
	Gfx.knight(c, Vector2(px, gy - jh - lift), 1.32 * ds, cls, t, d_face, moving and jh == 0.0, d_atk, d_sq, false, wpx, jh + lift, clampf((inv - 0.5) / 0.4, 0.0, 1.0), guard_k)
	if parry_fx > 0.0:
		var pk := 1.0 - parry_fx / 0.3
		var fc := Vector2(px + face * 40.0 * ds, gy - jh - 72.0 * ds)
		c.draw_arc(fc, 14.0 + pk * 46.0, 0.0, TAU, 28, Color(1.0, 0.9, 0.4, 1.0 - pk), 6.0 * (1.0 - pk) + 1.0, true)
		c.draw_circle(fc, 12.0 * (1.0 - pk), Color(1, 1, 1, 0.9 * (1.0 - pk)))
		for q in range(8):
			var qa := float(q) * TAU / 8.0 + 0.4
			c.draw_line(fc + Vector2(cos(qa), sin(qa)) * (10.0 + pk * 30.0), fc + Vector2(cos(qa), sin(qa)) * (20.0 + pk * 46.0), Color(1.0, 0.95, 0.6, 1.0 - pk), 3.0)


func _draw_enemy(c: Node2D, e: Ent) -> void:
	var ds := _depth_scale(e.y) * ACTOR_K * draw_k
	var pos := Vector2(e.x, e.y)
	var fl := e.flash > 0.0
	var top := 70.0
	match e.kind:
		"slime":
			Gfx.slime(c, pos, 1.3 * ds, t, e.ph, fl)
			top = 90.0 * ds
		"wolf":
			Gfx.wolf(c, pos, 1.18 * ds, t, e.face, e.state == "walk" or e.state == "strike", e.pose, fl)
			top = 98.0 * ds
		"knight":
			Gfx.dknight(c, pos, 1.32 * ds, t, e.face, e.state == "walk", e.ang, fl)
			top = 170.0 * ds
		"goblin":
			Gfx.goblin(c, pos, 1.22 * ds, t, e.face, e.state == "walk" or e.state == "recover" or e.state == "strike", e.ang, fl)
			top = 100.0 * ds
		"orc":
			Gfx.orc(c, pos, 1.45 * ds, t, e.face, e.state == "walk", e.ang, fl)
			top = 190.0 * ds
		"captain":
			Gfx.dknight(c, pos, 1.75 * ds, t, e.face, e.state == "walk", e.ang, fl, true)
			top = 240.0 * ds
		"alpha":
			Gfx.wolf(c, pos, 2.1 * ds, t, e.face, e.state == "walk" or e.state == "strike", e.pose, fl, true)
			top = 160.0 * ds
		"dechu":
			Gfx.dechu(c, pos, 1.3 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 175.0 * ds
		"troll":
			Gfx.troll(c, pos, 1.4 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 200.0 * ds
		"pestifere":
			Gfx.pestifere(c, pos, 1.28 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 175.0 * ds
		"araignee":
			Gfx.araignee(c, pos, 1.25 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 115.0 * ds
		"demon":
			Gfx.demon(c, pos, 1.3 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 170.0 * ds
		"archer":
			Gfx.archer_sq(c, pos, 1.3 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 175.0 * ds
		"rodeur":
			Gfx.rodeur(c, pos, 1.28 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 135.0 * ds
		"loup_acier":
			Gfx.wolf(c, pos, 1.25 * ds, t, e.face, e.state == "walk" or e.state == "strike", e.pose, fl, false, true)
			top = 105.0 * ds
		"bourreau":
			Gfx.bourreau(c, pos, 1.4 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 195.0 * ds
		"harpie":
			Gfx.harpie(c, pos, 1.3 * ds, t, e.face, e.state == "walk", e.ang, fl, e.alt / 120.0)
			top = (130.0 + e.alt) * ds
		"golem":
			Gfx.golem(c, pos, 1.5 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 250.0 * ds
		"noble":
			Gfx.noble(c, pos, 1.35 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 190.0 * ds
		"abomination":
			Gfx.abomination(c, pos, 1.45 * ds, t, e.face, e.state == "walk", e.ang, fl, e.aux)
			top = 225.0 * ds
	if e.shown > 0.0 and not e.boss:
		var w := 54.0
		var bp := Vector2(e.x - w * 0.5, e.y - top - 10.0)
		c.draw_rect(Rect2(bp - Vector2(2, 2), Vector2(w + 4, 12)), Gfx.INK)
		c.draw_rect(Rect2(bp, Vector2(w * clampf(e.hp / e.maxhp, 0.0, 1.0), 8)), Color("ff4d4d"))
		if Bestiary.CREATURES.has(e.kind) and Bestiary.CREATURES[e.kind]["cat"] != "commun":
			Gfx.ctext(c, str(Bestiary.CREATURES[e.kind]["name"]), e.x, bp.y - 10.0, 13, Color("ffd9a0"))


func _draw_drop(c: Node2D, dr: Drop) -> void:
	var bob := sin(dr.t * 4.0) * 5.0
	if dr.kind == "gold" or dr.kind == "mat":
		var by := dr.y - 16.0 - dr.h + sin(dr.t * 5.0) * (3.0 if dr.h <= 0.0 else 0.0)
		c.draw_colored_polygon(Gfx.ellipse_pts(Vector2(dr.x, dr.y), 12.0, 3.5), Color(0, 0, 0, 0.25))
		if dr.kind == "gold":
			Gfx.mat_icon(c, Vector2(dr.x, by), 0.62, "or", dr.t)
		else:
			var rr := int(Bestiary.MATS[dr.id]["rar"])
			if rr >= 3:
				c.draw_circle(Vector2(dr.x, by), 18.0 + sin(dr.t * 4.0) * 2.0, Color(Bestiary.RAR_COL[rr], 0.28))
			Gfx.mat_icon(c, Vector2(dr.x, by), 0.62, dr.id, dr.t)
		return
	if dr.kind == "apple":
		c.draw_colored_polygon(Gfx.ellipse_pts(Vector2(dr.x, dr.y), 16.0, 4.0), Color(0, 0, 0, 0.25))
		Gfx.blob(c, Vector2(dr.x, dr.y - 18.0 + bob), 12, 11, Color("e63946"), 3.5)
		c.draw_line(Vector2(dr.x, dr.y - 30.0 + bob), Vector2(dr.x + 3, dr.y - 38.0 + bob), Gfx.INK, 3.0)
		return
	c.draw_colored_polygon(Gfx.ellipse_pts(Vector2(dr.x, dr.y), 24.0, 6.0), Color(0, 0, 0, 0.25))
	var rar: int = int(Data.WEAPONS[dr.id]["tier"])
	if rar >= 2:
		var rc: Color = Data.RARITY_COL[rar]
		var bw := 16.0 + sin(dr.t * 3.0) * 3.0
		Gfx.vgrad(c, Rect2(dr.x - bw, dr.y - 190.0, bw * 2.0, 190.0), Color(rc, 0.0), Color(rc, 0.38))
		c.draw_colored_polygon(Gfx.ellipse_pts(Vector2(dr.x, dr.y), 30.0, 8.0), Color(rc, 0.3))
	Gfx.weapon_icon(c, Vector2(dr.x, dr.y - 40.0 + bob), 0.9, dr.id, t)
	var near := absf(dr.x - px) < 60.0 and absf(dr.y - gy) < 40.0
	if near:
		var wn: String = Data.WEAPONS[dr.id]["name"]
		Gfx.ctext(c, ("[%s] %s" % [Game.key_label("pick"), wn]) if not Game.touch.enabled else ("Prendre : %s" % wn), dr.x, dr.y - 98.0, 17, Data.RARITY_COL[rar])


func _draw_zone(c: Node2D, z: Dictionary) -> void:
	var a := clampf(float(z["life"]) / 0.6, 0.0, 1.0) * clampf((float(z["max"]) - float(z["life"])) / 0.25 + 0.2, 0.0, 1.0)
	var pos := Vector2(float(z["x"]), float(z["y"]))
	var r := float(z["r"])
	c.draw_colored_polygon(Gfx.ellipse_pts(pos, r, r * 0.34, 24), Color(0.35, 0.8, 0.25, 0.34 * a))
	var pts := Gfx.ellipse_pts(pos, r, r * 0.34, 24)
	c.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.6, 1.0, 0.4, 0.7 * a), 3.0, true)
	for q in range(6):
		var u: float = fposmod(t * 0.7 + float(q) * 0.17, 1.0)
		var bx: float = pos.x + sin(float(q) * 2.4 + t) * r * 0.7
		c.draw_circle(Vector2(bx, pos.y - u * 60.0), 5.0 + u * 7.0, Color(0.55, 0.95, 0.35, 0.35 * (1.0 - u) * a))


func _draw_eproj(c: Node2D, p: EProj) -> void:
	var pos := Vector2(p.x, p.y - p.h)
	c.draw_colored_polygon(Gfx.ellipse_pts(Vector2(p.x, p.y), 12.0, 3.5), Color(0, 0, 0, 0.2))
	var dir := signf(p.vx) if p.vx != 0.0 else 1.0
	match p.kind:
		"arrow":
			Gfx.stroke(c, pos + Vector2(-22 * dir, 0), pos + Vector2(14 * dir, 0), 6.0, Gfx.INK)
			c.draw_line(pos + Vector2(-22 * dir, 0), pos + Vector2(14 * dir, 0), Color("d9c7a0"), 3.0)
			Gfx.shape(c, PackedVector2Array([pos + Vector2(12 * dir, -6), pos + Vector2(26 * dir, 0), pos + Vector2(12 * dir, 6)]), Color("cfd6e0"), 3.0)
			Gfx.shape(c, PackedVector2Array([pos + Vector2(-22 * dir, 0), pos + Vector2(-30 * dir, -6), pos + Vector2(-16 * dir, 0), pos + Vector2(-30 * dir, 6)]), Color("e63946"), 2.5)
		"feather":
			var rot := sin(t * 20.0 + p.x * 0.05) * 0.3
			Gfx.shape(c, PackedVector2Array([pos + Vector2(-16 * dir, 0).rotated(rot), pos + Vector2(0, -7).rotated(rot), pos + Vector2(18 * dir, 0).rotated(rot), pos + Vector2(0, 7).rotated(rot)]), Color("c8a878"), 2.5)
			c.draw_line(pos + Vector2(-16 * dir, 0).rotated(rot), pos + Vector2(14 * dir, 0).rotated(rot), Color("8a6a52"), 2.0)
		"web":
			c.draw_circle(pos, 20.0, Color(1, 1, 1, 0.18))
			for q in range(6):
				var a := float(q) * TAU / 6.0 + t * 3.0
				c.draw_line(pos, pos + Vector2(cos(a), sin(a)) * 16.0, Color(1, 1, 1, 0.9), 2.0)
			c.draw_arc(pos, 9.0, 0.0, TAU, 10, Color(1, 1, 1, 0.9), 2.0)
			c.draw_arc(pos, 15.0, 0.0, TAU, 12, Color(1, 1, 1, 0.9), 2.0)
		"spit":
			Gfx.blob(c, pos, 10, 9, Color("8be05a"), 3.0)
			c.draw_circle(pos + Vector2(-3, -3), 3.0, Color(1, 1, 1, 0.7))


func _draw_thrown(c: Node2D, pos: Vector2, ang: float, is_sword: bool, col: Color, alpha: float) -> void:
	c.draw_set_transform(pos, ang, Vector2(1.25, 1.25))
	var outline := alpha >= 0.99
	if is_sword:
		var blade := PackedVector2Array([Vector2(-4, 20), Vector2(-4, -26), Vector2(0, -38), Vector2(4, -26), Vector2(4, 20)])
		if outline:
			Gfx.shape(c, blade, col, 3.0)
			Gfx.rect(c, Rect2(-13, 20, 26, 7), 3.0, Color("ffd23f"), 3.0)
			Gfx.rect(c, Rect2(-3, 27, 6, 16), 3.0, Color("7a4a1e"), 3.0)
		else:
			c.draw_colored_polygon(blade, Color(col, alpha))
			c.draw_rect(Rect2(-13, 20, 26, 7), Color(1.0, 0.82, 0.25, alpha))
	else:
		if outline:
			Gfx.rect(c, Rect2(-3.5, -24, 7, 62), 3.0, Color("8a5a34"), 3.5)
			Gfx.rect(c, Rect2(-15, -46, 30, 28), 6.0, col, 4.0)
			c.draw_circle(Vector2(0, -32), 5.0, Color(1, 1, 1, 0.7))
		else:
			c.draw_rect(Rect2(-3.5, -24, 7, 62), Color(0.54, 0.35, 0.2, alpha))
			c.draw_rect(Rect2(-15, -46, 30, 28), Color(col, alpha))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_proj(c: Node2D, p: Proj) -> void:
	var pos := Vector2(p.x, p.y - p.h)
	c.draw_colored_polygon(Gfx.ellipse_pts(Vector2(p.x, p.y), 14.0, 4.0), Color(0, 0, 0, 0.2))
	if p.boom:
		var sp := p.age * 21.0 * (1.0 if p.vx >= 0.0 else -1.0) * (-1.0 if p.ret else 1.0)
		for gi in range(4, 0, -1):
			_draw_thrown(c, pos, sp - float(gi) * 0.45 * signf(sp), p.c == "guerrier", p.col, 0.1 * float(5 - gi))
		_draw_thrown(c, pos, sp, p.c == "guerrier", p.col, 1.0)
		_glow(c, pos, 26.0, Color(p.col, 0.5))
		return
	if p.c == "mage":
		c.draw_circle(pos, 18.0, Color(p.col, 0.35))
		Gfx.blob(c, pos, 10.0, 10.0, p.col.lerp(Color("ff8c1a"), 0.35), 3.0)
		c.draw_circle(pos + Vector2(-3, -3), 4.0, Color("fff2a8"))
	else:
		var dir := signf(p.vx)
		if p.trail:
			for ti in range(9):
				var f0 := float(ti) / 9.0
				var f1 := float(ti + 1) / 9.0
				c.draw_line(pos - Vector2(dir * 100.0 * f0, p.vy * 0.104 * f0), pos - Vector2(dir * 100.0 * f1, p.vy * 0.104 * f1), Color(0.65, 1.0, 0.5, (1.0 - f0) * 0.7), 9.0 * (1.0 - f0) + 2.0, true)
			_glow(c, pos + Vector2(20 * dir, 0), 14.0, Color(0.7, 1.0, 0.6, 0.8))
		Gfx.stroke(c, pos + Vector2(-18 * dir, 0), pos + Vector2(14 * dir, 0), 6.0, Gfx.INK)
		c.draw_line(pos + Vector2(-18 * dir, 0), pos + Vector2(14 * dir, 0), Color("d9c7a0"), 3.0)
		Gfx.shape(c, PackedVector2Array([pos + Vector2(12 * dir, -6), pos + Vector2(24 * dir, 0), pos + Vector2(12 * dir, 6)]), Color("cfd6e0"), 3.0)


func _draw_hud() -> void:
	var c := hud
	if flash_a > 0.0:
		c.draw_rect(Rect2(0, 0, 960, 540), Color(flash_col, minf(flash_a, 0.8)))
	c.draw_texture_rect(vig_tex, Rect2(0, 0, 960, 540), false)
	if hp < hpmax * 0.3 and done == 0:
		var pulse := 0.5 + 0.5 * sin(t * 6.0)
		c.draw_texture_rect(vig_tex, Rect2(0, 0, 960, 540), false, Color(1.0, 0.1, 0.1, 0.35 + 0.4 * pulse))
	_draw_intro(c)
	var sinfo: Dictionary = SPEC[cls]
	var sr := 1.0 - spec_cd / float(sinfo["cd"])
	var skey := "touche" if Game.touch.enabled else ("%s / clic droit" % Game.key_label("special"))
	Gfx.text(c, "%s : %s" % [skey, str(sinfo["name"])] if sr >= 1.0 else str(sinfo["name"]), 148.0, 284.0, 14, Color("ffd23f") if sr >= 1.0 else Color("c9d0dc"))
	c.draw_rect(Rect2(148, 292, 110, 7), Color(0, 0, 0, 0.5))
	c.draw_rect(Rect2(148, 292, 110.0 * sr, 7), Color("ffd23f") if sr >= 1.0 else Color("8a4fe0"))
	var ainfo: Dictionary = ALT[cls]
	var ar := 1.0 - alt_cd / float(ainfo["cd"])
	var akey := "Alt" if Game.touch.enabled else Game.key_label("alt")
	var atxt := "Arme lancée…" if weapon_out else ("%s : %s" % [akey, str(ainfo["name"])] if ar >= 1.0 else str(ainfo["name"]))
	Gfx.text(c, atxt, 148.0, 318.0, 13, Color("7fe8dc") if ar >= 1.0 and not weapon_out else Color("c9d0dc"))
	c.draw_rect(Rect2(148, 324, 110, 5), Color(0, 0, 0, 0.5))
	c.draw_rect(Rect2(148, 324, 110.0 * ar, 5), Color("2fa59b"))
	if combo_n >= 3:
		var k := 1.0 + 0.25 * clampf(combo_t - 2.1, 0.0, 0.3) * 3.0
		Gfx.ctext(c, "COMBO x%d" % combo_n, 840.0, 150.0, int(26.0 * k), Color("ffd23f") if combo_n < 10 else Color("ff8a3a"))
		c.draw_rect(Rect2(780, 166, 120.0 * clampf(combo_t / 2.4, 0.0, 1.0), 5), Color("ffd23f"))
	# barres de vie et d'XP à côté du portrait
	var lv := Game.hero_level()
	var ratio := clampf(hp_show / hpmax, 0.0, 1.0)
	Gfx.rect(c, Rect2(102, 82, 250, 28), 8.0, Color("3a1a22"), 4.0)
	var hc := Color("ff4d4d") if ratio > 0.3 else Color("ff9a3a")
	c.draw_rect(Rect2(106, 86, 242.0 * ratio, 20), hc)
	c.draw_rect(Rect2(106, 86, 242.0 * ratio, 7), Color(1, 1, 1, 0.3))
	Gfx.ctext(c, "%d / %d" % [int(ceil(hp)), int(hpmax)], 227.0, 97.0, 16)
	var need := float(Game.xp_need(lv))
	var xr := clampf(float(Game.xp_in_level()) / need, 0.0, 1.0)
	Gfx.rect(c, Rect2(102, 114, 250, 16), 6.0, Color("1d2a48"), 3.5)
	c.draw_rect(Rect2(105, 117, 244.0 * xr, 10), Color("4aa8ff"))
	c.draw_rect(Rect2(105, 117, 244.0 * xr, 4), Color(1, 1, 1, 0.3))
	Gfx.blob(c, Vector2(86, 144), 17, 17, Color("ffd23f"), 4.0)
	Gfx.ctext(c, str(lv), 86.0, 144.0, 19, Color("2b1a14"), 0)
	var wn: String = W["name"]
	Gfx.text(c, wn, 110.0, 156.0, 15, Color("e8eef5"))
	Gfx.mat_icon(c, Vector2(114, 178), 0.5, "or", t)
	Gfx.text(c, str(Game.gold), 128.0, 185.0, 15, Color("ffd23f"))
	var pots := Game.mat_count("potion_mineure") + Game.mat_count("potion_soin")
	Gfx.mat_icon(c, Vector2(190, 178), 0.5, "potion_soin", t)
	Gfx.text(c, "%d  [%s]" % [pots, Game.key_label("potion")], 204.0, 185.0, 15, Color("ff8a9a"))
	var sy := 205.0
	if poison_t > 0.0:
		Gfx.text(c, "POISON %.0fs" % poison_t, 110.0, sy, 15, Color("a8ff6a"))
		sy += 20.0
	if slow_t > 0.0:
		Gfx.text(c, "RALENTI %.0fs" % slow_t, 110.0, sy, 15, Color("9fd3ff"))
		sy += 20.0
	if root_t > 0.0:
		Gfx.text(c, "IMMOBILISÉ %.0fs" % root_t, 110.0, sy, 15, Color("e8e8f0"))
		sy += 20.0
	if stun_t > 0.0:
		Gfx.text(c, "ÉTOURDI", 110.0, sy, 15, Color("ffe066"))
	# progression du niveau
	var bx := 330.0
	var bw := 300.0
	var by := 58.0
	c.draw_rect(Rect2(bx - 3, by - 3, bw + 6, 12), Gfx.INK)
	c.draw_rect(Rect2(bx, by, bw, 6), Color(0.2, 0.2, 0.3, 0.8))
	var pr := clampf(px / L, 0.0, 1.0)
	c.draw_rect(Rect2(bx, by, bw * pr, 6), Color("8be9ff"))
	for wv in waves:
		var wx := bx + bw * clampf(wv.x / L, 0.0, 1.0)
		c.draw_circle(Vector2(wx, by + 3), 5.0 if wv.boss else 3.0, Color("ff6b6b") if wv.boss else Color("ffd23f"))
	Gfx.shape(c, PackedVector2Array([Vector2(bx + bw + 6, by - 8), Vector2(bx + bw + 24, by - 3), Vector2(bx + bw + 6, by + 2)]), Color("e63946"), 2.0)
	Gfx.blob(c, Vector2(bx + bw * pr, by + 3), 6, 6, Color.WHITE, 2.5)
	# barre du boss
	if boss_ref != null and not boss_ref.dead and not boss_dead:
		var bnm: String = _kind_info(boss_ref.kind)["name"]
		var br := clampf(boss_ref.hp / boss_ref.maxhp, 0.0, 1.0)
		Gfx.rect(c, Rect2(250, 480, 460, 22), 8.0, Color("3a1a22"), 4.0)
		c.draw_rect(Rect2(254, 484, 452.0 * br, 14), Color("d62828"))
		c.draw_rect(Rect2(254, 484, 452.0 * br, 5), Color(1, 1, 1, 0.25))
		Gfx.ctext(c, bnm, 480.0, 466.0, 18, Color("ffd23f"))
	# flèche "avance"
	if active == null and done == 0 and not boss_dead and not (pal["boss"] != "" and wave_i >= waves.size()):
		var blink := fmod(go_t, 0.9) < 0.6
		if blink and px < L - 320.0:
			Gfx.shape(c, PackedVector2Array([Vector2(868, 250), Vector2(900, 250), Vector2(900, 232), Vector2(932, 262), Vector2(900, 292), Vector2(900, 274), Vector2(868, 274)]), Color("ffd23f"), 3.5)
			Gfx.ctext(c, "AVANCE", 900.0, 312.0, 16)


func _draw_intro(c: Control) -> void:
	if intro_t <= 0.0:
		return
	var a := clampf(minf(intro_t, 4.2 - intro_t + 0.0) * 2.0, 0.0, 1.0)
	var slide := (1.0 - clampf((4.2 - intro_t) * 3.0, 0.0, 1.0)) * 120.0
	var y := 196.0 - slide
	Gfx.rect(c, Rect2(180, y - 36, 600, 118), 16.0, Color(0.08, 0.06, 0.14, 0.78 * a), 4.0)
	Gfx.ctext(c, "Niveau %d" % (idx + 1), 480.0, y - 12.0, 18, Color(1, 1, 1, a))
	Gfx.ctext(c, str(pal["name"]), 480.0, y + 18.0, 32, Color(1.0, 0.82, 0.25, a))
	var names: Array = []
	for ent in Bestiary.SPAWN[mini(idx, Bestiary.SPAWN.size() - 1)]:
		var kd: String = ent[0]
		var nm: String = str(_kind_info(kd)["name"])
		if not names.has(nm) and names.size() < 5:
			names.append(nm)
	if pal["boss"] != "":
		names.append("Boss : " + str(_kind_info(str(pal["boss"]))["name"]))
	Gfx.ctext(c, "Menaces : " + ", ".join(names), 480.0, y + 56.0, 15, Color(0.85, 0.9, 1.0, a))


func _draw_gear() -> void:
	var c := gear
	var ctr := Vector2(30, 30)
	var k := 1.12 if gear_hover else 1.0
	var rot := t * 2.0 if gear_hover else 0.0
	c.draw_circle(ctr + Vector2(0, 3), 30.0 * k, Color(0, 0, 0, 0.3))
	for i in range(8):
		var a := rot + TAU * float(i) / 8.0
		var moved := PackedVector2Array()
		for p in Gfx.rrect_pts(Rect2(-6, -29, 12, 13), 3.0):
			moved.append(ctr + (p * k).rotated(a))
		Gfx.shape(c, moved, Color("c9d0dc"), 3.5)
	Gfx.blob(c, ctr, 21.0 * k, 21.0 * k, Color("c9d0dc"), 4.5)
	Gfx.blob(c, ctr, 9.0 * k, 9.0 * k, Color("7a8498"), 4.0)
