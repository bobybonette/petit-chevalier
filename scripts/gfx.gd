class_name Gfx
extends RefCounted
## Dessin vectoriel « cartoon » : formes remplies avec un gros contour sombre.
## Toutes les fonctions dessinent sur un CanvasItem (dans un signal draw ou _draw).

const INK := Color("2b1a14")
static var font: Font


# ---------------------------------------------------------------- géométrie
static func ellipse_pts(c: Vector2, rx: float, ry: float, n: int = 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n):
		var a := TAU * float(i) / float(n)
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


static func arc_pts(c: Vector2, r: float, a0: float, a1: float, n: int = 16) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n + 1):
		var a := a0 + (a1 - a0) * float(i) / float(n)
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts


static func rrect_pts(r: Rect2, rad: float, n: int = 6) -> PackedVector2Array:
	rad = minf(rad, minf(r.size.x, r.size.y) * 0.5)
	var pts := PackedVector2Array()
	var cs: Array = [
		[Vector2(r.end.x - rad, r.position.y + rad), -PI * 0.5],
		[Vector2(r.end.x - rad, r.end.y - rad), 0.0],
		[Vector2(r.position.x + rad, r.end.y - rad), PI * 0.5],
		[Vector2(r.position.x + rad, r.position.y + rad), PI],
	]
	for cn in cs:
		for i in range(n + 1):
			var a: float = float(cn[1]) + PI * 0.5 * float(i) / float(n)
			pts.append((cn[0] as Vector2) + Vector2(cos(a), sin(a)) * rad)
	return pts


static func qcurve(p0: Vector2, p1: Vector2, p2: Vector2, n: int = 8) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n + 1):
		var u := float(i) / float(n)
		pts.append(p0 * (1.0 - u) * (1.0 - u) + p1 * 2.0 * u * (1.0 - u) + p2 * u * u)
	return pts


static func _area(p: PackedVector2Array) -> float:
	var a := 0.0
	var n := p.size()
	for i in range(n):
		var q := p[(i + 1) % n]
		a += p[i].x * q.y - q.x * p[i].y
	return absf(a) * 0.5


# ---------------------------------------------------------------- formes de base
static func shape(ci: CanvasItem, pts: PackedVector2Array, fill: Color, lw: float = 4.0) -> void:
	if pts.size() < 3:
		return
	var outs: Array = Geometry2D.offset_polygon(pts, lw, Geometry2D.JOIN_ROUND)
	if outs.is_empty() or _area(outs[0]) < _area(pts):
		outs = Geometry2D.offset_polygon(pts, -lw, Geometry2D.JOIN_ROUND)
	for o in outs:
		ci.draw_colored_polygon(o, INK)
	ci.draw_colored_polygon(pts, fill)


static func blob(ci: CanvasItem, c: Vector2, rx: float, ry: float, fill: Color, lw: float = 4.0) -> void:
	shape(ci, ellipse_pts(c, rx, ry), fill, lw)


static func rect(ci: CanvasItem, r: Rect2, rad: float, fill: Color, lw: float = 4.0) -> void:
	shape(ci, rrect_pts(r, rad), fill, lw)


static func stroke(ci: CanvasItem, a: Vector2, b: Vector2, w: float, col: Color) -> void:
	ci.draw_line(a, b, col, w)
	ci.draw_circle(a, w * 0.5, col)
	ci.draw_circle(b, w * 0.5, col)


static func glass(ci: CanvasItem, pts: PackedVector2Array, a: float = 0.3) -> void:
	ci.draw_colored_polygon(pts, Color(1, 1, 1, a))


static func vgrad(ci: CanvasItem, r: Rect2, top: Color, bot: Color) -> void:
	var pts := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	ci.draw_polygon(pts, PackedColorArray([top, top, bot, bot]))


static func reset(ci: CanvasItem) -> void:
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)


# ---------------------------------------------------------------- texte
static func text(ci: CanvasItem, s: String, left: float, baseline: float, size: int, fill: Color = Color.WHITE, align: int = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0, outline: int = -1) -> void:
	var o: int = int(size / 5.0) if outline < 0 else outline
	ci.draw_string_outline(font, Vector2(left, baseline), s, align, width, size, o, INK)
	ci.draw_string(font, Vector2(left, baseline), s, align, width, size, fill)


static func ctext(ci: CanvasItem, s: String, cx: float, cy: float, size: int, fill: Color = Color.WHITE, outline: int = -1) -> void:
	text(ci, s, cx - 600.0, cy + size * 0.35, size, fill, HORIZONTAL_ALIGNMENT_CENTER, 1200.0, outline)


# ---------------------------------------------------------------- décors
static func sky(ci: CanvasItem, r: Rect2, top: Color, bot: Color) -> void:
	vgrad(ci, r, top, bot)


static func hill_y(x: float, y0: float, amp: float, k: int, sd: float, period: float = 1920.0) -> float:
	var w := TAU * float(k) / period
	return y0 - sin(x * w + sd) * amp - sin(x * w * 3.0 + sd * 2.0) * amp * 0.4


static func hills(ci: CanvasItem, x0: float, x1: float, y0: float, amp: float, col: Color, k: int, sd: float, bottom: float, period: float = 1920.0) -> void:
	var top := PackedVector2Array()
	var x := x0
	while x < x1:
		top.append(Vector2(x, hill_y(x, y0, amp, k, sd, period)))
		x += 10.0
	top.append(Vector2(x1, hill_y(x1, y0, amp, k, sd, period)))
	var pts := PackedVector2Array([Vector2(x0, bottom)])
	pts.append_array(top)
	pts.append(Vector2(x1, bottom))
	ci.draw_colored_polygon(pts, col)
	ci.draw_polyline(top, INK, 5.0, true)


static func sun(ci: CanvasItem, c: Vector2, r: float, t: float, col: Color = Color("ffe066")) -> void:
	for i in range(12):
		var a := t * 0.15 + TAU * float(i) / 12.0
		var tri := PackedVector2Array([Vector2(-8, -r - 4), Vector2(0, -r - 24), Vector2(8, -r - 4)])
		var rot := PackedVector2Array()
		for p in tri:
			rot.append(c + p.rotated(a))
		shape(ci, rot, Color("ffd23f"), 3.0)
	blob(ci, c, r, r, col, 5.0)
	glass(ci, ellipse_pts(c + Vector2(-r * 0.3, -r * 0.3), r * 0.25, r * 0.18, 14), 0.5)


static func cloud(ci: CanvasItem, pos: Vector2, s: float) -> void:
	var parts: Array = [[0.0, 0.0, 22.0], [26.0, -12.0, 28.0], [58.0, 2.0, 22.0]]
	for p in parts:
		ci.draw_circle(pos + Vector2(p[0], p[1]) * s, (float(p[2]) + 4.0) * s, INK)
	ci.draw_rect(Rect2(pos + Vector2(0, -8) * s, Vector2(58, 30) * s).grow(4.0 * s), INK)
	for p in parts:
		ci.draw_circle(pos + Vector2(p[0], p[1]) * s, float(p[2]) * s, Color.WHITE)
	ci.draw_rect(Rect2(pos + Vector2(0, -8) * s, Vector2(58, 30) * s), Color.WHITE)
	ci.draw_circle(pos + Vector2(20, 12) * s, 10.0 * s, Color(0.8, 0.9, 1.0, 0.5))


# ---------------------------------------------------------------- arbres détaillés
static func _star(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(10):
		var a: float = -PI * 0.5 + TAU * float(i) / 10.0
		var rr: float = r if i % 2 == 0 else r * 0.45
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	ci.draw_colored_polygon(pts, col)


static func _hash(a: int, b: int = 0) -> float:
	return fposmod(sin(float(a * 131 + b * 71) * 12.9898) * 43758.5453, 1.0)


## touffe de feuillage pointue (conifères)
static func _tuft(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color, seed: int = 0) -> void:
	var pts := PackedVector2Array()
	var n := 16
	for i in range(n):
		var a: float = TAU * float(i) / float(n)
		var k: float = 1.0 if i % 2 == 0 else 0.68 + _hash(seed, i) * 0.12
		pts.append(c + Vector2(cos(a) * rx * k, sin(a) * ry * k))
	shape(ci, pts, col, 3.5)
	var hi := PackedVector2Array()
	for i in range(n):
		var a2: float = TAU * float(i) / float(n)
		var k2: float = 0.55 if i % 2 == 0 else 0.38
		hi.append(c + Vector2(-rx * 0.18, -ry * 0.22) + Vector2(cos(a2) * rx * k2, sin(a2) * ry * k2))
	ci.draw_colored_polygon(hi, Color(1, 1, 1, 0.13))


static func oak(ci: CanvasItem, pos: Vector2, s: float, leaf: Color = Color("4fb84a"), seed: int = 0) -> void:
	var bark := Color("8a5a34")
	var bark_d := Color("5e3a20")
	var bark_l := Color("b07a48")
	ci.draw_colored_polygon(ellipse_pts(pos + Vector2(0, 3) * s, 58.0 * s, 9.0 * s), Color(0, 0, 0, 0.2))
	var trunk := PackedVector2Array([
		pos + Vector2(-38, 3) * s, pos + Vector2(-18, -8) * s, pos + Vector2(-12, -50) * s, pos + Vector2(-9, -96) * s,
		pos + Vector2(9, -96) * s, pos + Vector2(13, -50) * s, pos + Vector2(18, -8) * s, pos + Vector2(40, 3) * s,
		pos + Vector2(14, 6) * s, pos + Vector2(-12, 6) * s])
	shape(ci, trunk, bark, 4.0)
	ci.draw_colored_polygon(PackedVector2Array([pos + Vector2(3, -94) * s, pos + Vector2(9, -94) * s, pos + Vector2(13, -50) * s, pos + Vector2(18, -8) * s, pos + Vector2(36, 2) * s, pos + Vector2(10, 4) * s, pos + Vector2(6, -10) * s, pos + Vector2(4, -50) * s]), Color(bark_d, 0.55))
	ci.draw_colored_polygon(PackedVector2Array([pos + Vector2(-9, -92) * s, pos + Vector2(-5, -92) * s, pos + Vector2(-8, -50) * s, pos + Vector2(-13, -10) * s, pos + Vector2(-17, -8) * s, pos + Vector2(-12, -50) * s]), Color(bark_l, 0.6))
	for i in range(7):
		var by: float = -14.0 - float(i) * 12.0
		var bx: float = -6.0 + _hash(seed, i) * 12.0
		ci.draw_line(pos + Vector2(bx, by) * s, pos + Vector2(bx + 2.0, by - 8.0) * s, bark_d, 2.5 * s)
	# racines
	ci.draw_line(pos + Vector2(-20, -2) * s, pos + Vector2(-34, 2) * s, bark_d, 2.5 * s)
	ci.draw_line(pos + Vector2(20, -2) * s, pos + Vector2(36, 2) * s, bark_d, 2.5 * s)
	# branches
	stroke(ci, pos + Vector2(0, -70) * s, pos + Vector2(-36, -106) * s, 12.0 * s, INK)
	stroke(ci, pos + Vector2(4, -66) * s, pos + Vector2(42, -100) * s, 12.0 * s, INK)
	stroke(ci, pos + Vector2(0, -70) * s, pos + Vector2(-36, -106) * s, 7.0 * s, bark)
	stroke(ci, pos + Vector2(4, -66) * s, pos + Vector2(42, -100) * s, 7.0 * s, bark)
	# canopée
	var cs: Array = [Vector2(-44, -114), Vector2(-22, -138), Vector2(8, -148), Vector2(38, -132), Vector2(56, -106), Vector2(-56, -94), Vector2(0, -110), Vector2(26, -104), Vector2(-26, -106), Vector2(-4, -128)]
	var rs: Array = [24.0, 28.0, 32.0, 28.0, 21.0, 19.0, 33.0, 25.0, 26.0, 28.0]
	for i in range(cs.size()):
		var cc: Vector2 = pos + ((cs[i] as Vector2) + Vector2(_hash(seed, i) * 6.0 - 3.0, _hash(seed, i + 9) * 6.0 - 3.0)) * s
		ci.draw_circle(cc, (float(rs[i]) + 4.0) * s, INK)
	for i in range(cs.size()):
		ci.draw_circle(pos + (cs[i] as Vector2) * s, float(rs[i]) * s, leaf.darkened(0.2))
	for i in range(cs.size()):
		ci.draw_circle(pos + ((cs[i] as Vector2) + Vector2(-3, -5)) * s, float(rs[i]) * 0.86 * s, leaf)
	for i in range(cs.size()):
		if (cs[i] as Vector2).y < -100.0:
			ci.draw_circle(pos + ((cs[i] as Vector2) + Vector2(-8, -11)) * s, float(rs[i]) * 0.5 * s, leaf.lightened(0.2))
			var tc: Vector2 = pos + ((cs[i] as Vector2) + Vector2(-2, 4)) * s
			for k in range(3):
				var o: Vector2 = Vector2(float(k - 1) * 11.0, float(k % 2) * 6.0) * s
				ci.draw_line(tc + o, tc + o + Vector2(-4, -4) * s, leaf.darkened(0.35), 2.0 * s)
				ci.draw_line(tc + o, tc + o + Vector2(4, -4) * s, leaf.darkened(0.35), 2.0 * s)
	# lianes
	for i in range(3):
		var vx: float = -30.0 + float(i) * 34.0
		ci.draw_line(pos + Vector2(vx, -100) * s, pos + Vector2(vx + 3.0, -70.0 - _hash(seed, i + 20) * 16.0) * s, Color("2d7a2a"), 2.5 * s)


static func pine(ci: CanvasItem, pos: Vector2, s: float, leaf: Color = Color("2f7d45"), snow: bool = false, seed: int = 0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos + Vector2(0, 3) * s, 40.0 * s, 7.0 * s), Color(0, 0, 0, 0.2))
	rect(ci, Rect2(pos + Vector2(-7, -34) * s, Vector2(14, 40) * s), 3.0, Color("7a4a2a"), 3.5)
	for i in range(5):
		var y0: float = -26.0 - float(i) * 34.0
		var w: float = 56.0 - float(i) * 10.0
		var h: float = 52.0
		var pts := PackedVector2Array([pos + Vector2(0, y0 - h) * s, pos + Vector2(w, y0) * s])
		var teeth := 4
		for k in range(teeth):
			var u: float = 1.0 - float(k + 1) / float(teeth)
			pts.append(pos + Vector2(w * (u * 2.0 - 1.0) + w * 0.25, y0 - 9.0) * s)
			pts.append(pos + Vector2(w * (u * 2.0 - 1.0), y0 + (3.0 if k < teeth - 1 else 0.0)) * s)
		var col: Color = leaf.lightened(0.04 * float(i))
		shape(ci, pts, col, 3.5)
		ci.draw_colored_polygon(PackedVector2Array([pos + Vector2(0, y0 - h) * s, pos + Vector2(-w, y0) * s, pos + Vector2(-w * 0.35, y0) * s]), Color(1, 1, 1, 0.13))
		ci.draw_colored_polygon(PackedVector2Array([pos + Vector2(0, y0 - h) * s, pos + Vector2(w, y0) * s, pos + Vector2(w * 0.3, y0 - 2.0) * s]), Color(0, 0, 0, 0.14))
		if snow:
			ci.draw_colored_polygon(PackedVector2Array([pos + Vector2(0, y0 - h) * s, pos + Vector2(-w * 0.5, y0 - h * 0.42) * s, pos + Vector2(-w * 0.28, y0 - h * 0.55) * s, pos + Vector2(-w * 0.1, y0 - h * 0.38) * s, pos + Vector2(w * 0.12, y0 - h * 0.5) * s, pos + Vector2(w * 0.3, y0 - h * 0.4) * s, pos + Vector2(w * 0.5, y0 - h * 0.42) * s]), Color("f4fbff"))


## grand pin fin au tronc orangé, feuillage en touffes tout en haut
static func tallpine(ci: CanvasItem, pos: Vector2, s: float, leaf: Color = Color("2f7d45"), seed: int = 0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos + Vector2(0, 3) * s, 24.0 * s, 5.0 * s), Color(0, 0, 0, 0.2))
	var trunk := PackedVector2Array([pos + Vector2(-9, 4) * s, pos + Vector2(-5, -300) * s, pos + Vector2(5, -300) * s, pos + Vector2(10, 4) * s])
	shape(ci, trunk, Color("c9672a"), 3.5)
	ci.draw_colored_polygon(PackedVector2Array([pos + Vector2(2, -296) * s, pos + Vector2(5, -296) * s, pos + Vector2(10, 2) * s, pos + Vector2(3, 2) * s]), Color(0.3, 0.1, 0.05, 0.35))
	for i in range(9):
		var y: float = -20.0 - float(i) * 30.0
		ci.draw_line(pos + Vector2(-5, y) * s, pos + Vector2(5, y - 5.0) * s, Color(0.3, 0.1, 0.05, 0.5), 2.0 * s)
	var spots: Array = [Vector2(-34, -232), Vector2(30, -246), Vector2(-4, -276), Vector2(-26, -276), Vector2(34, -216), Vector2(0, -214)]
	for i in range(spots.size()):
		var c: Vector2 = pos + (spots[i] as Vector2) * s
		var to: Vector2 = pos + Vector2(0, (spots[i] as Vector2).y + 40.0) * s
		ci.draw_line(to, c, Color("8a4a22"), 4.0 * s)
	for i in range(spots.size()):
		_tuft(ci, pos + (spots[i] as Vector2) * s, (36.0 - float(i % 3) * 5.0) * s, 20.0 * s, leaf.lightened(0.02 * float(i)), seed + i)


static func cactus(ci: CanvasItem, pos: Vector2, s: float, col: Color = Color("5cae4a")) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos + Vector2(0, 3) * s, 36.0 * s, 6.0 * s), Color(0, 0, 0, 0.22))
	rect(ci, Rect2(pos + Vector2(-14, -120) * s, Vector2(28, 122) * s), 13.0 * s, col, 4.0)
	shape(ci, PackedVector2Array([pos + Vector2(14, -60) * s, pos + Vector2(36, -60) * s, pos + Vector2(36, -96) * s, pos + Vector2(26, -96) * s, pos + Vector2(26, -72) * s, pos + Vector2(14, -72) * s]), col, 4.0)
	shape(ci, PackedVector2Array([pos + Vector2(-14, -44) * s, pos + Vector2(-34, -44) * s, pos + Vector2(-34, -78) * s, pos + Vector2(-24, -78) * s, pos + Vector2(-24, -56) * s, pos + Vector2(-14, -56) * s]), col, 4.0)
	for rx in [-5.0, 5.0]:
		ci.draw_line(pos + Vector2(rx, -112) * s, pos + Vector2(rx, -6) * s, col.darkened(0.25), 2.0 * s)
	glass(ci, PackedVector2Array([pos + Vector2(-10, -112) * s, pos + Vector2(-6, -112) * s, pos + Vector2(-6, -10) * s, pos + Vector2(-10, -10) * s]), 0.25)
	ci.draw_circle(pos + Vector2(0, -124) * s, 5.0 * s, Color("ff6b9a"))


static func deadtree(ci: CanvasItem, pos: Vector2, s: float, col: Color = Color("3a2a30")) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos + Vector2(0, 3) * s, 40.0 * s, 6.0 * s), Color(0, 0, 0, 0.25))
	var trunk := PackedVector2Array([pos + Vector2(-16, 4) * s, pos + Vector2(-8, -60) * s, pos + Vector2(-5, -110) * s, pos + Vector2(5, -110) * s, pos + Vector2(9, -60) * s, pos + Vector2(18, 4) * s])
	shape(ci, trunk, col, 3.5)
	var br: Array = [[Vector2(-4, -80), Vector2(-40, -118)], [Vector2(4, -92), Vector2(38, -132)], [Vector2(0, -108), Vector2(-14, -150)], [Vector2(-30, -104), Vector2(-52, -100)], [Vector2(30, -118), Vector2(56, -112)]]
	for b in br:
		stroke(ci, pos + (b[0] as Vector2) * s, pos + (b[1] as Vector2) * s, 11.0 * s, INK)
	for b in br:
		stroke(ci, pos + (b[0] as Vector2) * s, pos + (b[1] as Vector2) * s, 6.0 * s, col)
	ci.draw_line(pos + Vector2(-9, -20) * s, pos + Vector2(-5, -90) * s, Color(1, 1, 1, 0.12), 3.0 * s)


## choix d'un arbre selon le niveau
static func tree_any(ci: CanvasItem, pos: Vector2, s: float, lvl: int, leaf: Color, seed: int) -> void:
	if lvl == 5:
		cactus(ci, pos, s * 0.7)
		return
	if lvl == 7:
		deadtree(ci, pos, s * 0.8)
		return
	var r: float = _hash(seed, 3)
	if lvl == 6:
		pine(ci, pos, s * 0.62, Color("6fa8c8"), true, seed)
	elif r < 0.4 and lvl != 3 and lvl != 8:
		oak(ci, pos, s * 0.85, leaf, seed)
	elif r < 0.75:
		pine(ci, pos, s * 0.62, leaf.darkened(0.25), false, seed)
	else:
		tallpine(ci, pos, s * 0.6, leaf.darkened(0.25), seed)


## ancien nom conservé pour la carte et le titre
static func tree(ci: CanvasItem, pos: Vector2, s: float = 1.0, leaf: Color = Color("4fb84a")) -> void:
	oak(ci, pos, s * 0.5, leaf, int(pos.x))


static func flower(ci: CanvasItem, pos: Vector2, s: float, col: Color) -> void:
	ci.draw_line(pos, pos + Vector2(0, 14) * s, Color("2d7a2a"), 2.5 * s)
	for i in range(5):
		var a: float = TAU * float(i) / 5.0
		ci.draw_circle(pos + Vector2(cos(a), sin(a)) * 4.5 * s, 4.2 * s, INK)
	for i in range(5):
		var a2: float = TAU * float(i) / 5.0
		ci.draw_circle(pos + Vector2(cos(a2), sin(a2)) * 4.5 * s, 3.0 * s, col)
	ci.draw_circle(pos, 3.0 * s, Color("f59e0b"))


## grande plante à larges feuilles (avant-plan)
static func plant(ci: CanvasItem, x: float, y: float, s: float, col: Color, seed: int = 0) -> void:
	for i in range(7):
		var a: float = -PI * 0.5 + (float(i) - 3.0) * 0.34
		var ln: float = (46.0 + _hash(seed, i) * 34.0) * s
		var tip := Vector2(x, y) + Vector2(cos(a), sin(a)) * ln
		var mid := Vector2(x, y) + Vector2(cos(a - 0.18), sin(a - 0.18)) * ln * 0.55
		var mid2 := Vector2(x, y) + Vector2(cos(a + 0.18), sin(a + 0.18)) * ln * 0.55
		shape(ci, PackedVector2Array([Vector2(x - 5.0 * s, y), mid, tip, mid2, Vector2(x + 5.0 * s, y)]), col.lightened(0.05 * float(i % 3)), 3.0)
		ci.draw_line(Vector2(x, y), tip, col.darkened(0.35), 1.8)


## feuillage suspendu en haut de l'écran, avec lianes
static func canopy(ci: CanvasItem, x0: float, x1: float, col: Color, seed: int = 0) -> void:
	var x := x0
	var i := 0
	while x < x1:
		var r: float = 46.0 + _hash(seed, i) * 30.0
		ci.draw_circle(Vector2(x, -10.0), r + 4.0, INK)
		i += 1
		x += 70.0
	x = x0
	i = 0
	while x < x1:
		var r2: float = 46.0 + _hash(seed, i) * 30.0
		ci.draw_circle(Vector2(x, -10.0), r2, col)
		ci.draw_circle(Vector2(x - 8.0, -18.0), r2 * 0.6, col.lightened(0.12))
		if i % 2 == 0:
			var ln: float = 40.0 + _hash(seed, i + 40) * 50.0
			ci.draw_line(Vector2(x + 10.0, r2 - 12.0), Vector2(x + 14.0, r2 + ln), INK, 5.0)
			ci.draw_line(Vector2(x + 10.0, r2 - 12.0), Vector2(x + 14.0, r2 + ln), Color("3f9a3a"), 2.5)
			ci.draw_circle(Vector2(x + 14.0, r2 + ln), 4.0, Color("3f9a3a"))
		i += 1
		x += 70.0




static func mountain(ci: CanvasItem, x: float, y: float, s: float, col: Color = Color("9a95b5")) -> void:
	shape(ci, PackedVector2Array([Vector2(x - 80 * s, y), Vector2(x, y - 110 * s), Vector2(x + 80 * s, y)]), col, 5.0)
	shape(ci, PackedVector2Array([Vector2(x - 24 * s, y - 80 * s), Vector2(x, y - 110 * s), Vector2(x + 24 * s, y - 80 * s), Vector2(x + 10 * s, y - 70 * s), Vector2(x, y - 82 * s), Vector2(x - 12 * s, y - 70 * s)]), Color.WHITE, 4.0)


static func flowers(ci: CanvasItem, seed_x: float = 0.0) -> void:
	var data: Array = [[60, 505, "ff6b9a"], [150, 520, "ffd23f"], [330, 512, "ffffff"], [520, 522, "ff6b9a"], [640, 508, "ffd23f"], [860, 518, "ffffff"], [920, 500, "ff6b9a"]]
	for d in data:
		var p := Vector2(float(d[0]) + seed_x, float(d[1]))
		ci.draw_line(p, p + Vector2(0, 14), Color("2d7a2a"), 4.0)
		ci.draw_circle(p, 10.0, INK)
		ci.draw_circle(p, 7.0, Color(str(d[2])))
		ci.draw_circle(p, 2.5, Color("f59e0b"))


static func castle(ci: CanvasItem, pos: Vector2, s: float, t: float, dark: bool = false, princess: bool = false) -> void:
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s, s), 0.0, pos))
	var stone := Color("7a6a8c") if dark else Color("ddd6ea")
	var stone2 := Color("5a4a6c") if dark else Color("bdb4d2")
	var roof := Color("8a2fb8") if dark else Color("e63946")
	rect(ci, Rect2(-55, -120, 110, 120), 2.0, stone, 5.0)
	for i in range(-55, 55, 28):
		rect(ci, Rect2(i, -136, 16, 18), 2.0, stone, 4.0)
	for yy in range(-100, -40, 20):
		ci.draw_line(Vector2(-55, yy), Vector2(55, yy), Color(0.17, 0.1, 0.08, 0.2), 2.0)
	var gate := PackedVector2Array([Vector2(-20, 0), Vector2(-20, -36)])
	gate.append_array(arc_pts(Vector2(0, -36), 20.0, PI, TAU, 10))
	gate.append(Vector2(20, 0))
	shape(ci, gate, Color("3a2418"), 4.0)
	for sd in [-1.0, 1.0]:
		var tx: float = sd * 80.0
		rect(ci, Rect2(tx - 25, -175, 50, 175), 2.0, stone2, 5.0)
		shape(ci, PackedVector2Array([Vector2(tx - 34, -175), Vector2(tx, -240), Vector2(tx + 34, -175)]), roof, 5.0)
		rect(ci, Rect2(tx - 8, -90, 16, 28), 8.0, Color("2a1a3a"), 3.0)
	ci.draw_line(Vector2(80, -240), Vector2(80, -272), INK, 4.0)
	shape(ci, PackedVector2Array([Vector2(80, -272), Vector2(110, -264 + sin(t * 5.0) * 3.0), Vector2(80, -254)]), Color("c0392b") if dark else Color("ffd23f"), 3.0)
	rect(ci, Rect2(-91, -150, 22, 32), 11.0, Color("2a1a3a"), 3.0)
	if princess:
		blob(ci, Vector2(-80, -130), 9, 9, Color("ffd23f"), 3.0)
		blob(ci, Vector2(-80, -128), 7, 7, Color("ffd9b3"), 2.5)
		shape(ci, PackedVector2Array([Vector2(-86, -137), Vector2(-83, -146), Vector2(-80, -139), Vector2(-77, -146), Vector2(-74, -137)]), Color("ffb400"), 2.0)
		stroke(ci, Vector2(-70, -122), Vector2(-58, -138 + sin(t * 6.0) * 6.0), 8.0, INK)
		stroke(ci, Vector2(-70, -122), Vector2(-58, -138 + sin(t * 6.0) * 6.0), 4.0, Color("ffd9b3"))
	reset(ci)


