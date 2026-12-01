class_name Panels
extends CanvasLayer
## Fenêtres de la carte : fiche du héros (attributs) et armurerie (choix d'arme).

var veil: ColorRect
var holder: Control
var mode := ""
var armory_cls := ""
var hero_view: Control
var t := 0.0
var _open_frame := -1
var _close_req := false


func _ready() -> void:
	layer = 50
	veil = ColorRect.new()
	veil.color = Color(0.1, 0.05, 0.16, 0.62)
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.visible = false
	add_child(veil)


func _wrap(content: Control) -> void:
	if holder != null:
		holder.queue_free()
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cc)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Game.panel_style())
	cc.add_child(pc)
	pc.add_child(content)
	holder = cc


func _close() -> void:
	if holder != null:
		holder.queue_free()
		holder = null
	veil.visible = false
	mode = ""
	hero_view = null
	Game.modal_open = false


func _title(txt: String) -> Label:
	var l := Game.make_label(txt, 32, Color("ffcf40"), true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _start(which: String) -> bool:
	if Game.modal_open:
		return false
	mode = which
	veil.visible = true
	Game.modal_open = true
	_open_frame = Engine.get_process_frames()
	_close_req = false
	return true


func _process(delta: float) -> void:
	t += delta
	if mode == "":
		return
	if hero_view != null:
		hero_view.queue_redraw()
	if _close_req and Engine.get_process_frames() != _open_frame:
		_close()


func _input(event: InputEvent) -> void:
	if mode == "":
		return
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == Game.keys["back"]:
		_close_req = true
		get_viewport().set_input_as_handled()


# ================================================================ HÉROS
func open_stats() -> void:
	if not _start("stats"):
		return
	_build_stats()


func _build_stats() -> void:
	var cn: String = Game.cls if Game.cls != "" else "guerrier"
	var K: Dictionary = Data.CLASSES[cn]
	var W: Dictionary = Game.weapon(cn)
	var root := HBoxContainer.new()
	root.add_theme_constant_override("separation", 22)
	hero_view = Control.new()
	hero_view.custom_minimum_size = Vector2(170, 300)
	hero_view.draw.connect(func():
		var c := hero_view
		Gfx.knight(c, Vector2(85, 250), 1.9, cn, t, 1.0, false, 0.0, Vector2.ONE, true, W))
	root.add_child(hero_view)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 7)
	vb.custom_minimum_size = Vector2(470, 0)
	vb.add_child(_title("HÉROS — %s" % K["name"]))
	var lv := Game.hero_level()
	var info := Game.make_label("Niveau %d    ·    XP %d / %d" % [lv, Game.xp_in_level(), Game.xp_need(lv)], 20)
	vb.add_child(info)
	var dmg: float = float(W["dmg"]) * (1.0 + Game.power() * 0.12)
	var info2 := Game.make_label("Vie max : %d    ·    Dégâts par coup : %.1f" % [Game.max_hp(), dmg], 18, Color("8a5a2a"))
	vb.add_child(info2)
	var free := Game.points_free()
	var pts := Game.make_label("Points à dépenser : %d" % free, 24, Color("b3261e") if free > 0 else Color("6b5a4e"))
	vb.add_child(pts)
	for a in Data.ATTRS:
		var id: String = a[0]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var nm := Game.make_label(a[1], 22)
		nm.custom_minimum_size = Vector2(92, 0)
		row.add_child(nm)
		var ds := Game.make_label(a[2], 16, Color("8a5a2a"))
		ds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(ds)
		var vtxt := str(Game.max_hp()) if id == "vie" else str(Game.stat_total(id))
		var bn := int(Game.bonus[id])
		if bn > 0:
			vtxt += " (+%d)" % bn
		var val := Game.make_label(vtxt, 22)
		val.custom_minimum_size = Vector2(96, 0)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(val)
		var plus := Game.make_button("+", 22, Color("3da83a"))
		plus.add_theme_stylebox_override("disabled", Game.btn_style(Color("a9a7b3")))
		plus.add_theme_color_override("font_disabled_color", Color("e4e2ec"))
		plus.disabled = free <= 0
		plus.custom_minimum_size = Vector2(52, 0)
		plus.pressed.connect(func():
			Game.bonus[id] = int(Game.bonus[id]) + 1
			Game.save_game()
			Game.sfx("win")
			_build_stats())
		row.add_child(plus)
		vb.add_child(row)
	var tip := Game.make_label("Tu gagnes 1 point d'attribut tous les 3 niveaux terminés.", 16, Color("6b5a4e"))
	vb.add_child(tip)
	var close := Game.make_button("Fermer", 20, Color("3da83a"))
	close.pressed.connect(func():
		Game.sfx("click")
		_close())
	var cr := HBoxContainer.new()
	cr.alignment = BoxContainer.ALIGNMENT_CENTER
	cr.add_child(close)
	vb.add_child(cr)
	root.add_child(vb)
	_wrap(root)


