extends Node2D
## Carte des niveaux, à la Mario.

var t := 0.0
var back_layer: Node2D
var anim_layer: Node2D
var modals: Modals
var panels: Panels
var hero_btn: Button
var armory_hover := false
var gear: Control
var gear_hover := false

const ARMORY_AFTER := 3                    # l'armurerie se trouve sur la route, après le niveau 4 (avant le mini-boss)
const HOUSE_POS := Vector2(330, 338)       # bâtiment, à côté du chemin
var stops: Array = []                      # étapes de la route : {p: Vector2, lvl: int} (lvl = -1 pour l'armurerie)
var m := 0.0          # position (fractionnaire) du pion sur la route (index d'étape)
var sel := 0          # étape sélectionnée
var auto_enter := false
var last_step := 0


func _ready() -> void:
	var nl := Data.LEVELS.size()
	for i in range(Data.NODES.size()):
		stops.append({"p": Data.NODES[i], "lvl": i})
		if i == ARMORY_AFTER:
			var mid: Vector2 = (Data.NODES[i] as Vector2).lerp(Data.NODES[i + 1], 0.5)
			stops.append({"p": mid, "lvl": -1})
	sel = _max_stop()
	m = float(clampi(_stop_of_level(Game.last_level), 0, sel)) if Game.last_level >= 0 else float(sel)
	Game.last_level = -1

	back_layer = Node2D.new()
	back_layer.draw.connect(_draw_back)
	add_child(back_layer)
	anim_layer = Node2D.new()
	anim_layer.draw.connect(_draw_anim)
	add_child(anim_layer)
	var warm := CanvasModulate.new()
	warm.color = Color(1.0, 0.98, 0.94)
	add_child(warm)

	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	var menu_btn := Game.make_button("< Menu", 20)
	menu_btn.position = Vector2(20, 18)
	menu_btn.pressed.connect(func():
		if not Game.modal_open:
			Game.sfx("click")
			Game.goto("res://scenes/title.tscn"))
	ui.add_child(menu_btn)
	if Game.cls != "":
		var cls_btn := Game.make_button("Classe : " + Data.CLASSES[Game.cls]["name"], 18)
		cls_btn.position = Vector2(20, 478)
		cls_btn.pressed.connect(func():
			if not Game.modal_open:
				Game.sfx("click")
				modals.open_class(false, func(): pass))
		ui.add_child(cls_btn)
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

	hero_btn = Game.make_button("Héros", 20, Color("3d85f5"))
	hero_btn.position = Vector2(150, 18)
	hero_btn.pressed.connect(func():
		if not Game.modal_open:
			Game.sfx("click")
			panels.open_stats())
	ui.add_child(hero_btn)

	modals = Modals.new()
	add_child(modals)
	panels = Panels.new()
	add_child(panels)
	if Game.new_points:
		Game.new_points = false
		get_tree().create_timer(0.7).timeout.connect(func():
			if Game.points_free() > 0:
				panels.open_stats())

	var fl := CPUParticles2D.new()
	fl.position = Vector2(480, 300)
	fl.amount = 30
	fl.lifetime = 6.0
	fl.preprocess = 6.0
	fl.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fl.emission_rect_extents = Vector2(480, 200)
	fl.direction = Vector2(0, -1)
	fl.spread = 80.0
	fl.gravity = Vector2.ZERO
	fl.initial_velocity_min = 5.0
	fl.initial_velocity_max = 14.0
	fl.scale_amount_min = 2.0
	fl.scale_amount_max = 3.5
	fl.color = Color(1.0, 0.95, 0.6, 0.7)
	add_child(fl)


func _stop_of_level(i: int) -> int:
	return i if i <= ARMORY_AFTER else i + 1


func _max_stop() -> int:
	return _stop_of_level(clampi(Game.unlocked, 1, Data.LEVELS.size()) - 1)


func _is_armory(si: int) -> bool:
	return int(stops[si]["lvl"]) < 0


