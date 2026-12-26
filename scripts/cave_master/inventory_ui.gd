class_name InventoryUI
extends CanvasLayer

## 38-slot pack overlay and Fang Shop.

var open: bool = false
var trade: bool = false
var stage_clear: bool = false
var drag_from: int = -1
var cursor: int = 0
var shop_tab: int = 0
var shop_cursor: int = 0
var continue_focus: bool = false
var slots_ui: Array[TextureRect] = []
var icons: Array[TextureRect] = []
var counts: Array[Label] = []
var tooltip: Label
var status: Label
var root: Control
var shop_panel: Panel
var just_opened: bool = false
var action_buttons: Array[Button] = []
var shop_sig: String = ""
var stage_continue: Callable = Callable()


func _ready() -> void:
	GameFont.apply_window(get_window())
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.visible = false
	add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.03, 0.02, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	_build_grid()
	tooltip = _label(Vector2(214, 28), Vector2(256, 78), 9)
	status = _label(Vector2(214, 108), Vector2(256, 16), 9)
	_action("USE", Vector2(214, 128), func() -> void: PackHub.hub().use_slot(cursor))
	_action("COMBINE", Vector2(262, 128), func() -> void: PackHub.hub().combine_slot(cursor))
	_action("SELL", Vector2(326, 128), func() -> void: PackHub.hub().sell_slot(cursor, trade))
	_action("DROP", Vector2(370, 128), func() -> void: PackHub.hub().discard_slot(cursor))
	_action("SORT", Vector2(414, 128), func() -> void: PackHub.hub().auto_sort())
	_action("CLOSE", Vector2(414, 150), func() -> void: _close_pack())
	_action("SKINS", Vector2(214, 150), func() -> void:
		var host := get_parent()
		if host and host.has_method("_show_skins"):
			set_open(false)
			host.call("_show_skins")
	)
	shop_panel = Panel.new()
	shop_panel.visible = false
	shop_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.06, 0.04, 0.94)
	style.border_color = Color(0.72, 0.56, 0.28, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	shop_panel.add_theme_stylebox_override("panel", style)
	root.add_child(shop_panel)
	PackHub.hub().changed.connect(_refresh)
	_refresh()


func set_open(on: bool, as_trade: bool = false) -> void:
	open = on
	trade = as_trade and on
	if not on:
		stage_clear = false
		stage_continue = Callable()
		continue_focus = false
	just_opened = on
	root.visible = on
	shop_panel.visible = trade
	get_tree().paused = on
	if on:
		shop_tab = 0
		shop_cursor = 0
		continue_focus = stage_clear
		shop_sig = ""
		AudioHub.duck_story(true)
		AudioHub.play_sfx("inv_open.ogg", -2.0, 1.0, 1.0)
		_refresh()
	else:
		AudioHub.duck_story(false)
		AudioHub.play_sfx("inv_close.ogg", -2.0, 1.0, 1.0)
		drag_from = -1


func open_stage_shop(cb: Callable) -> void:
	stage_clear = true
	stage_continue = cb
	set_open(true, true)


func toggle() -> void:
	set_open(not open, false)


func shop_rect() -> Rect2:
	if shop_panel == null:
		return Rect2()
	return Rect2(shop_panel.position, shop_panel.size)


func layout_for(view: Vector2) -> void:
	var portrait := view.y > 400.0
	if trade:
		if portrait:
			shop_panel.position = Vector2(8, 228)
			shop_panel.size = Vector2(view.x - 16.0, view.y - 240.0)
		else:
			shop_panel.position = Vector2(248, 8)
			shop_panel.size = Vector2(228, 254)
		_place_actions(true, portrait)
		tooltip.visible = false
		status.visible = false
	else:
		shop_panel.visible = false
		tooltip.visible = true
		status.visible = true
		if portrait:
			tooltip.position = Vector2(8, 196)
			tooltip.size = Vector2(464, 48)
			status.position = Vector2(8, 246)
			_place_actions(false, true)
		else:
			tooltip.position = Vector2(214, 28)
			tooltip.size = Vector2(256, 78)
			status.position = Vector2(214, 108)
			_place_actions(false, false)
	shop_panel.visible = trade and open


func _place_actions(trading: bool, portrait: bool) -> void:
	var spots: Array[Vector2] = []
	if portrait:
		spots = [Vector2(8, 196), Vector2(84, 196), Vector2(176, 196), Vector2(248, 196), Vector2(320, 196), Vector2(392, 196), Vector2(8, 226)]
	elif trading:
		spots = [Vector2(8, 196), Vector2(56, 196), Vector2(120, 196), Vector2(168, 196), Vector2(8, 218), Vector2(56, 218), Vector2(120, 218)]
	else:
		spots = [Vector2(214, 128), Vector2(262, 128), Vector2(326, 128), Vector2(370, 128), Vector2(414, 128), Vector2(414, 150), Vector2(214, 150)]
	for i in action_buttons.size():
		action_buttons[i].position = spots[i]
		action_buttons[i].size = Vector2(68, 28) if portrait else Vector2(44, 18)


func _build_grid() -> void:
	for i in PackHub.hub().SLOTS:
		var slot := TextureRect.new()
		slot.texture = load("res://assets/ui/inventory/slot_quickslot.png" if i >= PackHub.hub().PACK else "res://assets/ui/inventory/slot_empty.png")
		slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slot.stretch_mode = TextureRect.STRETCH_SCALE
		slot.size = Vector2(28, 28)
		if i < PackHub.hub().PACK:
			slot.position = Vector2(8 + (i % 8) * 30, 28 + int(i / 8) * 30)
		else:
			slot.position = Vector2(8 + (i - PackHub.hub().PACK) * 30, 160)
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		var index := i
		slot.gui_input.connect(func(event: InputEvent) -> void: _slot_input(index, event))
		root.add_child(slot)
		slots_ui.append(slot)
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.position = slot.position + Vector2(3, 3)
		icon.size = Vector2(22, 22)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(icon)
		icons.append(icon)
		var count := Label.new()
		count.position = slot.position + Vector2(12, 16)
		GameFont.paint_ui(count, 8)
		count.add_theme_color_override("font_color", Color("fff6e4"))
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(count)
		counts.append(count)
	var hot := _label(Vector2(8, 148), Vector2(180, 12), 8)
	hot.text = "QUICKSLOTS  1-6"
	var pack := _label(Vector2(8, 14), Vector2(180, 12), 8)
	pack.text = "PACK  8x4"


func _slot_input(index: int, event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		cursor = index
		PackHub.hub().selected = index
		if mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed:
			drag_from = index
			AudioHub.play_sfx("inv_pickup_tile.ogg", -3.0, 0.98, 1.02)
		elif mouse.button_index == MOUSE_BUTTON_LEFT and not mouse.pressed:
			if drag_from >= 0 and drag_from != index:
				PackHub.hub().swap_slots(drag_from, index)
			drag_from = -1
		elif mouse.button_index == MOUSE_BUTTON_RIGHT and mouse.pressed:
			PackHub.hub().use_slot(index)
		_refresh()
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		cursor = index
		PackHub.hub().selected = index
		_refresh()


func _input(event: InputEvent) -> void:
	if not open or not trade:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).physical_keycode
		if key == KEY_W or key == KEY_UP:
			_shop_move(-1)
			get_viewport().set_input_as_handled()
		elif key == KEY_S or key == KEY_DOWN:
			_shop_move(1)
			get_viewport().set_input_as_handled()
		elif key == KEY_A or key == KEY_LEFT:
			_shop_tab(-1)
			get_viewport().set_input_as_handled()
		elif key == KEY_D or key == KEY_RIGHT:
			_shop_tab(1)
			get_viewport().set_input_as_handled()
		elif key == KEY_J or key == KEY_ENTER or key == KEY_SPACE:
			_shop_activate()
			get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed:
		var button := (event as InputEventJoypadButton).button_index
		if button == JOY_BUTTON_DPAD_UP:
			_shop_move(-1)
		elif button == JOY_BUTTON_DPAD_DOWN:
			_shop_move(1)
		elif button == JOY_BUTTON_DPAD_LEFT:
			_shop_tab(-1)
		elif button == JOY_BUTTON_DPAD_RIGHT:
			_shop_tab(1)
		elif button == JOY_BUTTON_A:
			_shop_activate()
		elif button == JOY_BUTTON_B:
			_close_pack()


func _process(_delta: float) -> void:
	if not open:
		return
	if just_opened:
		just_opened = false
		_refresh()
		return
	if Input.is_action_just_pressed("inventory") or Input.is_action_just_pressed("pause") or Input.is_action_just_pressed("save_exit") or (trade and Input.is_action_just_pressed("throw_club")):
		_close_pack()
		return
	if trade:
		if Input.get_joy_axis(0, JOY_AXIS_LEFT_Y) < -0.6 and not _stick_held:
			_shop_move(-1)
			_stick_held = true
		elif Input.get_joy_axis(0, JOY_AXIS_LEFT_Y) > 0.6 and not _stick_held:
			_shop_move(1)
			_stick_held = true
		elif Input.get_joy_axis(0, JOY_AXIS_LEFT_X) < -0.6 and not _stick_held:
			_shop_tab(-1)
			_stick_held = true
		elif Input.get_joy_axis(0, JOY_AXIS_LEFT_X) > 0.6 and not _stick_held:
			_shop_tab(1)
			_stick_held = true
		elif absf(Input.get_joy_axis(0, JOY_AXIS_LEFT_X)) < 0.3 and absf(Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)) < 0.3:
			_stick_held = false
		_refresh()
		return
	if Input.is_action_just_pressed("move_left"):
		cursor = maxi(cursor - 1, 0)
		AudioHub.play_sfx("inv_hover.ogg", -6.0, 0.98, 1.02)
	elif Input.is_action_just_pressed("move_right"):
		cursor = mini(cursor + 1, PackHub.hub().SLOTS - 1)
		AudioHub.play_sfx("inv_hover.ogg", -6.0, 0.98, 1.02)
	elif Input.is_action_just_pressed("duck"):
		cursor = mini(cursor + 8, PackHub.hub().SLOTS - 1)
		AudioHub.play_sfx("inv_hover.ogg", -6.0, 0.98, 1.02)
	elif Input.is_action_just_pressed("jump"):
		if drag_from < 0:
			drag_from = cursor
		else:
			PackHub.hub().swap_slots(drag_from, cursor)
			drag_from = -1
	elif Input.is_action_just_pressed("attack"):
		PackHub.hub().use_slot(cursor)
	_refresh()