# ================================================================ ARMURERIE & FORGE
var armory_tab := "armes"       # armes | forge | sac


func open_armory() -> void:
	if not _start("armory"):
		return
	armory_cls = Game.cls if Game.cls != "" else "guerrier"
	armory_tab = "armes"
	_build_armory()


func _tab_button(label: String, id: String) -> Button:
	var b := Game.make_button(label, 18, Color("ff9f43") if armory_tab == id else Color("a9a7b3"))
	b.pressed.connect(func():
		Game.sfx("click")
		armory_tab = id
		_build_armory())
	return b


func _cost_lines(cost: Dictionary, gold_cost: int) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var gl := Game.make_label("Or %d / %d" % [Game.gold, gold_cost], 12, Color("2f8a2f") if Game.gold >= gold_cost else Color("c0302f"))
	v.add_child(gl)
	for m in cost:
		var have := Game.mat_count(str(m))
		var need := int(cost[m])
		var ml := Game.make_label("%s %d/%d" % [Bestiary.mat_name(str(m)), have, need], 12, Color("2f8a2f") if have >= need else Color("c0302f"))
		v.add_child(ml)
	return v


func _build_armory() -> void:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	vb.add_child(_title("ARMURERIE ET FORGE"))
	var top := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_theme_constant_override("separation", 10)
	top.add_child(_tab_button("Armes", "armes"))
	top.add_child(_tab_button("Forge", "forge"))
	top.add_child(_tab_button("Sac", "sac"))
	var gl := Game.make_label("   Or : %d" % Game.gold, 20, Color("ffd23f"), true)
	top.add_child(gl)
	vb.add_child(top)
	match armory_tab:
		"armes": _view_weapons(vb)
		"forge": _view_forge(vb)
		"sac": _view_bag(vb)
	var close := Game.make_button("Fermer", 20, Color("3da83a"))
	close.pressed.connect(func():
		Game.sfx("click")
		_close())
	var cr := HBoxContainer.new()
	cr.alignment = BoxContainer.ALIGNMENT_CENTER
	cr.add_child(close)
	vb.add_child(cr)
	_wrap(vb)


func _view_weapons(vb: VBoxContainer) -> void:
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 10)
	for cn in Data.CLASS_ORDER:
		var K: Dictionary = Data.CLASSES[cn]
		var nm: String = K["name"]
		var col: Color = K["main"] if cn == armory_cls else Color("a9a7b3")
		var b := Game.make_button(nm, 16, col)
		var cid: String = cn
		b.pressed.connect(func():
			Game.sfx("click")
			armory_cls = cid
			_build_armory())
		tabs.add_child(b)
	vb.add_child(tabs)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	for id in Data.WEAPON_ORDER:
		var w: Dictionary = Data.WEAPONS[id]
		if w["cls"] != armory_cls:
			continue
		row.add_child(_card(id, w))
	vb.add_child(row)
	var tip := Game.make_label("Les armes se fabriquent avec le butin des ennemis (onglet Sac). Les boss lâchent leur arme légendaire : ramasse-la avec [%s]." % Game.key_label("pick"), 14, Color("6b5a4e"))
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.custom_minimum_size = Vector2(820, 0)
	vb.add_child(tip)


func _card_style(selected: bool, owned: bool) -> PanelContainer:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("fff2cf") if owned else Color("d6cfc0")
	sb.set_border_width_all(5 if selected else 3)
	sb.border_color = Color("ffb400") if selected else Gfx.INK
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(5)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", sb)
	return pc