# ---------------------------------------------------------------- le chevalier (détaillé)
static func _elbow(a: Vector2, h: Vector2, l1: float, l2: float) -> Vector2:
	var d: float = clampf(a.distance_to(h), absf(l1 - l2) + 0.5, l1 + l2 - 0.5)
	var dir: Vector2 = (h - a).normalized()
	var aa: float = (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var hh: float = sqrt(maxf(l1 * l1 - aa * aa, 0.0))
	var perp := Vector2(-dir.y, dir.x)
	var e1: Vector2 = a + dir * aa + perp * hh
	var e2: Vector2 = a + dir * aa - perp * hh
	return e1 if e1.y > e2.y else e2


static func knight(ci: CanvasItem, pos: Vector2, s: float, cls: String, t: float, face: float = 1.0, walk: bool = false, atk: float = 0.0, sq: Vector2 = Vector2.ONE, shadow: bool = true, wp: Dictionary = {}, air: float = 0.0, hurt: float = 0.0, guard: float = 0.0) -> void:
	var K: Dictionary = Data.CLASSES.get(cls, Data.CLASSES["guerrier"])
	var main: Color = K["main"]
	var dark: Color = K["dark"]
	var light: Color = K["light"]
	var wcol: Color = wp.get("col", Color("e8eef5"))
	var wtier: int = int(wp.get("tier", 1))
	var wsmall: bool = float(wp.get("dmg", 4.0)) < 3.5
	var metal := Color("c0c7d3")
	var metal_d := Color("8f98ab")
	var skin := Color("f2c9a0")
	var walking: bool = walk and air <= 0.0
	var ph: float = t * 14.0
	var wk: float = sin(ph) if walking else 0.0
	var bobv: float = (absf(wk) * 3.0) if walking else (sin(t * 3.0) * 1.2)
	var bob := 0.0
	var kk: float = clampf(atk, 0.0, 1.0)
	var lunge: float = sin(clampf((kk - 0.25) / 0.5, 0.0, 1.0) * PI) if atk > 0.0 else 0.0
	var windup: float = clampf(1.0 - absf(kk - 0.1) / 0.15, 0.0, 1.0) if atk > 0.0 else 0.0
	var lean: float = (0.07 if walking else sin(t * 3.0) * 0.015)
	if air > 0.0:
		lean = 0.1
	lean += -0.15 * windup + 0.3 * lunge - 0.3 * hurt - 0.06 * guard
	bobv -= guard * 2.5
	var base := Transform2D(0.0, Vector2(s * face * sq.x, s * sq.y), 0.0, pos)
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s * face * sq.x, s * sq.y), 0.0, pos))
	if shadow:
		ci.draw_colored_polygon(ellipse_pts(Vector2.ZERO, 28.0, 7.0), Color(0, 0, 0, 0.25))
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -24.0 - bobv)) * Transform2D(0.0, Vector2(0, 24.0))
	var neck := Vector2(0, -56)
	var hrot: float = -lean * 0.5 + (sin(ph * 2.0 + 0.8) * 0.04 if walking else sin(t * 2.2) * 0.02) + 0.05 * lunge - 0.25 * hurt
	var Mh: Transform2D = Mt * Transform2D(hrot, neck) * Transform2D(0.0, -neck)
	var crot: float = 0.1 + (0.18 * (0.5 + 0.5 * sin(ph * 0.5 + 1.0)) if walking else sin(t * 2.5) * 0.04) + 0.25 * lunge + (0.2 if air > 0.0 else 0.0)
	var Mc: Transform2D = Mt * Transform2D(crot, Vector2(-10, -50)) * Transform2D(0.0, Vector2(10, 50))
	# cape : doublure claire et bord déchiré
	ci.draw_set_transform_matrix(Mc)
	var cw: float = sin(t * 4.0) * 3.0
	var cape := PackedVector2Array([Vector2(-14, -50 - bob), Vector2(-26 - cw, -38), Vector2(-34, -22), Vector2(-31, -13), Vector2(-25, -18), Vector2(-21, -9), Vector2(-15, -16), Vector2(-9, -9), Vector2(-4, -22)])
	shape(ci, cape, dark, 4.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-15, -46 - bob), Vector2(-25 - cw, -37), Vector2(-29, -24), Vector2(-15, -30)]), Color(main, 0.5))
	ci.draw_set_transform_matrix(Mt)
	# carquois de l'archer
	if cls == "archer":
		ci.draw_set_transform_matrix(Mt * Transform2D(-0.35, Vector2(-15, -50 - bob)))
		rect(ci, Rect2(-6, -4, 12, 34), 4.0, Color("7a4a1e"), 3.0)
		rect(ci, Rect2(-6, 14, 12, 4), 1.0, Color("d9a566"), 2.0)
		for k in range(3):
			ci.draw_line(Vector2(-3 + k * 3, -4), Vector2(-3 + k * 3, -18), Color("d9c7a0"), 2.0)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-5 + k * 3, -18), Vector2(-3 + k * 3, -26), Vector2(-1 + k * 3, -18)]), main)
		ci.draw_set_transform_matrix(Mt)
	# jambes articulées (cuisse, genou, botte)
	for sd in [-1.0, 1.0]:
		var lph: float = ph + (0.0 if sd > 0.0 else PI)
		var th: float = sin(lph) * 0.62 if walking else (sd * 0.07)
		var fx: float = max(0.0, sin(lph + 1.3)) * 0.95 if walking else 0.0
		if air > 0.0:
			th = -0.55 if sd > 0.0 else 0.35
			fx = 0.9 if sd > 0.0 else 0.6
		if atk > 0.0:
			th += sd * (0.28 * lunge) - sd * 0.12 * windup
		var Tl: Transform2D = base * Transform2D(th, Vector2(sd * 8.0, -24.0 - bobv))
		ci.draw_set_transform_matrix(Tl)
		rect(ci, Rect2(-7, -2, 14, 16), 5.0, Color("6b5a4e"), 4.0)
		var Tk: Transform2D = Tl * Transform2D(fx, Vector2(0, 13))
		ci.draw_set_transform_matrix(Tk)
		rect(ci, Rect2(-6.5, -1, 13, 12), 4.0, Color("5a493d"), 3.5)
		blob(ci, Vector2(0, 0), 5.5, 4.5, Color("8f98ab"), 2.5)
		var Tf: Transform2D = Tk * Transform2D(-(th + fx) * 0.8, Vector2(0, 11))
		ci.draw_set_transform_matrix(Tf)
		rect(ci, Rect2(-8, -2, 21, 12), 4.0, Color("4a3426"), 3.5)
		rect(ci, Rect2(-8, -3, 20, 4), 2.0, Color("8a6a44"), 2.5)
		ci.draw_circle(Vector2(-2, 5), 1.4, Color(1, 1, 1, 0.35))
	ci.draw_set_transform_matrix(Mt)
	# corps
	rect(ci, Rect2(-18, -50 - bob, 36, 34), 12.0, main, 4.0)
	var tab := PackedVector2Array([Vector2(-18, -27 - bob), Vector2(18, -27 - bob), Vector2(21, -13), Vector2(11, -18), Vector2(0, -11), Vector2(-11, -18), Vector2(-21, -13)])
	shape(ci, tab, main.lightened(0.08), 3.5)
	if cls == "mage":
		for sx in [-12.0, 0.0, 12.0]:
			_star(ci, Vector2(sx, -19 - (0.0 if sx == 0.0 else 3.0)), 3.2, Color("ffd23f"))
	rect(ci, Rect2(-12, -50 - bob, 24, 20), 7.0, metal, 3.0)
	var ec := Vector2(0, -40 - bob)
	if cls == "guerrier":
		shape(ci, PackedVector2Array([ec + Vector2(0, -8), ec + Vector2(6, 0), ec + Vector2(0, 8), ec + Vector2(-6, 0)]), main, 2.5)
	elif cls == "mage":
		_star(ci, ec, 8.0, Color("ffb400"))
	elif cls == "archer":
		blob(ci, ec, 7, 4.5, Color("3cb44b"), 2.5)
		ci.draw_line(ec + Vector2(-7, 3), ec + Vector2(7, -3), Color("1f7a2b"), 1.8)
	else:
		rect(ci, Rect2(ec + Vector2(-2.5, -8), Vector2(5, 16)), 1.0, Color("ffd23f"), 2.0)
		rect(ci, Rect2(ec + Vector2(-7, -3), Vector2(14, 5)), 1.0, Color("ffd23f"), 2.0)
	ci.draw_colored_polygon(rrect_pts(Rect2(6, -48 - bob, 11, 30), 5.0), Color(0, 0, 0, 0.13))
	rect(ci, Rect2(-18, -32 - bob, 36, 7), 3.0, Color("7a4a1e"), 3.0)
	rect(ci, Rect2(-5, -33 - bob, 10, 9), 2.0, Color("ffd23f"), 2.5)
	for rx in [-13.0, -9.0, 9.0, 13.0]:
		ci.draw_circle(Vector2(rx, -28.5 - bob), 1.5, Color("e8b86a"))
	glass(ci, rrect_pts(Rect2(-11, -47 - bob, 9, 5), 3.0), 0.3)
	# épaulières
	for sd in [-1.0, 1.0]:
		blob(ci, Vector2(sd * 20.0, -48 - bob), 11, 9, metal, 3.5)
		ci.draw_circle(Vector2(sd * 20.0 - 3.0, -51 - bob), 2.4, Color(1, 1, 1, 0.65))
		ci.draw_circle(Vector2(sd * 20.0 + 3.0, -45 - bob), 1.5, metal_d)
	# bras articulés (épaule, coude, main) avec cinématique inverse
	var sleeve: Color = main.darkened(0.12)
	var rest_h := Vector2(22, -38)
	var hand: Vector2 = rest_h
	var guard_h := Vector2(30, -54) if (cls == "guerrier" or cls == "paladin") else Vector2(27, -48)
	if walking:
		hand += Vector2(sin(ph + PI) * 6.0, -absf(sin(ph)) * 2.0)
	if atk > 0.0:
		if cls == "guerrier" or cls == "paladin":
			var p0: Vector2 = rest_h
			var p1 := Vector2(-2, -70)
			var p2 := Vector2(33, -33)
			if kk < 0.25:
				hand = p0.lerp(p1, kk / 0.25)
			elif kk < 0.55:
				hand = p1.lerp(p2, (kk - 0.25) / 0.3)
			else:
				hand = p2.lerp(p0, (kk - 0.55) / 0.45)
		elif cls == "mage":
			hand = rest_h.lerp(Vector2(28, -50), sin(kk * PI))
		else:
			hand = rest_h.lerp(Vector2(31, -47), sin(kk * PI))
	if guard > 0.0:
		hand = hand.lerp(guard_h, guard)
	if air > 0.0:
		hand += Vector2(4, -10)
	var bh := Vector2(-22, -34)
	if walking:
		bh += Vector2(sin(ph) * 6.0, -absf(sin(ph)) * 2.0)
	bh += Vector2(lunge * 10.0, -lunge * 4.0)
	if guard > 0.0:
		bh = bh.lerp(Vector2(17, -44), guard)
	if air > 0.0:
		bh += Vector2(-4, -12)
	var sh_f := Vector2(17, -46)
	var sh_b := Vector2(-17, -46)
	var el_b: Vector2 = _elbow(sh_b, bh, 16.0, 16.0)
	stroke(ci, sh_b, el_b, 13.0, INK)
	stroke(ci, el_b, bh, 12.0, INK)
	stroke(ci, sh_b, el_b, 8.0, sleeve)
	stroke(ci, el_b, bh, 7.0, Color("8f98ab") if cls == "guerrier" or cls == "paladin" else sleeve)
	var el_f: Vector2 = _elbow(sh_f, hand, 17.0, 17.0)
	stroke(ci, sh_f, el_f, 13.0, INK)
	stroke(ci, el_f, hand, 12.0, INK)
	stroke(ci, sh_f, el_f, 8.0, sleeve)
	stroke(ci, el_f, hand, 7.0, Color("8f98ab") if cls == "guerrier" or cls == "paladin" else sleeve)
	ci.draw_circle(el_f, 2.0, Color(1, 1, 1, 0.35))
	# arme
	if wp.get("hide", false):
		pass
	elif cls == "guerrier":
		var ang: float = (-1.3 + atk * 2.8) if atk > 0.0 else lerpf(-0.25 + sin(t * 3.0) * 0.04, 0.14, guard)
		ci.draw_set_transform_matrix(Mt * Transform2D(ang, hand))
		if wtier >= 3:
			ci.draw_circle(Vector2(0, -36), 34.0, Color(wcol, 0.25))
		var bw: float = 3.0 if wsmall else 5.0
		shape(ci, PackedVector2Array([Vector2(-bw, -8), Vector2(-bw, -54), Vector2(0, -64), Vector2(bw, -54), Vector2(bw, -8)]), wcol, 3.5)
		ci.draw_line(Vector2(0, -10), Vector2(0, -56), Color(0.47, 0.55, 0.67, 0.7), 2.0)
		ci.draw_line(Vector2(-bw + 1.5, -12), Vector2(-bw + 1.5, -50), Color(1, 1, 1, 0.5), 1.6)
		rect(ci, Rect2(-13, -13, 26, 7), 3.0, Color("ffd23f"), 3.0)
		ci.draw_circle(Vector2(0, -9.5), 1.8, Color("d62828"))
		rect(ci, Rect2(-3, -7, 6, 16), 3.0, Color("7a4a1e"), 3.0)
		blob(ci, Vector2(0, 10), 4, 4, Color("ffd23f"), 2.0)
	elif cls == "paladin":
		var ang2: float = (-1.7 + atk * 3.2) if atk > 0.0 else lerpf(-0.3 + sin(t * 3.0) * 0.04, 0.4, guard)
		ci.draw_set_transform_matrix(Mt * Transform2D(ang2, hand))
		rect(ci, Rect2(-3.5, -52, 7, 66), 3.0, Color("8a5a34"), 3.5)
		if wtier >= 3:
			ci.draw_circle(Vector2(0, -64), 40.0, Color(wcol, 0.25))
		var hw: float = 15.0 if wsmall else 19.0
		rect(ci, Rect2(-hw, -78, hw * 2.0, 28), 6.0, wcol, 4.0)
		rect(ci, Rect2(-hw, -68, hw * 2.0, 7), 2.0, Color("ffd23f"), 3.0)
		for sp in [-1.0, 1.0]:
			shape(ci, PackedVector2Array([Vector2(sp * hw, -72), Vector2(sp * (hw + 9.0), -64), Vector2(sp * hw, -56)]), wcol.darkened(0.1), 2.5)
		glass(ci, rrect_pts(Rect2(-hw + 4, -75, 8, 4), 2.0), 0.4)
	elif cls == "mage":
		var ang3: float = (-0.15 + sin(atk * PI) * 0.7) if atk > 0.0 else lerpf(-0.12 + sin(t * 2.0) * 0.03, 1.38, guard)
		ci.draw_set_transform_matrix(Mt * Transform2D(ang3, hand))
		rect(ci, Rect2(-3.5, -72, 7, 100), 3.0, Color("8a5a34"), 3.5)
		for kn in range(3):
			ci.draw_line(Vector2(-3, -50 + kn * 22), Vector2(3, -46 + kn * 22), Color("5e3a20"), 2.0)
		var gl: float = 16.0 + sin(t * 5.0) * 2.0 + ((sin(atk * PI) * 14.0) if atk > 0.0 else 0.0)
		var oc: Color = wcol if wp.has("col") else light
		ci.draw_circle(Vector2(0, -82), gl + (8.0 if wtier >= 3 else 0.0), Color(oc, 0.35))
		blob(ci, Vector2(0, -82), 11, 11, oc, 3.5)
		ci.draw_circle(Vector2(-3, -85), 3.0, Color(1, 1, 1, 0.8))
		for pr in range(3):
			var pa: float = t * 3.0 + float(pr) * 2.1
			ci.draw_circle(Vector2(cos(pa) * 18.0, -82.0 + sin(pa) * 8.0), 2.0, Color(oc, 0.8))
	else:
		ci.draw_set_transform_matrix(Mt * Transform2D(lerpf(-0.05, 0.0, guard), hand))
		var pull: float = (sin(atk * PI) * 14.0) if atk > 0.0 else 0.0
		var arc := arc_pts(Vector2(-14, -4), 34.0, -1.1, 1.1, 14)
		ci.draw_polyline(arc, INK, 11.0, true)
		if wtier >= 3:
			ci.draw_polyline(arc, Color(wcol, 0.3), 16.0, true)
		ci.draw_polyline(arc, wcol if wp.has("col") else Color("a8703a"), 5.0, true)
		var ex := -14.0 + 34.0 * cos(1.1)
		var ey := 34.0 * sin(1.1) - 4.0
		ci.draw_polyline(PackedVector2Array([Vector2(ex, -ey - 8), Vector2(ex - pull, -4), Vector2(ex, ey)]), INK, 2.5, true)
		if pull > 1.0:
			stroke(ci, Vector2(ex - pull, -4), Vector2(ex + 34, -4), 4.0, INK)
			ci.draw_line(Vector2(ex - pull, -4), Vector2(ex + 34, -4), Color("d9c7a0"), 2.0)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(ex + 32, -8), Vector2(ex + 44, -4), Vector2(ex + 32, 0)]), Color("cfd6e0"))
	ci.draw_set_transform_matrix(Mt)
	# main arrière / bouclier
	var glove: Color = skin if (cls == "mage" or cls == "archer") else metal
	if cls == "guerrier":
		ci.draw_set_transform_matrix(Mt * Transform2D(0.0, bh))
		var sh := PackedVector2Array([Vector2(-14, -17), Vector2(14, -17), Vector2(14, 4)])
		sh.append_array(qcurve(Vector2(14, 4), Vector2(14, 21), Vector2(0, 28), 6))
		sh.append_array(qcurve(Vector2(0, 28), Vector2(-14, 21), Vector2(-14, 4), 6))
		shape(ci, sh, dark, 4.0)
		ci.draw_polyline(PackedVector2Array([Vector2(-10, -13), Vector2(10, -13), Vector2(10, 4), Vector2(0, 21), Vector2(-10, 4), Vector2(-10, -13)]), Color(1, 1, 1, 0.25), 2.0, true)
		shape(ci, PackedVector2Array([Vector2(0, -10), Vector2(8, 4), Vector2(0, 17), Vector2(-8, 4)]), Color("ffd23f"), 3.0)
		for rv in [Vector2(-10, -13), Vector2(10, -13)]:
			ci.draw_circle(rv, 1.6, Color("ffe9a0"))
		ci.draw_set_transform_matrix(Mt)
	else:
		blob(ci, bh, 7.5, 7.5, glove, 3.0)
	blob(ci, hand, 8.0, 8.0, glove, 3.0)
	ci.draw_circle(hand + Vector2(-2.5, -2.5), 2.0, Color(1, 1, 1, 0.5))
	# écharpe (archer)
	if cls == "archer":
		var scf := PackedVector2Array([Vector2(-8, -78 - bob + 22), Vector2(-26, -64 - bob + sin(t * 5.0) * 3.0), Vector2(-32, -54 - bob), Vector2(-20, -58 - bob), Vector2(-6, -66 - bob)])
		shape(ci, scf, main, 3.0)
	# panache / ailes derrière la tête
	ci.draw_set_transform_matrix(Mh)
	var hy := -76.0 - bob
	if cls == "guerrier":
		var pl := qcurve(Vector2(-4, -98 - bob), Vector2(-30, -126 - bob + sin(t * 5.0) * 2.0), Vector2(-36, -92 - bob), 8)
		pl.append_array(qcurve(Vector2(-36, -92 - bob), Vector2(-16, -98 - bob), Vector2(-4, -98 - bob), 6))
		shape(ci, pl, main, 3.5)
		ci.draw_polyline(qcurve(Vector2(-6, -100 - bob), Vector2(-26, -118 - bob), Vector2(-32, -98 - bob), 6), Color(1, 1, 1, 0.3), 2.0, true)
	elif cls == "paladin":
		for wi in range(3):
			var wing := PackedVector2Array()
			var wa: float = -0.9 + float(wi) * 0.28 + sin(t * 4.0) * 0.06
			for p in ellipse_pts(Vector2(-10, 0), 30.0 - float(wi) * 4.0, 9.0, 20):
				wing.append(Vector2(-24, -88 - bob + float(wi) * 5.0) + p.rotated(wa))
			shape(ci, wing, Color.WHITE if wi == 0 else Color("e6eefc"), 3.0)
	# tête
	blob(ci, Vector2(0, hy), 27, 27, metal, 4.0)
	ci.draw_arc(Vector2(0, hy), 23.0, PI * 1.02, PI * 1.98, 20, metal_d, 4.0)
	glass(ci, ellipse_pts(Vector2(-11, hy - 14), 9.0, 5.0, 14), 0.55)
	ci.draw_circle(Vector2(-14, hy - 4), 1.8, metal_d)
	ci.draw_circle(Vector2(-16, hy + 5), 1.8, metal_d)
	blob(ci, Vector2(-9, hy + 15), 11, 7, metal_d, 3.0)
	rect(ci, Rect2(-6, hy - 9, 33, 17), 8.0, Color("2a2230"), 3.5)
	ci.draw_line(Vector2(-3, hy - 9), Vector2(26, hy - 9), metal_d, 3.0)
	ci.draw_line(Vector2(9, hy - 9), Vector2(9, hy + 8), Color(metal_d, 0.6), 2.0)
	var blink: bool = fposmod(t, 3.6) < 0.12
	for ex2 in [8.0, 19.0]:
		if blink:
			ci.draw_line(Vector2(ex2 - 4, hy - 1), Vector2(ex2 + 4, hy - 1), Color.WHITE, 2.5)
		else:
			ci.draw_circle(Vector2(ex2, hy - 1), 4.5, Color.WHITE)
			ci.draw_circle(Vector2(ex2 + 1.2, hy - 1), 2.2, INK)
			ci.draw_circle(Vector2(ex2 + 0.2, hy - 2.2), 0.9, Color.WHITE)
	blob(ci, Vector2(-14, hy + 8), 2.5, 2.5, Color("e0e5ec"), 2.0)
	# couvre-chef et détails de classe
	if cls == "mage":
		var bd := PackedVector2Array([Vector2(2, hy + 8), Vector2(26, hy + 8), Vector2(23, hy + 24), Vector2(17, hy + 19), Vector2(12, hy + 32), Vector2(7, hy + 20), Vector2(2, hy + 26)])
		shape(ci, bd, Color("f4f4fa"), 3.0)
		var hat := qcurve(Vector2(-28, hy - 16), Vector2(-10, hy - 70), Vector2(22 + sin(t * 3.0) * 3.0, hy - 52), 10)
		hat.append_array(qcurve(Vector2(22 + sin(t * 3.0) * 3.0, hy - 52), Vector2(14, hy - 40), Vector2(28, hy - 16), 8))
		shape(ci, hat, main, 4.0)
		blob(ci, Vector2(0, hy - 16), 36, 9, dark, 4.0)
		ci.draw_line(Vector2(-22, hy - 22), Vector2(22, hy - 24), Color("ffd23f"), 4.0)
		_star(ci, Vector2(-3, hy - 40), 5.5, Color("ffd23f"))
		_star(ci, Vector2(10, hy - 33), 3.0, Color("ffe9a0"))
	elif cls == "archer":
		var cap := arc_pts(Vector2(0, hy - 4), 28.0, PI * 1.05, PI * 1.95, 12)
		cap.append(Vector2(20, hy - 14))
		cap.append(Vector2(0, hy - 20))
		cap.append(Vector2(-20, hy - 14))
		shape(ci, cap, main, 4.0)
		ci.draw_line(Vector2(-18, hy - 16), Vector2(18, hy - 16), dark, 3.0)
		var fe := qcurve(Vector2(-6, hy - 26), Vector2(-22, hy - 50), Vector2(-40, hy - 40 + sin(t * 4.0) * 2.0), 6)
		fe.append_array(qcurve(Vector2(-40, hy - 40 + sin(t * 4.0) * 2.0), Vector2(-22, hy - 36), Vector2(-6, hy - 26), 6))
		shape(ci, fe, Color.WHITE, 3.0)
		ci.draw_line(Vector2(-8, hy - 28), Vector2(-34, hy - 40), Color(0.6, 0.7, 0.8, 0.8), 1.8)
	elif cls == "paladin":
		shape(ci, PackedVector2Array([Vector2(-8, hy - 25), Vector2(0, hy - 42), Vector2(8, hy - 25)]), main, 3.5)
		var halo := ellipse_pts(Vector2(0, hy - 48), 20.0, 6.0, 20)
		halo.append(halo[0])
		ci.draw_polyline(halo, Color("ffd23f", 0.35), 9.0, true)
		ci.draw_polyline(halo, Color("ffd23f"), 3.5, true)
	else:
		blob(ci, Vector2(8, hy - 27), 4, 4, main, 2.5)
		ci.draw_arc(Vector2(0, hy), 27.0, PI * 1.35, PI * 1.65, 8, dark, 4.0)
	reset(ci)


