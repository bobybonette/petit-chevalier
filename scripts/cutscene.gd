class_name Cutscene
extends CanvasLayer
## Scènes animées : l'enlèvement de la princesse (niveau 1) et les embuscades de fin de niveau.

var kind := "kidnap"          # "kidnap" | "ambush"
var lvl := 0
var vkind := "roi"
var T := 0.0
var dur := 16.0
var done_cb: Callable
var ctl: Control
var lines: Array = []
var cls := "guerrier"
var finished := false
var flash := 0.0
var shake := 0.0
var fired := {}

const INK := Color("2a1a14")


static func play(parent: Node, k: String, level_idx: int, done: Callable) -> void:
	var c := Cutscene.new()
	c.kind = k
	c.lvl = level_idx
	c.done_cb = done
	parent.add_child(c)


static func ambush_kind(level_idx: int) -> String:
	match level_idx:
		2: return "sorcier"
		5: return "chevalier"
		8: return "roi"
	return ""


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	Game.modal_open = true
	cls = Game.cls if Game.cls != "" else "guerrier"
	ctl = Control.new()
	ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ctl.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctl.draw.connect(_draw_all)
	add_child(ctl)
	if kind == "kidnap":
		dur = 16.4
		lines = [
			[0.7, 3.2, "Princesse Élodie", "Un chevalier ! Quelle belle journée au royaume !", Color("ff9ccb")],
			[3.5, 5.0, "", "Mais soudain, le ciel s'assombrit…", Color.WHITE],
			[5.1, 6.4, "Princesse Élodie", "Qui… qui est là ?!", Color("ff9ccb")],
			[6.5, 8.4, "Roi Sombre", "Ha ha ha ! Cette princesse est à moi !", Color("ff5a6a")],
			[8.6, 10.2, "Princesse Élodie", "Au secours, chevalier !!", Color("ff9ccb")],
			[10.4, 12.6, "Roi Sombre", "Viens me chercher… si tu l'oses, petit chevalier.", Color("ff5a6a")],
			[12.9, 16.0, "", "Impuissant, tu regardes le Roi Sombre disparaître dans la nuit…", Color.WHITE],
		]
	else:
		vkind = ambush_kind(lvl)
		if vkind == "":
			vkind = "roi"
		dur = 19.4
		var vname := "Le sorcier"
		var vline := "Merci d'avoir ouvert la cage à ma place ! Hi hi hi !"
		if vkind == "chevalier":
			vname = "Le Chevalier Noir"
			vline = "Tu croyais que ce serait si facile ? Le Roi Sombre te salue !"
		elif vkind == "roi":
			vname = "Roi Sombre"
			vline = "Belle tentative, petit chevalier… mais elle est à moi !"
		lines = [
			[0.5, 2.6, "", "Après tant d'épreuves, tu aperçois enfin la princesse…", Color.WHITE],
			[3.3, 4.9, "Princesse Élodie", "Mon héros ! Tu es venu me sauver !", Color("ff9ccb")],
			[5.1, 7.0, "Princesse Élodie", "Merci, brave chevalier ! Rentrons au château !", Color("ff9ccb")],
			[7.2, 8.6, "", "Mission accomplie… ou presque.", Color.WHITE],
			[9.3, 11.0, vname, vline, Color("ff5a6a") if vkind != "sorcier" else Color("d9a8ff")],
			[11.2, 12.6, "Princesse Élodie", "Chevalier !! À l'aide !!", Color("ff9ccb")],
			[14.6, 19.0, "", "Elle t'a encore échappé… Tu dois la retrouver !", Color.WHITE],
		]


func _process(delta: float) -> void:
	if finished:
		return
	T += delta
	flash = maxf(0.0, flash - delta * 2.0)
	shake = maxf(0.0, shake - delta * 20.0)
	_events()
	ctl.queue_redraw()
	if T >= dur:
		_finish()


func _once(id: String, at: float) -> bool:
	if T >= at and not fired.has(id):
		fired[id] = true
		return true
	return false