var _stick_held: bool = false


func _shop_move(dir: int) -> void:
	var offers := PackHub.hub().shop_offers(PackHub.SHOP_TABS[shop_tab])
	if stage_clear and continue_focus:
		if dir > 0:
			continue_focus = false
			shop_cursor = 0
		AudioHub.play_sfx("inv_hover.ogg", -6.0, 0.98, 1.02)
		shop_sig = ""
		return
	var next := shop_cursor + dir
	if stage_clear and next < 0:
		continue_focus = true
	else:
		shop_cursor = clampi(next, 0, maxi(offers.size() - 1, 0))
	AudioHub.play_sfx("inv_hover.ogg", -6.0, 0.98, 1.02)
	shop_sig = ""


func _shop_tab(dir: int) -> void:
	shop_tab = posmod(shop_tab + dir, PackHub.SHOP_TABS.size())
	shop_cursor = 0
	continue_focus = false
	AudioHub.play_sfx("inv_hover.ogg", -6.0, 0.98, 1.02)
	shop_sig = ""


func _shop_activate() -> void:
	if stage_clear and continue_focus:
		_finish_stage_shop()
		return
	var offers := PackHub.hub().shop_offers(PackHub.SHOP_TABS[shop_tab])
	if shop_cursor < 0 or shop_cursor >= offers.size():
		return
	var offer: Dictionary = offers[shop_cursor]
	if PackHub.hub().buy_offer(offer):
		AudioHub.play_sfx("ui_confirm.ogg", -2.0, 1.0, 1.0)
		AudioHub.play_sfx("fang_coin_pickup.ogg", -3.0, 0.96, 1.04)
	else:
		AudioHub.play_sfx("inv_drop_swap.ogg", -4.0, 0.9, 1.0)
	shop_sig = ""