static func slime(ci: CanvasItem, pos: Vector2, s: float, t: float, ph: float = 0.0, flash: bool = false, col: Color = Color("7bd35a")) -> void:
	var a: float = t * 3.0 + ph
	var sn: float = sin(a)
	var hop: float = absf(sn)
	var vy: float = cos(a) * signf(sn)
	var h: float = hop * 18.0
	var ground: float = pow(1.0 - hop, 4.0)
	var sy: float = 1.0 - ground * 0.24 + hop * 0.14
	var sx: float = 1.0 + ground * 0.2 - hop * 0.1
	ci.draw_colored_polygon(ellipse_pts(pos, 26.0 * s * (1.0 - hop * 0.3), 6.0 * s), Color(0, 0, 0, 0.25))
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s * sx, s * sy), 0.0, pos + Vector2(0, -h)))
	var lag: float = vy * 2.6 * hop
	var body := qcurve(Vector2(-28, 0), Vector2(-32, -46), Vector2(0, -48), 8)
	body.append_array(qcurve(Vector2(0, -48), Vector2(32, -46), Vector2(28, 0), 8))
	for i in range(body.size()):
		var wgt: float = pow(clampf(-body[i].y / 48.0, 0.0, 1.0), 2.0)
		body[i].x += sin(t * 9.0 + body[i].y * 0.14 + ph) * 1.7 * wgt * (0.4 + hop)
		body[i].y -= lag * wgt * 0.8
	var body_col: Color = Color.WHITE if flash else col
	# petits bras de gelée qui battent
	for sd in [-1.0, 1.0]:
		var ay: float = -17.0 - vy * 7.0 * hop + sin(t * 6.0 + sd) * 1.5
		blob(ci, Vector2(sd * 31.0, ay), 7.5, 5.5, body_col.darkened(0.04), 3.5)
	shape(ci, body, body_col, 4.0)
	# ventre translucide et bulles
	ci.draw_colored_polygon(ellipse_pts(Vector2(0, -8), 20.0, 8.0, 14), Color(1, 1, 1, 0.16))
	ci.draw_colored_polygon(rrect_pts(Rect2(6, -30, 20, 28), 10.0), Color(0, 0, 0, 0.1))
	for bb in [Vector2(14, -14), Vector2(-18, -10), Vector2(20, -28)]:
		var bp: Vector2 = bb + Vector2(0, sin(t * 2.0 + bb.x) * 2.0)
		ci.draw_circle(bp, 3.0, Color(1, 1, 1, 0.35))
		ci.draw_circle(bp + Vector2(-0.8, -0.8), 1.0, Color(1, 1, 1, 0.7))
	glass(ci, ellipse_pts(Vector2(-12, -34 - lag * 0.5), 6.0, 9.0, 14), 0.45)
	# sourcils fâchés + yeux (suivent avec un léger retard)
	for ex in [-9.0, 9.0]:
		blob(ci, Vector2(ex, -22 + lag), 6.5, 6.5, Color.WHITE, 2.5)
		ci.draw_circle(Vector2(ex + 1.5, -21 + lag), 3.0, INK)
		ci.draw_circle(Vector2(ex + 0.6, -22.4 + lag), 1.0, Color.WHITE)
	ci.draw_line(Vector2(-15, -33 + lag), Vector2(-4, -29 + lag), INK, 3.0)
	ci.draw_line(Vector2(15, -33 + lag), Vector2(4, -29 + lag), INK, 3.0)
	var mo: float = clampf(vy * hop, 0.0, 1.0)
	ci.draw_polyline(arc_pts(Vector2(0, -10 + lag), 6.0 + mo * 2.0, 0.1, PI - 0.1, 8), INK, 3.0 + mo * 2.0, true)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-3, -9 + lag), Vector2(-1, -5 + lag), Vector2(1, -9 + lag)]), Color.WHITE)
	# goutte qui coule
	ci.draw_colored_polygon(ellipse_pts(Vector2(22, 4 + hop * 3.0), 3.0, 5.0, 8), body_col.darkened(0.05) if not flash else Color.WHITE)
	reset(ci)


## crouch : 0..1 (se ramasse avant de bondir), run : en course, boss : version géante aux yeux rouges
static func wolf(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, run: bool, crouch: float, flash: bool, boss: bool = false, steel: bool = false) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 40.0 * s, 8.0 * s), Color(0, 0, 0, 0.25))
	var fur: Color = Color("4a4658") if boss else Color("8a8f9e")
	var fur2: Color = Color("2e2a3a") if boss else Color("5c6070")
	var belly: Color = Color("6a6480") if boss else Color("d8dbe6")
	if steel:
		fur = Color("7e8ea0")
		fur2 = Color("46525f")
		belly = Color("b8c4d0")
	if flash:
		fur = Color.WHITE
		fur2 = Color.WHITE
		belly = Color.WHITE
	var gait: float = t * 18.0
	var low: float = crouch * 12.0
	var bobw: float = (absf(sin(gait)) * 3.0) if run else sin(t * 3.0) * 1.0
	var pitch: float = (sin(gait) * 0.035 if run else sin(t * 3.0) * 0.01) - crouch * 0.06
	var base := Transform2D(0.0, Vector2(s * face * (1.0 + crouch * 0.1), s * (1.0 - crouch * 0.12)), 0.0, pos)
	var Mb: Transform2D = base * Transform2D(pitch, Vector2(0, -30.0 - bobw)) * Transform2D(0.0, Vector2(0, 30.0))
	var wag: float = sin(t * 6.0) * 0.22 + (sin(gait * 0.5) * 0.12 if run else 0.0) - crouch * 0.35
	var Mtail: Transform2D = Mb * Transform2D(wag, Vector2(-30, -32.0 + low)) * Transform2D(0.0, Vector2(30, 32.0 - low))
	var neck := Vector2(24, -40.0 + low)
	var hrot: float = (sin(gait) * 0.05 if run else sin(t * 3.0 + 1.0) * 0.02) + crouch * 0.3
	var Mh: Transform2D = Mb * Transform2D(hrot, neck) * Transform2D(0.0, -neck)
	ci.draw_set_transform_matrix(Mtail)
	# queue touffue
	var tail := qcurve(Vector2(-30, -34 + low), Vector2(-58, -52 + sin(t * 6.0) * 1.5), Vector2(-64, -24), 8)
	tail.append_array(qcurve(Vector2(-64, -24), Vector2(-46, -34), Vector2(-30, -26 + low), 6))
	shape(ci, tail, fur2, 3.5)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-58, -40), Vector2(-64, -24), Vector2(-52, -30)]), belly if not boss else Color("8a84a0"))
	# pattes articulées (cuisse, genou, patte avec griffes)
	for i in range(4):
		var lx: float = -24.0 + float(i) * 15.0
		var lph: float = gait + (0.0 if (i == 0 or i == 3) else PI)
		var th: float = sin(lph) * 0.75 if run else 0.03
		var fx: float = max(0.0, sin(lph + 1.2)) * 0.95 if run else 0.0
		if crouch > 0.0:
			th += (-0.5 if i < 2 else 0.3) * crouch
			fx = maxf(fx, crouch * 0.6)
		var Tl: Transform2D = base * Transform2D(th, Vector2(lx, -22.0 + low * 0.3 - bobw))
		ci.draw_set_transform_matrix(Tl)
		rect(ci, Rect2(-5, -2, 10, 14), 4.0, fur2, 3.5)
		var Tk: Transform2D = Tl * Transform2D(fx, Vector2(0, 12))
		ci.draw_set_transform_matrix(Tk)
		rect(ci, Rect2(-4.5, -1, 9, 11), 4.0, fur2, 3.5)
		var Tf: Transform2D = Tk * Transform2D(-(th + fx) * 0.8, Vector2(0, 10))
		ci.draw_set_transform_matrix(Tf)
		blob(ci, Vector2(3, 1), 8, 4.5, fur2, 3.0)
		for cl in range(3):
			ci.draw_line(Vector2(6 + cl * 2.5, 3), Vector2(8 + cl * 2.5, 6), Color.WHITE, 1.6)
	ci.draw_set_transform_matrix(Mb)
	# corps + crête de poils
	var spikes := PackedVector2Array()
	spikes.append(Vector2(-30, -42 + low))
	for k in range(8):
		var kx: float = -30.0 + float(k) * 9.0
		spikes.append(Vector2(kx + 4.5, -62 + low + (4.0 if k % 2 == 0 else 0.0)))
		spikes.append(Vector2(kx + 9.0, -50 + low))
	spikes.append(Vector2(34, -46 + low))
	spikes.append(Vector2(34, -34 + low))
	spikes.append(Vector2(-30, -34 + low))
	shape(ci, spikes, fur2, 3.0)
	blob(ci, Vector2(-2, -36 + low), 36, 20, fur, 4.0)
	blob(ci, Vector2(-2, -26 + low), 28, 8, belly, 3.0)
	glass(ci, ellipse_pts(Vector2(-12, -46 + low), 14.0, 5.0, 12), 0.3)
	for fk in range(3):
		ci.draw_line(Vector2(-18 + fk * 14, -40 + low), Vector2(-14 + fk * 14, -30 + low), fur2, 2.2)
	if boss:
		ci.draw_line(Vector2(-10, -50 + low), Vector2(10, -28 + low), Color("d62828"), 3.0)
	if steel:
		var pc: Color = Color.WHITE if flash else Color("aab8c8")
		for q in range(3):
			var px0: float = -22.0 + float(q) * 17.0
			shape(ci, PackedVector2Array([Vector2(px0, -50 + low), Vector2(px0 + 15, -50 + low), Vector2(px0 + 17, -32 + low), Vector2(px0 + 2, -30 + low)]), pc, 3.0)
			ci.draw_circle(Vector2(px0 + 4, -46 + low), 1.8, Color("46525f"))
			ci.draw_circle(Vector2(px0 + 12, -46 + low), 1.8, Color("46525f"))
		ci.draw_line(Vector2(-14, -36 + low), Vector2(-2, -48 + low), Color(1, 1, 1, 0.5), 2.0)
		ci.draw_line(Vector2(8, -34 + low), Vector2(18, -44 + low), Color("3a2a2a"), 2.0)
	ci.draw_set_transform_matrix(Mh)
	# tête
	var hx := 34.0
	var hy := -44.0 + low
	shape(ci, PackedVector2Array([Vector2(hx - 14, hy - 12), Vector2(hx - 10, hy - 36), Vector2(hx + 2, hy - 14)]), fur2, 3.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(hx - 11, hy - 15), Vector2(hx - 9, hy - 30), Vector2(hx - 2, hy - 16)]), Color("f0a0b0") if not boss else Color("7a3a5a"))
	shape(ci, PackedVector2Array([Vector2(hx - 24, hy - 8), Vector2(hx - 22, hy - 28), Vector2(hx - 12, hy - 12)]), fur2, 3.0)
	blob(ci, Vector2(hx, hy), 19, 16, fur, 4.0)
	# collerette de poils
	shape(ci, PackedVector2Array([Vector2(hx - 14, hy + 6), Vector2(hx - 24, hy + 16), Vector2(hx - 12, hy + 14), Vector2(hx - 16, hy + 24), Vector2(hx - 4, hy + 16), Vector2(hx, hy + 22), Vector2(hx + 2, hy + 10)]), belly, 2.5)
	var jopen: float = maxf(crouch * 0.6, 0.04 + sin(t * 2.0) * 0.02) + (0.3 if flash else 0.0)
	ci.draw_set_transform_matrix(Mh * Transform2D(jopen, Vector2(hx + 8, hy + 10)))
	shape(ci, PackedVector2Array([Vector2(0, -3), Vector2(26, -3), Vector2(23, 7), Vector2(4, 9)]), fur2, 3.0)
	if jopen > 0.2:
		shape(ci, PackedVector2Array([Vector2(17, -3), Vector2(19, -10), Vector2(22, -3)]), Color.WHITE, 2.0)
	ci.draw_set_transform_matrix(Mh)
	var snout := PackedVector2Array([Vector2(hx + 8, hy - 8), Vector2(hx + 34, hy + 2), Vector2(hx + 30, hy + 12), Vector2(hx + 8, hy + 12)])
	shape(ci, snout, fur, 3.5)
	ci.draw_circle(Vector2(hx + 33, hy + 2), 4.0, INK)
	ci.draw_circle(Vector2(hx + 32, hy + 1), 1.2, Color(1, 1, 1, 0.7))
	for wh in range(3):
		ci.draw_line(Vector2(hx + 26, hy + 5 + wh * 2), Vector2(hx + 44, hy + 2 + wh * 5), Color(1, 1, 1, 0.7), 1.2)
	if crouch > 0.3 or flash or jopen > 0.2:
		shape(ci, PackedVector2Array([Vector2(hx + 14, hy + 11), Vector2(hx + 18, hy + 19), Vector2(hx + 22, hy + 11)]), Color.WHITE, 2.0)
		shape(ci, PackedVector2Array([Vector2(hx + 24, hy + 11), Vector2(hx + 27, hy + 17), Vector2(hx + 30, hy + 11)]), Color.WHITE, 2.0)
	var ec: Color = Color("ff3030") if boss else Color("ffd23f")
	blob(ci, Vector2(hx + 6, hy - 4), 5, 4.5, ec, 2.5)
	ci.draw_circle(Vector2(hx + 7, hy - 4), 1.8, INK)
	ci.draw_line(Vector2(hx - 1, hy - 11), Vector2(hx + 12, hy - 7), INK, 2.5)
	ci.draw_line(Vector2(hx - 3, hy - 8), Vector2(hx + 3, hy + 4), Color(0.9, 0.3, 0.3, 0.8), 2.0)
	if boss:
		ci.draw_circle(Vector2(hx + 6, hy - 4), 9.0, Color(1, 0.2, 0.2, 0.25))
	reset(ci)


## ang : angle de l'épée (−0.25 au repos, plus négatif = levée). boss : capitaine (cornes, cape, plumet rouge)
static func dknight(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, boss: bool = false) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 30.0 * s, 7.0 * s), Color(0, 0, 0, 0.25))
	var arm: Color = Color.WHITE if flash else Color("3b3850")
	var arm2: Color = Color.WHITE if flash else Color("57536e")
	var arm3: Color = Color.WHITE if flash else Color("6d688a")
	var trim: Color = Color("d62828") if boss else Color("7a4aa8")
	var ph: float = t * 10.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 2.5) if walk else (sin(t * 2.5) * 1.2)
	var bob := 0.0
	var raise: float = clampf((-0.25 - ang) / 1.65, 0.0, 1.0)
	var strike: float = clampf((ang + 0.25) / 1.35, 0.0, 1.0)
	var lean: float = (0.06 if walk else sin(t * 2.5) * 0.012) + clampf(ang * 0.12, -0.3, 0.3)
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	ci.draw_set_transform_matrix(base)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -24.0 - bobv)) * Transform2D(0.0, Vector2(0, 24.0))
	var neck := Vector2(0, -60)
	var hrot: float = -lean * 0.4 + sin(t * 2.5) * 0.015 + strike * 0.05
	var Mh: Transform2D = Mt * Transform2D(hrot, neck) * Transform2D(0.0, -neck)
	var crot: float = 0.1 + (0.16 * (0.5 + 0.5 * sin(ph * 0.5 + 1.0)) if walk else sin(t * 2.5) * 0.04) + 0.2 * strike
	var Mc: Transform2D = Mt * Transform2D(crot, Vector2(-12, -50)) * Transform2D(0.0, Vector2(12, 50))
	var rest_h := Vector2(24, -38)
	var hand: Vector2 = rest_h
	if walk:
		hand += Vector2(sin(ph + PI) * 5.0, -absf(sin(ph)) * 2.0)
	hand += (Vector2(4, -68) - rest_h) * raise + (Vector2(34, -34) - rest_h) * strike
	var bh := Vector2(-24, -34)
	if walk:
		bh += Vector2(sin(ph) * 5.0, -absf(sin(ph)) * 2.0)
	bh += Vector2(strike * 8.0, -strike * 3.0)
	var sh_f := Vector2(18, -48)
	var sh_b := Vector2(-18, -48)
	# jambes articulées
	for sd in [-1.0, 1.0]:
		var lph: float = ph + (0.0 if sd > 0.0 else PI)
		var th: float = sin(lph) * 0.55 if walk else (sd * 0.06)
		var fx: float = max(0.0, sin(lph + 1.3)) * 0.85 if walk else 0.0
		th += sd * 0.2 * strike
		var Tl: Transform2D = base * Transform2D(th, Vector2(sd * 8.0, -24.0 - bobv))
		ci.draw_set_transform_matrix(Tl)
		rect(ci, Rect2(-7, -2, 14, 16), 5.0, arm, 4.0)
		var Tk: Transform2D = Tl * Transform2D(fx, Vector2(0, 13))
		ci.draw_set_transform_matrix(Tk)
		rect(ci, Rect2(-6.5, -1, 13, 12), 4.0, arm, 3.5)
		blob(ci, Vector2(2, 0), 5.5, 4.5, arm2, 2.5)
		var Tf: Transform2D = Tk * Transform2D(-(th + fx) * 0.8, Vector2(0, 11))
		ci.draw_set_transform_matrix(Tf)
		rect(ci, Rect2(-8, -2, 21, 12), 4.0, Color("231f30") if not flash else Color.WHITE, 3.5)
	ci.draw_set_transform_matrix(Mc)
	# cape en lambeaux
	var cape := PackedVector2Array([Vector2(-14, -50 - bob), Vector2(-28 - sin(t * 3.5) * 3.0, -38), Vector2(-36, -22), Vector2(-33, -10), Vector2(-27, -16), Vector2(-23, -6), Vector2(-17, -15), Vector2(-11, -8), Vector2(-6, -22)])
	shape(ci, cape, trim if boss else Color("2a2638"), 4.0)
	# bras arrière puis épée
	ci.draw_set_transform_matrix(Mt)
	var el_b: Vector2 = _elbow(sh_b, bh, 16.0, 16.0)
	stroke(ci, sh_b, el_b, 12.0, INK)
	stroke(ci, el_b, bh, 11.0, INK)
	stroke(ci, sh_b, el_b, 7.0, arm)
	stroke(ci, el_b, bh, 6.0, arm2)
	blob(ci, bh, 7, 7, arm2, 3.0)
	ci.draw_set_transform_matrix(Mt * Transform2D(ang, hand))
	var bl: float = 74.0 if boss else 60.0
	var bwid: float = 7.0 if boss else 5.5
	shape(ci, PackedVector2Array([Vector2(-bwid, -8), Vector2(-bwid, -bl), Vector2(0, -bl - 11), Vector2(bwid, -bl), Vector2(bwid, -8)]), Color.WHITE if flash else Color("2a2638"), 3.5)
	ci.draw_line(Vector2(bwid - 2, -10), Vector2(bwid - 2, -bl + 2), Color("ff5a5a") if boss else Color("a67aff"), 2.0)
	for nk in range(4):
		ci.draw_line(Vector2(-bwid, -20 - nk * 12), Vector2(-bwid - 3, -24 - nk * 12), Color("2a2638"), 2.5)
	rect(ci, Rect2(-14, -13, 28, 7), 3.0, trim, 3.0)
	rect(ci, Rect2(-3, -7, 6, 16), 3.0, Color("4a3a30"), 3.0)
	ci.draw_set_transform_matrix(Mt)
	# torse : cotte de mailles, plastron, ceinture
	rect(ci, Rect2(-20, -52 - bob, 40, 36), 11.0, arm, 4.0)
	for r in range(3):
		for c in range(6):
			ci.draw_circle(Vector2(-14.0 + float(c) * 5.6 + (2.8 if r % 2 == 1 else 0.0), -24.0 - float(r) * 5.0 - bob), 1.3, Color(1, 1, 1, 0.14))
	rect(ci, Rect2(-14, -52 - bob, 28, 18), 7.0, arm2, 3.5)
	ci.draw_line(Vector2(0, -50 - bob), Vector2(0, -36 - bob), Color(trim, 0.9), 3.0)
	rect(ci, Rect2(-20, -33 - bob, 40, 7), 3.0, trim, 3.0)
	ci.draw_circle(Vector2(0, -29.5 - bob), 4.0, Color("e8e0c8"))
	ci.draw_circle(Vector2(-1.5, -30 - bob), 1.0, INK)
	ci.draw_circle(Vector2(1.5, -30 - bob), 1.0, INK)
	glass(ci, rrect_pts(Rect2(-13, -48 - bob, 9, 6), 3.0), 0.2)
	# épaulières à pointes
	for sd in [-1.0, 1.0]:
		shape(ci, PackedVector2Array([Vector2(sd * 20.0, -58 - bob), Vector2(sd * 26.0, -70 - bob), Vector2(sd * 29.0, -56 - bob)]), arm3, 2.5)
		blob(ci, Vector2(sd * 20.0, -50 - bob), 11, 9, arm2, 3.5)
		ci.draw_circle(Vector2(sd * 20.0 - 3.0, -53 - bob), 2.2, Color(1, 1, 1, 0.3))
	var el_f: Vector2 = _elbow(sh_f, hand, 17.0, 17.0)
	stroke(ci, sh_f, el_f, 12.0, INK)
	stroke(ci, el_f, hand, 11.0, INK)
	stroke(ci, sh_f, el_f, 7.0, arm)
	stroke(ci, el_f, hand, 6.0, arm2)
	blob(ci, hand, 8, 8, arm2, 3.0)
	ci.draw_set_transform_matrix(Mh)
	# casque
	var hy := -78.0 - bob
	if boss:
		for sd2 in [-1.0, 1.0]:
			var horn := qcurve(Vector2(sd2 * 18, hy - 14), Vector2(sd2 * 40, hy - 24), Vector2(sd2 * 34, hy - 50), 8)
			horn.append_array(qcurve(Vector2(sd2 * 34, hy - 50), Vector2(sd2 * 26, hy - 28), Vector2(sd2 * 10, hy - 8), 6))
			shape(ci, horn, Color("e8e0c8"), 3.0)
	else:
		var plume := qcurve(Vector2(-4, hy - 24), Vector2(-26, hy - 44 + sin(t * 5.0) * 3.0), Vector2(-34, hy - 18), 8)
		plume.append_array(qcurve(Vector2(-34, hy - 18), Vector2(-16, hy - 22), Vector2(-4, hy - 24), 6))
		shape(ci, plume, trim, 3.5)
	blob(ci, Vector2(0, hy), 25, 27, arm2, 4.0)
	ci.draw_arc(Vector2(0, hy), 22.0, PI * 1.02, PI * 1.98, 18, arm, 4.0)
	ci.draw_line(Vector2(0, hy - 27), Vector2(0, hy - 14), arm, 4.0)
	glass(ci, ellipse_pts(Vector2(-10, hy - 14), 8.0, 5.0, 12), 0.25)
	rect(ci, Rect2(-2, hy - 7, 28, 10), 4.0, Color("14101c"), 3.0)
	ci.draw_line(Vector2(12, hy - 7), Vector2(12, hy + 3), Color(arm2, 0.8), 2.0)
	for ex in [6.0, 18.0]:
		ci.draw_circle(Vector2(ex, hy - 2), 5.5, Color(1, 0.2, 0.2, 0.28))
		ci.draw_circle(Vector2(ex, hy - 2), 2.6, Color("ff3a3a"))
	blob(ci, Vector2(-8, hy + 15), 9, 6, arm, 3.0)
	reset(ci)


## gobelin : petit, vert, oreilles pointues, dague. ang : angle de la dague (-0.25 au repos)
static func goblin(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 24.0 * s, 6.0 * s), Color(0, 0, 0, 0.25))
	var skin: Color = Color.WHITE if flash else Color("7cba3e")
	var skin_d: Color = Color.WHITE if flash else Color("4f8a2a")
	var cloth: Color = Color.WHITE if flash else Color("8a5a34")
	var cloth_d: Color = Color.WHITE if flash else Color("5e3a1e")
	var steel: Color = Color.WHITE if flash else Color("cfd6e0")
	var ph: float = t * 13.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 2.5) if walk else sin(t * 3.5) * 0.8
	var raise: float = clampf((-0.25 - ang) / 1.3, 0.0, 1.0)
	var strike: float = clampf((ang + 0.25) / 1.25, 0.0, 1.0)
	var lean: float = 0.16 + (0.06 if walk else 0.0) + clampf(ang * 0.12, -0.25, 0.25)
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -22.0 - bobv)) * Transform2D(0.0, Vector2(0, 22.0))
	var neck := Vector2(2, -50)
	var hrot: float = -lean * 0.6 + sin(t * 6.0) * 0.03 + strike * 0.1
	var Mh: Transform2D = Mt * Transform2D(hrot, neck) * Transform2D(0.0, -neck)
	# jambes fines et grands pieds nus
	for sd in [-1.0, 1.0]:
		var lph: float = ph + (0.0 if sd > 0.0 else PI)
		var th: float = sin(lph) * 0.7 if walk else sd * 0.1
		var fx: float = max(0.0, sin(lph + 1.3)) * 0.9 if walk else 0.0
		var Tl: Transform2D = base * Transform2D(th, Vector2(sd * 6.0, -22.0 - bobv))
		ci.draw_set_transform_matrix(Tl)
		rect(ci, Rect2(-4.5, -2, 9, 13), 3.0, skin, 3.5)
		var Tk: Transform2D = Tl * Transform2D(fx, Vector2(0, 11))
		ci.draw_set_transform_matrix(Tk)
		rect(ci, Rect2(-4, -1, 8, 10), 3.0, skin, 3.5)
		var Tf: Transform2D = Tk * Transform2D(-(th + fx) * 0.8, Vector2(0, 9))
		ci.draw_set_transform_matrix(Tf)
		blob(ci, Vector2(4, 2), 9, 4.5, skin_d, 3.0)
		for q in range(3):
			ci.draw_line(Vector2(9 + q, 0 + q * 2), Vector2(12 + q, 1 + q * 2), Color("f0e8c0"), 1.4)
	ci.draw_set_transform_matrix(Mt)
	# bras
	var sh_f := Vector2(10, -44)
	var sh_b := Vector2(-10, -44)
	var rest_h := Vector2(18, -32)
	var hand: Vector2 = rest_h
	if walk:
		hand += Vector2(sin(ph + PI) * 4.0, -absf(sin(ph)) * 2.0)
	hand += (Vector2(2, -58) - rest_h) * raise + (Vector2(27, -28) - rest_h) * strike
	var bh := Vector2(-16, -28)
	if walk:
		bh += Vector2(sin(ph) * 4.0, -absf(sin(ph)) * 2.0)
	var el_b: Vector2 = _elbow(sh_b, bh, 12.0, 12.0)
	stroke(ci, sh_b, el_b, 10.0, INK)
	stroke(ci, el_b, bh, 9.0, INK)
	stroke(ci, sh_b, el_b, 6.0, skin)
	stroke(ci, el_b, bh, 5.5, skin)
	blob(ci, bh, 5.5, 5.5, skin, 2.5)
	# tunique en lambeaux, ceinture
	rect(ci, Rect2(-13, -46, 26, 26), 8.0, cloth, 3.5)
	shape(ci, PackedVector2Array([Vector2(-14, -24), Vector2(14, -24), Vector2(15, -16), Vector2(9, -21), Vector2(4, -13), Vector2(-2, -20), Vector2(-8, -12), Vector2(-15, -18)]), cloth, 3.0)
	rect(ci, Rect2(-13, -33, 26, 5), 2.0, cloth_d, 2.5)
	blob(ci, Vector2(0, -30.5), 4, 3.5, Color("d9b34a") if not flash else Color.WHITE, 2.0)
	ci.draw_line(Vector2(-8, -42), Vector2(-3, -38), Color(cloth_d, 0.9), 2.0)
	ci.draw_line(Vector2(-8, -38), Vector2(-3, -42), Color(cloth_d, 0.9), 2.0)
	ci.draw_colored_polygon(rrect_pts(Rect2(4, -44, 8, 22), 4.0), Color(0, 0, 0, 0.1))
	# dague courbe
	ci.draw_set_transform_matrix(Mt * Transform2D(ang, hand))
	shape(ci, PackedVector2Array([Vector2(-3.5, -6), Vector2(-3, -22), Vector2(1, -33), Vector2(5, -26), Vector2(3.5, -6)]), steel, 3.0)
	ci.draw_line(Vector2(-1.5, -8), Vector2(-0.5, -26), Color(1, 1, 1, 0.6), 1.5)
	rect(ci, Rect2(-8, -8, 16, 4), 2.0, cloth_d, 2.5)
	rect(ci, Rect2(-2.5, -5, 5, 11), 2.0, cloth, 2.5)
	ci.draw_set_transform_matrix(Mt)
	var el_f: Vector2 = _elbow(sh_f, hand, 12.0, 12.0)
	stroke(ci, sh_f, el_f, 10.0, INK)
	stroke(ci, el_f, hand, 9.0, INK)
	stroke(ci, sh_f, el_f, 6.0, skin)
	stroke(ci, el_f, hand, 5.5, skin)
	blob(ci, hand, 5.5, 5.5, skin, 2.5)
	# tête : grandes oreilles, gros nez, dents pointues
	ci.draw_set_transform_matrix(Mh)
	var hc := Vector2(0, -60)
	for side in [-1.0, 1.0]:
		var flap: float = sin(t * 7.0 + side) * 0.12 + (0.0 if not walk else sin(ph) * 0.08)
		var ear := PackedVector2Array([Vector2(0, -5), Vector2(18, -11), Vector2(36, -24), Vector2(21, 2), Vector2(2, 7)])
		var ear_in := PackedVector2Array([Vector2(5, -3), Vector2(18, -9), Vector2(29, -18), Vector2(18, 0)])
		var pts := PackedVector2Array()
		var pts_in := PackedVector2Array()
		for p in ear:
			pts.append(hc + Vector2(side * 13.0, 0.0) + Vector2(p.x * side, p.y).rotated(flap * side))
		for p in ear_in:
			pts_in.append(hc + Vector2(side * 13.0, 0.0) + Vector2(p.x * side, p.y).rotated(flap * side))
		shape(ci, pts, skin, 3.0)
		ci.draw_colored_polygon(pts_in, Color("e8a0a0") if not flash else Color.WHITE)
	blob(ci, hc, 19, 17, skin, 4.0)
	glass(ci, ellipse_pts(hc + Vector2(-8, -10), 7.0, 4.0, 10), 0.4)
	shape(ci, PackedVector2Array([Vector2(10, -63), Vector2(27, -54), Vector2(23, -50), Vector2(11, -52)]), skin_d, 3.0)
	for ex in [4.0, 15.0]:
		blob(ci, Vector2(ex, -65), 5.2, 5.0, Color("ffe040"), 2.5)
		ci.draw_line(Vector2(ex + 0.8, -69), Vector2(ex + 0.8, -61), INK, 2.2)
	ci.draw_line(Vector2(-1, -73), Vector2(10, -69), INK, 2.5)
	ci.draw_line(Vector2(11, -71), Vector2(20, -72), INK, 2.5)
	var mouth := PackedVector2Array([Vector2(2, -52), Vector2(18, -50), Vector2(14, -44), Vector2(6, -45)])
	shape(ci, mouth, Color("5a1a1a") if not flash else Color.WHITE, 2.5)
	for q in range(3):
		ci.draw_colored_polygon(PackedVector2Array([Vector2(4 + q * 4.5, -51.5), Vector2(6 + q * 4.5, -47), Vector2(8 + q * 4.5, -51.5)]), Color.WHITE)
	# bonnet de cuir avec un os
	var cap := arc_pts(hc + Vector2(0, 2), 20.0, PI * 1.05, PI * 1.95, 10)
	cap.append(hc + Vector2(12, -7))
	cap.append(hc + Vector2(-12, -7))
	shape(ci, cap, cloth_d, 3.5)
	ci.draw_line(hc + Vector2(-8, -18), hc + Vector2(10, -22), Color("f0e8c0"), 3.0)
	blob(ci, hc + Vector2(-9, -18), 2.5, 2.5, Color("f0e8c0"), 1.5)
	blob(ci, hc + Vector2(11, -22), 2.5, 2.5, Color("f0e8c0"), 1.5)
	reset(ci)


