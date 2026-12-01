class_name TouchUI
extends CanvasLayer
## Contrôles tactiles : joystick flottant à gauche, boutons d'action à droite, bouton plein écran,
## et avertissement quand l'appareil est tenu à la verticale.

const BTN := {
	"attack": {"c": Vector2(842, 428), "r": 56.0, "col": Color("e63946"), "label": "Coup"},
	"jump": {"c": Vector2(724, 462), "r": 42.0, "col": Color("3d85f5"), "label": "Saut"},
	"parry": {"c": Vector2(900, 312), "r": 40.0, "col": Color("f2a93b"), "label": "Parer"},
	"pick": {"c": Vector2(780, 346), "r": 34.0, "col": Color("3fae49"), "label": "Prendre"},
	"special": {"c": Vector2(688, 372), "r": 36.0, "col": Color("8a4fe0"), "label": "Spécial"},
	"alt": {"c": Vector2(918, 472), "r": 28.0, "col": Color("2fa59b"), "label": "Alt"},
	"potion": {"c": Vector2(632, 480), "r": 30.0, "col": Color("c2428a"), "label": "Potion"},
}
const STICK_R := 66.0
const FS_C := Vector2(828, 37)

var enabled := false
var in_level := false
var ctl: Control
var stick_id := -1
var stick_c := Vector2(130, 410)
var stick_off := Vector2.ZERO
var held := {}          # bouton -> index du doigt
var rep_t := 0.0
var repress := false
var fs_flash := 0.0
var spec_ratio := 0.0


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	ctl = Control.new()
	ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ctl.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctl.draw.connect(_draw_ui)
	add_child(ctl)
	enabled = DisplayServer.is_touchscreen_available()
	if OS.has_feature("web"):
		var r = JavaScriptBridge.eval("(('ontouchstart' in window) || (navigator.maxTouchPoints > 0)) ? 1 : 0")
		if r != null and int(r) == 1:
			enabled = true


func _controls_on() -> bool:
	return enabled and in_level and not Game.modal_open


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not enabled:
			enabled = true
		var p: Vector2 = event.position
		if event.pressed:
			# plein écran
			if p.distance_to(FS_C) < 30.0:
				_toggle_fullscreen()
				get_viewport().set_input_as_handled()
				return
			if not _controls_on():
				return
			for b in BTN:
				var d: Dictionary = BTN[b]
				if p.distance_to(d["c"]) < float(d["r"]) + 14.0 and not held.has(b):
					held[b] = event.index
					Input.action_press("cv_" + str(b))
					if b == "attack":
						rep_t = 0.3
					get_viewport().set_input_as_handled()
					return
			if p.x < 480.0 and stick_id == -1 and p.y > 130.0:
				stick_id = event.index
				stick_c = Vector2(clampf(p.x, 100.0, 330.0), clampf(p.y, 330.0, 470.0))
				stick_off = Vector2.ZERO
				get_viewport().set_input_as_handled()
		else:
			for b in held.keys():
				if held[b] == event.index:
					held.erase(b)
					Input.action_release("cv_" + str(b))
			if event.index == stick_id:
				stick_id = -1
				stick_off = Vector2.ZERO
				_apply_stick()
	elif event is InputEventScreenDrag:
		if event.index == stick_id:
			var d: Vector2 = event.position - stick_c
			stick_off = d.limit_length(STICK_R)
			_apply_stick()
			get_viewport().set_input_as_handled()


func _apply_stick() -> void:
	var o := stick_off
	_set_act("cv_left", o.x < -STICK_R * 0.28)
	_set_act("cv_right", o.x > STICK_R * 0.28)
	_set_act("cv_up", o.y < -STICK_R * 0.34)
	_set_act("cv_down", o.y > STICK_R * 0.34)


func _set_act(a: String, on: bool) -> void:
	if on and not Input.is_action_pressed(a):
		Input.action_press(a)
	elif not on and Input.is_action_pressed(a):
		Input.action_release(a)


func _release_all() -> void:
	for b in held.keys():
		Input.action_release("cv_" + str(b))
	held.clear()
	stick_id = -1
	stick_off = Vector2.ZERO
	_apply_stick()


func _toggle_fullscreen() -> void:
	fs_flash = 0.3
	var m := DisplayServer.window_get_mode()
	if m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _process(delta: float) -> void:
	fs_flash = maxf(0.0, fs_flash - delta)
	if not enabled:
		return
	if not _controls_on():
		if not held.is_empty() or stick_id != -1:
			_release_all()
	else:
		if repress:
			repress = false
			if held.has("attack"):
				Input.action_press("cv_attack")
		if held.has("attack"):
			rep_t -= delta
			if rep_t <= 0.0:
				rep_t = 0.34
				Input.action_release("cv_attack")
				repress = true
	ctl.queue_redraw()