func _events() -> void:
	if kind == "kidnap":
		if _once("th1", 3.3):
			flash = 0.9
			Game.sfx("hit")
		if _once("vil", 4.4):
			Game.sfx("no")
			shake = 8.0
		if _once("grab", 6.4):
			flash = 0.5
			Game.sfx("hit")
		if _once("wave", 7.6):
			flash = 0.7
			shake = 16.0
			Game.sfx("hit")
		if _once("away", 11.4):
			flash = 0.9
			Game.sfx("win")
	else:
		if _once("cut", 3.2):
			Game.sfx("swing")
		if _once("open", 3.4):
			Game.sfx("pop")
			flash = 0.3
		if _once("joy", 4.9):
			Game.sfx("win")
		if _once("dark", 8.6):
			Game.sfx("no")
			shake = 6.0
		if _once("arrive", 9.0):
			flash = 0.8
			shake = 16.0
			Game.sfx("hit")
		if _once("gone", 13.0):
			flash = 0.9
			Game.sfx("win")


func _input(event: InputEvent) -> void:
	if finished:
		return
	var skip := false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			skip = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mp := ctl.get_local_mouse_position()
		if Rect2(790, 490, 160, 44).has_point(mp):
			skip = true
	elif event is InputEventScreenTouch and event.pressed:
		if Rect2(790, 490, 160, 44).has_point(event.position):
			skip = true
	if skip:
		get_viewport().set_input_as_handled()
		_finish()


func _finish() -> void:
	if finished:
		return
	finished = true
	Game.modal_open = false
	if done_cb.is_valid():
		done_cb.call()
	queue_free()


# ================================================================ utilitaires
func _sm(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


func _eo(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return 1.0 - pow(1.0 - x, 3.0)


func _seg(a: float, b: float, t0: float, t1: float) -> float:
	return lerpf(a, b, _sm((T - t0) / (t1 - t0)))


func _ell(c: Control, ctr: Vector2, rx: float, ry: float, col: Color, w: float, n: int = 32) -> void:
	var pts := PackedVector2Array()
	for i in range(n + 1):
		var a := TAU * float(i) / float(n)
		pts.append(ctr + Vector2(cos(a) * rx, sin(a) * ry))
	c.draw_polyline(pts, col, w, true)


func _star4(c: Control, p: Vector2, r: float, col: Color, rot: float = 0.0) -> void:
	var pts := PackedVector2Array()
	for v in [Vector2(0, -r), Vector2(r * 0.22, -r * 0.22), Vector2(r, 0), Vector2(r * 0.22, r * 0.22), Vector2(0, r), Vector2(-r * 0.22, r * 0.22), Vector2(-r, 0), Vector2(-r * 0.22, -r * 0.22)]:
		pts.append(p + (v as Vector2).rotated(rot))
	c.draw_colored_polygon(pts, col)


func _heart(c: Control, p: Vector2, sz: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(24):
		var a := TAU * float(i) / 24.0
		pts.append(p + Vector2(16.0 * pow(sin(a), 3.0), -(13.0 * cos(a) - 5.0 * cos(2.0 * a) - 2.0 * cos(3.0 * a) - cos(4.0 * a))) * sz / 16.0)
	c.draw_colored_polygon(pts, col)


func _crow(c: Control, p: Vector2, sz: float, ph: float, col: Color = Color("1a1224")) -> void:
	var f := sin(ph)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-2, 0) * sz, p + Vector2(-22, -14 * f - 2) * sz, p + Vector2(-9, 6) * sz]), col)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(2, 0) * sz, p + Vector2(22, -14 * f - 2) * sz, p + Vector2(9, 6) * sz]), col)
	Gfx.blob(c, p + Vector2(0, 2) * sz, 6.0 * sz, 5.0 * sz, col, 0.0)


func _hero(c: Control, x: float, y: float, s: float, face: float, walk: bool, atk: float = 0.0, air: float = 0.0, hurt: float = 0.0) -> void:
	Gfx.knight(c, Vector2(x, y - air), s, cls, T, face, walk, atk, Vector2.ONE, true, {}, air, hurt, 0.0)


