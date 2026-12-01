class_name Modals
extends CanvasLayer
## Fenêtres superposées : paramètres, histoire, choix de classe.

var veil: ColorRect
var settings_p: Control
var story_p: Control
var class_p: Control

var _open_frame := -1
var _rebind := ""
var _rebind_frame := -1
var key_buttons := {}

var story_page := 0
var typed := 0.0
var story_label: Label
var story_page_label: Label
var story_next: Button
var story_art: Control
var story_done: Callable

var sel_class := "guerrier"
var class_start := true
var class_done: Callable
var cards := {}
var class_text: Label
var stat_view: Control
var class_cancel: Button
var mode := ""


func _ready() -> void:
	layer = 50
	veil = ColorRect.new()
	veil.color = Color(0.1, 0.05, 0.16, 0.62)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.visible = false
	add_child(veil)
	_build_settings()
	_build_story()
	_build_class()
	_hide_all()


func _hide_all() -> void:
	veil.visible = false
	settings_p.visible = false
	story_p.visible = false
	class_p.visible = false
	mode = ""
	Game.modal_open = false


func _show(which: String) -> void:
	_hide_all()
	mode = which
	veil.visible = true
	Game.modal_open = true
	_open_frame = Engine.get_process_frames()
	match which:
		"settings": settings_p.visible = true
		"story": story_p.visible = true
		"class": class_p.visible = true


func _center(content: Control) -> CenterContainer:
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cc)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Game.panel_style())
	cc.add_child(pc)
	pc.add_child(content)
	return cc


func _title(txt: String) -> Label:
	var l := Game.make_label(txt, 34, Color("ffcf40"), true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


# ================================================================ PARAMÈTRES
func _build_settings() -> void:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	vb.custom_minimum_size = Vector2(580, 0)
	vb.add_child(_title("PARAMÈTRES"))
	for spec in [["Volume général", "master"], ["Musique", "music"], ["Effets sonores", "sfx"]]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var lab := Game.make_label(spec[0], 20)
		lab.custom_minimum_size = Vector2(190, 0)
		row.add_child(lab)
		var sl := HSlider.new()
		sl.min_value = 0
		sl.max_value = 100
		sl.step = 1
		sl.value = Game.get_vol(spec[1]) * 100.0
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sl.custom_minimum_size = Vector2(240, 30)
		row.add_child(sl)
		var val := Game.make_label("%d%%" % int(sl.value), 18)
		val.custom_minimum_size = Vector2(54, 0)
		row.add_child(val)
		var which: String = spec[1]
		sl.value_changed.connect(func(v: float):
			Game.set_vol(which, v / 100.0)
			val.text = "%d%%" % int(v))
		sl.drag_ended.connect(func(_c: bool): Game.sfx("click"))
		vb.add_child(row)
	var sub := Game.make_label("Touches : clique, puis appuie sur la nouvelle touche", 17, Color("b3261e"))
	vb.add_child(sub)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 26)
	grid.add_theme_constant_override("v_separation", 8)
	for a in Data.ACTIONS:
		var id: String = a[0]
		var box := HBoxContainer.new()
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var l := Game.make_label(a[1], 18)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_child(l)
		var b := Game.make_button(Game.key_label(id), 15, Color("c9833a"))
		b.custom_minimum_size = Vector2(120, 0)
		b.pressed.connect(func():
			Game.sfx("click")
			_start_rebind(id))
		key_buttons[id] = b
		box.add_child(b)
		grid.add_child(box)
	vb.add_child(grid)
	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 16)
	var reset := Game.make_button("Touches par défaut", 16, Color("c9833a"))
	reset.pressed.connect(func():
		Game.sfx("click")
		Game.reset_keys()
		_refresh_keys())
	var close := Game.make_button("Fermer", 18, Color("3da83a"))
	close.pressed.connect(func():
		Game.sfx("click")
		_hide_all())
	row2.add_child(reset)
	row2.add_child(close)
	vb.add_child(row2)
	settings_p = _center(vb)


func _refresh_keys() -> void:
	for id in key_buttons:
		(key_buttons[id] as Button).text = "Appuie sur une touche…" if id == _rebind else Game.key_label(id)


func _start_rebind(id: String) -> void:
	_rebind = id
	_refresh_keys()


func open_settings() -> void:
	_rebind = ""
	_refresh_keys()
	_show("settings")