func _draw_ui() -> void:
	if not enabled:
		return
	var c := ctl
	# bouton plein écran (toujours visible sur appareil tactile)
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	c.draw_circle(FS_C + Vector2(0, 3), 24.0, Color(0, 0, 0, 0.3))
	c.draw_circle(FS_C, 22.0, Color("c9d0dc") if fs_flash <= 0.0 else Color.WHITE)
	c.draw_arc(FS_C, 22.0, 0.0, TAU, 20, Gfx.INK, 3.0)
	var q := 8.0 if not full else 4.0
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var cp := FS_C + Vector2(sx * 11.0, sy * 11.0)
			c.draw_line(cp, cp + Vector2(-sx * q, 0), Gfx.INK, 3.5)
			c.draw_line(cp, cp + Vector2(0, -sy * q), Gfx.INK, 3.5)
	# avertissement portrait
	var ws := DisplayServer.window_get_size()
	if ws.y > ws.x:
		c.draw_rect(Rect2(0, 0, 960, 540), Color(0.05, 0.04, 0.12, 0.92))
		var rot := sin(Time.get_ticks_msec() / 400.0) * 0.5 + 1.2
		var ph := PackedVector2Array()
		for pt in [Vector2(-28, -46), Vector2(28, -46), Vector2(28, 46), Vector2(-28, 46)]:
			ph.append(Vector2(480, 210) + (pt as Vector2).rotated(rot))
		c.draw_colored_polygon(ph, Color("e8eef5"))
		c.draw_polyline(ph + PackedVector2Array([ph[0]]), Gfx.INK, 4.0)
		Gfx.ctext(c, "Tourne ton appareil", 480.0, 320.0, 30)
		Gfx.ctext(c, "Le jeu se joue en mode paysage", 480.0, 360.0, 18, Color("c9d0dc"))
		return
	if not _controls_on():
		return
	# joystick
	var sc := stick_c if stick_id != -1 else Vector2(130, 410)
	c.draw_circle(sc, STICK_R + 8.0, Color(0, 0, 0, 0.18))
	c.draw_arc(sc, STICK_R + 8.0, 0.0, TAU, 32, Color(1, 1, 1, 0.55), 4.0)
	for a in [0.0, PI * 0.5, PI, PI * 1.5]:
		var dv := Vector2(cos(a), sin(a))
		c.draw_colored_polygon(PackedVector2Array([sc + dv * (STICK_R - 4.0), sc + dv * (STICK_R - 20.0) + dv.orthogonal() * 8.0, sc + dv * (STICK_R - 20.0) - dv.orthogonal() * 8.0]), Color(1, 1, 1, 0.45))
	var kc := sc + stick_off
	c.draw_circle(kc + Vector2(0, 4), 30.0, Color(0, 0, 0, 0.3))
	c.draw_circle(kc, 30.0, Color("e8eef5") if stick_id != -1 else Color(1, 1, 1, 0.7))
	c.draw_arc(kc, 30.0, 0.0, TAU, 24, Gfx.INK, 4.0)
	# boutons
	for b in BTN:
		var d: Dictionary = BTN[b]
		var cc: Vector2 = d["c"]
		var r: float = d["r"]
		var on := held.has(b)
		var col: Color = d["col"]
		if b == "special" and spec_ratio > 0.0:
			col = Color("6a6a7a")
		if b == "potion" and Game.mat_count("potion_mineure") + Game.mat_count("potion_soin") <= 0:
			col = Color("6a6a7a")
		c.draw_circle(cc + Vector2(0, 5), r + 2.0, Color(0, 0, 0, 0.3))
		c.draw_circle(cc, r, col.lightened(0.25) if on else Color(col, 0.88))
		c.draw_arc(cc, r, 0.0, TAU, 28, Gfx.INK, 4.0)
		c.draw_circle(cc + Vector2(-r * 0.3, -r * 0.32), r * 0.22, Color(1, 1, 1, 0.35))
		Gfx.ctext(c, str(d["label"]), cc.x, cc.y, 17 if r > 36.0 else 14)
		if b == "special" and spec_ratio > 0.0:
			c.draw_arc(cc, r + 5.0, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - spec_ratio), 24, Color("ffd23f"), 4.0)