func _grass_ground(c: Control, top: Color, mid: Color, ground: Color, k: float = 0.0) -> void:
	Gfx.hills(c, 0.0, 960.0, 300.0, 20.0, top, 1, 1.0, 540.0, 960.0)
	Gfx.hills(c, 0.0, 960.0, 362.0, 14.0, mid, 2, 2.0, 540.0, 960.0)
	c.draw_rect(Rect2(0, 410, 960, 140), ground)
	c.draw_line(Vector2(0, 410), Vector2(960, 410), INK, 5.0)
	for i in range(22):
		var gx := float((i * 97) % 960)
		var gyy := 430.0 + float((i * 53) % 90)
		c.draw_line(Vector2(gx, gyy), Vector2(gx + 3, gyy - 8), Color(0, 0, 0, 0.25), 3.0)


# ================================================================ dessin général
func _draw_all() -> void:
	var c := ctl
	var off := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake
	c.draw_set_transform(off, 0.0, Vector2.ONE)
	if kind == "kidnap":
		_draw_kidnap(c)
	else:
		_draw_ambush(c)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if flash > 0.0:
		c.draw_rect(Rect2(0, 0, 960, 540), Color(1, 1, 1, minf(flash, 0.9) * 0.8))
	# bandes de cinéma
	var bar := 46.0 * _sm(T / 0.6)
	c.draw_rect(Rect2(0, 0, 960, bar), Color.BLACK)
	c.draw_rect(Rect2(0, 540.0 - bar - 38.0, 960, bar + 38.0), Color.BLACK)
	_draw_dialogue(c)
	# fondu
	var fa := 1.0 - _sm(T / 0.7)
	if T > dur - 0.9:
		fa = maxf(fa, _sm((T - (dur - 0.9)) / 0.9))
	if fa > 0.0:
		c.draw_rect(Rect2(0, 0, 960, 540), Color(0, 0, 0, fa))
	if T > 0.8:
		Gfx.text(c, "Passer  >>", 800.0, 520.0, 18, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_LEFT, -1.0, 3)


func _draw_dialogue(c: Control) -> void:
	for ln in lines:
		var t0: float = ln[0]
		var t1: float = ln[1]
		if T >= t0 and T <= t1:
			var who: String = ln[2]
			var txt: String = ln[3]
			var col: Color = ln[4]
			var shown := mini(txt.length(), int((T - t0) * 38.0))
			var y := 478.0
			if who != "":
				Gfx.text(c, who, 80.0, 454.0, 17, col, HORIZONTAL_ALIGNMENT_CENTER, 800.0, 3)
				Gfx.text(c, txt.substr(0, shown), 80.0, y + 6.0, 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 800.0, 4)
			else:
				Gfx.text(c, txt.substr(0, shown), 80.0, y + 2.0, 22, Color(0.85, 0.9, 1.0), HORIZONTAL_ALIGNMENT_CENTER, 800.0, 4)
			return


