extends Node2D
## Écran d'accueil.

var t := 0.0
var back_layer: Node2D
var anim_layer: Node2D
var modals: Modals
var play_btn: Button
var gear: Control
var gear_hover := false


func _ready() -> void:
	back_layer = Node2D.new()
	back_layer.draw.connect(_draw_back)
	add_child(back_layer)
	anim_layer = Node2D.new()
	anim_layer.draw.connect(_draw_anim)
	add_child(anim_layer)

	# lumière chaude de fin de journée sur toute la scène
	var warm := CanvasModulate.new()
	warm.color = Color(1.0, 0.97, 0.92)
	add_child(warm)

	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	play_btn = Game.make_button("JOUER", 48, Color("3da83a"))
	play_btn.custom_minimum_size = Vector2(280, 90)
	play_btn.size = Vector2(280, 90)
	play_btn.position = Vector2(340, 285)
	play_btn.pivot_offset = Vector2(140, 45)
	play_btn.pressed.connect(_on_play)
	play_btn.mouse_entered.connect(func(): _pop(play_btn, 1.08))
	play_btn.mouse_exited.connect(func(): _pop(play_btn, 1.0))
	ui.add_child(play_btn)

	gear = Control.new()
	gear.position = Vector2(880, 20)
	gear.size = Vector2(60, 60)
	gear.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	gear.draw.connect(_draw_gear)
	gear.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			Game.sfx("click")
			modals.open_settings())
	gear.mouse_entered.connect(func(): gear_hover = true)
	gear.mouse_exited.connect(func(): gear_hover = false)
	ui.add_child(gear)

	modals = Modals.new()
	add_child(modals)

	# lucioles / poussière de lumière
	var fl := CPUParticles2D.new()
	fl.position = Vector2(480, 330)
	fl.amount = 28
	fl.lifetime = 6.0
	fl.preprocess = 6.0
	fl.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fl.emission_rect_extents = Vector2(480, 150)
	fl.direction = Vector2(0, -1)
	fl.spread = 60.0
	fl.gravity = Vector2.ZERO
	fl.initial_velocity_min = 6.0
	fl.initial_velocity_max = 16.0
	fl.scale_amount_min = 2.0
	fl.scale_amount_max = 4.0
	fl.color = Color(1.0, 0.95, 0.55, 0.8)
	add_child(fl)


func _pop(c: Control, s: float) -> void:
	var tw := create_tween()
	tw.tween_property(c, "scale", Vector2(s, s), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_play() -> void:
	if Game.modal_open:
		return
	Game.sfx("click")
	Game.goto("res://scenes/map.tscn")


func _process(delta: float) -> void:
	t += delta
	anim_layer.queue_redraw()
	gear.queue_redraw()
	play_btn.position.y = 285.0 + sin(t * 4.0) * 3.0
	if not Game.modal_open and Game.pressed("confirm"):
		_on_play()


# ---------------------------------------------------------------- décor fixe
func _draw_back() -> void:
	var c := back_layer
	var pal: Dictionary = Data.LEVELS[0]
	Gfx.sky(c, Rect2(0, 0, 960, 540), pal["sky"][0], pal["sky"][1])
	Gfx.hills(c, 0, 960, 370, 24, Color("a9e58a"), 1, 2.0, 545)
	Gfx.castle(c, Vector2(770, Gfx.hill_y(770, 370, 24, 1, 2.0) + 14.0), 0.58, 0.0, false, false)
	Gfx.hills(c, 0, 960, 440, 28, Color("6cc24a"), 1, 5.0, 545)
	Gfx.vgrad(c, Rect2(0, 488, 960, 60), Color("58bd44"), Color("3e9a30"))
	c.draw_line(Vector2(0, 488), Vector2(960, 488), Gfx.INK, 5.0)
	Gfx.flowers(c)
	Gfx.tree(c, Vector2(70, 470), 1.1)
	Gfx.tree(c, Vector2(900, 468), 1.0)


# ---------------------------------------------------------------- animé
func _draw_anim() -> void:
	var c := anim_layer
	Gfx.sun(c, Vector2(150, 110), 40.0, t)
	for d in [[40.0, 90.0, 1.0, 9.0], [380.0, 60.0, 0.8, 6.0], [700.0, 120.0, 1.1, 7.0]]:
		var x := fposmod(float(d[0]) + t * float(d[3]), 1200.0) - 160.0
		Gfx.cloud(c, Vector2(x, float(d[1])), float(d[2]))
	# le château de la princesse (drapeau et bras animés)
	Gfx.castle(c, Vector2(770, Gfx.hill_y(770, 370, 24, 1, 2.0) + 14.0), 0.58, t, false, true)
	var ph := fposmod(t, 3.2)
	Gfx.knight(c, Vector2(210, 484), 1.55, "guerrier", t, 1.0, false, (ph / 0.45) if ph < 0.45 else 0.0)
	Gfx.slime(c, Vector2(700, 494), 1.1, t, 0.0)
	Gfx.slime(c, Vector2(790, 502), 0.8, t, 2.0)
	# titre qui rebondit
	_bounce("PETIT", 480.0, 76.0, 76, 0.0, Color("ffd23f"))
	_bounce("CHEVALIER", 480.0, 150.0, 80, 1.0, Color("ff5a4d"))
	var rib := PackedVector2Array([Vector2(280, 202), Vector2(680, 202), Vector2(704, 224), Vector2(680, 246), Vector2(280, 246), Vector2(256, 224)])
	Gfx.shape(c, rib, Color("e63946"), 5.0)
	Gfx.ctext(c, "Sauve la princesse !", 480.0, 224.0, 26)
	if not Game.touch.enabled:
		Gfx.ctext(c, "%s : jouer" % Game.key_label("confirm"), 480.0, 410.0, 15, Color.WHITE, 4)


func _bounce(s: String, cx: float, y: float, size: int, off: float, col: Color) -> void:
	var widths: Array = []
	var total := 0.0
	for ch in s:
		var w := Gfx.font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		widths.append(w)
		total += w
	var x := cx - total * 0.5
	for i in range(s.length()):
		var w: float = widths[i]
		Gfx.ctext(anim_layer, s[i], x + w * 0.5, y + sin((t + off) * 3.0 + i * 0.6) * 5.0, size, col, int(size / 4.5))
		x += w


func _draw_gear() -> void:
	var c := gear
	var ctr := Vector2(30, 30)
	var k := 1.12 if gear_hover else 1.0
	var rot := t * 2.0 if gear_hover else 0.0
	c.draw_circle(ctr + Vector2(0, 3), 30.0 * k, Color(0, 0, 0, 0.3))
	for i in range(8):
		var a := rot + TAU * float(i) / 8.0
		var tooth := Gfx.rrect_pts(Rect2(-6, -29, 12, 13), 3.0)
		var moved := PackedVector2Array()
		for p in tooth:
			moved.append(ctr + (p * k).rotated(a))
		Gfx.shape(c, moved, Color("c9d0dc"), 3.5)
	Gfx.blob(c, ctr, 21.0 * k, 21.0 * k, Color("c9d0dc"), 4.5)
	Gfx.blob(c, ctr, 9.0 * k, 9.0 * k, Color("7a8498"), 4.0)