func _finish_stage_shop() -> void:
	var cb := stage_continue
	stage_clear = false
	set_open(false)
	if cb.is_valid():
		cb.call()


func _close_pack() -> void:
	if stage_clear:
		_finish_stage_shop()
		return
	set_open(false)


func _refresh() -> void:
	if tooltip == null:
		return
	for i in PackHub.hub().SLOTS:
		var selected := i == cursor or i == drag_from
		slots_ui[i].texture = load("res://assets/ui/inventory/slot_selected.png" if selected else ("res://assets/ui/inventory/slot_quickslot.png" if i >= PackHub.hub().PACK else "res://assets/ui/inventory/slot_empty.png"))
		var item_id: String = PackHub.hub().slots[i].id
		if item_id == "":
			icons[i].texture = null
			counts[i].text = ""
		else:
			icons[i].texture = load(PackHub.hub().icon_path(item_id))
			counts[i].text = str(PackHub.hub().slots[i].count) if int(PackHub.hub().slots[i].count) > 1 else ""
	var item_id: String = PackHub.hub().slots[cursor].id
	if item_id == "":
		tooltip.text = "Empty slot\nDrag or Space to move.\nJ uses. Right-click uses."
	else:
		var data := PackHub.hub().info(item_id)
		tooltip.text = "%s\n%s\n%s\nSell %d Fangs\nStack %d" % [data.name, str(data.cat).to_upper(), data.tip, int(data.sell), int(PackHub.hub().slots[cursor].count)]
	status.text = "FANGS %d%s" % [PackHub.hub().fangs, "   FANG SHOP" if trade else ""]
	var view := get_viewport().get_visible_rect().size
	if view.x < 8.0:
		view = Vector2(480, 854) if RunState.portrait else Vector2(480, 270)
	layout_for(view)
	_rebuild_trade()


