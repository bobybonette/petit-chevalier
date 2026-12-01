extends Node
## Autoload « Game » : sauvegarde, réglages, touches, audio, transitions, styles d'interface.

const SAVE_PATH := "user://petit_chevalier.cfg"
const RATE := 22050
const DEFAULT_KEYS := {
	"left": KEY_LEFT, "right": KEY_RIGHT, "up": KEY_UP, "down": KEY_DOWN, "jump": KEY_SPACE,
	"attack": KEY_X, "parry": KEY_C, "potion": KEY_Q, "special": KEY_R, "alt": KEY_Z, "pick": KEY_E, "confirm": KEY_ENTER, "back": KEY_ESCAPE,
}

var master := 0.8
var music := 0.6
var sfx_vol := 0.8
var keys: Dictionary = DEFAULT_KEYS.duplicate()

var unlocked := 1
var xp := 0
var bonus := {"vie": 0, "force": 0, "defense": 0, "magie": 0, "vitesse": 0}
var done_levels: Array = []
var owned: Array = []
var equipped := {}
var story_seen := false
var cuts_seen: Array = []
var cls := ""
var pending_level := 0
var last_level := -1
var gold := 0
var mats: Dictionary = {}    # matériaux et potions : id -> quantité
var armor := ""              # armure équipée (id de Bestiary.ARMORS)
var armors_owned: Array = []
var modal_open := false
var touch: TouchUI
var shake := 0.0
var new_points := false

var _fade: ColorRect
var _busy := false
var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_streams := {}
var _sfx_i := 0


func _ready() -> void:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Arial Black", "Impact", "Arial"])
	f.font_weight = 900
	Gfx.font = f
	load_game()
	apply_keys()
	touch = TouchUI.new()
	add_child(touch)
	_build_fade()
	_build_audio()
	apply_volumes()


# ---------------------------------------------------------------- sauvegarde
func save_game() -> void:
	var c := ConfigFile.new()
	c.set_value("save", "unlocked", unlocked)
	c.set_value("save", "story_seen", story_seen)
	c.set_value("save", "cuts_seen", cuts_seen)
	c.set_value("save", "cls", cls)
	c.set_value("save", "xp", xp)
	c.set_value("save", "bonus", bonus)
	c.set_value("save", "done", done_levels)
	c.set_value("save", "owned", owned)
	c.set_value("save", "equipped", equipped)
	c.set_value("save", "gold", gold)
	c.set_value("save", "mats", mats)
	c.set_value("save", "armor", armor)
	c.set_value("save", "armors_owned", armors_owned)
	c.set_value("set", "master", master)
	c.set_value("set", "music", music)
	c.set_value("set", "sfx", sfx_vol)
	for a in keys:
		c.set_value("keys", a, keys[a])
	c.save(SAVE_PATH)


func load_game() -> void:
	var c := ConfigFile.new()
	if c.load(SAVE_PATH) != OK:
		_ensure_weapons()
		return
	xp = int(c.get_value("save", "xp", 0))
	var b: Variant = c.get_value("save", "bonus", bonus)
	if b is Dictionary:
		for k in bonus:
			bonus[k] = int((b as Dictionary).get(k, 0))
	var dl: Variant = c.get_value("save", "done", [])
	done_levels = (dl as Array) if dl is Array else []
	var ow: Variant = c.get_value("save", "owned", [])
	owned = (ow as Array) if ow is Array else []
	var eq: Variant = c.get_value("save", "equipped", {})
	equipped = (eq as Dictionary) if eq is Dictionary else {}
	var ma: Variant = c.get_value("save", "mats", {})
	mats = (ma as Dictionary) if ma is Dictionary else {}
	gold = int(c.get_value("save", "gold", 0))
	armor = str(c.get_value("save", "armor", ""))
	var ao: Variant = c.get_value("save", "armors_owned", [])
	armors_owned = (ao as Array) if ao is Array else []
	_ensure_weapons()
	unlocked = int(c.get_value("save", "unlocked", 1))
	story_seen = bool(c.get_value("save", "story_seen", false))
	cuts_seen = c.get_value("save", "cuts_seen", [])
	cls = str(c.get_value("save", "cls", ""))
	master = float(c.get_value("set", "master", master))
	music = float(c.get_value("set", "music", music))
	sfx_vol = float(c.get_value("set", "sfx", sfx_vol))
	for a in DEFAULT_KEYS:
		keys[a] = int(c.get_value("keys", a, DEFAULT_KEYS[a]))