func _card(id: String, w: Dictionary) -> Control:
	var owned := Game.owned.has(id)
	var eq := str(Game.equipped.get(armory_cls, "")) == id
	var pc := _card_style(eq, owned)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	vb.custom_minimum_size = Vector2(112, 0)
	var ic := Control.new()
	ic.custom_minimum_size = Vector2(112, 70)
	if not owned:
		ic.modulate = Color(0.12, 0.1, 0.18, 0.55)
	ic.draw.connect(func():
		Gfx.weapon_icon(ic, Vector2(56, 44), 0.72, id, t, owned))
	vb.add_child(ic)
	var nm := Game.make_label(str(w["name"]) if owned or Bestiary.RECIPES.has(id) else "???", 13, Color("2b1a14"))
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.custom_minimum_size = Vector2(112, 32)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(nm)
	var recipe: Dictionary = Bestiary.RECIPES.get(id, {})
	if owned or recipe.is_empty():
		var info: String
		if owned:
			info = "Dégâts %d · Portée %d\nCoup : %.2f s" % [int(w["dmg"]), int(w["rng"]), float(w["spd"])]
		else:
			info = "Trouvé sur :\n%s" % str(w["src"])
		var st := Game.make_label(info, 11, Color("5a4a3a"))
		st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		st.custom_minimum_size = Vector2(112, 76)
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(st)
	else:
		var st2 := Game.make_label("Dég. %d · Portée %d" % [int(w["dmg"]), int(w["rng"])], 11, Color("5a4a3a"))
		st2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(st2)
		var cl := _cost_lines(recipe["cost"], int(recipe["gold"]))
		cl.custom_minimum_size = Vector2(112, 60)
		vb.add_child(cl)
	var label := "Équipée" if eq else ("Équiper" if owned else ("Forger" if not recipe.is_empty() else "Bloquée"))
	var can := owned and not eq
	if not owned and not recipe.is_empty():
		can = Game.can_afford(recipe["cost"], int(recipe["gold"]))
	var btn := Game.make_button(label, 14, Color("3da83a") if can else Color("a9a7b3"))
	btn.disabled = not can
	btn.add_theme_stylebox_override("disabled", Game.btn_style(Color("a9a7b3") if not eq else Color("ffb400")))
	btn.add_theme_color_override("font_disabled_color", Color.WHITE)
	btn.pressed.connect(func():
		if owned:
			Game.equipped[armory_cls] = id
		else:
			Game.pay(recipe["cost"], int(recipe["gold"]))
			Game.add_weapon(id)
			Game.equipped[armory_cls] = id
		Game.save_game()
		Game.sfx("win")
		_build_armory())
	vb.add_child(btn)
	pc.add_child(vb)
	return pc