func _activate(si: int) -> void:
	if _is_armory(si):
		Game.sfx("click")
		panels.open_armory()
	else:
		_enter_level(int(stops[si]["lvl"]))


func _enter_level(i: int) -> void:
	Game.pending_level = i
	if i == 0 and not Game.story_seen:
		modals.open_story(func():
			Game.story_seen = true
			Game.save_game()
			modals.open_class(true, func(): Game.goto("res://scenes/level.tscn")))
	elif Game.cls == "":
		modals.open_class(true, func(): Game.goto("res://scenes/level.tscn"))
	else:
		Game.goto("res://scenes/level.tscn")


func _process(delta: float) -> void:
	t += delta
	anim_layer.queue_redraw()
	gear.queue_redraw()
	var hover := false
	var mp := get_global_mouse_position()
	for si in range(stops.size()):
		if si <= _max_stop() and mp.distance_to(stops[si]["p"]) < 46.0:
			hover = true
	armory_hover = (not Game.modal_open) and (mp.distance_to(HOUSE_POS + Vector2(0, -34)) < 60.0)
	if armory_hover and not _armory_open():
		hover = false
		armory_hover = false
	hero_btn.text = "Héros (%d)" % Game.points_free() if Game.points_free() > 0 else "Héros"
	if not Game.modal_open:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if (hover or armory_hover) else Input.CURSOR_ARROW)
	if Game.modal_open:
		return
	var arrived := absf(m - sel) < 0.02
	if Game.pressed("back"):
		Game.sfx("click")
		Game.goto("res://scenes/title.tscn")
		return
	if Game.pressed("left") and sel > 0:
		sel -= 1
		auto_enter = false
		Game.sfx("step")
	if Game.pressed("right") and sel < _max_stop():
		sel += 1
		auto_enter = false
		Game.sfx("step")
	var d := float(sel) - m
	if absf(d) > 0.02:
		m += signf(d) * minf(absf(d), delta * 3.2)
		var fl := floori(m)
		if fl != last_step:
			last_step = fl
			Game.sfx("step")
	else:
		m = float(sel)
		if auto_enter:
			auto_enter = false
			_activate(sel)
			return
	if arrived and Game.pressed("confirm"):
		_activate(sel)


func _armory_open() -> bool:
	return _max_stop() > _stop_of_level(ARMORY_AFTER)


func _unhandled_input(event: InputEvent) -> void:
	if Game.modal_open:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mp := get_global_mouse_position()
		var asi := _stop_of_level(ARMORY_AFTER) + 1
		if mp.distance_to(HOUSE_POS + Vector2(0, -34)) < 60.0 or mp.distance_to(stops[asi]["p"]) < 30.0:
			if _armory_open():
				Game.sfx("click")
				sel = asi
				auto_enter = true
			else:
				Game.sfx("no")
			return
		for si in range(stops.size()):
			if not _is_armory(si) and mp.distance_to(stops[si]["p"]) < 46.0:
				if si <= _max_stop():
					Game.sfx("click")
					sel = si
					auto_enter = true
				else:
					Game.sfx("no")
				return