# ---------------------------------------------------------------- héros : niveau, attributs, armes
func _ensure_weapons() -> void:
	for id in Data.WEAPONS:
		if Data.WEAPONS[id]["start"] and not owned.has(id):
			owned.append(id)
	for cn in Data.CLASS_ORDER:
		var cur: String = str(equipped.get(cn, ""))
		if cur == "" or not owned.has(cur):
			for id in Data.WEAPON_ORDER:
				if Data.WEAPONS[id]["cls"] == cn and owned.has(id):
					equipped[cn] = id
					break


func mat_count(id: String) -> int:
	return int(mats.get(id, 0))


func add_mat(id: String, n: int = 1) -> void:
	mats[id] = mat_count(id) + n


func can_afford(cost: Dictionary, gold_cost: int) -> bool:
	if gold < gold_cost:
		return false
	for m in cost:
		if mat_count(str(m)) < int(cost[m]):
			return false
	return true


func pay(cost: Dictionary, gold_cost: int) -> void:
	gold -= gold_cost
	for m in cost:
		mats[m] = mat_count(str(m)) - int(cost[m])


func xp_need(lv: int) -> int:
	return 30 + 20 * (lv - 1)


func hero_level() -> int:
	var lv := 1
	var left := xp
	while left >= xp_need(lv):
		left -= xp_need(lv)
		lv += 1
	return lv


func xp_in_level() -> int:
	var lv := 1
	var left := xp
	while left >= xp_need(lv):
		left -= xp_need(lv)
		lv += 1
	return left


func stat_total(which: String) -> int:
	var idx := {"force": 0, "defense": 1, "magie": 2, "vitesse": 3}
	var base := 0
	if cls != "" and idx.has(which):
		base = int(Data.CLASSES[cls]["stats"][idx[which]])
	if which == "defense" and armor != "" and Bestiary.ARMORS.has(armor):
		base += int(Bestiary.ARMORS[armor]["def"])
	return base + int(bonus.get(which, 0))


func max_hp() -> int:
	var d := 3
	if cls != "":
		d = int(Data.CLASSES[cls]["stats"][1])
	return 70 + d * 4 + (hero_level() - 1) * 10 + int(bonus["vie"]) * 15


func points_free() -> int:
	var spent := 0
	for k in bonus:
		spent += int(bonus[k])
	return maxi(0, int(done_levels.size() / 3.0) - spent)


func power() -> float:
	match cls:
		"mage": return float(stat_total("magie"))
		"archer": return (float(stat_total("force")) + float(stat_total("vitesse"))) * 0.5
	return float(stat_total("force"))


func weapon_id(cn: String = "") -> String:
	var c2 := cn if cn != "" else cls
	if c2 == "":
		c2 = "guerrier"
	return str(equipped.get(c2, "epee_fer"))


func weapon(cn: String = "") -> Dictionary:
	return Data.WEAPONS[weapon_id(cn)]


func add_weapon(id: String) -> bool:
	if owned.has(id):
		return false
	owned.append(id)
	save_game()
	return true


func add_xp(n: int) -> bool:
	var before := hero_level()
	xp += n
	return hero_level() > before