# ================================================================ HISTOIRE
func _build_story() -> void:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	story_art = Control.new()
	story_art.custom_minimum_size = Vector2(540, 220)
	story_art.clip_contents = true
	story_art.draw.connect(_draw_story)
	vb.add_child(story_art)
	story_label = Game.make_label("", 21)
	story_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_label.custom_minimum_size = Vector2(540, 96)
	vb.add_child(story_label)
	var row := HBoxContainer.new()
	story_page_label = Game.make_label("1 / 4", 16, Color("8a5a2a"))
	story_page_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(story_page_label)
	story_next = Game.make_button("Suivant", 18, Color("3da83a"))
	story_next.pressed.connect(_story_advance)
	row.add_child(story_next)
	vb.add_child(row)
	story_p = _center(vb)


func open_story(done: Callable) -> void:
	story_done = done
	story_page = 0
	typed = 0.0
	story_label.text = Data.STORY[0]
	story_label.visible_characters = 0
	_story_ui()
	_show("story")


func _story_ui() -> void:
	story_page_label.text = "%d / %d" % [story_page + 1, Data.STORY.size()]
	story_next.text = "Choisir ma classe" if story_page == Data.STORY.size() - 1 else "Suivant"


func _story_advance() -> void:
	Game.sfx("click")
	var full: int = Data.STORY[story_page].length()
	if typed < full:
		typed = full
		story_label.visible_characters = -1
		return
	if story_page < Data.STORY.size() - 1:
		story_page += 1
		typed = 0.0
		story_label.text = Data.STORY[story_page]
		story_label.visible_characters = 0
		_story_ui()
	else:
		_hide_all()
		if story_done.is_valid():
			story_done.call()


func _draw_story() -> void:
	var c := story_art
	var t := Time.get_ticks_msec() / 1000.0
	var skies: Array = [[Color("72d0ff"), Color("dff6ff")], [Color("1a0f33"), Color("7a1b3a")], [Color("e7a1c0"), Color("ffd9a0")], [Color("ff9f5a"), Color("ffe9a8")]]
	var sk: Array = skies[story_page]
	Gfx.vgrad(c, Rect2(0, 0, 540, 220), sk[0], sk[1])
	if story_page == 0:
		Gfx.blob(c, Vector2(80, 60), 28, 28, Color("ffe066"), 4.0)
	if story_page == 1:
		Gfx.blob(c, Vector2(400, 66), 42, 42, Color("d62828"), 4.0)
		for i in range(20):
			c.draw_rect(Rect2((i * 97) % 540, (i * 41) % 90, 2, 2), Color.WHITE)
	if story_page == 3:
		Gfx.blob(c, Vector2(90, 170), 52, 52, Color("ffe066"), 4.0)
	Gfx.hills(c, 0, 540, 176, 10, Color("2f4a3a") if story_page == 1 else Color("6cc24a"), 1, 1.0, 220, 540.0)
	match story_page:
		0:
			Gfx.castle(c, Vector2(370, 182), 0.5, t, false, true)
		1:
			Gfx.castle(c, Vector2(370, 182), 0.5, t, true, false)
			Gfx.slime(c, Vector2(80, 196), 0.9, t, 0.0, false, Color("3a2a5a"))
			Gfx.slime(c, Vector2(170, 204), 0.7, t, 2.0, false, Color("3a2a5a"))
			Gfx.slime(c, Vector2(250, 206), 0.8, t, 4.0, false, Color("3a2a5a"))
		2:
			Gfx.castle(c, Vector2(450, 176), 0.3, t, true, false)
			Gfx.knight(c, Vector2(220, 205), 1.0, "guerrier", t)
		3:
			Gfx.castle(c, Vector2(450, 176), 0.34, t, true, false)
			var ph := fposmod(t, 2.0)
			Gfx.knight(c, Vector2(190, 207), 1.1, "guerrier", t, 1.0, false, ph / 0.5 if ph < 0.5 else 0.0)