## orc : grand, massif, défenses, énorme massue. ang : angle de la massue (-0.25 au repos)
static func orc(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 40.0 * s, 9.0 * s), Color(0, 0, 0, 0.28))
	var skin: Color = Color.WHITE if flash else Color("6c9c48")
	var skin_d: Color = Color.WHITE if flash else Color("46702e")
	var skin_l: Color = Color.WHITE if flash else Color("86b862")
	var leather: Color = Color.WHITE if flash else Color("5a3a22")
	var leather_d: Color = Color.WHITE if flash else Color("3a2414")
	var iron: Color = Color.WHITE if flash else Color("6a7080")
	var ivory: Color = Color.WHITE if flash else Color("efe6c8")
	var ph: float = t * 8.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 3.5) if walk else sin(t * 2.2) * 1.8
	var raise: float = clampf((-0.25 - ang) / 1.95, 0.0, 1.0)
	var strike: float = clampf((ang + 0.25) / 1.45, 0.0, 1.0)
	var lean: float = 0.1 + (0.05 if walk else sin(t * 2.2) * 0.012) + clampf(ang * 0.1, -0.3, 0.25)
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -30.0 - bobv)) * Transform2D(0.0, Vector2(0, 30.0))
	var neck := Vector2(2, -86)
	var hrot: float = -lean * 0.5 + sin(t * 2.2 + 1.0) * 0.02 + strike * 0.08 - raise * 0.12
	var Mh: Transform2D = Mt * Transform2D(hrot, neck) * Transform2D(0.0, -neck)
	# jambes épaisses, bottes de cuir
	for sd in [-1.0, 1.0]:
		var lph: float = ph + (0.0 if sd > 0.0 else PI)
		var th: float = sin(lph) * 0.5 if walk else sd * 0.07
		var fx: float = max(0.0, sin(lph + 1.3)) * 0.7 if walk else 0.0
		th += sd * 0.15 * strike
		var Tl: Transform2D = base * Transform2D(th, Vector2(sd * 12.0, -30.0 - bobv))
		ci.draw_set_transform_matrix(Tl)
		rect(ci, Rect2(-10, -2, 20, 19), 7.0, skin_d, 4.0)
		var Tk: Transform2D = Tl * Transform2D(fx, Vector2(0, 16))
		ci.draw_set_transform_matrix(Tk)
		rect(ci, Rect2(-9, -1, 18, 15), 6.0, leather, 4.0)
		blob(ci, Vector2(2, 0), 8, 6, iron, 3.0)
		var Tf: Transform2D = Tk * Transform2D(-(th + fx) * 0.8, Vector2(0, 13))
		ci.draw_set_transform_matrix(Tf)
		rect(ci, Rect2(-11, -2, 30, 15), 5.0, leather_d, 4.0)
		rect(ci, Rect2(-11, -4, 29, 5), 2.0, leather, 3.0)
	# pagne de fourrure
	ci.draw_set_transform_matrix(Mt)
	shape(ci, PackedVector2Array([Vector2(-22, -44), Vector2(22, -44), Vector2(26, -22), Vector2(18, -28), Vector2(12, -18), Vector2(4, -27), Vector2(-4, -17), Vector2(-12, -27), Vector2(-20, -19), Vector2(-26, -24)]), Color("8a6a44") if not flash else Color.WHITE, 3.5)
	# bras arrière
	var sh_f := Vector2(26, -78)
	var sh_b := Vector2(-26, -78)
	var rest_h := Vector2(34, -54)
	var hand: Vector2 = rest_h
	if walk:
		hand += Vector2(sin(ph + PI) * 4.0, -absf(sin(ph)) * 2.0)
	hand += (Vector2(4, -108) - rest_h) * raise + (Vector2(50, -54) - rest_h) * strike
	var bh := Vector2(-34, -52)
	if walk:
		bh += Vector2(sin(ph) * 5.0, -absf(sin(ph)) * 2.0)
	bh += Vector2(strike * 14.0, -strike * 4.0)
	var el_b: Vector2 = _elbow(sh_b, bh, 24.0, 24.0)
	stroke(ci, sh_b, el_b, 21.0, INK)
	stroke(ci, el_b, bh, 19.0, INK)
	stroke(ci, sh_b, el_b, 15.0, skin_d)
	stroke(ci, el_b, bh, 13.0, skin_d)
	blob(ci, bh, 10, 10, skin_d, 3.5)
	# massue (derrière le torse quand elle est levée)
	ci.draw_set_transform_matrix(Mt * Transform2D(ang, hand))
	rect(ci, Rect2(-4.5, -58, 9, 76), 4.0, Color("8a5a34") if not flash else Color.WHITE, 4.0)
	var chead := PackedVector2Array([Vector2(-12, -62), Vector2(-15, -92), Vector2(-7, -108), Vector2(7, -108), Vector2(15, -92), Vector2(12, -62)])
	shape(ci, chead, Color("7a5230") if not flash else Color.WHITE, 4.5)
	ci.draw_line(Vector2(-6, -66), Vector2(-8, -100), Color(1, 1, 1, 0.25), 3.0)
	for sp in [Vector2(-15, -78), Vector2(15, -78), Vector2(-14, -96), Vector2(14, -96), Vector2(0, -108)]:
		var sdir: Vector2 = Vector2(signf(sp.x) if sp.x != 0.0 else 0.0, -1.0 if sp.x == 0.0 else -0.2).normalized()
		ci.draw_colored_polygon(PackedVector2Array([sp + sdir.orthogonal() * 3.5, sp + sdir * 11.0, sp - sdir.orthogonal() * 3.5]), iron)
	ci.draw_set_transform_matrix(Mt)
	# torse massif : poitrine nue, harnais, ceinture de fer
	var chest := PackedVector2Array([Vector2(-24, -80), Vector2(24, -80), Vector2(28, -58), Vector2(20, -42), Vector2(-20, -42), Vector2(-28, -58)])
	shape(ci, chest, skin, 4.5)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(8, -78), Vector2(24, -78), Vector2(26, -58), Vector2(16, -46), Vector2(8, -46)]), Color(0, 0, 0, 0.12))
	ci.draw_line(Vector2(-12, -62), Vector2(-4, -58), Color(skin_d, 0.9), 2.5)
	ci.draw_line(Vector2(4, -62), Vector2(12, -58), Color(skin_d, 0.9), 2.5)
	ci.draw_line(Vector2(-10, -52), Vector2(10, -52), Color(skin_d, 0.9), 2.5)
	glass(ci, ellipse_pts(Vector2(-12, -72), 9.0, 4.0, 10), 0.3)
	ci.draw_line(Vector2(-22, -80), Vector2(18, -44), INK, 9.0)
	ci.draw_line(Vector2(-22, -80), Vector2(18, -44), leather, 5.0)
	blob(ci, Vector2(-2, -62), 5, 5, iron, 2.5)
	rect(ci, Rect2(-22, -46, 44, 9), 3.0, iron, 4.0)
	blob(ci, Vector2(0, -41.5), 7, 5.5, Color("d9b34a") if not flash else Color.WHITE, 2.5)
	for rx in [-16.0, -9.0, 9.0, 16.0]:
		ci.draw_circle(Vector2(rx, -41.5), 1.6, Color(1, 1, 1, 0.45))
	# épaulières cloutées
	for sd in [-1.0, 1.0]:
		blob(ci, Vector2(sd * 27.0, -78), 14, 11, leather, 4.0)
		for q in range(3):
			var a: float = -0.9 + float(q) * 0.9
			ci.draw_colored_polygon(PackedVector2Array([Vector2(sd * 27.0 + cos(a) * 11.0 * sd, -78 + sin(a) * 9.0 - 3.0), Vector2(sd * 27.0 + cos(a) * 19.0 * sd, -78 + sin(a) * 15.0 - 3.0), Vector2(sd * 27.0 + cos(a) * 11.0 * sd + 3.0, -78 + sin(a) * 9.0 + 3.0)]), iron)
	# bras avant
	var el_f: Vector2 = _elbow(sh_f, hand, 24.0, 24.0)
	stroke(ci, sh_f, el_f, 21.0, INK)
	stroke(ci, el_f, hand, 19.0, INK)
	stroke(ci, sh_f, el_f, 15.0, skin)
	stroke(ci, el_f, hand, 13.0, skin)
	rect(ci, Rect2(hand + Vector2(-9, -16), Vector2(18, 10)), 3.0, leather, 3.0)
	blob(ci, hand, 10.5, 10.5, skin, 3.5)
	# tête : mâchoire lourde, défenses, crête
	ci.draw_set_transform_matrix(Mh)
	var hc := Vector2(2, -100)
	blob(ci, hc, 22, 19, skin, 4.5)
	glass(ci, ellipse_pts(hc + Vector2(-9, -10), 8.0, 4.0, 10), 0.35)
	blob(ci, hc + Vector2(8, 11), 20, 10, skin_d, 4.0)
	for ex in [8.0, 21.0]:
		blob(ci, hc + Vector2(ex - 2.0, -4), 5.2, 4.6, Color("ffb020"), 2.5)
		ci.draw_circle(hc + Vector2(ex - 1.0, -4), 2.0, INK)
	ci.draw_line(hc + Vector2(0, -15), hc + Vector2(15, -7), INK, 4.0)
	ci.draw_line(hc + Vector2(15, -11), hc + Vector2(27, -12), INK, 4.0)
	blob(ci, hc + Vector2(16, 3), 6, 4.5, skin_d, 2.5)
	for tk in [-1.0, 1.0]:
		var tx: float = 8.0 + tk * 13.0
		ci.draw_colored_polygon(PackedVector2Array([hc + Vector2(tx - 4.5, 15), hc + Vector2(tx + tk * 3.0, 0), hc + Vector2(tx + 4.5, 15)]), ivory)
		ci.draw_polyline(PackedVector2Array([hc + Vector2(tx - 4.5, 15), hc + Vector2(tx + tk * 3.0, 0), hc + Vector2(tx + 4.5, 15)]), INK, 2.0, true)
	ci.draw_line(hc + Vector2(-6, 18), hc + Vector2(22, 16), Color(0.3, 0.05, 0.05, 0.8), 3.0)
	ci.draw_line(hc + Vector2(12, -18), hc + Vector2(6, -2), Color("d62828") if not flash else Color.WHITE, 3.0)
	for q in range(5):
		var qa: float = -2.6 + float(q) * 0.42
		ci.draw_colored_polygon(PackedVector2Array([hc + Vector2(cos(qa) * 20.0, sin(qa) * 18.0), hc + Vector2(cos(qa + 0.2) * 34.0, sin(qa + 0.2) * 31.0 - 3.0), hc + Vector2(cos(qa + 0.4) * 20.0, sin(qa + 0.4) * 18.0)]), Color("1f1a22") if not flash else Color.WHITE)
	ci.draw_polyline(PackedVector2Array([hc + Vector2(-22, -2), hc + Vector2(-26, -8), hc + Vector2(-22, -12)]), Color(skin_d, 0.9), 3.0, true)
	reset(ci)


# ---------------------------------------------------------------- icônes de matériaux
static func mat_icon(ci: CanvasItem, pos: Vector2, s: float, id: String, t: float = 0.0) -> void:
	var ic := "coin"
	var col := Color("ffd23f")
	var rar := 1
	if id != "or":
		var m: Dictionary = Bestiary.MATS.get(id, {})
		if m.is_empty():
			return
		ic = str(m["ic"])
		col = m["col"]
		rar = int(m["rar"])
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s, s), 0.0, pos))
	var dk: Color = col.darkened(0.3)
	var lt: Color = col.lightened(0.35)
	match ic:
		"coin":
			blob(ci, Vector2.ZERO, 14, 14, col, 3.5)
			ci.draw_arc(Vector2.ZERO, 8.0, 0.0, TAU, 14, dk, 2.5)
			ci.draw_line(Vector2(-2, -5), Vector2(-2, 5), dk, 2.5)
			ci.draw_circle(Vector2(-5, -6), 2.0, Color(1, 1, 1, 0.7))
		"bone":
			ci.draw_line(Vector2(-11, 7), Vector2(11, -7), INK, 9.0)
			ci.draw_line(Vector2(-11, 7), Vector2(11, -7), col, 5.0)
			for p in [Vector2(-12, 5), Vector2(-9, 9), Vector2(12, -5), Vector2(9, -9)]:
				blob(ci, p, 4.5, 4.5, col, 2.5)
		"wood":
			rect(ci, Rect2(-14, -8, 28, 16), 5.0, col, 3.5)
			ci.draw_arc(Vector2(10, 0), 6.0, 0.0, TAU, 10, dk, 2.0)
			ci.draw_line(Vector2(-10, -3), Vector2(4, -3), dk, 1.8)
			ci.draw_line(Vector2(-8, 3), Vector2(2, 3), dk, 1.8)
		"stone":
			shape(ci, PackedVector2Array([Vector2(-13, 6), Vector2(-9, -6), Vector2(2, -12), Vector2(12, -4), Vector2(13, 7)]), col, 3.5)
			ci.draw_line(Vector2(-4, -6), Vector2(2, 2), dk, 2.0)
			ci.draw_circle(Vector2(-4, -3), 2.5, Color(1, 1, 1, 0.35))
		"herb":
			for a in [-0.8, 0.0, 0.8]:
				var lf := PackedVector2Array()
				for p in ellipse_pts(Vector2(0, -9), 5.0, 10.0, 10):
					lf.append(p.rotated(a) + Vector2(0, 8))
				shape(ci, lf, col, 2.5)
			ci.draw_line(Vector2(0, 8), Vector2(0, -2), dk, 2.0)
		"cloth":
			shape(ci, PackedVector2Array([Vector2(-13, -9), Vector2(11, -11), Vector2(13, 9), Vector2(5, 6), Vector2(-3, 11), Vector2(-12, 7)]), col, 3.5)
			ci.draw_line(Vector2(-8, -3), Vector2(7, -4), dk, 1.8)
			ci.draw_line(Vector2(-8, 2), Vector2(7, 1), dk, 1.8)
		"metal":
			shape(ci, PackedVector2Array([Vector2(-14, 5), Vector2(-9, -7), Vector2(11, -7), Vector2(14, 5)]), col, 3.5)
			ci.draw_line(Vector2(-8, -3), Vector2(8, -3), lt, 2.5)
		"plate":
			shape(ci, ellipse_pts(Vector2.ZERO, 13.0, 11.0, 6), col, 3.5)
			ci.draw_line(Vector2(-6, -3), Vector2(6, -3), dk, 2.0)
			ci.draw_line(Vector2(0, -8), Vector2(0, 8), dk, 2.0)
			ci.draw_circle(Vector2(-5, -5), 2.0, Color(1, 1, 1, 0.5))
		"blade":
			ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s, s), 0.0, pos) * Transform2D(0.7, Vector2.ZERO))
			shape(ci, PackedVector2Array([Vector2(-3, 4), Vector2(-3, -14), Vector2(0, -18), Vector2(3, -14), Vector2(3, 4)]), col.lightened(0.15), 3.0)
			rect(ci, Rect2(-8, 4, 16, 4), 2.0, dk, 2.5)
			rect(ci, Rect2(-2, 8, 4, 8), 1.5, Color("7a4a1e"), 2.0)
		"bow":
			ci.draw_polyline(arc_pts(Vector2(-8, 0), 18.0, -1.0, 1.0, 10), INK, 7.0, true)
			ci.draw_polyline(arc_pts(Vector2(-8, 0), 18.0, -1.0, 1.0, 10), col, 3.5, true)
			ci.draw_line(Vector2(2, -15), Vector2(2, 15), Color("d9c7a0"), 1.6)
		"arrow":
			ci.draw_line(Vector2(-14, 8), Vector2(10, -6), INK, 5.0)
			ci.draw_line(Vector2(-14, 8), Vector2(10, -6), col, 2.4)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(8, -11), Vector2(15, -9), Vector2(9, -2)]), Color("cfd6e0"))
			ci.draw_colored_polygon(PackedVector2Array([Vector2(-14, 8), Vector2(-17, 3), Vector2(-9, 4)]), Color("e63946"))
		"skull":
			blob(ci, Vector2(0, -2), 12, 11, col, 3.5)
			rect(ci, Rect2(-6, 6, 12, 7), 2.0, col, 3.0)
			ci.draw_circle(Vector2(-4.5, -2), 3.2, INK)
			ci.draw_circle(Vector2(4.5, -2), 3.2, INK)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(0, 2), Vector2(-2, 6), Vector2(2, 6)]), INK)
		"web":
			for a in range(6):
				var an: float = float(a) * PI / 3.0
				ci.draw_line(Vector2.ZERO, Vector2(cos(an), sin(an)) * 13.0, INK, 4.0)
			for a in range(6):
				var an2: float = float(a) * PI / 3.0
				ci.draw_line(Vector2.ZERO, Vector2(cos(an2), sin(an2)) * 13.0, col, 1.6)
			ci.draw_arc(Vector2.ZERO, 7.0, 0.0, TAU, 12, col, 1.6)
			ci.draw_arc(Vector2.ZERO, 11.0, 0.0, TAU, 12, col, 1.6)
		"claw", "horn":
			shape(ci, PackedVector2Array([Vector2(-8, 10), Vector2(-9, -2), Vector2(-3, -11), Vector2(10, -13), Vector2(3, -4), Vector2(5, 10)]), col, 3.5)
			ci.draw_line(Vector2(-5, 6), Vector2(-4, -2), Color(1, 1, 1, 0.5), 2.0)
		"egg":
			shape(ci, ellipse_pts(Vector2.ZERO, 10.0, 13.0, 14), col, 3.5)
			for p in [Vector2(-3, -4), Vector2(3, 3), Vector2(-2, 6)]:
				ci.draw_circle(p, 2.0, dk)
		"drop":
			var dp := qcurve(Vector2(0, -15), Vector2(-14, 4), Vector2(0, 13), 8)
			dp.append_array(qcurve(Vector2(0, 13), Vector2(14, 4), Vector2(0, -15), 8))
			shape(ci, dp, col, 3.5)
			ci.draw_circle(Vector2(-4, 2), 2.6, Color(1, 1, 1, 0.55))
		"flame":
			var fl := qcurve(Vector2(0, 13), Vector2(-16, 0), Vector2(-3, -15), 8)
			fl.append_array(qcurve(Vector2(-3, -15), Vector2(3, -5), Vector2(8, -6), 5))
			fl.append_array(qcurve(Vector2(8, -6), Vector2(16, 3), Vector2(0, 13), 8))
			shape(ci, fl, col, 3.5)
			ci.draw_colored_polygon(ellipse_pts(Vector2(0, 5), 4.0, 6.0, 8), Color("ffe066"))
		"gem":
			shape(ci, PackedVector2Array([Vector2(-11, -4), Vector2(-6, -11), Vector2(6, -11), Vector2(11, -4), Vector2(0, 12)]), col, 3.5)
			ci.draw_line(Vector2(-11, -4), Vector2(11, -4), lt, 2.0)
			ci.draw_line(Vector2(-6, -11), Vector2(-2, -4), lt, 1.6)
			ci.draw_line(Vector2(6, -11), Vector2(2, -4), lt, 1.6)
		"tongue":
			var tg := qcurve(Vector2(-13, -6), Vector2(2, -16), Vector2(12, -2), 8)
			tg.append_array(qcurve(Vector2(12, -2), Vector2(6, 10), Vector2(-4, 6), 8))
			shape(ci, tg, col, 3.5)
			ci.draw_line(Vector2(-6, -3), Vector2(7, 0), dk, 2.0)
		"fur":
			for q in range(5):
				var fa: float = -1.1 + float(q) * 0.55
				ci.draw_colored_polygon(PackedVector2Array([Vector2(-5, 9), Vector2(sin(fa) * 15.0, -cos(fa) * 14.0), Vector2(5, 9)]), col)
				ci.draw_polyline(PackedVector2Array([Vector2(-5, 9), Vector2(sin(fa) * 15.0, -cos(fa) * 14.0), Vector2(5, 9)]), INK, 2.5, true)
		"meat":
			blob(ci, Vector2(-2, 0), 12, 9, col, 3.5)
			rect(ci, Rect2(6, -3, 10, 6), 2.5, Color("efe6c8"), 2.5)
			blob(ci, Vector2(17, 0), 3.5, 3.5, Color("efe6c8"), 2.0)
			ci.draw_circle(Vector2(-6, -3), 2.5, Color(1, 1, 1, 0.4))
		"helm":
			blob(ci, Vector2(0, -1), 13, 12, col, 3.5)
			rect(ci, Rect2(-3, -7, 6, 17), 2.0, dk, 2.5)
			ci.draw_line(Vector2(-12, 3), Vector2(12, 3), dk, 2.5)
		"feather":
			var fe := qcurve(Vector2(-12, 11), Vector2(-10, -13), Vector2(12, -12), 8)
			fe.append_array(qcurve(Vector2(12, -12), Vector2(12, 8), Vector2(-12, 11), 8))
			shape(ci, fe, col, 3.0)
			ci.draw_line(Vector2(-11, 10), Vector2(8, -9), dk, 2.0)
		"heart":
			var hp1 := qcurve(Vector2(0, 12), Vector2(-17, -2), Vector2(-7, -10), 8)
			hp1.append_array(qcurve(Vector2(-7, -10), Vector2(0, -14), Vector2(0, -5), 5))
			hp1.append_array(qcurve(Vector2(0, -5), Vector2(0, -14), Vector2(7, -10), 5))
			hp1.append_array(qcurve(Vector2(7, -10), Vector2(17, -2), Vector2(0, 12), 8))
			var beat: float = 1.0 + sin(t * 6.0) * 0.06
			ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s * beat, s * beat), 0.0, pos))
			shape(ci, hp1, col, 3.5)
			ci.draw_circle(Vector2(-6, -6), 2.5, Color(1, 1, 1, 0.55))
		"potion":
			rect(ci, Rect2(-8, -2, 16, 15), 6.0, Color(col, 0.9), 3.5)
			rect(ci, Rect2(-4, -12, 8, 11), 2.0, Color("e8eef5"), 3.0)
			rect(ci, Rect2(-5, -15, 10, 5), 2.0, Color("8a5a34"), 2.5)
			ci.draw_circle(Vector2(-3, 4), 2.2, Color(1, 1, 1, 0.6))
	if rar >= 4:
		var tw: float = 0.5 + 0.5 * sin(t * 5.0)
		ci.draw_line(Vector2(12, -14 - tw * 2), Vector2(12, -8 + tw * 2), Color(1, 1, 0.8, 0.9), 2.0)
		ci.draw_line(Vector2(9, -11), Vector2(15, -11), Color(1, 1, 0.8, 0.9), 2.0)
	reset(ci)


# ================================================================ BESTIAIRE : créatures (style cartoon macabre)
# Signature commune : (ci, pos, s, t, face, walk, ang, flash, aux)
#   ang : angle de l'arme / de l'attaque (-0.25 repos, négatif = armé, positif = frappe)   aux : état spécial 0..1

static func _limb(ci: CanvasItem, a: Vector2, b: Vector2, w: float, col: Color) -> void:
	stroke(ci, a, b, w + 4.0, INK)
	stroke(ci, a, b, w, col)


## deux jambes articulées : cuisse, genou, pied. base = matrice de la créature (pieds au sol), hipy = hauteur de la hanche (positive)
static func _legs(ci: CanvasItem, base: Transform2D, bobv: float, ph: float, walk: bool, hipx: float, hipy: float, l1: float, l2: float, w: float, col: Color, foot_col: Color, foot_len: float, amp: float = 0.6, strike: float = 0.0) -> void:
	for sd in [-1.0, 1.0]:
		var lph: float = ph + (0.0 if sd > 0.0 else PI)
		var th: float = sin(lph) * amp if walk else sd * 0.07
		var fx: float = max(0.0, sin(lph + 1.3)) * amp * 1.3 if walk else 0.0
		th += sd * 0.2 * strike
		var Tl: Transform2D = base * Transform2D(th, Vector2(sd * hipx, -hipy - bobv))
		ci.draw_set_transform_matrix(Tl)
		rect(ci, Rect2(-w * 0.5, -2, w, l1 + 3), minf(w * 0.4, 6.0), col, 3.5)
		var Tk: Transform2D = Tl * Transform2D(fx, Vector2(0, l1))
		ci.draw_set_transform_matrix(Tk)
		rect(ci, Rect2(-w * 0.5 + 0.5, -1, w - 1.0, l2 + 2), minf(w * 0.4, 6.0), col, 3.5)
		blob(ci, Vector2(0, 0), w * 0.45, w * 0.38, col.lightened(0.12), 2.5)
		var Tf: Transform2D = Tk * Transform2D(-(th + fx) * 0.8, Vector2(0, l2 - 1.0))
		ci.draw_set_transform_matrix(Tf)
		rect(ci, Rect2(-w * 0.5 - 1, -2, foot_len, w * 0.5 + 2), 3.0, foot_col, 3.5)