# ---------------------------------------------------------------- touches
func apply_keys() -> void:
	for a in DEFAULT_KEYS:
		var act: String = "cv_" + str(a)
		if not InputMap.has_action(act):
			InputMap.add_action(act)
		InputMap.action_erase_events(act)
		var ev := InputEventKey.new()
		ev.physical_keycode = keys[a]
		InputMap.action_add_event(act, ev)


func key_label(a: String) -> String:
	var code: int = keys[a]
	var k: int = 0 if OS.has_feature("web") else DisplayServer.keyboard_get_keycode_from_physical(code)
	var s := OS.get_keycode_string(k if k != 0 else code)
	return _fr(s) if s != "" else "?"


func rebind(a: String, code: int) -> void:
	for other in keys:
		if other != a and keys[other] == code:
			keys[other] = keys[a]
	keys[a] = code
	apply_keys()
	save_game()


func reset_keys() -> void:
	keys = DEFAULT_KEYS.duplicate()
	apply_keys()
	save_game()


func pressed(a: String) -> bool:
	return Input.is_action_just_pressed("cv_" + a)


func held(a: String) -> bool:
	return Input.is_action_pressed("cv_" + a)


# ---------------------------------------------------------------- volumes
func get_vol(which: String) -> float:
	match which:
		"master": return master
		"music": return music
	return sfx_vol


func set_vol(which: String, v: float) -> void:
	match which:
		"master": master = v
		"music": music = v
		_: sfx_vol = v
	apply_volumes()
	save_game()


func apply_volumes() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master, 0.0001)))
	if _music_player:
		_music_player.volume_db = linear_to_db(maxf(music * 0.35, 0.0001))
	for p in _sfx_players:
		p.volume_db = linear_to_db(maxf(sfx_vol, 0.0001))


# ---------------------------------------------------------------- audio synthétisé
func _tone(freq: float, dur: float, wave: String = "square", vol: float = 0.3, slide: float = 1.0) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in range(n):
		var u := float(i) / float(n)
		var f := freq * pow(slide, u)
		phase += f / RATE
		var ph := fposmod(phase, 1.0)
		var v := 0.0
		match wave:
			"square": v = 1.0 if ph < 0.5 else -1.0
			"saw": v = ph * 2.0 - 1.0
			"tri": v = absf(ph * 4.0 - 2.0) - 1.0
			_: v = sin(ph * TAU)
		out[i] = v * vol * pow(1.0 - u, 2.0)
	return out


func _to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in range(samples.size()):
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 30000.0))
	w.data = data
	return w


func _build_audio() -> void:
	_sfx_streams["click"] = _to_wav(_tone(520.0, 0.09, "square", 0.25, 1.6))
	_sfx_streams["step"] = _to_wav(_tone(380.0, 0.08, "tri", 0.3, 1.3))
	_sfx_streams["no"] = _to_wav(_tone(160.0, 0.18, "saw", 0.25, 0.7))
	_sfx_streams["swing"] = _to_wav(_tone(420.0, 0.14, "saw", 0.18, 0.35))
	_sfx_streams["hit"] = _to_wav(_tone(190.0, 0.14, "square", 0.35, 0.35))
	_sfx_streams["jump"] = _to_wav(_tone(300.0, 0.16, "square", 0.22, 2.2))
	_sfx_streams["pop"] = _to_wav(_tone(700.0, 0.2, "tri", 0.4, 0.3))
	var win := PackedFloat32Array()
	for f in [523.0, 659.0, 784.0, 1046.0]:
		win.append_array(_tone(f, 0.16, "square", 0.3, 1.0))
	_sfx_streams["win"] = _to_wav(win)
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_players.append(p)
	# musique : 32 pas en boucle
	var mel := [523, 0, 659, 0, 784, 659, 0, 587, 523, 0, 659, 784, 880, 784, 659, 0, 698, 0, 880, 0, 784, 698, 0, 659, 587, 659, 698, 587, 523, 0, 0, 0]
	var bass := [131, 131, 196, 196, 175, 175, 196, 196]
	var step_len := int(0.23 * RATE)
	var total := step_len * mel.size()
	var buf := PackedFloat32Array()
	buf.resize(total)
	for s in range(mel.size()):
		var off := s * step_len
		if mel[s] > 0:
			var t1 := _tone(float(mel[s]), 0.2, "tri", 0.5, 1.0)
			for i in range(t1.size()):
				buf[off + i] += t1[i]
		if s % 4 == 0:
			var t2 := _tone(float(bass[(s / 4) % bass.size()]), 0.4, "square", 0.22, 1.0)
			for i in range(mini(t2.size(), total - off)):
				buf[off + i] += t2[i]
	var mw := _to_wav(buf)
	mw.loop_mode = AudioStreamWAV.LOOP_FORWARD
	mw.loop_begin = 0
	mw.loop_end = total
	_music_player = AudioStreamPlayer.new()
	_music_player.stream = mw
	add_child(_music_player)
	_music_player.play()