func _view_forge(vb: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	for id in Bestiary.ARMORS:
		row.add_child(_armor_card(str(id)))
	row.add_child(_potion_card("potion_soin"))
	vb.add_child(row)
	var tip := Game.make_label("Armures : +DÉF. Potions : bois-les en niveau avec [%s]. Les ennemis élites laissent plus souvent des ressources rares." % Game.key_label("potion"), 14, Color("6b5a4e"))
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.custom_minimum_size = Vector2(780, 0)
	vb.add_child(tip)


func _armor_card(id: String) -> Control:
	var A: Dictionary = Bestiary.ARMORS[id]
	var owned := Game.armors_owned.has(id)
	var eq := Game.armor == id
	var pc := _card_style(eq, owned or true)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	vb.custom_minimum_size = Vector2(140, 0)
	var ic := Control.new()
	ic.custom_minimum_size = Vector2(140, 70)
	ic.draw.connect(func():
		Gfx.armor_icon(ic, Vector2(70, 42), 0.9, A["col"], t))
	vb.add_child(ic)
	var nm := Game.make_label(str(A["name"]), 14, Color("2b1a14"))
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.custom_minimum_size = Vector2(140, 34)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(nm)
	var st := Game.make_label("Défense +%d\n%s" % [int(A["def"]), str(A["desc"])], 11, Color("5a4a3a"))
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st.custom_minimum_size = Vector2(140, 44)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(st)
	if not owned:
		var cl := _cost_lines(A["cost"], int(A["gold"]))
		cl.custom_minimum_size = Vector2(140, 62)
		vb.add_child(cl)
	var label := "Équipée" if eq else ("Équiper" if owned else "Forger")
	var can := owned and not eq
	if not owned:
		can = Game.can_afford(A["cost"], int(A["gold"]))
	var btn := Game.make_button(label, 14, Color("3da83a") if can else Color("a9a7b3"))
	btn.disabled = not can
	btn.add_theme_stylebox_override("disabled", Game.btn_style(Color("a9a7b3") if not eq else Color("ffb400")))
	btn.add_theme_color_override("font_disabled_color", Color.WHITE)
	btn.pressed.connect(func():
		if not owned:
			Game.pay(A["cost"], int(A["gold"]))
			Game.armors_owned.append(id)
		Game.armor = id
		Game.save_game()
		Game.sfx("win")
		_build_armory())
	vb.add_child(btn)
	pc.add_child(vb)
	return pc


func _potion_card(id: String) -> Control:
	var P: Dictionary = Bestiary.POTIONS[id]
	var pc := _card_style(false, true)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	vb.custom_minimum_size = Vector2(140, 0)
	var ic := Control.new()
	ic.custom_minimum_size = Vector2(140, 70)
	ic.draw.connect(func():
		Gfx.mat_icon(ic, Vector2(70, 42), 1.5, id, t))
	vb.add_child(ic)
	var nm := Game.make_label("Potion de soin", 14, Color("2b1a14"))
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.custom_minimum_size = Vector2(140, 34)
	vb.add_child(nm)
	var st := Game.make_label("Rend %d %% de vie.\nEn stock : %d" % [int(float(P["heal"]) * 100.0), Game.mat_count(id)], 11, Color("5a4a3a"))
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st.custom_minimum_size = Vector2(140, 44)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(st)
	var cl := _cost_lines(P["cost"], int(P["gold"]))
	cl.custom_minimum_size = Vector2(140, 62)
	vb.add_child(cl)
	var can := Game.can_afford(P["cost"], int(P["gold"]))
	var btn := Game.make_button("Fabriquer", 14, Color("3da83a") if can else Color("a9a7b3"))
	btn.disabled = not can
	btn.add_theme_stylebox_override("disabled", Game.btn_style(Color("a9a7b3")))
	btn.add_theme_color_override("font_disabled_color", Color.WHITE)
	btn.pressed.connect(func():
		Game.pay(P["cost"], int(P["gold"]))
		Game.add_mat(id, 1)
		Game.save_game()
		Game.sfx("win")
		_build_armory())
	vb.add_child(btn)
	pc.add_child(vb)
	return pc


func _view_bag(vb: VBoxContainer) -> void:
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(820, 270)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var grid := GridContainer.new()
	grid.columns = 7
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	var any := false
	for id in Bestiary.MATS:
		var n := Game.mat_count(str(id))
		if n <= 0:
			continue
		any = true
		var rar := int(Bestiary.MATS[id]["rar"])
		var pc := _card_style(false, true)
		(pc.get_theme_stylebox("panel") as StyleBoxFlat).border_color = Bestiary.RAR_COL[rar]
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		v.custom_minimum_size = Vector2(106, 0)
		var ic := Control.new()
		ic.custom_minimum_size = Vector2(106, 44)
		var mid: String = str(id)
		ic.draw.connect(func():
			Gfx.mat_icon(ic, Vector2(53, 24), 0.9, mid, t))
		v.add_child(ic)
		var nl := Game.make_label(Bestiary.mat_name(mid), 12, Color("2b1a14"))
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.custom_minimum_size = Vector2(106, 30)
		v.add_child(nl)
		var cl := Game.make_label("x%d" % n, 14, Bestiary.RAR_COL[rar].darkened(0.35), true)
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(cl)
		pc.add_child(v)
		grid.add_child(pc)
	if not any:
		var empty := Game.make_label("Ton sac est vide : vaincs des ennemis pour récolter des ressources !", 18, Color("6b5a4e"))
		grid.columns = 1
		grid.add_child(empty)
	sc.add_child(grid)
	vb.add_child(sc)
