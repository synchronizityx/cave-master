class_name InventoryUI
extends CanvasLayer

## 38-slot pack overlay and campfire trade.

var open: bool = false
var trade: bool = false
var drag_from: int = -1
var cursor: int = 0
var slots_ui: Array[TextureRect] = []
var icons: Array[TextureRect] = []
var counts: Array[Label] = []
var tooltip: Label
var status: Label
var root: Control
var trade_box: VBoxContainer
var just_opened: bool = false
var action_buttons: Array[Button] = []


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
	_action("SELL", Vector2(326, 128), func() -> void: PackHub.hub().sell_slot(cursor))
	_action("DROP", Vector2(370, 128), func() -> void: PackHub.hub().discard_slot(cursor))
	_action("SORT", Vector2(414, 128), func() -> void: PackHub.hub().auto_sort())
	_action("CLOSE", Vector2(414, 150), func() -> void: set_open(false))
	trade_box = VBoxContainer.new()
	trade_box.position = Vector2(214, 172)
	trade_box.size = Vector2(250, 90)
	trade_box.visible = false
	root.add_child(trade_box)
	PackHub.hub().changed.connect(_refresh)
	_refresh()


func set_open(on: bool, as_trade: bool = false) -> void:
	open = on
	trade = as_trade and on
	just_opened = on
	root.visible = on
	trade_box.visible = trade
	get_tree().paused = on
	if on:
		AudioHub.duck_story(true)
		AudioHub.play_sfx("inv_open.ogg", -2.0, 1.0, 1.0)
		_refresh()
	else:
		AudioHub.duck_story(false)
		AudioHub.play_sfx("inv_close.ogg", -2.0, 1.0, 1.0)
		drag_from = -1


func toggle() -> void:
	set_open(not open, false)


func _build_grid() -> void:
	for i in PackHub.hub().SLOTS:
		var slot := TextureRect.new()
		slot.texture = load("res://assets/ui/inventory/slot_quickslot.png" if i >= PackHub.hub().PACK else "res://assets/ui/inventory/slot_empty.png")
		slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.position = slot.position + Vector2(3, 3)
		icon.size = Vector2(22, 22)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(icon)
		icons.append(icon)
		var count := Label.new()
		count.position = slot.position + Vector2(12, 16)
		count.add_theme_font_size_override("font_size", 8)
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


func _process(_delta: float) -> void:
	if not open:
		return
	if just_opened:
		just_opened = false
		_refresh()
		return
	if Input.is_action_just_pressed("inventory") or Input.is_action_just_pressed("pause") or Input.is_action_just_pressed("save_exit"):
		set_open(false)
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
	status.text = "FANGS %d%s" % [PackHub.hub().fangs, "   CAMPFIRE TRADE" if trade else ""]
	_rebuild_trade()


func _rebuild_trade() -> void:
	for child in trade_box.get_children():
		child.queue_free()
	if not trade:
		return
	for offer in PackHub.hub().SHOP:
		var row := Button.new()
		var item_id := str(offer.id)
		var cost := int(offer.cost)
		var count := int(offer.get("count", 1))
		row.text = "%s  %d" % [PackHub.hub().info(item_id).name, cost]
		row.add_theme_font_size_override("font_size", 8)
		row.pressed.connect(func() -> void: PackHub.hub().buy(item_id, cost, count))
		trade_box.add_child(row)


func _label(at: Vector2, size: Vector2, font: int) -> Label:
	var label := Label.new()
	label.position = at
	label.size = size
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font)
	label.add_theme_color_override("font_color", Color("fff6e4"))
	root.add_child(label)
	return label


func _action(text: String, at: Vector2, cb: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.position = at
	button.size = Vector2(44, 18)
	button.add_theme_font_size_override("font_size", 8)
	button.pressed.connect(cb)
	root.add_child(button)
	action_buttons.append(button)