# ---------------------------------------------------------------- décor fixe
func _draw_back() -> void:
	var c := back_layer
	var pal: Dictionary = Data.LEVELS[0]
	Gfx.sky(c, Rect2(0, 0, 960, 540), pal["sky"][0], pal["sky"][1])
	for mt in [[170, 215, 0.8], [420, 215, 0.6], [610, 215, 0.9]]:
		Gfx.mountain(c, float(mt[0]), float(mt[1]), float(mt[2]))
	# montagne du château (plateau rocheux sur lequel il est bâti)
	var rock := PackedVector2Array([Vector2(745, 235), Vector2(790, 190), Vector2(835, 158), Vector2(848, 150), Vector2(915, 150), Vector2(930, 158), Vector2(960, 185), Vector2(960, 235)])
	Gfx.shape(c, rock, Color("8d86a8"), 5.0)
	Gfx.shape(c, PackedVector2Array([Vector2(848, 150), Vector2(915, 150), Vector2(930, 158), Vector2(900, 170), Vector2(870, 164), Vector2(838, 168)]), Color("6f6a8c"), 3.0)
	for rk in [[780, 214], [830, 200], [940, 205], [895, 192]]:
		c.draw_line(Vector2(float(rk[0]), float(rk[1])), Vector2(float(rk[0]) + 14.0, float(rk[1]) - 16.0), Color(0.17, 0.1, 0.2, 0.35), 3.0)
	Gfx.hills(c, 0, 960, 205, 12, Color("a9e58a"), 2, 1.0, 545)
	Gfx.hills(c, 0, 960, 262, 16, Color("8fd46d"), 1, 4.0, 545)
	# lac
	Gfx.blob(c, Vector2(430, 478), 100, 38, Color("63c3f0"), 5.0)
	c.draw_colored_polygon(Gfx.ellipse_pts(Vector2(415, 470), 36.0, 8.0, 16), Color(1, 1, 1, 0.4))
	# chemin
	var pts := PackedVector2Array()
	for st in stops:
		pts.append(st["p"])
	var asp: Vector2 = stops[_stop_of_level(ARMORY_AFTER) + 1]["p"]
	var spur := PackedVector2Array([asp, asp.lerp(HOUSE_POS, 0.5) + Vector2(0, 6), HOUSE_POS + Vector2(-22, 2)])
	c.draw_polyline(spur, Gfx.INK, 24.0, true)
	c.draw_polyline(spur, Color("e6c88a"), 14.0, true)
	c.draw_polyline(pts, Gfx.INK, 36.0, true)
	for p in pts:
		c.draw_circle(p, 18.0, Gfx.INK)
	c.draw_polyline(pts, Color("e6c88a"), 24.0, true)
	for p in pts:
		c.draw_circle(p, 12.0, Color("e6c88a"))
	c.draw_polyline(pts, Color(0.7, 0.54, 0.27, 0.8), 3.0, true)
	var trees: Array = [[50, 330], [70, 390], [40, 250], [135, 225], [120, 352], [425, 240], [610, 310], [700, 440], [820, 430], [885, 340], [690, 205], [570, 500], [300, 505], [150, 505], [905, 480], [750, 380]]
	trees.sort_custom(func(a, b): return a[1] < b[1])
	for tree_p in trees:
		Gfx.tree(c, Vector2(float(tree_p[0]), float(tree_p[1])), 0.8)