func _rebuild_trade() -> void:
	if not trade:
		shop_sig = ""
		return
	var pack := PackHub.hub()
	var sig := "%d|%d|%d|%d|%s|%s|%s|%s" % [shop_tab, shop_cursor, pack.fangs, RunState.bonus_hearts, str(RunState.fang_magnet), str(RunState.second_wind), str(continue_focus), str(stage_clear)]
	if sig == shop_sig and shop_panel.get_child_count() > 0:
		return
	shop_sig = sig
	for child in shop_panel.get_children():
		child.queue_free()
	var portrait := shop_panel.size.y > 300.0
	var title := Label.new()
	title.text = "FANG SHOP"
	title.position = Vector2(28, 4)
	title.size = Vector2(140, 16)
	GameFont.paint_ui(title, 12, true)
	title.add_theme_color_override("font_color", Color("ffe08a"))
	shop_panel.add_child(title)
	var fang_icon := TextureRect.new()
	fang_icon.texture = load("res://assets/ui/inventory/currency_icon.png")
	fang_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fang_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fang_icon.position = Vector2(6, 4)
	fang_icon.size = Vector2(18, 18)
	fang_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shop_panel.add_child(fang_icon)
	var fangs := Label.new()
	fangs.text = "FANGS %d" % pack.fangs
	fangs.position = Vector2(shop_panel.size.x - 92.0, 4)
	fangs.size = Vector2(86, 16)
	fangs.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	GameFont.paint_ui(fangs, 10)
	fangs.add_theme_color_override("font_color", Color("ffe08a"))
	shop_panel.add_child(fangs)
	var flavor := Label.new()
	flavor.text = "THE FIRE TAKES FANGS."
	flavor.position = Vector2(6, 22)
	flavor.size = Vector2(shop_panel.size.x - 12.0, 14)
	GameFont.paint_ui(flavor, 10)
	flavor.add_theme_color_override("font_color", Color("d8c4a0"))
	shop_panel.add_child(flavor)
	var tab_names := ["RESTOCK", "GEAR", "CHARMS", "MOUNTS"]
	var tab_w := (shop_panel.size.x - 16.0) / float(tab_names.size())
	for i in tab_names.size():
		var tab := Button.new()
		tab.text = tab_names[i]
		tab.position = Vector2(6 + i * tab_w, 38)
		tab.size = Vector2(tab_w - 4.0, 22 if not portrait else 32)
		tab.focus_mode = Control.FOCUS_NONE
		GameFont.paint_ui(tab, 8, true)
		if i == shop_tab:
			tab.modulate = Color(1.15, 1.05, 0.7)
		var tab_i := i
		tab.pressed.connect(func() -> void:
			shop_tab = tab_i
			shop_cursor = 0
			continue_focus = false
			shop_sig = ""
			AudioHub.play_sfx("inv_hover.ogg", -6.0, 0.98, 1.02)
		)
		shop_panel.add_child(tab)
	var offers := pack.shop_offers(PackHub.SHOP_TABS[shop_tab])
	var row_h := 36.0 if portrait else 22.0
	var row_y := 62.0 if not portrait else 76.0
	var row_gap := 4.0 if portrait else 1.0
	var icon_s := 20.0 if portrait else 18.0
	for i in offers.size():
		var offer: Dictionary = offers[i]
		var row := Button.new()
		row.position = Vector2(6, row_y + i * (row_h + row_gap))
		row.size = Vector2(shop_panel.size.x - 12.0, row_h)
		row.focus_mode = Control.FOCUS_NONE
		row.clip_contents = true
		var block := pack.offer_block(offer)
		var price := pack.offer_cost(offer)
		var label := pack.offer_name(offer)
		if int(offer.get("count", 1)) > 1:
			label += " x%d" % int(offer.count)
		if block != "":
			row.text = "    %s   %s" % [label, block]
			row.modulate = Color(0.62, 0.58, 0.52)
		else:
			row.text = "    %s   %d" % [label, price]
		if i == shop_cursor and not continue_focus:
			row.modulate = Color(1.2, 1.1, 0.75) if block == "" else Color(0.85, 0.78, 0.55)
		GameFont.paint_ui(row, 10)
		var icon := TextureRect.new()
		icon.texture = load(pack.offer_icon(offer))
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.position = Vector2(4, (row_h - icon_s) * 0.5)
		icon.size = Vector2(icon_s, icon_s)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
		var offer_copy: Dictionary = offer
		var row_i := i
		row.pressed.connect(func() -> void:
			shop_cursor = row_i
			continue_focus = false
			if pack.buy_offer(offer_copy):
				AudioHub.play_sfx("ui_confirm.ogg", -2.0, 1.0, 1.0)
				AudioHub.play_sfx("fang_coin_pickup.ogg", -3.0, 0.96, 1.04)
			else:
				AudioHub.play_sfx("inv_drop_swap.ogg", -4.0, 0.9, 1.0)
			shop_sig = ""
		)
		shop_panel.add_child(row)
	if stage_clear:
		var cont := Button.new()
		cont.text = "CONTINUE"
		cont.position = Vector2(6, shop_panel.size.y - (40.0 if portrait else 28.0))
		cont.size = Vector2(shop_panel.size.x - 12.0, 34.0 if portrait else 22.0)
		cont.focus_mode = Control.FOCUS_NONE
		GameFont.paint_ui(cont, 11, true)
		if continue_focus:
			cont.modulate = Color(1.2, 1.1, 0.7)
		cont.pressed.connect(_finish_stage_shop)
		shop_panel.add_child(cont)


func _label(at: Vector2, size: Vector2, font: int) -> Label:
	var label := Label.new()
	label.position = at
	label.size = size
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	GameFont.paint_ui(label, font)
	label.add_theme_color_override("font_color", Color("fff6e4"))
	root.add_child(label)
	return label


func _action(text: String, at: Vector2, cb: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.position = at
	button.size = Vector2(44, 18)
	GameFont.paint_ui(button, 8)
	button.pressed.connect(cb)
	root.add_child(button)
	action_buttons.append(button)