## ----------------------------------------------------------------- 1. Chevalier déchu
static func dechu(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 30.0 * s, 7.0 * s), Color(0, 0, 0, 0.25))
	var skin: Color = Color.WHITE if flash else Color("9db58a")
	var rust: Color = Color.WHITE if flash else Color("8a6a52")
	var rust2: Color = Color.WHITE if flash else Color("a8825e")
	var dark: Color = Color.WHITE if flash else Color("4a3c34")
	var ph: float = t * 8.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 2.5) if walk else sin(t * 2.0) * 1.5
	var raise: float = clampf((-0.25 - ang) / 1.65, 0.0, 1.0)
	var strike: float = clampf((ang + 0.25) / 1.35, 0.0, 1.0)
	var lean: float = 0.12 + (0.05 if walk else 0.0) + clampf(ang * 0.1, -0.25, 0.25) - aux * 0.05
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -24.0 - bobv)) * Transform2D(0.0, Vector2(0, 24.0))
	var neck := Vector2(0, -58)
	var hrot: float = -lean * 0.4 + sin(t * 1.7) * 0.05 + strike * 0.08 + 0.12
	var Mh: Transform2D = Mt * Transform2D(hrot, neck) * Transform2D(0.0, -neck)
	_legs(ci, base, bobv, ph, walk, 8.0, 24.0, 13.0, 11.0, 13.0, dark, Color("3a2a22") if not flash else Color.WHITE, 22.0, 0.5, strike)
	# cape en loques
	ci.draw_set_transform_matrix(Mt * Transform2D(0.1 + 0.15 * strike, Vector2(-12, -50)) * Transform2D(0.0, Vector2(12, 50)))
	shape(ci, PackedVector2Array([Vector2(-14, -50), Vector2(-28, -38), Vector2(-34, -20), Vector2(-30, -9), Vector2(-25, -15), Vector2(-22, -4), Vector2(-16, -14), Vector2(-10, -6), Vector2(-5, -22)]), Color("5a2a3a") if not flash else Color.WHITE, 4.0)
	ci.draw_set_transform_matrix(Mt)
	# bras arrière + bouclier fendu
	var sh_f := Vector2(18, -48)
	var sh_b := Vector2(-18, -48)
	var bh: Vector2 = Vector2(-22, -34).lerp(Vector2(24, -44), aux)
	if walk:
		bh += Vector2(sin(ph) * 3.0, 0.0)
	var el_b: Vector2 = _elbow(sh_b, bh, 16.0, 16.0)
	_limb(ci, sh_b, el_b, 8.0, skin)
	_limb(ci, el_b, bh, 7.0, rust)
	var shield_c: Vector2 = bh + Vector2(2.0 + aux * 8.0, 2)
	ci.draw_set_transform_matrix(Mt * Transform2D(aux * 0.08, shield_c))
	var sp := PackedVector2Array([Vector2(-15, -19), Vector2(15, -19), Vector2(14, 2), Vector2(8, 22), Vector2(0, 28), Vector2(-9, 20), Vector2(-14, 4)])
	shape(ci, sp, rust, 4.0)
	ci.draw_polyline(PackedVector2Array([Vector2(-3, -19), Vector2(1, -9), Vector2(-4, 0), Vector2(2, 10), Vector2(-1, 20)]), INK, 2.5, true)
	ci.draw_circle(Vector2(-8, -12), 2.2, rust2)
	ci.draw_circle(Vector2(9, -12), 2.2, rust2)
	rect(ci, Rect2(-14, -2, 28, 6), 2.0, rust2, 2.5)
	ci.draw_set_transform_matrix(Mt)
	# torse : armure éventrée, côtes visibles
	rect(ci, Rect2(-19, -52, 38, 34), 11.0, rust, 4.0)
	rect(ci, Rect2(-8, -46, 20, 18), 5.0, Color("2a1a1a") if not flash else Color.WHITE, 3.0)
	for r in range(3):
		ci.draw_line(Vector2(-6, -43 + r * 6), Vector2(10, -43 + r * 6), Color("efe6c8") if not flash else Color.WHITE, 2.6)
	ci.draw_line(Vector2(2, -46), Vector2(2, -28), Color("efe6c8") if not flash else Color.WHITE, 2.6)
	ci.draw_line(Vector2(-19, -30), Vector2(-9, -26), INK, 2.5)
	rect(ci, Rect2(-19, -33, 38, 6), 3.0, dark, 3.0)
	blob(ci, Vector2(0, -30), 4, 4, rust2, 2.0)
	blob(ci, Vector2(-21, -50), 10, 8, rust2, 3.5)
	blob(ci, Vector2(21, -50), 10, 8, rust2, 3.5)
	ci.draw_circle(Vector2(-23, -53), 2.0, Color(1, 1, 1, 0.35))
	# bras avant (os apparent) + épée rouillée
	var rest_h := Vector2(24, -38)
	var hand: Vector2 = rest_h + (Vector2(4, -68) - rest_h) * raise + (Vector2(34, -34) - rest_h) * strike
	if walk:
		hand += Vector2(sin(ph + PI) * 3.0, -absf(sin(ph)) * 1.5)
	ci.draw_set_transform_matrix(Mt * Transform2D(ang, hand))
	shape(ci, PackedVector2Array([Vector2(-5, -8), Vector2(-5, -36), Vector2(-3, -44), Vector2(-6, -52), Vector2(0, -62), Vector2(6, -52), Vector2(3, -44), Vector2(5, -34), Vector2(5, -8)]), Color("a89a8a") if not flash else Color.WHITE, 3.5)
	ci.draw_line(Vector2(0, -12), Vector2(0, -52), Color("7a4a2a", 0.7), 2.0)
	rect(ci, Rect2(-13, -13, 26, 6), 2.5, dark, 3.0)
	rect(ci, Rect2(-2.5, -7, 5, 15), 2.0, Color("4a3426"), 2.5)
	ci.draw_set_transform_matrix(Mt)
	var el_f: Vector2 = _elbow(sh_f, hand, 17.0, 17.0)
	_limb(ci, sh_f, el_f, 8.0, skin)
	_limb(ci, el_f, hand, 6.0, Color("efe6c8") if not flash else Color.WHITE)
	blob(ci, el_f, 4, 4, Color("efe6c8"), 2.0)
	blob(ci, hand, 6, 6, skin, 2.5)
	# tête : casque cabossé, œil mort, mâchoire qui pend
	ci.draw_set_transform_matrix(Mh)
	var hy := -76.0
	blob(ci, Vector2(0, hy), 24, 25, skin, 4.0)
	var hel := arc_pts(Vector2(0, hy - 1), 26.0, PI * 1.0, PI * 2.0, 14)
	hel.append(Vector2(24, hy + 2))
	hel.append(Vector2(-24, hy + 2))
	shape(ci, hel, rust, 4.0)
	ci.draw_line(Vector2(-4, hy - 26), Vector2(2, hy - 14), INK, 2.5)
	ci.draw_circle(Vector2(-15, hy - 12), 2.0, rust2)
	rect(ci, Rect2(-3, hy - 1, 22, 10), 4.0, Color("1a1420") if not flash else Color.WHITE, 3.0)
	ci.draw_circle(Vector2(9, hy + 4), 3.2, Color("b8ff6a"))
	ci.draw_circle(Vector2(9, hy + 4), 1.4, INK)
	blob(ci, Vector2(-9, hy + 6), 5, 5, Color("1a1420"), 2.5)
	var jaw := 3.0 + sin(t * 3.0) * 1.5 + strike * 6.0
	shape(ci, PackedVector2Array([Vector2(-6, hy + 14), Vector2(14, hy + 14), Vector2(11, hy + 22 + jaw), Vector2(-3, hy + 22 + jaw)]), Color("e8dfc0") if not flash else Color.WHITE, 3.0)
	for q in range(3):
		ci.draw_line(Vector2(-1 + q * 4.5, hy + 14), Vector2(-1 + q * 4.5, hy + 18), INK, 1.6)
	ci.draw_line(Vector2(-16, hy + 16), Vector2(-8, hy + 14), INK, 2.0)
	reset(ci)


## ----------------------------------------------------------------- 2. Troll des forêts
static func troll(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 44.0 * s, 10.0 * s), Color(0, 0, 0, 0.28))
	var skin: Color = Color.WHITE if flash else Color("8a7a52")
	var skin_d: Color = Color.WHITE if flash else Color("5e5236")
	var moss: Color = Color.WHITE if flash else Color("5aa84a")
	var belly: Color = Color.WHITE if flash else Color("b8a878")
	var ph: float = t * 6.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 3.5) if walk else sin(t * 1.8) * 2.0
	var raise: float = clampf((-0.25 - ang) / 1.95, 0.0, 1.0)
	var strike: float = clampf((ang + 0.25) / 1.45, 0.0, 1.0)
	var lean: float = 0.22 + (0.04 if walk else sin(t * 1.8) * 0.015) + clampf(ang * 0.09, -0.25, 0.2)
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -28.0 - bobv)) * Transform2D(0.0, Vector2(0, 28.0))
	var neck := Vector2(8, -80)
	var Mh: Transform2D = Mt * Transform2D(-lean * 0.7 + sin(t * 1.8 + 1.0) * 0.03 + strike * 0.1, neck) * Transform2D(0.0, -neck)
	_legs(ci, base, bobv, ph, walk, 14.0, 28.0, 14.0, 14.0, 20.0, skin_d, skin_d, 30.0, 0.4, strike)
	ci.draw_set_transform_matrix(Mt)
	# bras arrière traînant
	var sh_f := Vector2(26, -70)
	var sh_b := Vector2(-26, -70)
	var bh := Vector2(-34, -30 + sin(t * 1.8) * 2.0)
	var el_b: Vector2 = _elbow(sh_b, bh, 26.0, 26.0)
	_limb(ci, sh_b, el_b, 18.0, skin)
	_limb(ci, el_b, bh, 17.0, skin)
	blob(ci, bh, 11, 11, skin_d, 3.5)
	# dos : champignons et mousse (humour)
	ci.draw_set_transform_matrix(Mt)
	for mp in [Vector2(-22, -80), Vector2(-8, -88), Vector2(-30, -62)]:
		rect(ci, Rect2(mp + Vector2(-2, 0), Vector2(4, 12)), 1.5, Color("efe6c8"), 2.0)
		shape(ci, ellipse_pts(mp + Vector2(0, -2), 9.0, 6.0, 10), Color("e63946") if not flash else Color.WHITE, 2.5)
		ci.draw_circle(mp + Vector2(-3, -3), 1.6, Color.WHITE)
		ci.draw_circle(mp + Vector2(3, -2), 1.3, Color.WHITE)
	# torse : gros ventre
	var body := PackedVector2Array([Vector2(-28, -84), Vector2(28, -84), Vector2(34, -60), Vector2(30, -34), Vector2(14, -22), Vector2(-14, -22), Vector2(-30, -34), Vector2(-34, -60)])
	shape(ci, body, skin, 4.5)
	ci.draw_colored_polygon(ellipse_pts(Vector2(6, -48), 22.0, 22.0, 16), belly)
	ci.draw_arc(Vector2(6, -48), 22.0, 0.0, TAU, 16, INK, 3.0)
	blob(ci, Vector2(8, -50), 3.5, 3.5, skin_d, 2.0)
	glass(ci, ellipse_pts(Vector2(-14, -74), 9.0, 4.0, 10), 0.25)
	shape(ci, PackedVector2Array([Vector2(-30, -86), Vector2(-14, -92), Vector2(-4, -84), Vector2(-20, -80)]), moss, 3.0)
	shape(ci, PackedVector2Array([Vector2(10, -86), Vector2(30, -88), Vector2(26, -80)]), moss, 3.0)
	rect(ci, Rect2(-28, -36, 56, 9), 3.0, Color("6a4a2a") if not flash else Color.WHITE, 3.5)
	# pagne de feuilles
	for q in range(5):
		var lx: float = -22.0 + float(q) * 11.0
		shape(ci, PackedVector2Array([Vector2(lx - 5, -28), Vector2(lx + 5, -28), Vector2(lx + 1, -12 + (q % 2) * 4)]), moss, 2.5)
	# massue (une branche feuillue)
	var rest_h := Vector2(36, -44)
	var hand: Vector2 = rest_h + (Vector2(10, -118) - rest_h) * raise + (Vector2(56, -44) - rest_h) * strike
	ci.draw_set_transform_matrix(Mt * Transform2D(ang, hand))
	rect(ci, Rect2(-5, -64, 10, 84), 4.0, Color("7a5230") if not flash else Color.WHITE, 4.0)
	var club := PackedVector2Array([Vector2(-13, -64), Vector2(-17, -92), Vector2(-8, -112), Vector2(9, -112), Vector2(17, -92), Vector2(13, -64)])
	shape(ci, club, Color("8a5a34") if not flash else Color.WHITE, 4.5)
	ci.draw_line(Vector2(-6, -70), Vector2(-9, -104), Color(1, 1, 1, 0.22), 3.0)
	for lf in [Vector2(-14, -100), Vector2(14, -96), Vector2(0, -112)]:
		shape(ci, PackedVector2Array([lf, lf + Vector2(signf(lf.x) * 12.0 if lf.x != 0.0 else 0.0, -9), lf + Vector2(signf(lf.x) * 4.0, -3.0 + 6.0)]), moss, 2.5)
	ci.draw_set_transform_matrix(Mt)
	var el_f: Vector2 = _elbow(sh_f, hand, 26.0, 26.0)
	_limb(ci, sh_f, el_f, 18.0, skin)
	_limb(ci, el_f, hand, 17.0, skin)
	blob(ci, hand, 11.5, 11.5, skin_d, 3.5)
	blob(ci, Vector2(-28, -80), 14, 11, moss, 3.5)
	blob(ci, Vector2(28, -80), 14, 11, skin_d, 3.5)
	# petite tête, énorme mâchoire
	ci.draw_set_transform_matrix(Mh)
	var hc := Vector2(10, -98)
	blob(ci, hc, 17, 14, skin, 4.0)
	blob(ci, hc + Vector2(9, 11), 19, 11, skin_d, 4.0)
	blob(ci, hc + Vector2(16, -2), 8, 6.5, skin_d, 3.0)
	for tk in [-1.0, 1.0]:
		ci.draw_colored_polygon(PackedVector2Array([hc + Vector2(8.0 + tk * 11.0 - 3.5, 12), hc + Vector2(8.0 + tk * 11.0, -2 + 4.0 * tk), hc + Vector2(8.0 + tk * 11.0 + 3.5, 12)]), Color("efe6c8") if not flash else Color.WHITE)
	for ex in [3.0, 15.0]:
		ci.draw_circle(hc + Vector2(ex, -6), 4.2, Color.WHITE)
		ci.draw_circle(hc + Vector2(ex + 1.2, -5.5 + (1.0 if strike > 0.2 else 0.0)), 2.0, INK)
	ci.draw_line(hc + Vector2(-2, -12), hc + Vector2(10, -8), INK, 3.0)
	ci.draw_line(hc + Vector2(11, -10), hc + Vector2(21, -13), INK, 3.0)
	for q in range(3):
		var fa: float = -2.9 + float(q) * 0.5
		ci.draw_colored_polygon(PackedVector2Array([hc + Vector2(cos(fa) * 15.0, sin(fa) * 12.0), hc + Vector2(cos(fa + 0.1) * 26.0, sin(fa + 0.1) * 24.0), hc + Vector2(cos(fa + 0.3) * 15.0, sin(fa + 0.3) * 12.0)]), moss)
	for ep in [Vector2(-14, -6), Vector2(-16, 2)]:
		blob(ci, hc + ep, 5, 4.5, skin_d, 2.5)
	reset(ci)


## ----------------------------------------------------------------- 3. Le pestiféré
static func pestifere(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 28.0 * s, 7.0 * s), Color(0, 0, 0, 0.25))
	var coat: Color = Color.WHITE if flash else Color("3a3544")
	var coat2: Color = Color.WHITE if flash else Color("56506a")
	var leather: Color = Color.WHITE if flash else Color("6a4a2e")
	var bone: Color = Color.WHITE if flash else Color("e8dcc0")
	var ph: float = t * 7.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 2.0) if walk else sin(t * 2.4) * 1.4
	var raise: float = clampf((-0.25 - ang) / 1.5, 0.0, 1.0)
	var strike: float = clampf((ang + 0.25) / 1.3, 0.0, 1.0)
	var lean: float = 0.1 + (0.04 if walk else 0.0) + clampf(ang * 0.08, -0.2, 0.2) - aux * 0.1
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -26.0 - bobv)) * Transform2D(0.0, Vector2(0, 26.0))
	var neck := Vector2(2, -66)
	var Mh: Transform2D = Mt * Transform2D(-lean * 0.5 + sin(t * 3.0) * 0.04 + aux * 0.1, neck) * Transform2D(0.0, -neck)
	_legs(ci, base, bobv, ph, walk, 6.0, 26.0, 13.0, 13.0, 9.0, Color("2a2630") if not flash else Color.WHITE, Color("1c1820") if not flash else Color.WHITE, 17.0, 0.45)
	ci.draw_set_transform_matrix(Mt)
	# long manteau qui flotte
	var sway: float = sin(t * 3.5) * 3.0 + (4.0 if walk else 0.0)
	var coat_pts := PackedVector2Array([Vector2(-14, -64), Vector2(14, -64), Vector2(18, -40), Vector2(22 - sway, -8), Vector2(12, -2), Vector2(4, -10), Vector2(-4, -1), Vector2(-14, -10), Vector2(-22 - sway, -4), Vector2(-17, -40)])
	shape(ci, coat_pts, coat, 4.0)
	ci.draw_line(Vector2(0, -62), Vector2(0, -6), coat2, 3.0)
	for q in range(4):
		ci.draw_circle(Vector2(-3.0, -56.0 + float(q) * 12.0), 1.8, bone)
	rect(ci, Rect2(-14, -42, 28, 5), 2.0, leather, 3.0)
	# bourses, fioles et un rat mort (humour)
	rect(ci, Rect2(-20, -40, 10, 12), 3.0, leather, 3.0)
	blob(ci, Vector2(14, -30), 5, 6, Color("8be05a") if not flash else Color.WHITE, 2.5)
	rect(ci, Rect2(12, -39, 4, 4), 1.0, bone, 2.0)
	# bras arrière : lanterne verte
	var sh_f := Vector2(12, -60)
	var sh_b := Vector2(-12, -60)
	var bh := Vector2(-18, -36) + (Vector2(10, 14) * aux)
	var el_b: Vector2 = _elbow(sh_b, bh, 14.0, 14.0)
	_limb(ci, sh_b, el_b, 7.0, coat2)
	_limb(ci, el_b, bh, 6.0, coat2)
	var lp: Vector2 = bh + Vector2(0, 10)
	ci.draw_line(bh, lp, INK, 2.0)
	blob(ci, lp + Vector2(0, 7), 7, 8, Color("a8ff6a") if not flash else Color.WHITE, 3.0)
	ci.draw_circle(lp + Vector2(0, 7), 11.0 + sin(t * 6.0) * 2.0 + aux * 12.0, Color(0.6, 1.0, 0.4, 0.22))
	# cloche (arme)
	var rest_h := Vector2(20, -42)
	var hand: Vector2 = rest_h + (Vector2(6, -70) - rest_h) * raise + (Vector2(30, -38) - rest_h) * strike
	ci.draw_set_transform_matrix(Mt * Transform2D(ang, hand))
	rect(ci, Rect2(-2, -24, 4, 28), 1.5, leather, 2.5)
	var bell := qcurve(Vector2(-12, -24), Vector2(-12, -42), Vector2(0, -46), 6)
	bell.append_array(qcurve(Vector2(0, -46), Vector2(12, -42), Vector2(12, -24), 6))
	shape(ci, bell, Color("d9b34a") if not flash else Color.WHITE, 3.5)
	ci.draw_line(Vector2(-14, -24), Vector2(14, -24), INK, 3.5)
	ci.draw_circle(Vector2(0, -22 + sin(t * 18.0) * 1.0 * (1.0 + strike * 3.0)), 3.0, Color("8a6a1a"))
	ci.draw_set_transform_matrix(Mt)
	var el_f: Vector2 = _elbow(sh_f, hand, 14.0, 14.0)
	_limb(ci, sh_f, el_f, 7.0, coat2)
	_limb(ci, el_f, hand, 6.0, coat2)
	blob(ci, hand, 5, 5, leather, 2.5)
	# tête : masque à long bec, chapeau, lunettes
	ci.draw_set_transform_matrix(Mh)
	var hc := Vector2(2, -76)
	blob(ci, hc, 13, 14, coat2, 3.5)
	var beak := PackedVector2Array([Vector2(8, -80), Vector2(38, -68), Vector2(32, -64), Vector2(8, -66)])
	shape(ci, beak, bone, 3.5)
	ci.draw_line(Vector2(14, -72), Vector2(34, -67), Color(0, 0, 0, 0.25), 2.0)
	ci.draw_line(Vector2(12, -73), Vector2(24, -76), Color(1, 1, 1, 0.5), 1.8)
	for ex in [8.0, 1.0]:
		ci.draw_circle(Vector2(ex, -80), 5.5, Color("1a1420"))
		ci.draw_circle(Vector2(ex, -80), 3.6, Color("a8ff6a"))
		ci.draw_circle(Vector2(ex + 0.6, -80), 1.4, INK)
		ci.draw_arc(Vector2(ex, -80), 5.5, 0.0, TAU, 10, bone, 1.6)
	ci.draw_line(Vector2(-3, -80), Vector2(5, -80), INK, 2.0)
	blob(ci, Vector2(2, -88), 21, 5, coat, 4.0)
	var topH := PackedVector2Array([Vector2(-10, -88), Vector2(-8, -104), Vector2(12, -104), Vector2(14, -88)])
	shape(ci, topH, coat, 4.0)
	rect(ci, Rect2(-9, -94, 22, 4), 1.5, Color("8a6a1a"), 2.0)
	# volutes de gaz toxique
	for q in range(3):
		var u: float = fposmod(t * 0.6 + float(q) * 0.33, 1.0)
		ci.draw_circle(Vector2(30.0 + u * 12.0, -66.0 - u * 26.0), 3.0 + u * 5.0, Color(0.5, 0.95, 0.35, 0.4 * (1.0 - u)))
	reset(ci)


## ----------------------------------------------------------------- 4. Araignée des catacombes
static func araignee(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 44.0 * s, 8.0 * s), Color(0, 0, 0, 0.26))
	var body: Color = Color.WHITE if flash else Color("3a2a48")
	var body2: Color = Color.WHITE if flash else Color("5a3f70")
	var leg: Color = Color.WHITE if flash else Color("2a1c36")
	var strike: float = clampf((ang + 0.25) / 1.3, 0.0, 1.0)
	var raise: float = clampf((-0.25 - ang) / 1.5, 0.0, 1.0)
	var ph: float = t * 16.0
	var bob: float = (absf(sin(ph)) * 2.5) if walk else sin(t * 2.5) * 1.0
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	ci.draw_set_transform_matrix(base)
	var cx := 0.0
	var cy: float = -32.0 - bob + raise * 6.0
	# huit pattes articulées
	for i in range(8):
		var side: float = 1.0 if i < 4 else -1.0
		var k: int = i % 4
		var phase: float = ph + float(k) * 1.6 + (0.0 if side > 0.0 else PI)
		var ax: float = -14.0 + float(k) * 11.0
		var anchor := Vector2(ax, cy + 2.0)
		var out_x: float = ax + (float(k) - 1.5) * 9.0 + sin(phase) * (7.0 if walk else 1.5) + strike * 8.0 * (1.0 if k > 1 else 0.0)
		var knee := Vector2(ax + (float(k) - 1.5) * 8.0, cy - 26.0 - float(3 - k) * 2.0 + (0.0 if side > 0.0 else 4.0))
		var foot := Vector2(out_x, -2.0 - (maxf(0.0, sin(phase + 1.0)) * 6.0 if walk else 0.0))
		if side < 0.0:
			knee.y = cy - 20.0
			knee.x -= 4.0
		_limb(ci, anchor, knee, 4.5, leg)
		_limb(ci, knee, foot, 4.0, leg)
		ci.draw_circle(knee, 2.5, body2)
	# abdomen avec un crâne dessiné dessus (humour macabre)
	var ab: Vector2 = Vector2(-22.0 - raise * 4.0, cy - 6.0 - raise * 12.0 + aux * 8.0)
	blob(ci, ab, 26, 22, body, 4.5)
	glass(ci, ellipse_pts(ab + Vector2(-8, -10), 9.0, 5.0, 10), 0.3)
	blob(ci, ab + Vector2(2, 0), 11, 10, Color("e8dfc0") if not flash else Color.WHITE, 2.5)
	ci.draw_circle(ab + Vector2(-1, -1), 2.6, INK)
	ci.draw_circle(ab + Vector2(6, -1), 2.6, INK)
	ci.draw_line(ab + Vector2(0, 6), ab + Vector2(6, 6), INK, 2.0)
	for q in range(3):
		ci.draw_line(ab + Vector2(-4 + q * 4, 5), ab + Vector2(-4 + q * 4, 8), INK, 1.4)
	# filet de toile quand elle tire
	if aux > 0.1:
		ci.draw_polyline(PackedVector2Array([ab + Vector2(-20, 6), ab + Vector2(-34, 12 + sin(t * 20.0) * 2.0), ab + Vector2(-44, 10)]), Color(1, 1, 1, aux), 2.5, true)
	# céphalothorax, crocs, yeux
	blob(ci, Vector2(8, cy), 17, 15, body2, 4.0)
	for sd in [-1.0, 1.0]:
		var fx: float = 20.0 + strike * 8.0
		shape(ci, PackedVector2Array([Vector2(fx - 2, cy + 6 + sd * 4), Vector2(fx + 12, cy + 18 + strike * 4), Vector2(fx + 3, cy + 10 + sd * 4)]), Color("e8dfc0") if not flash else Color.WHITE, 2.5)
	for e2 in [Vector2(14, cy - 7), Vector2(20, cy - 3), Vector2(8, cy - 10), Vector2(22, cy - 11), Vector2(15, cy - 13), Vector2(3, cy - 5)]:
		var big: float = 3.6 if e2.y > cy - 8 else 2.6
		ci.draw_circle(e2, big, Color("ff3b3b"))
		ci.draw_circle(e2 + Vector2(0.6, -0.6), 1.0, Color(1, 1, 1, 0.8))
	ci.draw_line(Vector2(6, cy - 14), Vector2(18, cy - 9), INK, 2.5)
	reset(ci)