# ---------------------------------------------------------------- animé
func _draw_anim() -> void:
	var c := anim_layer
	Gfx.sun(c, Vector2(110, 70), 34.0, t)
	for d in [[40.0, 90.0, 1.0, 7.0], [380.0, 60.0, 0.8, 5.0], [700.0, 120.0, 1.1, 6.0]]:
		Gfx.cloud(c, Vector2(fposmod(float(d[0]) + t * float(d[3]), 1200.0) - 160.0, float(d[1])), float(d[2]))
	Gfx.castle(c, Vector2(881, 154), 0.36, t, true, true)
	Gfx.armory(c, HOUSE_POS, 0.75, t, armory_hover)
	# portions verrouillées du chemin
	if Game.unlocked < Data.LEVELS.size():
		var lock := PackedVector2Array()
		for si in range(_max_stop(), stops.size()):
			lock.append(stops[si]["p"])
		c.draw_polyline(lock, Color(0.27, 0.23, 0.35, 0.4), 24.0, true)
	# étape « Armurerie » sur la route
	var asi := _stop_of_level(ARMORY_AFTER) + 1
	var ap: Vector2 = stops[asi]["p"]
	var aop := _armory_open()
	var ak := 1.0 + (sin(t * 5.0) * 0.06 if (aop and sel == asi) else 0.0)
	c.draw_circle(ap + Vector2(0, 4), 19.0 * ak, Color(0, 0, 0, 0.3))
	Gfx.blob(c, ap, 19.0 * ak, 19.0 * ak, Color("f0a030") if aop else Color("8d8c9a"), 4.5)
	if aop:
		for sd in [-1.0, 1.0]:
			c.draw_line(ap + Vector2(-8.0 * sd, 8), ap + Vector2(8.0 * sd, -9), Gfx.INK, 5.0)
			c.draw_line(ap + Vector2(-8.0 * sd, 8), ap + Vector2(8.0 * sd, -9), Color("e8eef5"), 2.4)
	else:
		Gfx.rect(c, Rect2(ap + Vector2(-7, -2), Vector2(14, 11)), 3.0, Color("c9c7d6"), 3.0)
		c.draw_polyline(Gfx.arc_pts(ap + Vector2(0, -3), 5.5, PI, TAU, 8), Gfx.INK, 3.5, true)
	# disques de niveaux
	for i in range(Data.NODES.size()):
		var p: Vector2 = Data.NODES[i]
		var open := i < Game.unlocked
		var cur := i == Game.unlocked - 1
		var done := i < Game.unlocked - 1
		var pulse := 1.0 + (sin(t * 5.0) * 0.08 if cur else 0.0)
		var hov := open and get_global_mouse_position().distance_to(p) < 32.0 and not Game.modal_open
		var k := pulse * (1.12 if hov else 1.0)
		c.draw_circle(p + Vector2(0, 5), 26.0 * k, Color(0, 0, 0, 0.3))
		var col := Color("8d8c9a")
		if open:
			col = Color("6fd36f") if done else Color("ffd23f")
		Gfx.blob(c, p, 26.0 * k, 26.0 * k, col, 5.0)
		if open:
			c.draw_circle(p + Vector2(-8, -9) * k, 8.0 * k, Color(1, 1, 1, 0.4))
			Gfx.ctext(c, str(i + 1), p.x, p.y + 2.0, int(28.0 * k), Color.WHITE)
		else:
			Gfx.rect(c, Rect2(p + Vector2(-9, -3), Vector2(18, 15)), 3.0, Color("c9c7d6"), 3.0)
			c.draw_polyline(Gfx.arc_pts(p + Vector2(0, -4), 7.0, PI, TAU, 8), Gfx.INK, 4.0, true)
	# pion
	var i0 := clampi(floori(m), 0, stops.size() - 1)
	var i1 := mini(stops.size() - 1, i0 + 1)
	var fr := m - float(i0)
	var a: Vector2 = stops[i0]["p"]
	var b: Vector2 = stops[i1]["p"]
	var pos := a.lerp(b, fr)
	var moving := absf(float(sel) - m) > 0.02
	var face := 1.0
	if moving:
		var dir := (b - a).x if sel > m else (a - b).x
		face = 1.0 if dir >= 0.0 else -1.0
	var hop := 0.0 if moving else absf(sin(t * 4.0)) * 5.0
	Gfx.knight(c, pos + Vector2(0, -24.0 - hop), 0.5, Game.cls if Game.cls != "" else "guerrier", t, face, moving)
	# bannière du bas
	var ribbon := PackedVector2Array([Vector2(210, 478), Vector2(730, 478), Vector2(758, 504), Vector2(730, 530), Vector2(210, 530), Vector2(182, 504)])
	Gfx.shape(c, ribbon, Color("e63946"), 5.0)
	if _is_armory(sel):
		Gfx.ctext(c, "Armurerie — choisis ton arme", 470.0, 504.0, 22)
	else:
		var lv: int = int(stops[sel]["lvl"])
		Gfx.ctext(c, "Niveau %d — %s" % [lv + 1, Data.LEVELS[lv]["name"]], 470.0, 504.0, 22)
	if Game.touch.enabled:
		Gfx.ctext(c, "Touche un niveau pour jouer", 480.0, 28.0, 15, Color.WHITE, 4)
	else:
		Gfx.ctext(c, "%s %s : choisir   ·   %s : jouer" % [Game.key_label("left"), Game.key_label("right"), Game.key_label("confirm")], 480.0, 28.0, 15, Color.WHITE, 4)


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