# ================================================================ L'ENLÈVEMENT
func _draw_kidnap(c: Control) -> void:
	var k := _sm((T - 3.2) / 1.4)
	Gfx.vgrad(c, Rect2(-20, -20, 1000, 580), Color("5aa8e8").lerp(Color("1a0a2a"), k), Color("ffe0a8").lerp(Color("8a1b3a"), k))
	if k > 0.1:
		for i in range(34):
			c.draw_rect(Rect2(float((i * 211) % 960), float((i * 67) % 260), 2.5, 2.5), Color(1, 1, 1, k * (0.5 + 0.5 * sin(T * 3.0 + float(i)))))
	c.draw_circle(Vector2(130, 180), 44.0, Color(1.0, 0.95, 0.7, 1.0 - k))
	if k > 0.05:
		Gfx.blob(c, Vector2(690, 110), 46.0 * k, 46.0 * k, Color("d62828"), 4.0)
	_grass_ground(c, Color("8fcf7a").lerp(Color("3a2a4a"), k), Color("6cc24a").lerp(Color("2a1f3a"), k), Color("58b947").lerp(Color("1f1830"), k))
	Gfx.castle(c, Vector2(810, 414), 1.05, T, k > 0.5, false)
	if k > 0.05:
		for i in range(9):
			var bx := fposmod(1100.0 - (T - 3.4) * (120.0 + float(i) * 14.0) + float(i) * 140.0, 1200.0) - 120.0
			var by := 70.0 + float((i * 37) % 170) + sin(T * 3.0 + float(i)) * 14.0
			_crow(c, Vector2(bx, by), 0.8, T * 12.0 + float(i), Color(0.1, 0.06, 0.16, k))
	var gy := 420.0
	# portail sombre
	var pk := _sm((T - 4.0) / 0.6) * (1.0 - _sm((T - 8.6) / 0.8))
	if pk > 0.0:
		for q in range(4):
			_ell(c, Vector2(700, gy), (70.0 - float(q) * 14.0) * pk, (18.0 - float(q) * 3.0) * pk, Color(0.55, 0.15, 0.7, 0.8 - float(q) * 0.15), 5.0)
		c.draw_colored_polygon(Gfx.ellipse_pts(Vector2(700, gy), 68.0 * pk, 17.0 * pk), Color(0.05, 0.0, 0.1, 0.8))
	# princesse
	var lift_p := 190.0 * _eo((T - 6.4) / 2.6)
	if T > 9.0:
		lift_p += (T - 9.0) * (T - 9.0) * 90.0
	var pxr := 600.0 + maxf(0.0, T - 9.0) * 80.0
	var wob := sin(T * 26.0) * 3.0 * _sm((T - 6.4) / 0.4)
	var arms := 1.0 - _sm((T - 4.2) / 0.6)
	var scared := _sm((T - 4.6) / 0.4)
	Gfx.princess(c, Vector2(pxr + wob, gy), 1.5, T, -1.0, false, arms, scared, lift_p)
	# méchant (Roi Sombre)
	if T > 4.3:
		var vs := 1.55 * _eo((T - 4.3) / 0.7)
		var vx := lerpf(700.0, pxr + 70.0, _sm((T - 6.0) / 0.5))
		var cast := _sm((T - 5.6) / 0.8)
		Gfx.villain(c, Vector2(vx, gy), vs, T, -1.0, "roi", cast, lift_p)
		if T > 6.4 and T < 9.0:
			for q in range(6):
				var qa := T * 5.0 + float(q) * 1.05
				c.draw_circle(Vector2(pxr, gy - lift_p - 70.0) + Vector2(cos(qa) * 36.0, sin(qa) * 54.0), 4.0, Color(0.75, 0.3, 0.9, 0.8))
	# chevalier
	var hx := 0.0
	var walking := false
	var hurt := 0.0
	var hatk := 0.0
	if T < 2.8:
		hx = _seg(-60.0, 200.0, 0.0, 2.8)
		walking = true
	elif T < 5.2:
		hx = 200.0
	elif T < 6.8:
		hx = _seg(200.0, 340.0, 5.2, 6.8)
		walking = true
	elif T < 7.6:
		hx = 340.0
	else:
		hx = lerpf(340.0, 230.0, _eo((T - 7.6) / 0.6))
		hurt = 1.0 - _sm((T - 9.2) / 1.6) * 0.6
	_hero(c, hx, gy, 1.6, 1.0, walking, hatk, 0.0, hurt)
	if T > 9.6 and T < 12.0:
		var rk := 14.0 * sin((T - 9.6) * 4.0)
		c.draw_line(Vector2(hx + 40.0, gy - 120.0), Vector2(hx + 62.0 + rk, gy - 150.0), Color(1, 1, 1, 0.0), 1.0)
	# sbires
	if T > 7.0:
		for i in range(3):
			var ss := 1.05 * _eo((T - 7.0 - float(i) * 0.12) / 0.3)
			var sl := _sm((T - 13.2) / 1.0)
			if ss > 0.0 and sl < 1.0:
				Gfx.slime(c, Vector2(440.0 + float(i) * 56.0, gy + 4.0 + float(i % 2) * 6.0), ss * (1.0 - sl), T, float(i) * 2.0, false, Color("3a2a5a"))
	# onde de choc des sbires
	var wv := (T - 7.6) / 0.8
	if wv > 0.0 and wv < 1.0:
		var r := 420.0 * _eo(wv)
		_ell(c, Vector2(520, gy), r, r * 0.22, Color(0.8, 0.3, 1.0, 1.0 - wv), 12.0 * (1.0 - wv) + 2.0, 40)
	# tourbillon de départ
	if T > 10.8 and T < 12.4:
		var sk := (T - 10.8) / 1.6
		for q in range(10):
			var qa := T * 8.0 + float(q) * 0.628
			var cc := Vector2(pxr + 30.0, gy - lift_p - 80.0)
			c.draw_circle(cc + Vector2(cos(qa), sin(qa)) * (40.0 + sk * 60.0), 5.0 * (1.0 - sk), Color(0.8, 0.3, 1.0, 1.0 - sk))
	# obscurité finale
	if T > 12.5:
		c.draw_rect(Rect2(0, 0, 960, 540), Color(0.05, 0.0, 0.1, 0.25 * _sm((T - 12.5) / 1.5)))