# ================================================================ CLASSES
func _build_class() -> void:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	vb.add_child(_title("CHOISIS TA CLASSE"))
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 12)
	for id in Data.CLASS_ORDER:
		var b := Button.new()
		b.custom_minimum_size = Vector2(150, 200)
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var cid: String = id
		b.pressed.connect(func():
			Game.sfx("click")
			_pick(cid))
		var view := Control.new()
		view.set_anchors_preset(Control.PRESET_FULL_RECT)
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		view.draw.connect(_draw_card.bind(view, cid))
		b.add_child(view)
		hb.add_child(b)
		cards[id] = {"button": b, "view": view}
	vb.add_child(hb)
	var info := HBoxContainer.new()
	info.add_theme_constant_override("separation", 16)
	class_text = Game.make_label("", 18)
	class_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	class_text.custom_minimum_size = Vector2(330, 90)
	class_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(class_text)
	stat_view = Control.new()
	stat_view.custom_minimum_size = Vector2(250, 96)
	stat_view.draw.connect(_draw_stats)
	info.add_child(stat_view)
	vb.add_child(info)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	class_cancel = Game.make_button("Annuler", 18, Color("c9833a"))
	class_cancel.pressed.connect(func():
		Game.sfx("click")
		_hide_all())
	row.add_child(class_cancel)
	var ok := Game.make_button("C'est parti !", 20, Color("3da83a"))
	ok.pressed.connect(_class_ok)
	row.add_child(ok)
	vb.add_child(row)
	class_p = _center(vb)


func open_class(start: bool, done: Callable) -> void:
	class_start = start
	class_done = done
	class_cancel.visible = not start
	_pick(Game.cls if Game.cls != "" else "guerrier")
	_show("class")


func _pick(id: String) -> void:
	sel_class = id
	for k in cards:
		var b: Button = cards[k]["button"]
		var col := Color("ffd75e") if k == id else Color("fff2cf")
		b.add_theme_stylebox_override("normal", Game.btn_style(col))
		b.add_theme_stylebox_override("hover", Game.btn_style(col.lightened(0.1)))
		b.add_theme_stylebox_override("pressed", Game.btn_style(col, true))
	class_text.text = Data.CLASSES[id]["desc"]
	stat_view.queue_redraw()


func _class_ok() -> void:
	Game.sfx("win")
	Game.cls = sel_class
	Game.save_game()
	_hide_all()
	if class_done.is_valid():
		class_done.call()


func _draw_card(view: Control, id: String) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var sz := view.size
	var ph := fposmod(t, 1.8)
	var a: float = (ph / 0.5) if (id == sel_class and ph < 0.5) else 0.0
	Gfx.knight(view, Vector2(sz.x * 0.5, sz.y - 52), 1.0, id, t, 1.0, false, a)
	Gfx.ctext(view, Data.CLASSES[id]["name"], sz.x * 0.5, sz.y - 22, 20, Color.WHITE, 5)


func _draw_stats() -> void:
	var st: Array = Data.CLASSES[sel_class]["stats"]
	for i in range(4):
		var y := 14.0 + i * 24.0
		Gfx.text(stat_view, Data.STAT_LABELS[i], 0, y + 6, 17, Color("2b1a14"), HORIZONTAL_ALIGNMENT_LEFT, -1, 0)
		for k in range(5):
			var p := Vector2(130 + k * 22, y)
			stat_view.draw_circle(p, 9.0, Gfx.INK)
			stat_view.draw_circle(p, 6.5, Color("ff8a2a") if k < int(st[i]) else Color("d9c9a0"))


func _process(delta: float) -> void:
	if mode == "story":
		story_art.queue_redraw()
		var full: int = Data.STORY[story_page].length()
		if typed < full:
			typed = minf(full, typed + delta * 48.0)
			story_label.visible_characters = int(typed)
		else:
			story_label.visible_characters = -1
	elif mode == "class":
		for k in cards:
			(cards[k]["view"] as Control).queue_redraw()
	if Engine.get_process_frames() == _open_frame or Engine.get_process_frames() == _rebind_frame:
		return
	if mode == "settings" and _rebind == "" and Game.pressed("back"):
		Game.sfx("click")
		_hide_all()
	elif mode == "story" and Game.pressed("confirm"):
		_story_advance()
	elif mode == "class":
		var i := Data.CLASS_ORDER.find(sel_class)
		if Game.pressed("left"):
			Game.sfx("step")
			_pick(Data.CLASS_ORDER[(i + Data.CLASS_ORDER.size() - 1) % Data.CLASS_ORDER.size()])
		elif Game.pressed("right"):
			Game.sfx("step")
			_pick(Data.CLASS_ORDER[(i + 1) % Data.CLASS_ORDER.size()])
		elif Game.pressed("confirm"):
			_class_ok()
		elif Game.pressed("back") and not class_start:
			_hide_all()


func _input(event: InputEvent) -> void:
	if _rebind == "":
		return
	if event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if event.physical_keycode != KEY_ESCAPE:
			Game.rebind(_rebind, event.physical_keycode)
			Game.sfx("click")
		_rebind = ""
		_rebind_frame = Engine.get_process_frames()
		_refresh_keys()