## ----------------------------------------------------------------- 5. Démon cornu
static func demon(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 30.0 * s, 7.0 * s), Color(0, 0, 0, 0.26))
	var skin: Color = Color.WHITE if flash else Color("d6404a")
	var skin_d: Color = Color.WHITE if flash else Color("8a1a2a")
	var horn: Color = Color.WHITE if flash else Color("efe2c0")
	var ph: float = t * 15.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 3.0) if walk else sin(t * 3.0) * 1.2
	var strike: float = clampf((ang + 0.25) / 1.3, 0.0, 1.0)
	var crouch: float = clampf((-0.25 - ang) / 1.5, 0.0, 1.0) + aux * 0.5
	var lean: float = 0.12 + (0.1 if walk else 0.0) + strike * 0.25 + crouch * 0.12
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var hip: float = 22.0 - crouch * 6.0
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -hip - bobv)) * Transform2D(0.0, Vector2(0, hip))
	var neck := Vector2(4, -56)
	var Mh: Transform2D = Mt * Transform2D(-lean * 0.4 + strike * 0.35 - crouch * 0.1, neck) * Transform2D(0.0, -neck)
	# traînée de flammes pendant la charge
	if aux > 0.2:
		for q in range(5):
			var fx: float = -30.0 - float(q) * 18.0
			ci.draw_set_transform_matrix(base)
			ci.draw_circle(Vector2(fx, -20.0 - sin(t * 20.0 + q) * 4.0), 9.0 - float(q), Color(1.0, 0.5 + float(q) * 0.08, 0.1, 0.55 * aux))
	_legs(ci, base, bobv, ph, walk, 8.0, hip, 11.0, 11.0, 11.0, skin_d, Color("3a0f18") if not flash else Color.WHITE, 17.0, 0.7, strike)
	ci.draw_set_transform_matrix(Mt)
	# queue à pointe de flèche
	var tw: float = sin(t * 5.0) * 5.0
	ci.draw_polyline(PackedVector2Array([Vector2(-14, -22), Vector2(-30, -26 + tw), Vector2(-40, -42 + tw), Vector2(-34, -52 + tw)]), INK, 7.0, true)
	ci.draw_polyline(PackedVector2Array([Vector2(-14, -22), Vector2(-30, -26 + tw), Vector2(-40, -42 + tw), Vector2(-34, -52 + tw)]), skin_d, 3.5, true)
	shape(ci, PackedVector2Array([Vector2(-34, -50 + tw), Vector2(-42, -62 + tw), Vector2(-27, -58 + tw)]), skin, 3.0)
	# petites ailes de chauve-souris
	var wf: float = sin(t * 9.0) * 0.22 + 0.2
	for sd in [0, 1]:
		var wing := PackedVector2Array([Vector2(-8, -48), Vector2(-26, -76), Vector2(-14, -66), Vector2(-18, -90), Vector2(-4, -68), Vector2(-4, -56)])
		var pts := PackedVector2Array()
		for p in wing:
			pts.append(Vector2(-8, -48) + (p - Vector2(-8, -48)).rotated(wf if sd == 0 else wf + 0.25))
		shape(ci, pts, skin_d if sd == 0 else skin, 3.0)
	# torse musclé, griffes
	var chest := PackedVector2Array([Vector2(-14, -56), Vector2(14, -56), Vector2(16, -38), Vector2(10, -20), Vector2(-10, -20), Vector2(-16, -38)])
	shape(ci, chest, skin, 4.0)
	ci.draw_line(Vector2(0, -52), Vector2(0, -30), skin_d, 2.5)
	ci.draw_arc(Vector2(-6, -44), 7.0, PI * 0.1, PI * 0.9, 8, skin_d, 2.2)
	ci.draw_arc(Vector2(7, -44), 7.0, PI * 0.1, PI * 0.9, 8, skin_d, 2.2)
	rect(ci, Rect2(-14, -26, 28, 6), 2.0, Color("3a0f18") if not flash else Color.WHITE, 3.0)
	var sh_f := Vector2(14, -52)
	var sh_b := Vector2(-14, -52)
	var hand: Vector2 = Vector2(22, -34).lerp(Vector2(30, -26), strike).lerp(Vector2(12, -30), crouch * 0.5)
	var bh := Vector2(-20, -30 + sin(ph) * 3.0 * (1.0 if walk else 0.0))
	var el_b: Vector2 = _elbow(sh_b, bh, 12.0, 12.0)
	_limb(ci, sh_b, el_b, 8.0, skin_d)
	_limb(ci, el_b, bh, 7.0, skin_d)
	var el_f: Vector2 = _elbow(sh_f, hand, 13.0, 13.0)
	_limb(ci, sh_f, el_f, 8.0, skin)
	_limb(ci, el_f, hand, 7.0, skin)
	for hnd in [bh, hand]:
		blob(ci, hnd, 6, 6, skin, 2.5)
		for q in range(3):
			ci.draw_colored_polygon(PackedVector2Array([hnd + Vector2(3 + q * 2, -2 + q * 2), hnd + Vector2(11 + q * 2, 0 + q * 2), hnd + Vector2(3 + q * 2, 2 + q * 2)]), horn)
	# tête : grandes cornes, yeux de braise, grand sourire
	ci.draw_set_transform_matrix(Mh)
	var hc := Vector2(4, -68)
	for sd in [-1.0, 1.0]:
		var hr := qcurve(hc + Vector2(sd * 9.0, -10), hc + Vector2(sd * 26.0, -26), hc + Vector2(sd * 18.0 + 8.0, -46), 8)
		hr.append_array(qcurve(hc + Vector2(sd * 18.0 + 8.0, -46), hc + Vector2(sd * 16.0, -24), hc + Vector2(sd * 3.0, -8), 6))
		shape(ci, hr, horn, 3.5)
	blob(ci, hc, 17, 15, skin, 4.0)
	glass(ci, ellipse_pts(hc + Vector2(-6, -9), 7.0, 3.5, 10), 0.3)
	for ex in [3.0, 13.0]:
		ci.draw_circle(hc + Vector2(ex, -3), 5.0, Color("ffe066"))
		ci.draw_circle(hc + Vector2(ex + 0.8, -3), 2.4, INK)
	ci.draw_line(hc + Vector2(-2, -10), hc + Vector2(8, -6), INK, 3.0)
	ci.draw_line(hc + Vector2(9, -7), hc + Vector2(18, -11), INK, 3.0)
	var gr := PackedVector2Array([hc + Vector2(-2, 6), hc + Vector2(17, 4), hc + Vector2(14, 12 + strike * 4), hc + Vector2(2, 13 + strike * 4)])
	shape(ci, gr, Color("2a0a10") if not flash else Color.WHITE, 2.5)
	for q in range(4):
		ci.draw_colored_polygon(PackedVector2Array([hc + Vector2(0 + q * 4, 5.5), hc + Vector2(2 + q * 4, 10), hc + Vector2(4 + q * 4, 5.2)]), Color.WHITE)
	reset(ci)


## ----------------------------------------------------------------- 6. Archer squelettique
## ang : 0 → arc au repos, positif = corde tendue (0..1)
static func archer_sq(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 26.0 * s, 6.0 * s), Color(0, 0, 0, 0.24))
	var bone: Color = Color.WHITE if flash else Color("efe6c8")
	var bone_d: Color = Color.WHITE if flash else Color("b8aa88")
	var cloth: Color = Color.WHITE if flash else Color("5a4a68")
	var ph: float = t * 9.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 2.5) if walk else sin(t * 2.7) * 1.3
	var pull: float = clampf(ang, 0.0, 1.0)
	var lean: float = 0.04 + (0.05 if walk else 0.0) - pull * 0.08
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -24.0 - bobv)) * Transform2D(0.0, Vector2(0, 24.0))
	var neck := Vector2(0, -58)
	var Mh: Transform2D = Mt * Transform2D(-lean * 0.5 + sin(t * 4.0) * 0.06 + 0.1, neck) * Transform2D(0.0, -neck)
	_legs(ci, base, bobv, ph, walk, 7.0, 24.0, 12.0, 12.0, 5.0, bone, bone_d, 15.0, 0.6)
	ci.draw_set_transform_matrix(Mt)
	# écharpe déchirée
	shape(ci, PackedVector2Array([Vector2(-8, -54), Vector2(-26, -48 + sin(t * 5.0) * 3.0), Vector2(-34, -36 + sin(t * 5.0) * 4.0), Vector2(-22, -42), Vector2(-6, -46)]), cloth, 3.0)
	# carquois
	ci.draw_set_transform_matrix(Mt * Transform2D(-0.3, Vector2(-10, -54)))
	rect(ci, Rect2(-5, -2, 10, 30), 3.0, Color("6a4a2e") if not flash else Color.WHITE, 3.0)
	for k in range(3):
		ci.draw_line(Vector2(-3 + k * 3, -2), Vector2(-3 + k * 3, -14), bone_d, 1.8)
		ci.draw_colored_polygon(PackedVector2Array([Vector2(-5 + k * 3, -14), Vector2(-3 + k * 3, -20), Vector2(-1 + k * 3, -14)]), Color("e63946"))
	ci.draw_set_transform_matrix(Mt)
	# cage thoracique : colonne + côtes
	ci.draw_line(Vector2(0, -56), Vector2(0, -26), INK, 7.0)
	ci.draw_line(Vector2(0, -56), Vector2(0, -26), bone, 3.5)
	for r in range(4):
		var ry: float = -50.0 + float(r) * 6.5
		var rw: float = 15.0 - absf(float(r) - 1.0) * 2.0
		ci.draw_line(Vector2(-rw, ry), Vector2(rw, ry + 2.0), INK, 5.5)
		ci.draw_line(Vector2(-rw, ry), Vector2(rw, ry + 2.0), bone, 2.8)
	blob(ci, Vector2(0, -24), 11, 5, bone, 3.0)
	# bras : arc tendu devant, main sur la corde
	var sh_f := Vector2(8, -52)
	var sh_b := Vector2(-6, -52)
	var bow_h := Vector2(26, -50)
	var draw_h: Vector2 = Vector2(18, -50).lerp(Vector2(2, -50), pull)
	var el_f: Vector2 = _elbow(sh_f, bow_h, 13.0, 13.0)
	_limb(ci, sh_f, el_f, 4.0, bone)
	_limb(ci, el_f, bow_h, 3.5, bone)
	var el_b: Vector2 = _elbow(sh_b, draw_h, 13.0, 13.0)
	_limb(ci, sh_b, el_b, 4.0, bone)
	_limb(ci, el_b, draw_h, 3.5, bone)
	ci.draw_set_transform_matrix(Mt * Transform2D(0.0, bow_h))
	ci.draw_polyline(arc_pts(Vector2(-10, 0), 30.0, -1.1, 1.1, 12), INK, 8.0, true)
	ci.draw_polyline(arc_pts(Vector2(-10, 0), 30.0, -1.1, 1.1, 12), Color("8a5a2a") if not flash else Color.WHITE, 4.0, true)
	var ex: float = -10.0 + 30.0 * cos(1.1)
	var ey: float = 30.0 * sin(1.1)
	ci.draw_set_transform_matrix(Mt)
	ci.draw_polyline(PackedVector2Array([bow_h + Vector2(ex, -ey), draw_h, bow_h + Vector2(ex, ey)]), Color("d9c7a0"), 1.8, true)
	if pull > 0.15:
		ci.draw_line(draw_h, bow_h + Vector2(8, 0), INK, 4.0)
		ci.draw_line(draw_h, bow_h + Vector2(8, 0), Color("d9c7a0"), 2.0)
		ci.draw_colored_polygon(PackedVector2Array([bow_h + Vector2(6, -4), bow_h + Vector2(16, 0), bow_h + Vector2(6, 4)]), Color("cfd6e0"))
	blob(ci, bow_h, 4.5, 4.5, bone, 2.0)
	blob(ci, draw_h, 4.5, 4.5, bone, 2.0)
	# crâne : casque rouillé, flèche plantée (humour)
	ci.draw_set_transform_matrix(Mh)
	var hc := Vector2(0, -72)
	blob(ci, hc, 19, 18, bone, 4.0)
	rect(ci, Rect2(-4, hc.y + 8, 20, 12), 4.0, bone, 3.0)
	for q in range(4):
		ci.draw_line(Vector2(0.0 + q * 5.0, hc.y + 12), Vector2(0.0 + q * 5.0, hc.y + 19), INK, 1.6)
	for ex2 in [4.0, 15.0]:
		blob(ci, Vector2(ex2, hc.y - 2), 5, 5.5, Color("1a1420"), 2.0)
		ci.draw_circle(Vector2(ex2 + 0.5, hc.y - 2), 2.0, Color("7cf0ff"))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(9, hc.y + 5), Vector2(7, hc.y + 10), Vector2(12, hc.y + 10)]), INK)
	var helm := arc_pts(hc, 20.0, PI * 1.05, PI * 1.95, 10)
	shape(ci, helm, Color("8a6a52") if not flash else Color.WHITE, 3.5)
	ci.draw_line(Vector2(-12, hc.y - 14), Vector2(-24, hc.y - 22), INK, 4.0)
	ci.draw_line(Vector2(-12, hc.y - 14), Vector2(-24, hc.y - 22), Color("d9c7a0"), 2.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-22, hc.y - 20), Vector2(-30, hc.y - 22), Vector2(-24, hc.y - 26)]), Color("e63946"))
	reset(ci)


## ----------------------------------------------------------------- 7. Rôdeur des marécages
static func rodeur(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 30.0 * s, 7.0 * s), Color(0, 0, 0, 0.25))
	var skin: Color = Color.WHITE if flash else Color("3f9a7a")
	var skin_d: Color = Color.WHITE if flash else Color("266a56")
	var belly: Color = Color.WHITE if flash else Color("b8d86a")
	var ph: float = t * 12.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 3.0) if walk else sin(t * 3.2) * 1.4
	var strike: float = clampf((ang + 0.25) / 1.3, 0.0, 1.0)
	var raise: float = clampf((-0.25 - ang) / 1.5, 0.0, 1.0)
	var lean: float = 0.3 + (0.06 if walk else 0.0) + strike * 0.2
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var hip := 20.0
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -hip - bobv)) * Transform2D(0.0, Vector2(0, hip))
	var neck := Vector2(8, -52)
	var Mh: Transform2D = Mt * Transform2D(-lean * 0.7 + sin(t * 2.0) * 0.04, neck) * Transform2D(0.0, -neck)
	_legs(ci, base, bobv, ph, walk, 8.0, hip, 10.0, 10.0, 11.0, skin_d, skin_d, 22.0, 0.7, strike)
	ci.draw_set_transform_matrix(Mt)
	# algues dans le dos
	for q in range(4):
		var sw: float = sin(t * 3.0 + float(q)) * 3.0
		ci.draw_polyline(PackedVector2Array([Vector2(-14.0 + q * 3.0, -46), Vector2(-22.0 + q * 3.0 + sw, -58), Vector2(-20.0 + q * 3.0 - sw, -72)]), INK, 5.0, true)
		ci.draw_polyline(PackedVector2Array([Vector2(-14.0 + q * 3.0, -46), Vector2(-22.0 + q * 3.0 + sw, -58), Vector2(-20.0 + q * 3.0 - sw, -72)]), Color("2a6a3a"), 2.5, true)
	var body := PackedVector2Array([Vector2(-14, -52), Vector2(14, -52), Vector2(18, -34), Vector2(12, -18), Vector2(-12, -18), Vector2(-18, -34)])
	shape(ci, body, skin, 4.0)
	ci.draw_colored_polygon(ellipse_pts(Vector2(4, -34), 11.0, 15.0, 12), belly)
	for q in range(3):
		ci.draw_line(Vector2(-4, -42 + q * 7), Vector2(12, -42 + q * 7), Color(0.3, 0.45, 0.1, 0.5), 1.8)
	for sp in [Vector2(-10, -40), Vector2(-6, -28), Vector2(-14, -30)]:
		ci.draw_circle(sp, 2.2, skin_d)
	# nageoire dorsale
	shape(ci, PackedVector2Array([Vector2(-4, -52), Vector2(-10, -70), Vector2(2, -60), Vector2(8, -72), Vector2(12, -54)]), Color("2a8a9a") if not flash else Color.WHITE, 3.0)
	# bras palmés : griffes
	var sh_f := Vector2(12, -48)
	var sh_b := Vector2(-12, -48)
	var rest_h := Vector2(26, -26)
	var hand: Vector2 = rest_h + (Vector2(16, -62) - rest_h) * raise + (Vector2(40, -20) - rest_h) * strike
	var bh := Vector2(-22, -26 + sin(ph) * 3.0 * (1.0 if walk else 0.0))
	var el_b: Vector2 = _elbow(sh_b, bh, 15.0, 15.0)
	_limb(ci, sh_b, el_b, 8.0, skin_d)
	_limb(ci, el_b, bh, 7.0, skin_d)
	var el_f: Vector2 = _elbow(sh_f, hand, 16.0, 16.0)
	_limb(ci, sh_f, el_f, 8.5, skin)
	_limb(ci, el_f, hand, 7.5, skin)
	for hnd in [bh, hand]:
		shape(ci, PackedVector2Array([hnd + Vector2(-2, -7), hnd + Vector2(14, -5), hnd + Vector2(16, 0), hnd + Vector2(12, 6), hnd + Vector2(-2, 7)]), skin, 3.0)
		for q in range(3):
			ci.draw_colored_polygon(PackedVector2Array([hnd + Vector2(12, -4 + q * 4), hnd + Vector2(20, -3 + q * 4), hnd + Vector2(12, -1 + q * 4)]), Color("efe6c8") if not flash else Color.WHITE)
	# tête de crapaud : yeux globuleux, sac vocal qui gonfle (crachat)
	ci.draw_set_transform_matrix(Mh)
	var hc := Vector2(10, -64)
	var sac: float = 9.0 + aux * 12.0 + sin(t * 4.0) * 1.0
	blob(ci, hc + Vector2(8, 12), sac + 6.0, sac, Color("d8e86a") if not flash else Color.WHITE, 3.5)
	ci.draw_arc(hc + Vector2(8, 12), sac * 0.6, 0.2, PI - 0.2, 8, Color(0.4, 0.5, 0.1, 0.6), 2.0)
	blob(ci, hc, 20, 13, skin, 4.0)
	glass(ci, ellipse_pts(hc + Vector2(-6, -7), 8.0, 3.5, 10), 0.3)
	for ex in [-2.0, 14.0]:
		blob(ci, hc + Vector2(ex, -12), 8, 8, skin, 3.5)
		ci.draw_circle(hc + Vector2(ex + 1.0, -12), 5.2, Color("ffe066"))
		ci.draw_line(hc + Vector2(ex + 1.0, -17), hc + Vector2(ex + 1.0, -7), INK, 2.5)
	ci.draw_line(hc + Vector2(-16, 4), hc + Vector2(22, 3), INK, 3.0)
	if aux > 0.3:
		blob(ci, hc + Vector2(24, 4), 6.0, 3.0 + aux * 4.0, Color("8be05a"), 2.0)
	reset(ci)


## ----------------------------------------------------------------- 9. Bourreau sans tête
## aux : 0..1 tourbillon (la hache tourne)
static func bourreau(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 40.0 * s, 9.0 * s), Color(0, 0, 0, 0.28))
	var skin: Color = Color.WHITE if flash else Color("a8887a")
	var skin_d: Color = Color.WHITE if flash else Color("6a4a42")
	var cloth: Color = Color.WHITE if flash else Color("3a2438")
	var leather: Color = Color.WHITE if flash else Color("4a3224")
	var iron: Color = Color.WHITE if flash else Color("6a7080")
	var ph: float = t * 6.5
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 3.0) if walk else sin(t * 2.0) * 1.8
	var raise: float = clampf((-0.25 - ang) / 1.95, 0.0, 1.0)
	var strike: float = clampf((ang + 0.25) / 1.45, 0.0, 1.0)
	var spin: float = aux * t * 22.0
	var lean: float = 0.1 + (0.05 if walk else 0.0) + clampf(ang * 0.09, -0.25, 0.22)
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -30.0 - bobv)) * Transform2D(0.0, Vector2(0, 30.0))
	_legs(ci, base, bobv, ph, walk, 12.0, 30.0, 15.0, 15.0, 17.0, cloth, leather, 28.0, 0.45, strike)
	ci.draw_set_transform_matrix(Mt)
	# bras arrière : porte sa propre tête comme une lanterne (humour macabre)
	var sh_f := Vector2(26, -80)
	var sh_b := Vector2(-26, -80)
	var bh := Vector2(-32, -48 + sin(t * 2.0) * 2.0)
	var el_b: Vector2 = _elbow(sh_b, bh, 24.0, 24.0)
	_limb(ci, sh_b, el_b, 16.0, skin)
	_limb(ci, el_b, bh, 15.0, skin)
	var hp0: Vector2 = bh + Vector2(-3, 18)
	ci.draw_line(bh, hp0 + Vector2(0, -12), INK, 3.0)
	blob(ci, hp0, 14, 15, skin, 4.0)
	ci.draw_arc(hp0 + Vector2(0, -6), 14.0, PI * 1.05, PI * 1.95, 10, Color("1a1420") if not flash else Color.WHITE, 8.0)
	for ex in [-5.0, 5.0]:
		ci.draw_circle(hp0 + Vector2(ex, -2), 4.0, Color.WHITE)
		ci.draw_circle(hp0 + Vector2(ex, -1.4 + sin(t * 1.5) * 0.8), 1.8, INK)
	ci.draw_line(hp0 + Vector2(-9, -9), hp0 + Vector2(-1, -5), INK, 2.6)
	ci.draw_line(hp0 + Vector2(9, -9), hp0 + Vector2(1, -5), INK, 2.6)
	ci.draw_line(hp0 + Vector2(-6, 8), hp0 + Vector2(6, 7), INK, 2.5)
	blob(ci, bh, 9, 9, skin_d, 3.0)
	# torse : tablier ensanglanté, harnais de chaînes
	var chest := PackedVector2Array([Vector2(-26, -84), Vector2(26, -84), Vector2(30, -56), Vector2(22, -40), Vector2(-22, -40), Vector2(-30, -56)])
	shape(ci, chest, skin, 4.5)
	rect(ci, Rect2(-18, -78, 36, 44), 6.0, leather, 4.0)
	for q in range(4):
		var bx: float = -10.0 + float(q) * 7.0
		ci.draw_circle(Vector2(bx, -52 + (q % 2) * 6), 3.5, Color("b8102a") if not flash else Color.WHITE)
	ci.draw_line(Vector2(-22, -84), Vector2(18, -42), INK, 9.0)
	for q in range(6):
		var u: float = float(q) / 5.0
		blob(ci, Vector2(-22, -84).lerp(Vector2(18, -42), u), 3.5, 3.5, iron, 1.8)
	rect(ci, Rect2(-24, -46, 48, 9), 3.0, iron, 4.0)
	# moignon du cou (rouge, fumant)
	rect(ci, Rect2(-10, -92, 22, 12), 5.0, skin_d, 3.5)
	blob(ci, Vector2(1, -93), 10, 4.5, Color("c01830") if not flash else Color.WHITE, 3.0)
	for q in range(3):
		var u2: float = fposmod(t * 0.9 + float(q) * 0.33, 1.0)
		ci.draw_circle(Vector2(0.0 + sin(u2 * 8.0 + q) * 4.0, -97.0 - u2 * 22.0), 3.0 + u2 * 3.0, Color(0.9, 0.2, 0.25, 0.4 * (1.0 - u2)))
	blob(ci, Vector2(-26, -82), 13, 10, leather, 3.5)
	blob(ci, Vector2(26, -82), 13, 10, leather, 3.5)
	# grande hache
	var rest_h := Vector2(34, -50)
	var hand: Vector2 = rest_h + (Vector2(6, -108) - rest_h) * raise + (Vector2(52, -48) - rest_h) * strike
	ci.draw_set_transform_matrix(Mt * Transform2D(ang + spin, hand))
	rect(ci, Rect2(-4.5, -76, 9, 96), 4.0, Color("6a4428") if not flash else Color.WHITE, 4.0)
	var blade := PackedVector2Array([Vector2(4, -74), Vector2(30, -92), Vector2(38, -70), Vector2(30, -48), Vector2(4, -58)])
	shape(ci, blade, Color("aab2c0") if not flash else Color.WHITE, 4.5)
	ci.draw_line(Vector2(10, -66), Vector2(30, -80), Color(1, 1, 1, 0.5), 3.0)
	ci.draw_line(Vector2(14, -62), Vector2(34, -64), Color("7a3a2a", 0.6), 3.0)
	if aux > 0.2:
		ci.draw_arc(Vector2(0, -50), 70.0, 0.0, TAU, 20, Color(1, 1, 1, 0.35 * aux), 5.0)
	ci.draw_set_transform_matrix(Mt)
	var el_f: Vector2 = _elbow(sh_f, hand, 24.0, 24.0)
	_limb(ci, sh_f, el_f, 16.0, skin)
	_limb(ci, el_f, hand, 15.0, skin)
	blob(ci, hand, 10, 10, skin_d, 3.5)
	reset(ci)


## ----------------------------------------------------------------- 10. Harpie des ruines
## aux : altitude (0..1) ; ang : > 0 plongeon (serres en avant)
static func harpie(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	var alt: float = aux * 120.0
	ci.draw_colored_polygon(ellipse_pts(pos, (30.0 - alt * 0.08) * s, 6.0 * s), Color(0, 0, 0, 0.22 * (1.0 - aux * 0.4)))
	var skin: Color = Color.WHITE if flash else Color("d8b8a0")
	var plume: Color = Color.WHITE if flash else Color("8a6a52")
	var plume2: Color = Color.WHITE if flash else Color("c8a878")
	var talon: Color = Color.WHITE if flash else Color("e8b84a")
	var dive: float = clampf((ang + 0.25) / 1.3, 0.0, 1.0)
	var flap: float = sin(t * (14.0 if aux > 0.1 or dive > 0.1 else 6.0))
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos + Vector2(0, -alt * s))
	var tilt: float = 0.15 + dive * 0.7 - flap * 0.04
	var Mt: Transform2D = base * Transform2D(tilt, Vector2(0, -46)) * Transform2D(0.0, Vector2(0, 46))
	ci.draw_set_transform_matrix(Mt)
	# ailes immenses : os apparents, plumes déchiquetées
	for layer in [0, 1]:
		var wa: float = flap * 0.55 + (0.5 if layer == 1 else 0.0) - dive * 0.9
		var root := Vector2(-4, -58)
		var pts := PackedVector2Array()
		var wing := PackedVector2Array([Vector2(0, 0), Vector2(-20, -26), Vector2(-50, -40), Vector2(-62, -22), Vector2(-52, -26), Vector2(-56, -8), Vector2(-42, -14), Vector2(-42, 4), Vector2(-26, 0), Vector2(-14, 10)])
		for p in wing:
			pts.append(root + p.rotated(wa * (1.0 if layer == 0 else 0.7)))
		shape(ci, pts, plume if layer == 0 else plume2, 3.5)
		var bone_end: Vector2 = root + Vector2(-50, -38).rotated(wa * (1.0 if layer == 0 else 0.7))
		ci.draw_line(root, bone_end, INK, 4.5)
		ci.draw_line(root, bone_end, Color("efe6c8") if not flash else Color.WHITE, 2.0)
	# jambes à serres
	var legx: float = 4.0
	for sd in [-1.0, 1.0]:
		var top := Vector2(sd * 6.0, -30)
		var knee := Vector2(sd * 6.0 + 2.0 + dive * 10.0, -18 - flap * 2.0 * (1.0 if aux > 0.1 else 0.0))
		var foot := Vector2(sd * 6.0 + 8.0 + dive * 16.0, -6 + dive * 4.0 + (sin(t * 6.0) * 2.0 if aux > 0.1 else 0.0))
		_limb(ci, top, knee, 6.0, plume2)
		_limb(ci, knee, foot, 5.0, talon)
		for q in range(3):
			ci.draw_colored_polygon(PackedVector2Array([foot + Vector2(0, -2 + q * 2), foot + Vector2(10 + dive * 4.0, 1 + q * 3), foot + Vector2(0, 2 + q * 2)]), Color("f0e8c0") if not flash else Color.WHITE)
	# corps : plumage en haillons, buste de femme
	var body := PackedVector2Array([Vector2(-12, -62), Vector2(12, -62), Vector2(14, -44), Vector2(8, -28), Vector2(-8, -28), Vector2(-14, -44)])
	shape(ci, body, plume2, 4.0)
	var fl := PackedVector2Array([Vector2(-14, -48), Vector2(14, -48), Vector2(12, -28), Vector2(8, -34), Vector2(4, -24), Vector2(0, -33), Vector2(-5, -22), Vector2(-8, -33), Vector2(-13, -26)])
	shape(ci, fl, plume, 3.0)
	for q in range(3):
		ci.draw_line(Vector2(-8.0 + q * 8.0, -46), Vector2(-8.0 + q * 8.0, -32), plume.darkened(0.3), 1.8)
	ci.draw_colored_polygon(ellipse_pts(Vector2(0, -56), 8.0, 6.0, 8), skin)
	# bras-ailes courts
	_limb(ci, Vector2(10, -56), Vector2(22, -44 + flap * 4.0), 6.0, skin)
	blob(ci, Vector2(24, -43 + flap * 4.0), 5, 5, skin, 2.0)
	# tête : cheveux en bataille, bec, yeux fous
	var hc := Vector2(2, -72)
	ci.draw_set_transform_matrix(Mt * Transform2D(0.1 + dive * 0.2, Vector2(0, -62)) * Transform2D(0.0, Vector2(0, 62)))
	for q in range(7):
		var ha: float = PI + 0.2 + float(q) * 0.42
		var wv: float = sin(t * 7.0 + float(q)) * 3.0
		var tipp := hc + Vector2(cos(ha) * 30.0 + wv, sin(ha) * 26.0)
		ci.draw_colored_polygon(PackedVector2Array([hc + Vector2(cos(ha - 0.2) * 12.0, sin(ha - 0.2) * 12.0), tipp, hc + Vector2(cos(ha + 0.2) * 12.0, sin(ha + 0.2) * 12.0)]), Color("5a3a52") if not flash else Color.WHITE)
	blob(ci, hc, 14, 14, skin, 3.5)
	var beak := PackedVector2Array([Vector2(8, -76), Vector2(28, -66), Vector2(10, -64)])
	shape(ci, beak, talon, 3.0)
	ci.draw_line(Vector2(10, -69), Vector2(24, -67), INK, 1.8)
	for ex in [3.0, 11.0]:
		ci.draw_circle(Vector2(ex, -74), 4.6, Color.WHITE)
		ci.draw_circle(Vector2(ex + 0.8 + sin(t * 5.0) * 0.8, -74), 2.0, INK)
	ci.draw_line(Vector2(-1, -81), Vector2(8, -78), INK, 2.5)
	ci.draw_line(Vector2(9, -79), Vector2(16, -82), INK, 2.5)
	reset(ci)