# ================================================================ L'EMBUSCADE
func _draw_ambush(c: Control) -> void:
	var P: Dictionary = Data.LEVELS[clampi(lvl, 0, Data.LEVELS.size() - 1)]
	var sky: Array = P["sky"]
	var hill: Array = P["hill"]
	var grd: Array = P["ground"]
	var dark := _sm((T - 8.6) / 0.8) * (1.0 - _sm((T - 13.6) / 1.6) * 0.6)
	Gfx.vgrad(c, Rect2(-20, -20, 1000, 580), (sky[0] as Color).lerp(Color("1a0a2a"), dark * 0.65), (sky[1] as Color).lerp(Color("4a1a3a"), dark * 0.65))
	c.draw_circle(Vector2(150, 150), 40.0, Color(1.0, 0.96, 0.75, 0.9 * (1.0 - dark)))
	_grass_ground(c, (hill[0] as Color).lerp(Color("2a1a3a"), dark * 0.5), (hill[1] as Color).lerp(Color("2a1a3a"), dark * 0.5), (grd[0] as Color).lerp(Color("201830"), dark * 0.5))
	var gy := 420.0
	var heroface := 1.0
	# --- acteurs : positions
	var hx := 0.0
	var walking := false
	var hatk := 0.0
	var hurt := 0.0
	if T < 3.0:
		hx = _seg(-60.0, 380.0, 0.0, 3.0)
		walking = T < 2.95
	else:
		hx = 380.0
	if T > 3.0 and T < 3.5:
		hatk = (T - 3.0) / 0.5 * 0.9
	# repoussé par le méchant
	if T > 9.0:
		hx = lerpf(380.0, 240.0, _eo((T - 9.0) / 0.6))
		hurt = 1.0 - _sm((T - 14.0) / 1.6) * 0.6
	# --- la cage
	var open := _sm((T - 3.4) / 0.5)
	var cx := 640.0
	_cage(c, cx, gy, open, T > 3.4, false)
	# --- princesse
	var prx := cx
	var prlift := 0.0
	var pscared := 0.0
	var parms := 0.0
	var pjoy := 0.0
	var pface := -1.0
	var pwalk := false
	if T < 3.5:
		pscared = 0.6 * _sm((T - 1.0) / 0.5)
		prx = cx
	elif T < 5.0:
		prx = _seg(cx, 500.0, 3.5, 5.0)
		pwalk = T < 4.9
		pjoy = _sm((T - 4.4) / 0.4)
	elif T < 9.0:
		prx = 500.0
		pjoy = 1.0 - _sm((T - 8.0) / 0.6)
	else:
		prx = 500.0
		pscared = 1.0
	var vx := 760.0
	var vs := 1.55
	var vcast := 0.0
	var vlift := 0.0
	var vshow := false
	var carry := 0.0
	match vkind:
		"sorcier":
			vshow = T > 9.0 and T < 13.2
			vs = 1.55 * _eo((T - 9.0) / 0.6)
			vx = 780.0
			vcast = _sm((T - 9.8) / 0.6)
			carry = _sm((T - 10.6) / 1.8) * (1.0 - _sm((T - 12.6) / 0.6))
			prx = lerpf(prx, 740.0, carry) if T > 9.0 else prx
			prlift = 120.0 * carry
		"chevalier":
			vshow = T > 8.7 and T < 14.0
			vs = 1.5
			var drop := 1.0 - _eo((T - 8.7) / 0.5)
			vlift = 760.0 * drop
			vx = 600.0
			if T > 11.0:
				vx = 600.0 + (T - 11.0) * 170.0
				vlift = 240.0 * (T - 11.0) * (T - 11.0) * 0.5 + 40.0 * (T - 11.0)
			vcast = _sm((T - 9.4) / 0.5)
			if T > 10.4:
				prx = lerpf(500.0, vx - 50.0, _sm((T - 10.4) / 0.6))
				prlift = vlift + 40.0 * _sm((T - 10.4) / 0.6)
		_:
			vshow = T > 9.2 and T < 14.4
			vs = 1.55 * _eo((T - 9.2) / 0.8)
			vx = 700.0
			vcast = _sm((T - 9.8) / 0.6)
			if T > 10.8:
				var ck := (T - 10.8)
				vx = 700.0 + ck * 120.0
				vlift = ck * ck * 70.0
				prx = lerpf(500.0, vx - 60.0, _sm(ck / 0.8))
				prlift = vlift + 60.0 * _sm(ck / 0.6)
	# fond : traînée sombre avant le méchant
	if T > 8.4 and T < 9.4 and vkind == "roi":
		for i in range(18):
			var bx := fposmod(1100.0 - (T - 8.4) * 900.0 + float(i) * 60.0, 1200.0) - 100.0
			_crow(c, Vector2(bx, 90.0 + float((i * 47) % 260) + sin(T * 6.0 + float(i)) * 12.0), 1.0, T * 16.0 + float(i))
	if vkind == "sorcier" and T > 8.6 and T < 10.6:
		var rk := _sm((T - 8.6) / 0.4) * (1.0 - _sm((T - 10.0) / 0.6))
		for q in range(3):
			_ell(c, Vector2(vx, gy), (90.0 - float(q) * 20.0) * rk, (22.0 - float(q) * 5.0) * rk, Color(0.7, 0.4, 1.0, 0.9 - float(q) * 0.2), 5.0)
		c.draw_rect(Rect2(vx - 30.0 * rk, 120.0, 60.0 * rk, gy - 120.0), Color(0.8, 0.6, 1.0, 0.25 * rk))
	var showp := not (vkind == "sorcier" and T > 13.2) and not (vkind == "chevalier" and T > 14.0) and not (vkind == "roi" and T > 14.4)
	if showp:
		var wob := sin(T * 26.0) * 3.0 * clampf(maxf(prlift, vlift) / 40.0, 0.0, 1.0) * (1.0 if T > 9.0 else 0.0)
		Gfx.princess(c, Vector2(prx + wob, gy), 1.5, T, pface if (T < 3.5 or T > 9.0) else -1.0, pwalk, parms, pscared, prlift, pjoy)
	_cage(c, cx, gy, open, T > 3.4, true)
	# chevalier
	var jump := 0.0
	if T > 4.9 and T < 8.0:
		jump = 28.0 * absf(sin((T - 4.9) * 4.5))
	_hero(c, hx, gy, 1.6, heroface, walking, hatk, jump, hurt)
	if T > 3.3 and T < 4.0:
		for q in range(6):
			var qa := float(q) * 1.047 + T * 2.0
			_star4(c, Vector2(cx - 40.0, gy - 90.0) + Vector2(cos(qa), sin(qa)) * (20.0 + (T - 3.3) * 80.0), 9.0 * (1.0 - (T - 3.3) / 0.7), Color(1.0, 0.95, 0.5, 1.0 - (T - 3.3) / 0.7))
	# cœurs de joie
	if T > 4.8 and T < 8.0:
		for q in range(7):
			var ph := fposmod((T - 4.8) * 0.5 + float(q) * 0.14, 1.0)
			var hxp := lerpf(hx, prx, 0.5) + sin(float(q) * 2.7 + T * 2.0) * 50.0
			var a := sin(ph * PI)
			_heart(c, Vector2(hxp, gy - 130.0 - ph * 130.0), 11.0 + float(q % 3) * 3.0, Color(1.0, 0.35, 0.55, a))
	# méchant
	if vshow:
		Gfx.villain(c, Vector2(vx, gy), vs, T, -1.0, vkind, vcast, vlift)
	# marque d'alerte
	if T > 8.6 and T < 9.6:
		var a2 := 1.0 - _sm((T - 9.2) / 0.4)
		Gfx.ctext(c, "!", hx, gy - 190.0 + sin(T * 30.0) * 3.0, 54, Color(1.0, 0.25, 0.25, a2), 8)
	# onde de choc
	var wv := (T - 9.0) / 0.7
	if wv > 0.0 and wv < 1.0:
		var r := 360.0 * _eo(wv)
		var wc := Color(0.8, 0.3, 1.0, 1.0 - wv) if vkind != "chevalier" else Color(1.0, 0.5, 0.3, 1.0 - wv)
		_ell(c, Vector2(vx, gy), r, r * 0.22, wc, 12.0 * (1.0 - wv) + 2.0, 40)
	# étoiles d'étourdissement
	if T > 9.4 and T < 14.4:
		for q in range(3):
			var qa := T * 5.0 + float(q) * 2.094
			_star4(c, Vector2(hx, gy - 140.0) + Vector2(cos(qa) * 34.0, sin(qa) * 10.0), 9.0, Color("ffe14d"), qa)
	# poussière / départ
	if T > 13.0 and T < 14.4 and vkind == "sorcier":
		var sk := (T - 13.0) / 1.4
		for q in range(14):
			var qa := float(q) * 0.45 + T * 4.0
			c.draw_circle(Vector2(740.0, gy - 120.0) + Vector2(cos(qa), sin(qa)) * (30.0 + sk * 90.0), 6.0 * (1.0 - sk), Color(0.75, 0.4, 1.0, 1.0 - sk))
	# ombre qui retombe
	c.draw_rect(Rect2(0, 0, 960, 540), Color(0.04, 0.0, 0.1, 0.3 * dark))