func sfx(n: String) -> void:
	if not _sfx_streams.has(n) or _sfx_players.is_empty():
		return
	var p := _sfx_players[_sfx_i % _sfx_players.size()]
	_sfx_i += 1
	p.stream = _sfx_streams[n]
	p.play()


# ---------------------------------------------------------------- transitions
func _build_fade() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 100
	add_child(cl)
	_fade = ColorRect.new()
	_fade.color = Color(0.08, 0.04, 0.12, 0.0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_fade)


func goto(path: String) -> void:
	if _busy:
		return
	_busy = true
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", 1.0, 0.25)
	tw.tween_callback(func(): get_tree().change_scene_to_file(path))
	tw.tween_interval(0.05)
	tw.tween_property(_fade, "color:a", 0.0, 0.3)
	tw.tween_callback(func(): _busy = false)


# ---------------------------------------------------------------- styles d'interface
func panel_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("f7e4b5")
	sb.set_border_width_all(6)
	sb.border_color = Gfx.INK
	sb.set_corner_radius_all(22)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 0
	sb.shadow_offset = Vector2(0, 10)
	sb.set_content_margin_all(22)
	return sb


func btn_style(col: Color, pressed_style: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_border_width_all(5)
	sb.border_color = Gfx.INK
	sb.set_corner_radius_all(16)
	sb.shadow_color = Color(0, 0, 0, 0.4)
	sb.shadow_size = 0
	sb.shadow_offset = Vector2(0, 2) if pressed_style else Vector2(0, 7)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 8
	sb.content_margin_bottom = 12
	return sb


func style_button(b: Button, col: Color = Color("e0993f"), size: int = 22) -> void:
	b.add_theme_stylebox_override("normal", btn_style(col))
	b.add_theme_stylebox_override("hover", btn_style(col.lightened(0.15)))
	b.add_theme_stylebox_override("pressed", btn_style(col.darkened(0.1), true))
	b.add_theme_stylebox_override("focus", btn_style(col))
	b.add_theme_font_override("font", Gfx.font)
	b.add_theme_font_size_override("font_size", size)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, Color.WHITE)
	b.add_theme_color_override("font_outline_color", Gfx.INK)
	b.add_theme_constant_override("outline_size", maxi(3, int(size / 4.0)))
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func make_button(text: String, size: int = 22, col: Color = Color("e0993f")) -> Button:
	var b := Button.new()
	b.text = text
	style_button(b, col, size)
	return b


func make_label(text: String, size: int = 20, col: Color = Color("2b1a14"), outlined: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", Gfx.font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if outlined:
		l.add_theme_color_override("font_outline_color", Gfx.INK)
		l.add_theme_constant_override("outline_size", maxi(3, int(size / 4.0)))
	return l


func _fr(s: String) -> String:
	var m := {"Left": "<", "Right": ">", "Up": "^", "Down": "v", "Space": "Espace", "Enter": "Entrée", "Escape": "Échap", "Shift": "Maj", "BackSpace": "Retour"}
	return str(m.get(s, s))