## ----------------------------------------------------------------- 11. Golem des anciens
## ang : poing ; aux : 0..1 onde de choc (les deux poings frappent le sol)
static func golem(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 50.0 * s, 11.0 * s), Color(0, 0, 0, 0.3))
	var rock: Color = Color.WHITE if flash else Color("8a8f9c")
	var rock_d: Color = Color.WHITE if flash else Color("5a5f6c")
	var rock_l: Color = Color.WHITE if flash else Color("aab0bc")
	var moss: Color = Color.WHITE if flash else Color("5aa84a")
	var rune: Color = Color("5ad0ff")
	var ph: float = t * 4.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 3.0) if walk else sin(t * 1.4) * 1.5
	var raise: float = clampf((-0.25 - ang) / 1.95, 0.0, 1.0) + aux * 0.8
	var strike: float = clampf((ang + 0.25) / 1.45, 0.0, 1.0)
	var lean: float = 0.04 + clampf(ang * 0.06, -0.15, 0.15) - aux * 0.1
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -34.0 - bobv)) * Transform2D(0.0, Vector2(0, 34.0))
	_legs(ci, base, bobv, ph, walk, 15.0, 34.0, 17.0, 17.0, 24.0, rock_d, rock, 32.0, 0.3, strike)
	ci.draw_set_transform_matrix(Mt)
	# bras massifs (blocs)
	var sh_f := Vector2(34, -86)
	var sh_b := Vector2(-34, -86)
	var rest_h := Vector2(44, -42)
	var hand: Vector2 = rest_h + (Vector2(24, -128) - rest_h) * raise + (Vector2(64, -46) - rest_h) * strike
	var bh: Vector2 = Vector2(-44, -42) + (Vector2(-24, -128) - Vector2(-44, -42)) * aux + Vector2(sin(ph) * 3.0 * (1.0 if walk else 0.0), 0.0)
	var el_b: Vector2 = _elbow(sh_b, bh, 30.0, 30.0)
	_limb(ci, sh_b, el_b, 24.0, rock_d)
	_limb(ci, el_b, bh, 22.0, rock_d)
	for hnd in [bh]:
		shape(ci, PackedVector2Array([hnd + Vector2(-15, -14), hnd + Vector2(15, -14), hnd + Vector2(17, 14), hnd + Vector2(-17, 14)]), rock, 4.5)
	# torse : empilement de pierres, runes lumineuses
	var chest := PackedVector2Array([Vector2(-36, -100), Vector2(36, -100), Vector2(40, -66), Vector2(30, -40), Vector2(-30, -40), Vector2(-40, -66)])
	shape(ci, chest, rock, 5.0)
	for ln in [[Vector2(-38, -76), Vector2(38, -76)], [Vector2(-34, -58), Vector2(34, -58)], [Vector2(-8, -100), Vector2(-8, -76)], [Vector2(14, -76), Vector2(14, -58)], [Vector2(-18, -58), Vector2(-18, -42)]]:
		ci.draw_line(ln[0], ln[1], INK, 3.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(14, -98), Vector2(36, -98), Vector2(38, -66), Vector2(14, -66)]), Color(0, 0, 0, 0.14))
	glass(ci, ellipse_pts(Vector2(-22, -90), 11.0, 4.5, 10), 0.25)
	var glow: float = 0.7 + 0.3 * sin(t * 3.0) + aux * 0.5
	ci.draw_circle(Vector2(0, -68), 18.0 * glow, Color(rune, 0.25))
	ci.draw_arc(Vector2(0, -68), 11.0, 0.0, TAU, 14, rune, 3.0)
	ci.draw_line(Vector2(-6, -68), Vector2(6, -68), rune, 3.0)
	ci.draw_line(Vector2(0, -75), Vector2(0, -61), rune, 3.0)
	for rp in [Vector2(-26, -86), Vector2(24, -50), Vector2(-24, -48)]:
		ci.draw_line(rp, rp + Vector2(8, 0), rune, 2.5)
		ci.draw_line(rp + Vector2(4, -4), rp + Vector2(4, 4), rune, 2.5)
	# mousse, plantes et un oiseau qui a fait son nid (humour)
	shape(ci, PackedVector2Array([Vector2(-34, -100), Vector2(-12, -106), Vector2(-4, -100), Vector2(-20, -94)]), moss, 3.0)
	shape(ci, PackedVector2Array([Vector2(8, -100), Vector2(30, -104), Vector2(24, -96)]), moss, 3.0)
	blob(ci, Vector2(-40, -92), 16, 12, rock_l, 4.5)
	blob(ci, Vector2(40, -92), 16, 12, rock_l, 4.5)
	shape(ci, PackedVector2Array([Vector2(-48, -100), Vector2(-34, -104), Vector2(-30, -96)]), moss, 3.0)
	# poing avant
	var el_f: Vector2 = _elbow(sh_f, hand, 30.0, 30.0)
	_limb(ci, sh_f, el_f, 24.0, rock)
	_limb(ci, el_f, hand, 22.0, rock)
	shape(ci, PackedVector2Array([hand + Vector2(-16, -15), hand + Vector2(16, -15), hand + Vector2(18, 15), hand + Vector2(-18, 15)]), rock_l, 4.5)
	ci.draw_line(hand + Vector2(-6, -12), hand + Vector2(-6, 12), INK, 2.0)
	ci.draw_line(hand + Vector2(6, -12), hand + Vector2(6, 12), INK, 2.0)
	# tête : un bloc, deux yeux bleus, sourcils de pierre
	var hc := Vector2(6, -118)
	var Mh: Transform2D = Mt * Transform2D(-lean * 0.5 + strike * 0.1 - raise * 0.08, Vector2(0, -102)) * Transform2D(0.0, Vector2(0, 102))
	ci.draw_set_transform_matrix(Mh)
	shape(ci, PackedVector2Array([hc + Vector2(-18, -16), hc + Vector2(18, -16), hc + Vector2(20, 14), hc + Vector2(-20, 14)]), rock_l, 4.5)
	ci.draw_line(hc + Vector2(-18, -16), hc + Vector2(20, 14), Color(0, 0, 0, 0.0), 1.0)
	for ex in [-9.0, 9.0]:
		ci.draw_rect(Rect2(hc + Vector2(ex - 5, -6), Vector2(10, 7)), Color("0c1830") if not flash else Color.WHITE)
		ci.draw_circle(hc + Vector2(ex, -2.5), 3.5, rune)
		ci.draw_circle(hc + Vector2(ex, -2.5), 7.0 * glow, Color(rune, 0.3))
	ci.draw_line(hc + Vector2(-16, -9), hc + Vector2(-2, -4), INK, 4.0)
	ci.draw_line(hc + Vector2(16, -9), hc + Vector2(2, -4), INK, 4.0)
	ci.draw_line(hc + Vector2(-8, 8), hc + Vector2(8, 8), INK, 3.0)
	shape(ci, PackedVector2Array([hc + Vector2(-18, -16), hc + Vector2(-6, -22), hc + Vector2(6, -16)]), moss, 3.0)
	reset(ci)


## ----------------------------------------------------------------- 12. Noble sanguinaire
## aux : 0..1 téléportation (devient brumeux) ; ang : rapière
static func noble(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	var fade: float = 1.0 - aux * 0.75
	ci.draw_colored_polygon(ellipse_pts(pos, 28.0 * s, 6.0 * s), Color(0, 0, 0, 0.24 * fade))
	var skin: Color = Color.WHITE if flash else Color("e8dcdc")
	var coat: Color = (Color.WHITE if flash else Color("2a1626")).lerp(Color(0.1, 0.0, 0.1), aux * 0.3)
	var lining: Color = Color.WHITE if flash else Color("b8102a")
	var gold: Color = Color.WHITE if flash else Color("d9b34a")
	var ph: float = t * 9.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 2.0) if walk else sin(t * 2.2) * 1.4
	var raise: float = clampf((-0.25 - ang) / 1.5, 0.0, 1.0)
	var strike: float = clampf((ang + 0.25) / 1.3, 0.0, 1.0)
	var lean: float = 0.03 + (0.05 if walk else 0.0) + strike * 0.2 - raise * 0.08
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -28.0 - bobv)) * Transform2D(0.0, Vector2(0, 28.0))
	var neck := Vector2(0, -74)
	var Mh: Transform2D = Mt * Transform2D(-lean * 0.4 + sin(t * 2.4) * 0.03 + 0.05, neck) * Transform2D(0.0, -neck)
	ci.draw_set_transform_matrix(base)
	# chauves-souris qui s'échappent à la téléportation
	if aux > 0.05:
		for q in range(6):
			var u: float = fposmod(t * 1.6 + float(q) * 0.17, 1.0)
			var bp := Vector2(sin(float(q) * 2.0) * 34.0 * u, -40.0 - u * 50.0 - float(q) * 3.0)
			var fw: float = sin(t * 22.0 + float(q)) * 5.0
			ci.draw_colored_polygon(PackedVector2Array([bp, bp + Vector2(-9, -4 + fw), bp + Vector2(-4, 2), bp + Vector2(0, 5), bp + Vector2(4, 2), bp + Vector2(9, -4 + fw)]), Color(0.12, 0.0, 0.1, aux))
	_legs(ci, base, bobv, ph, walk, 6.0, 28.0, 14.0, 14.0, 9.0, Color("1c1220") if not flash else Color.WHITE, Color("0e080f") if not flash else Color.WHITE, 17.0, 0.5, strike)
	ci.draw_set_transform_matrix(Mt)
	# grande cape à haut col, doublure rouge
	var sway: float = sin(t * 3.0) * 3.0 + (5.0 if walk else 0.0) + strike * 10.0
	var cape := PackedVector2Array([Vector2(-12, -70), Vector2(12, -70), Vector2(6, -34), Vector2(-4, -10), Vector2(-14, -2), Vector2(-20, -10), Vector2(-30 - sway, -6), Vector2(-22 - sway, -30)])
	shape(ci, cape, lining, 4.0)
	shape(ci, PackedVector2Array([Vector2(-14, -66), Vector2(-4, -66), Vector2(-8, -36), Vector2(-14, -22), Vector2(-26 - sway, -12), Vector2(-22 - sway * 0.8, -30)]), coat, 3.0)
	# veste : plastron blanc, boutons dorés
	var chest := PackedVector2Array([Vector2(-13, -72), Vector2(13, -72), Vector2(15, -46), Vector2(10, -28), Vector2(-10, -28), Vector2(-15, -46)])
	shape(ci, chest, coat, 4.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-5, -70), Vector2(5, -70), Vector2(7, -34), Vector2(-7, -34)]), Color("f4efef") if not flash else Color.WHITE)
	for q in range(4):
		ci.draw_circle(Vector2(0, -64 + q * 9), 1.8, gold)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-5, -70), Vector2(5, -70), Vector2(0, -60)]), lining)
	rect(ci, Rect2(-13, -38, 26, 5), 2.0, gold, 3.0)
	# bras : rapière
	var sh_f := Vector2(12, -68)
	var sh_b := Vector2(-10, -68)
	var rest_h := Vector2(22, -44)
	var hand: Vector2 = rest_h + (Vector2(10, -78) - rest_h) * raise + (Vector2(40, -46) - rest_h) * strike
	var bh: Vector2 = Vector2(-14, -40) + Vector2(sin(ph) * 3.0 * (1.0 if walk else 0.0), 0.0) + Vector2(14.0, -26.0) * aux
	var el_b: Vector2 = _elbow(sh_b, bh, 15.0, 15.0)
	_limb(ci, sh_b, el_b, 7.0, coat)
	_limb(ci, el_b, bh, 6.0, coat)
	blob(ci, bh, 5, 5, skin, 2.0)
	ci.draw_set_transform_matrix(Mt * Transform2D(ang * 0.6 + 1.2, hand))
	ci.draw_line(Vector2(0, -6), Vector2(0, -58), INK, 5.5)
	ci.draw_line(Vector2(0, -6), Vector2(0, -58), Color("d8dde8") if not flash else Color.WHITE, 2.6)
	blob(ci, Vector2(0, -3), 8, 4, gold, 2.5)
	ci.draw_arc(Vector2(0, -6), 9.0, PI * 0.1, PI * 0.9, 8, gold, 2.5)
	rect(ci, Rect2(-2, 0, 4, 10), 1.5, Color("4a2a2a"), 2.0)
	ci.draw_set_transform_matrix(Mt)
	var el_f: Vector2 = _elbow(sh_f, hand, 16.0, 16.0)
	_limb(ci, sh_f, el_f, 7.0, coat)
	_limb(ci, el_f, hand, 6.0, Color("f4efef") if not flash else Color.WHITE)
	blob(ci, hand, 5, 5, skin, 2.0)
	# tête : cheveux gominés, grand col, monocle, crocs, un verre de sang
	ci.draw_set_transform_matrix(Mh)
	var hc := Vector2(2, -88)
	shape(ci, PackedVector2Array([Vector2(-14, -70), Vector2(-24, -98), Vector2(-8, -86), Vector2(-6, -72)]), coat, 3.0)
	shape(ci, PackedVector2Array([Vector2(14, -70), Vector2(24, -98), Vector2(8, -86), Vector2(6, -72)]), lining, 3.0)
	blob(ci, hc, 14, 16, skin, 3.5)
	var hair := arc_pts(hc + Vector2(0, 2), 16.0, PI * 0.95, PI * 2.05, 12)
	hair.append(hc + Vector2(14, -4))
	hair.append(hc + Vector2(-2, -12))
	shape(ci, hair, Color("1a1420") if not flash else Color.WHITE, 3.5)
	for ex in [6.0, 14.0]:
		ci.draw_circle(hc + Vector2(ex - 4.0, -2), 3.4, Color.WHITE)
		ci.draw_circle(hc + Vector2(ex - 3.4, -2), 2.0, Color("ff2a3a"))
	ci.draw_line(hc + Vector2(0, -8), hc + Vector2(8, -5), INK, 2.5)
	ci.draw_line(hc + Vector2(9, -6), hc + Vector2(16, -8), INK, 2.5)
	ci.draw_arc(hc + Vector2(10, -2), 6.5, 0.0, TAU, 10, gold, 2.0)
	ci.draw_line(hc + Vector2(14, 3), hc + Vector2(18, 13), gold, 1.6)
	ci.draw_line(hc + Vector2(2, 8), hc + Vector2(12, 8), INK, 2.2)
	for fx in [4.0, 10.0]:
		ci.draw_colored_polygon(PackedVector2Array([hc + Vector2(fx - 1.6, 8), hc + Vector2(fx, 13), hc + Vector2(fx + 1.6, 8)]), Color.WHITE)
	reset(ci)


## ----------------------------------------------------------------- 13. Abomination cousue
## aux : régénération (lueur verte) ; ang : bras écrasant
static func abomination(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float, walk: bool, ang: float, flash: bool, aux: float = 0.0) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos, 46.0 * s, 10.0 * s), Color(0, 0, 0, 0.28))
	var flesh: Color = Color.WHITE if flash else Color("b8a890")
	var flesh2: Color = Color.WHITE if flash else Color("8aa070")
	var flesh3: Color = Color.WHITE if flash else Color("a0788a")
	var stitch: Color = Color("2a1a1a")
	var ph: float = t * 7.0
	var wk: float = sin(ph) if walk else 0.0
	var bobv: float = (absf(wk) * 3.5) if walk else sin(t * 2.0) * 2.0
	var raise: float = clampf((-0.25 - ang) / 1.95, 0.0, 1.0)
	var strike: float = clampf((ang + 0.25) / 1.45, 0.0, 1.0)
	var lean: float = 0.14 + (0.08 if walk else 0.0) + strike * 0.12
	var base := Transform2D(0.0, Vector2(s * face, s), 0.0, pos)
	var Mt: Transform2D = base * Transform2D(lean, Vector2(0, -32.0 - bobv)) * Transform2D(0.0, Vector2(0, 32.0))
	# jambes dépareillées
	for sd in [-1.0, 1.0]:
		var lph: float = ph + (0.0 if sd > 0.0 else PI)
		var th: float = sin(lph) * 0.5 if walk else sd * 0.08
		var fx: float = max(0.0, sin(lph + 1.3)) * 0.7 if walk else 0.0
		var Tl: Transform2D = base * Transform2D(th, Vector2(sd * 13.0, -32.0 - bobv))
		ci.draw_set_transform_matrix(Tl)
		var c1: Color = flesh2 if sd > 0.0 else flesh3
		rect(ci, Rect2(-10, -2, 20 if sd > 0.0 else 16, 18), 6.0, c1, 4.0)
		ci.draw_line(Vector2(-10, 8), Vector2(10, 8), stitch, 2.2)
		var Tk: Transform2D = Tl * Transform2D(fx, Vector2(0, 16))
		ci.draw_set_transform_matrix(Tk)
		rect(ci, Rect2(-9, -1, 18, 17), 6.0, flesh if sd > 0.0 else flesh2, 4.0)
		var Tf: Transform2D = Tk * Transform2D(-(th + fx) * 0.8, Vector2(0, 15))
		ci.draw_set_transform_matrix(Tf)
		rect(ci, Rect2(-10, -2, 26, 11), 4.0, Color("4a3a3a"), 3.5)
	ci.draw_set_transform_matrix(Mt)
	# bras supplémentaires (4 au total) : un fin, un énorme
	var sh_f := Vector2(28, -84)
	var sh_b := Vector2(-28, -84)
	var rest_h := Vector2(40, -44)
	var hand: Vector2 = rest_h + (Vector2(16, -118) - rest_h) * raise + (Vector2(58, -44) - rest_h) * strike
	var hand2: Vector2 = Vector2(30, -64) + Vector2(sin(t * 3.0) * 4.0, cos(t * 2.4) * 3.0) + Vector2(14.0, 6.0) * strike
	var bh := Vector2(-40, -40 + sin(t * 2.0) * 2.0)
	var el_b: Vector2 = _elbow(sh_b, bh, 26.0, 26.0)
	_limb(ci, sh_b, el_b, 15.0, flesh3)
	_limb(ci, el_b, bh, 14.0, flesh3)
	for q in range(3):
		ci.draw_line(Vector2(-33, -62 + q * 8), Vector2(-27, -62 + q * 8), stitch, 2.0)
	blob(ci, bh, 9, 9, flesh2, 3.0)
	# torse : patchwork
	var chest := PackedVector2Array([Vector2(-30, -92), Vector2(30, -92), Vector2(36, -62), Vector2(26, -36), Vector2(-26, -36), Vector2(-36, -62)])
	shape(ci, chest, flesh, 5.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-34, -78), Vector2(-4, -92), Vector2(-4, -50), Vector2(-30, -46)]), Color(flesh2, 0.9))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(10, -64), Vector2(34, -66), Vector2(26, -38), Vector2(10, -38)]), Color(flesh3, 0.9))
	for ln in [[Vector2(-4, -92), Vector2(-4, -50)], [Vector2(10, -64), Vector2(10, -38)], [Vector2(-34, -78), Vector2(-30, -46)], [Vector2(10, -64), Vector2(34, -66)]]:
		ci.draw_line(ln[0], ln[1], INK, 3.0)
		var n := 5
		for q in range(n):
			var u: float = (float(q) + 0.5) / float(n)
			var p: Vector2 = (ln[0] as Vector2).lerp(ln[1], u)
			var nrm: Vector2 = ((ln[1] as Vector2) - (ln[0] as Vector2)).orthogonal().normalized() * 4.0
			ci.draw_line(p - nrm, p + nrm, stitch, 2.0)
	blob(ci, Vector2(-14, -48), 5, 5, Color("c8c8d0"), 2.5)
	ci.draw_line(Vector2(-14, -53), Vector2(-14, -64), INK, 4.0)
	ci.draw_line(Vector2(-20, -62), Vector2(-8, -62), Color("8a92a0"), 3.5)
	if aux > 0.05:
		ci.draw_circle(Vector2(0, -64), 46.0, Color(0.5, 1.0, 0.4, 0.16 * aux))
		for q in range(4):
			var u2: float = fposmod(t * 1.2 + float(q) * 0.25, 1.0)
			ci.draw_line(Vector2(-18.0 + q * 12.0, -40 - u2 * 40), Vector2(-18.0 + q * 12.0, -46 - u2 * 40), Color(0.6, 1.0, 0.5, aux * (1.0 - u2)), 3.0)
	blob(ci, Vector2(-34, -88), 14, 11, flesh3, 3.5)
	blob(ci, Vector2(34, -88), 14, 11, flesh2, 3.5)
	# petit bras collé sur le torse
	var el_c: Vector2 = _elbow(Vector2(24, -76), hand2, 11.0, 11.0)
	_limb(ci, Vector2(24, -76), el_c, 7.0, flesh2)
	_limb(ci, el_c, hand2, 6.0, flesh2)
	blob(ci, hand2, 5, 5, flesh3, 2.0)
	# énorme bras avant
	var el_f: Vector2 = _elbow(sh_f, hand, 28.0, 28.0)
	_limb(ci, sh_f, el_f, 20.0, flesh2)
	_limb(ci, el_f, hand, 18.0, flesh2)
	for q in range(3):
		ci.draw_line(el_f + Vector2(-8, -3 + q * 4), el_f + Vector2(8, -3 + q * 4), stitch, 2.0)
	shape(ci, PackedVector2Array([hand + Vector2(-13, -13), hand + Vector2(13, -13), hand + Vector2(15, 13), hand + Vector2(-15, 13)]), flesh3, 4.5)
	for q in range(3):
		ci.draw_line(hand + Vector2(-8 + q * 8, 13), hand + Vector2(-8 + q * 8, 20), INK, 3.0)
	# tête : deux yeux inégaux, sourire cousu, boulons
	var hc := Vector2(6, -110)
	var Mh: Transform2D = Mt * Transform2D(-lean * 0.5 + sin(t * 2.2) * 0.04 + strike * 0.1, Vector2(0, -94)) * Transform2D(0.0, Vector2(0, 94))
	ci.draw_set_transform_matrix(Mh)
	blob(ci, hc, 20, 18, flesh, 4.5)
	ci.draw_colored_polygon(PackedVector2Array([hc + Vector2(-20, -8), hc + Vector2(2, -18), hc + Vector2(2, 8), hc + Vector2(-18, 10)]), Color(flesh2, 0.9))
	ci.draw_line(hc + Vector2(2, -18), hc + Vector2(2, 8), stitch, 2.5)
	blob(ci, hc + Vector2(-8, -4), 8, 8, Color.WHITE, 3.0)
	ci.draw_circle(hc + Vector2(-6, -3), 3.0, INK)
	blob(ci, hc + Vector2(10, -2), 4.5, 4.5, Color("ffe066"), 2.5)
	ci.draw_circle(hc + Vector2(11, -2), 1.8, INK)
	ci.draw_line(hc + Vector2(-16, -14), hc + Vector2(-2, -10), INK, 3.0)
	ci.draw_line(hc + Vector2(4, -10), hc + Vector2(16, -8), INK, 3.0)
	ci.draw_polyline(PackedVector2Array([hc + Vector2(-12, 9), hc + Vector2(-2, 12), hc + Vector2(10, 10), hc + Vector2(16, 6)]), INK, 3.0, true)
	for q in range(5):
		var sx: float = -11.0 + float(q) * 6.5
		ci.draw_line(hc + Vector2(sx, 7.5 + (q % 2)), hc + Vector2(sx, 14.5), stitch, 2.0)
	for sd in [-1.0, 1.0]:
		ci.draw_line(hc + Vector2(sd * 20.0, 2), hc + Vector2(sd * 28.0, 2), Color("8a92a0"), 4.0)
		blob(ci, hc + Vector2(sd * 29.0, 2), 3.5, 3.5, Color("c8c8d0"), 2.0)
	reset(ci)