func _cage(c: Control, x: float, gy: float, open: float, broken: bool, front: bool) -> void:
	var w := 150.0
	var h := 150.0
	var wood := Color("8a5a2a")
	var wood_d := Color("5a3a1a")
	if not front:
		c.draw_rect(Rect2(x - w * 0.5, gy - h, w, h), Color(0, 0, 0, 0.25))
		return
	Gfx.rect(c, Rect2(x - w * 0.5 - 8.0, gy - h - 14.0, w + 16.0, 16.0), 4.0, wood, 4.0)
	Gfx.rect(c, Rect2(x - w * 0.5 - 6.0, gy - 6.0, w + 12.0, 12.0), 4.0, wood_d, 4.0)
	for i in range(6):
		var bx := x - w * 0.5 + 10.0 + float(i) * (w - 20.0) / 5.0
		if i == 0 and open > 0.0:
			continue
		c.draw_line(Vector2(bx, gy - h), Vector2(bx, gy - 4.0), INK, 9.0)
		c.draw_line(Vector2(bx, gy - h), Vector2(bx, gy - 4.0), wood, 5.0)
	if open > 0.0:
		var hx := x - w * 0.5 + 10.0
		var sw := 38.0 * sin(open * 1.2)
		c.draw_line(Vector2(hx, gy - h), Vector2(hx - sw, gy - h + 6.0), INK, 9.0)
		c.draw_line(Vector2(hx, gy - 4.0), Vector2(hx - sw, gy - 8.0), INK, 9.0)
		c.draw_line(Vector2(hx - sw, gy - h + 6.0), Vector2(hx - sw, gy - 8.0), INK, 9.0)
		c.draw_line(Vector2(hx - sw, gy - h + 6.0), Vector2(hx - sw, gy - 8.0), wood, 5.0)
	if not broken:
		Gfx.rect(c, Rect2(x - w * 0.5 + 2.0, gy - h * 0.5 - 12.0, 22.0, 22.0), 4.0, Color("ffd23f"), 3.0)
		c.draw_circle(Vector2(x - w * 0.5 + 13.0, gy - h * 0.5 - 4.0), 3.0, INK)