# ---------------------------------------------------------------- armes (icône isolée)
static func weapon_icon(ci: CanvasItem, pos: Vector2, s: float, id: String, t: float = 0.0, glow: bool = true) -> void:
	var w: Dictionary = Data.WEAPONS.get(id, {})
	if w.is_empty():
		return
	var col: Color = w["col"]
	var tier: int = int(w["tier"])
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s, s), 0.0, pos))
	if glow and tier >= 2:
		ci.draw_circle(Vector2.ZERO, 34.0 + sin(t * 4.0) * 3.0, Color(col, 0.22 if tier == 2 else 0.32))
	match str(w["cls"]):
		"guerrier":
			ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s, s), 0.0, pos) * Transform2D(0.6, Vector2(0, 26)))
			var bw: float = 3.0 if float(w["dmg"]) < 3.0 else 5.0
			shape(ci, PackedVector2Array([Vector2(-bw, -4), Vector2(-bw, -44), Vector2(0, -54), Vector2(bw, -44), Vector2(bw, -4)]), col, 3.0)
			rect(ci, Rect2(-12, -8, 24, 6), 3.0, Color("ffd23f"), 2.5)
			rect(ci, Rect2(-3, -3, 6, 14), 3.0, Color("7a4a1e"), 2.5)
		"paladin":
			ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s, s), 0.0, pos) * Transform2D(0.6, Vector2(0, 26)))
			rect(ci, Rect2(-3, -36, 6, 50), 3.0, Color("8a5a34"), 3.0)
			var hw: float = 12.0 if float(w["dmg"]) < 4.0 else 16.0
			rect(ci, Rect2(-hw, -56, hw * 2.0, 24), 5.0, col, 3.5)
			rect(ci, Rect2(-hw, -48, hw * 2.0, 6), 2.0, Color("ffd23f"), 2.5)
		"mage":
			ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s, s), 0.0, pos) * Transform2D(0.5, Vector2(0, 28)))
			rect(ci, Rect2(-3, -44, 6, 66), 3.0, Color("8a5a34"), 3.0)
			ci.draw_circle(Vector2(0, -52), 15.0, Color(col, 0.35))
			blob(ci, Vector2(0, -52), 9, 9, col, 3.0)
		_:
			ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s, s), 0.0, pos))
			var arc := arc_pts(Vector2(-18, 0), 34.0, -1.2, 1.2, 14)
			ci.draw_polyline(arc, INK, 11.0, true)
			ci.draw_polyline(arc, col, 5.0, true)
			var ex := -18.0 + 34.0 * cos(1.2)
			var ey := 34.0 * sin(1.2)
			ci.draw_polyline(PackedVector2Array([Vector2(ex, -ey), Vector2(ex, ey)]), INK, 2.5, true)
	reset(ci)


# ---------------------------------------------------------------- armurerie (carte)
static func armory(ci: CanvasItem, pos: Vector2, s: float, t: float, hover: bool) -> void:
	var k: float = s * (1.1 if hover else 1.0)
	ci.draw_colored_polygon(ellipse_pts(pos + Vector2(0, 4), 62.0 * k, 12.0 * k), Color(0, 0, 0, 0.25))
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(k, k), 0.0, pos))
	# cheminée + fumée
	rect(ci, Rect2(24, -92, 16, 40), 3.0, Color("8a8794"), 3.5)
	for i in range(3):
		var u: float = fposmod(t * 0.5 + float(i) * 0.33, 1.0)
		ci.draw_circle(Vector2(32 + sin(u * 6.0 + float(i)) * 6.0, -98 - u * 42.0), 6.0 + u * 8.0, Color(0.9, 0.9, 0.95, 0.55 * (1.0 - u)))
	# murs
	rect(ci, Rect2(-52, -58, 104, 58), 4.0, Color("b9b3c2"), 4.5)
	for r in range(3):
		for c in range(5):
			var off: float = 10.0 if r % 2 == 1 else 0.0
			ci.draw_rect(Rect2(-48 + c * 20 + off, -52 + r * 18, 16, 2), Color(0.3, 0.28, 0.36, 0.35))
	# toit
	var roof := PackedVector2Array([Vector2(-64, -56), Vector2(0, -102), Vector2(64, -56)])
	shape(ci, roof, Color("c1272d"), 4.5)
	glass(ci, PackedVector2Array([Vector2(-44, -62), Vector2(-4, -90), Vector2(-4, -80), Vector2(-40, -58)]), 0.25)
	# porte
	var door := rrect_pts(Rect2(-14, -36, 28, 36), 10.0)
	shape(ci, door, Color("7a4a1e"), 4.0)
	ci.draw_circle(Vector2(7, -16), 2.5, Color("ffd23f"))
	# enseigne : épées croisées
	rect(ci, Rect2(-40, -50, 20, 20), 4.0, Color("2b3a55"), 3.5)
	ci.draw_line(Vector2(-37, -33), Vector2(-23, -47), Color("e8eef5"), 3.0)
	ci.draw_line(Vector2(-37, -47), Vector2(-23, -33), Color("e8eef5"), 3.0)
	# enclume
	rect(ci, Rect2(30, -14, 26, 8), 2.0, Color("4a4858"), 3.0)
	rect(ci, Rect2(36, -6, 14, 8), 2.0, Color("4a4858"), 3.0)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	ctext(ci, "Armurerie", pos.x, pos.y + 22.0, 18)
	reset(ci)


# ---------------------------------------------------------------- accessoires de décor (triés avec les acteurs)
static func rock(ci: CanvasItem, pos: Vector2, s: float, col: Color = Color("a7a3b5")) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos + Vector2(0, 2) * s, 32.0 * s, 7.0 * s), Color(0, 0, 0, 0.22))
	var pts := PackedVector2Array([Vector2(-26, 0), Vector2(-30, -12), Vector2(-14, -28), Vector2(8, -30), Vector2(26, -16), Vector2(30, 0)])
	var moved := PackedVector2Array()
	for p in pts:
		moved.append(pos + p * s)
	shape(ci, moved, col, 3.5)
	glass(ci, PackedVector2Array([pos + Vector2(-16, -22) * s, pos + Vector2(2, -26) * s, pos + Vector2(-4, -18) * s, pos + Vector2(-18, -14) * s]), 0.3)


static func bush(ci: CanvasItem, pos: Vector2, s: float, col: Color = Color("4fb84a")) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos + Vector2(0, 2) * s, 44.0 * s, 8.0 * s), Color(0, 0, 0, 0.22))
	blob(ci, pos + Vector2(-22, -16) * s, 22.0 * s, 17.0 * s, col.darkened(0.12), 3.5)
	blob(ci, pos + Vector2(22, -16) * s, 22.0 * s, 17.0 * s, col.darkened(0.12), 3.5)
	blob(ci, pos + Vector2(0, -26) * s, 28.0 * s, 22.0 * s, col, 3.5)
	glass(ci, ellipse_pts(pos + Vector2(-10, -34) * s, 10.0 * s, 5.0 * s, 12), 0.3)


static func stump(ci: CanvasItem, pos: Vector2, s: float) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos + Vector2(0, 2) * s, 30.0 * s, 7.0 * s), Color(0, 0, 0, 0.22))
	rect(ci, Rect2(pos + Vector2(-16, -28) * s, Vector2(32, 28) * s), 4.0, Color("8a5a34"), 3.5)
	blob(ci, pos + Vector2(0, -28) * s, 18.0 * s, 7.0 * s, Color("d9a566"), 3.0)
	ci.draw_arc(pos + Vector2(0, -28) * s, 8.0 * s, 0.0, TAU, 14, Color("8a5a34"), 2.0)


## brins d'herbe sombres pour l'avant-plan (gros plan qui défile plus vite)
static func blades(ci: CanvasItem, x: float, y: float, s: float, col: Color, n: int = 6) -> void:
	for i in range(n):
		var bx: float = x + (float(i) - float(n) * 0.5) * 9.0 * s
		var h: float = (30.0 + float((i * 37) % 28)) * s
		var lean: float = (float((i * 53) % 21) - 10.0) * s
		var pts := PackedVector2Array([Vector2(bx - 7.0 * s, y), Vector2(bx + lean, y - h), Vector2(bx + 7.0 * s, y)])
		shape(ci, pts, col, 3.0)


# ---------------------------------------------------------------- paysage lointain
static func ridge(ci: CanvasItem, x0: float, x1: float, base_y: float, h: float, col: Color, seed: float = 0.0) -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var x := x0
	while x <= x1 + 1.0:
		var n: float = 0.5 + 0.5 * sin(x * 0.0071 + seed) * 0.6 + 0.4 * sin(x * 0.019 + seed * 2.0)
		n = clampf(0.25 + 0.75 * n, 0.15, 1.0)
		pts.append(Vector2(x, base_y - h * n))
		cols.append(col.lightened(0.22 * n))
		x += 36.0
	var last := pts.size()
	pts.append(Vector2(x1, base_y + 4.0))
	cols.append(col)
	pts.append(Vector2(x0, base_y + 4.0))
	cols.append(col)
	ci.draw_polygon(pts, cols)
	for i in range(last - 1):
		if pts[i].y < base_y - h * 0.82:
			ci.draw_line(pts[i], pts[i + 1], Color(1, 1, 1, 0.5), 3.0)


static func forest_row(ci: CanvasItem, x0: float, x1: float, base_y: float, h: float, col: Color, seed: int = 0) -> void:
	var x := x0
	var i := 0
	while x < x1:
		var hh: float = h * (0.6 + 0.8 * _hash(seed, i))
		var w: float = hh * 0.26
		var c: Color = col.lightened(0.05 * _hash(seed, i + 7))
		for k in range(3):
			var yy: float = base_y - float(k) * hh * 0.27
			var ww: float = w * (1.0 - float(k) * 0.25)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(x - ww, yy), Vector2(x, yy - hh * 0.5), Vector2(x + ww, yy)]), c)
		x += 18.0 + _hash(seed, i + 3) * 16.0
		i += 1
	ci.draw_rect(Rect2(x0, base_y - 2.0, x1 - x0, 14.0), col)


static func lake(ci: CanvasItem, x0: float, x1: float, y: float, h: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var n := 14
	for i in range(n + 1):
		var u: float = float(i) / float(n)
		pts.append(Vector2(lerpf(x0, x1, u), y - sin(u * PI) * 4.0 - (2.0 if i % 2 == 0 else 0.0)))
		cols.append(col.lightened(0.35))
	for i in range(n, -1, -1):
		var u2: float = float(i) / float(n)
		pts.append(Vector2(lerpf(x0, x1, u2), y + h + sin(u2 * PI) * 3.0))
		cols.append(col)
	ci.draw_polygon(pts, cols)
	ci.draw_polyline(PackedVector2Array([pts[0], pts[n]]), Color(0.17, 0.1, 0.08, 0.5), 3.0)
	for i in range(6):
		var lx: float = lerpf(x0 + 30.0, x1 - 60.0, float(i) / 5.0)
		var ly: float = y + 6.0 + float((i * 7) % 11) * h / 14.0
		ci.draw_line(Vector2(lx, ly), Vector2(lx + 26.0, ly), Color(1, 1, 1, 0.55), 2.5)


static func cabin(ci: CanvasItem, pos: Vector2, s: float) -> void:
	ci.draw_colored_polygon(ellipse_pts(pos + Vector2(0, 3) * s, 90.0 * s, 9.0 * s), Color(0, 0, 0, 0.2))
	rect(ci, Rect2(pos + Vector2(-70, -64) * s, Vector2(140, 64) * s), 3.0, Color("b89a72"), 4.0)
	for i in range(5):
		ci.draw_line(pos + Vector2(-68, -54 + i * 12) * s, pos + Vector2(68, -54 + i * 12) * s, Color(0.35, 0.22, 0.12, 0.6), 2.5 * s)
	var roof := PackedVector2Array([pos + Vector2(-84, -60) * s, pos + Vector2(-54, -100) * s, pos + Vector2(60, -100) * s, pos + Vector2(86, -60) * s])
	shape(ci, roof, Color("c9832a"), 4.0)
	for i in range(4):
		ci.draw_line(pos + Vector2(-70 + i * 4, -66 - i * 9) * s, pos + Vector2(72 - i * 4, -66 - i * 9) * s, Color(0.4, 0.2, 0.05, 0.5), 2.0 * s)
	rect(ci, Rect2(pos + Vector2(40, -128) * s, Vector2(18, 34) * s), 2.0, Color("9a8a8a"), 3.5)
	for i in range(3):
		ci.draw_circle(pos + Vector2(50 + float(i) * 8.0, -140 - float(i) * 20.0) * s, (8.0 + float(i) * 5.0) * s, Color(1, 1, 1, 0.5 - float(i) * 0.14))
	rect(ci, Rect2(pos + Vector2(-46, -48) * s, Vector2(30, 26) * s), 3.0, Color("7fc8ff"), 3.5)
	ci.draw_line(pos + Vector2(-31, -48) * s, pos + Vector2(-31, -22) * s, INK, 2.5 * s)
	rect(ci, Rect2(pos + Vector2(14, -46) * s, Vector2(26, 46) * s), 4.0, Color("7a4a1e"), 3.5)
	ci.draw_circle(pos + Vector2(34, -22) * s, 2.5 * s, Color("ffd23f"))


static func lava(ci: CanvasItem, x0: float, x1: float, y: float, h: float) -> void:
	var cols := PackedColorArray([Color("ffd23f"), Color("ffd23f"), Color("ff6a1a"), Color("ff6a1a")])
	ci.draw_polygon(PackedVector2Array([Vector2(x0, y), Vector2(x1, y), Vector2(x1, y + h), Vector2(x0, y + h)]), cols)
	for i in range(int((x1 - x0) / 140.0)):
		var lx: float = x0 + float(i) * 140.0 + _hash(i, 1) * 80.0
		ci.draw_line(Vector2(lx, y + 8.0 + _hash(i, 2) * h * 0.6), Vector2(lx + 50.0, y + 8.0 + _hash(i, 2) * h * 0.6), Color("fff2a8"), 3.0)


static func armor_icon(ci: CanvasItem, pos: Vector2, s: float, col: Color, t: float = 0.0) -> void:
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s, s), 0.0, pos))
	var body := PackedVector2Array([Vector2(-26, -22), Vector2(-12, -28), Vector2(-6, -22), Vector2(6, -22), Vector2(12, -28), Vector2(26, -22), Vector2(22, -4), Vector2(16, -2), Vector2(14, 22), Vector2(-14, 22), Vector2(-16, -2), Vector2(-22, -4)])
	shape(ci, body, col, 4.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(2, -20), Vector2(14, -20), Vector2(12, 20), Vector2(2, 20)]), Color(0, 0, 0, 0.12))
	ci.draw_line(Vector2(0, -20), Vector2(0, 18), col.darkened(0.3), 2.5)
	rect(ci, Rect2(-15, 6, 30, 6), 2.0, col.darkened(0.25), 2.5)
	for sd in [-1.0, 1.0]:
		blob(ci, Vector2(sd * 22.0, -22), 9, 7, col.lightened(0.1), 3.0)
	ci.draw_circle(Vector2(-9, -12), 2.5, Color(1, 1, 1, 0.55))
	var sp: float = 0.5 + 0.5 * sin(t * 4.0)
	ci.draw_line(Vector2(14, -16 - sp * 2.0), Vector2(14, -10 + sp * 2.0), Color(1, 1, 0.85, 0.8), 2.0)
	reset(ci)


# ---------------------------------------------------------------- la princesse Élodie
static func princess(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float = 1.0, walk: bool = false, arms: float = 0.0, scared: float = 0.0, lift: float = 0.0, joy: float = 0.0) -> void:
	var skin := Color("ffd9b3")
	var hair := Color("f2b84b")
	var hair_d := Color("c98a1e")
	var pink := Color("ff7eb6")
	var pink_l := Color("ffa6cf")
	var pink_d := Color("d94c8c")
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s * face, s), 0.0, pos))
	ci.draw_colored_polygon(ellipse_pts(Vector2.ZERO, 24.0, 6.0), Color(0, 0, 0, 0.25))
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s * face, s), 0.0, pos + Vector2(0, -lift)))
	var bob: float = (absf(sin(t * 12.0)) * 3.0) if walk else sin(t * 2.5) * 1.0
	bob += joy * absf(sin(t * 10.0)) * 6.0
	var sway: float = sin(t * 3.0 + 1.0) * 2.0 + (sin(t * 14.0) * 3.0 if walk else 0.0) + scared * sin(t * 30.0) * 1.5
	# cheveux (arrière)
	shape(ci, PackedVector2Array([Vector2(-15, -80 - bob), Vector2(15, -80 - bob), Vector2(19, -52), Vector2(15, -30 + sway), Vector2(-15, -30 - sway), Vector2(-19, -52)]), hair_d, 3.5)
	# robe
	var skirt := PackedVector2Array([Vector2(-8, -46 - bob), Vector2(8, -46 - bob), Vector2(18, -26), Vector2(27 + sway, -7), Vector2(20, -2), Vector2(10, -6), Vector2(0, -2), Vector2(-10, -6), Vector2(-20, -2), Vector2(-27 + sway, -7), Vector2(-18, -26)])
	shape(ci, skirt, pink, 4.0)
	ci.draw_line(Vector2(0, -44 - bob), Vector2(-9, -6), pink_d, 2.5)
	ci.draw_line(Vector2(0, -44 - bob), Vector2(9, -6), pink_d, 2.5)
	rect(ci, Rect2(-10, -52 - bob, 20, 8), 3.0, Color("ffd23f"), 3.0)
	shape(ci, PackedVector2Array([Vector2(-10, -66 - bob), Vector2(10, -66 - bob), Vector2(9, -50 - bob), Vector2(-9, -50 - bob)]), pink_l, 3.5)
	# bras
	var sh_f := Vector2(9, -62 - bob)
	var sh_b := Vector2(-9, -62 - bob)
	var hand_f := Vector2(15, -42).lerp(Vector2(22, -94 + sin(t * 9.0) * 7.0), arms).lerp(Vector2(10, -80), scared).lerp(Vector2(24, -96 + sin(t * 12.0) * 4.0), joy)
	var hand_b := Vector2(-15, -42).lerp(Vector2(-8, -80), scared).lerp(Vector2(-24, -96 + sin(t * 12.0 + 1.0) * 4.0), joy)
	for pair in [[sh_b, hand_b], [sh_f, hand_f]]:
		var el: Vector2 = _elbow(pair[0], pair[1], 12.0, 12.0)
		_limb(ci, pair[0], el, 7.0, pink)
		_limb(ci, el, pair[1], 6.0, skin)
		blob(ci, pair[1], 4.5, 4.5, skin, 2.5)
	# pieds
	var st: float = sin(t * 14.0) * 3.0 if walk else 0.0
	blob(ci, Vector2(-8, -1 - maxf(st, 0.0)), 6, 3, Color("8a4a2a"), 2.5)
	blob(ci, Vector2(8, -1 - maxf(-st, 0.0)), 6, 3, Color("8a4a2a"), 2.5)
	# tête
	blob(ci, Vector2(0, -74 - bob), 14, 14, skin, 4.0)
	var ey := -69.0 - bob
	if scared > 0.3 or joy > 0.3:
		if scared > 0.3:
			for ex in [4.0, 11.0]:
				ci.draw_circle(Vector2(ex, ey), 4.0, Color.WHITE)
				ci.draw_circle(Vector2(ex + 0.8, ey), 1.8, Color("2a1a14"))
			blob(ci, Vector2(8, -62 - bob), 3.0, 4.5, Color("5a1a2a"), 2.0)
		else:
			for ex in [4.0, 11.0]:
				ci.draw_arc(Vector2(ex, ey + 1.0), 3.0, PI * 1.1, PI * 1.9, 6, INK, 2.4)
			ci.draw_arc(Vector2(8, -64 - bob), 5.0, 0.1, PI - 0.1, 8, INK, 2.5)
	else:
		for ex in [4.0, 11.0]:
			blob(ci, Vector2(ex, ey), 1.8, 3.0, Color("2a1a14"), 0.0)
		ci.draw_arc(Vector2(8, -63 - bob), 3.5, 0.2, PI - 0.2, 8, INK, 2.0)
	ci.draw_circle(Vector2(12, -64 - bob), 2.6, Color(1.0, 0.5, 0.6, 0.45))
	# frange et couronne
	shape(ci, PackedVector2Array([Vector2(-14, -80 - bob), Vector2(14, -80 - bob), Vector2(15, -73 - bob), Vector2(9, -78 - bob), Vector2(1, -76 - bob), Vector2(-8, -79 - bob), Vector2(-15, -72 - bob)]), hair, 3.0)
	shape(ci, PackedVector2Array([Vector2(-9, -86 - bob), Vector2(-9, -95 - bob), Vector2(-4.5, -90 - bob), Vector2(0, -97 - bob), Vector2(4.5, -90 - bob), Vector2(9, -95 - bob), Vector2(9, -86 - bob)]), Color("ffd23f"), 2.5)
	reset(ci)


# ---------------------------------------------------------------- les méchants de l'enlèvement
static func villain(ci: CanvasItem, pos: Vector2, s: float, t: float, face: float = 1.0, kind: String = "roi", cast: float = 0.0, lift: float = 0.0) -> void:
	var robe := Color("2d1b45")
	var robe_d := Color("14091f")
	var trim := Color("b01e3c")
	var eye := Color("ff3b3b")
	match kind:
		"sorcier":
			robe = Color("6a3aa8")
			robe_d = Color("3a1a6a")
			trim = Color("c78bff")
			eye = Color("ffe14d")
		"chevalier":
			robe = Color("3b3b4f")
			robe_d = Color("1d1d2b")
			trim = Color("c0392b")
	var floating: bool = kind != "chevalier"
	var hover: float = (12.0 + sin(t * 2.6) * 4.0) if floating else 0.0
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s * face, s), 0.0, pos))
	ci.draw_colored_polygon(ellipse_pts(Vector2.ZERO, 34.0 - lift * 0.1, 8.0), Color(0, 0, 0, 0.28))
	ci.draw_set_transform_matrix(Transform2D(0.0, Vector2(s * face, s), 0.0, pos + Vector2(0, -hover - lift)))
	var w: float = sin(t * 4.0) * 3.0
	# cape / robe
	if kind == "chevalier":
		shape(ci, PackedVector2Array([Vector2(-14, -84), Vector2(-34 - w, -50), Vector2(-42 - w, -8), Vector2(-26, -14), Vector2(-14, -4), Vector2(-6, -40)]), trim, 4.0)
		shape(ci, PackedVector2Array([Vector2(-14, -44), Vector2(-14, 0), Vector2(-3, 0), Vector2(-3, -44)]), robe_d, 3.5)
		shape(ci, PackedVector2Array([Vector2(3, -44), Vector2(3, 0), Vector2(15, 0), Vector2(15, -44)]), robe_d, 3.5)
		rect(ci, Rect2(-17, 0 - 9, 15, 9), 3.0, Color("2a2a38"), 3.0)
		rect(ci, Rect2(2, -9, 17, 9), 3.0, Color("2a2a38"), 3.0)
		shape(ci, PackedVector2Array([Vector2(-20, -88), Vector2(20, -88), Vector2(18, -42), Vector2(-18, -42)]), robe, 4.5)
		ci.draw_line(Vector2(0, -88), Vector2(0, -44), robe_d, 3.0)
		rect(ci, Rect2(-19, -48, 38, 8), 3.0, trim, 3.0)
	else:
		var cloak := PackedVector2Array([Vector2(-22, -92), Vector2(22, -92), Vector2(30, -58), Vector2(38, -6 + w), Vector2(18, 4), Vector2(0, -8), Vector2(-18, 4), Vector2(-38, -6 - w), Vector2(-30, -58)])
		shape(ci, cloak, robe, 4.5)
		shape(ci, PackedVector2Array([Vector2(-9, -90), Vector2(9, -90), Vector2(4, -10), Vector2(-4, -10)]), robe_d, 3.0)
		ci.draw_line(Vector2(-22, -40), Vector2(-27, -6), robe_d, 3.0)
		ci.draw_line(Vector2(22, -40), Vector2(27, -6), robe_d, 3.0)
		if kind == "roi":
			for sd in [-1.0, 1.0]:
				shape(ci, PackedVector2Array([Vector2(sd * 12.0, -94), Vector2(sd * 30.0, -128), Vector2(sd * 38.0, -88), Vector2(sd * 26.0, -78)]), robe_d, 3.5)
				ci.draw_line(Vector2(sd * 15.0, -94), Vector2(sd * 30.0, -122), trim, 2.5)
	# bras
	var sh_f := Vector2(20, -86)
	var sh_b := Vector2(-20, -86)
	var hand_f := Vector2(28, -50).lerp(Vector2(46, -104 + sin(t * 12.0) * 3.0), cast)
	var hand_b := Vector2(-28, -54).lerp(Vector2(-40, -100), cast * 0.7)
	if kind == "sorcier":
		hand_b = Vector2(-30, -56)
		ci.draw_line(Vector2(-31, -8), Vector2(-31, -136), INK, 7.0)
		ci.draw_line(Vector2(-31, -8), Vector2(-31, -136), Color("8a5a2a"), 3.5)
		ci.draw_circle(Vector2(-31, -142), 11.0 + cast * 5.0, Color(trim, 0.35))
		blob(ci, Vector2(-31, -142), 8, 8, trim, 3.0)
	for pair in [[sh_b, hand_b], [sh_f, hand_f]]:
		var el: Vector2 = _elbow(pair[0], pair[1], 16.0, 16.0)
		_limb(ci, pair[0], el, 11.0, robe)
		_limb(ci, el, pair[1], 9.0, robe_d)
		blob(ci, pair[1], 6.5, 6.5, Color("cfc6e0") if kind != "chevalier" else Color("55556a"), 3.0)
		for q in range(3):
			ci.draw_line(pair[1] + Vector2(3.0, -3.0 + float(q) * 3.0), pair[1] + Vector2(10.0, -4.0 + float(q) * 4.0), INK, 2.0)
	if cast > 0.05:
		ci.draw_circle(hand_f, 12.0 + cast * 16.0, Color(trim, 0.3))
		ci.draw_circle(hand_f, 6.0 + cast * 8.0, Color(1, 1, 1, 0.35 * cast))
	# tête
	match kind:
		"sorcier":
			shape(ci, PackedVector2Array([Vector2(-18, -94), Vector2(-4, -130), Vector2(14, -122), Vector2(18, -94), Vector2(14, -84), Vector2(-14, -84)]), robe, 4.0)
			blob(ci, Vector2(4, -98), 11, 10, Color("0a0610"), 2.0)
			for ex in [0.0, 9.0]:
				ci.draw_circle(Vector2(ex + 2.0, -99), 5.0, Color(eye, 0.4))
				blob(ci, Vector2(ex + 2.0, -99), 2.2, 3.2, eye, 0.0)
		"chevalier":
			blob(ci, Vector2(0, -104), 15, 17, Color("55556a"), 4.0)
			rect(ci, Rect2(-3, -108, 20, 7), 3.0, Color("0a0610"), 2.0)
			ci.draw_circle(Vector2(10, -105), 6.0, Color(eye, 0.4))
			blob(ci, Vector2(10, -105), 5, 2, eye, 0.0)
			for sd in [-1.0, 1.0]:
				shape(ci, PackedVector2Array([Vector2(sd * 11.0, -112), Vector2(sd * 24.0, -124), Vector2(sd * 22.0, -144), Vector2(sd * 6.0, -120)]), Color("e9ddc0"), 3.5)
			shape(ci, PackedVector2Array([Vector2(-4, -120), Vector2(0, -132), Vector2(4, -120)]), trim, 2.5)
		_:
			blob(ci, Vector2(0, -104), 14, 16, Color("cfc6e0"), 4.0)
			for ex in [3.0, 11.0]:
				ci.draw_circle(Vector2(ex, -106), 5.0, Color(eye, 0.4))
				blob(ci, Vector2(ex, -106), 2.4, 3.2, eye, 0.0)
			ci.draw_line(Vector2(0, -113), Vector2(7, -109), INK, 2.5)
			ci.draw_line(Vector2(15, -113), Vector2(8, -109), INK, 2.5)
			ci.draw_line(Vector2(2, -96), Vector2(13, -96), INK, 2.5)
			for q in range(4):
				ci.draw_line(Vector2(4.0 + float(q) * 2.6, -97), Vector2(4.0 + float(q) * 2.6, -94), INK, 1.6)
			shape(ci, PackedVector2Array([Vector2(-14, -114), Vector2(-14, -130), Vector2(-7, -121), Vector2(0, -135), Vector2(7, -121), Vector2(14, -130), Vector2(14, -114)]), Color("ffd23f"), 3.0)
	reset(ci)
