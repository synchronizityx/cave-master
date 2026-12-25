class_name TouchPad
extends CanvasLayer

## HTML/mobile touch controls. Hidden on the native PC build.

signal context_tapped

const ART := "res://assets/ui/portrait/"

var root: Control
var visible_pad: bool = false
var full_deck: bool = false
var zone: Control
var knob: TextureRect
var pad_base: TextureRect
var finger: int = -1
var origin: Vector2 = Vector2.ZERO
var last: Vector2 = Vector2.ZERO
var down_msec: int = 0
var dragged: bool = false
var holding_run: bool = false
var trade_btn: Button


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	set_pad_visible(false)
	trade_btn = Button.new()
	trade_btn.text = "TRADE"
	trade_btn.visible = false
	trade_btn.focus_mode = Control.FOCUS_NONE
	GameFont.paint_ui(trade_btn, 14, true)
	trade_btn.pressed.connect(_open_trade)
	add_child(trade_btn)


func set_pad_visible(on: bool) -> void:
	visible_pad = on and wants_pad()
	root.visible = visible_pad
	_rebuild()


func wants_pad() -> bool:
	if not OS.has_feature("web") and not OS.has_feature("mobile_tester"):
		return false
	return DisplayServer.is_touchscreen_available() or OS.has_feature("mobile") or RunState.portrait


func refresh_layout() -> void:
	_clear_move()
	_rebuild()


func _rebuild() -> void:
	for child in root.get_children():
		child.queue_free()
	knob = null
	pad_base = null
	zone = null
	if not visible_pad:
		return
	var view := get_viewport().get_visible_rect().size
	if RunState.portrait and not full_deck:
		_simple_portrait(view)
	elif RunState.portrait:
		_full_portrait(view)
	else:
		_landscape(view)


func _simple_portrait(view: Vector2) -> void:
	var deck_top := view.y * 0.54
	zone = Control.new()
	zone.position = Vector2(36, deck_top + 28)
	zone.size = Vector2(view.x - 72, view.y - deck_top - 56)
	zone.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(zone)
	var hint := Label.new()
	hint.text = "HOLD RUN    TAP JUMP / HIT"
	hint.position = Vector2(0, zone.size.y * 0.42)
	hint.size = Vector2(zone.size.x, 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(hint, 12, true)
	hint.add_theme_color_override("font_color", Color("fff6e4"))
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zone.add_child(hint)
	_icon_button("touch_btn_inventory.png", Vector2(16, view.y - 78), Vector2(56, 56), "inventory", 1.0)
	_text_button("CONTROLS", Vector2(view.x - 108, view.y - 70), Vector2(92, 36), func() -> void:
		full_deck = true
		_rebuild()
	)


func _full_portrait(view: Vector2) -> void:
	var s := view.x / 720.0
	_pad(Vector2(62, 841) * s, 256.0 * s)
	_icon_button("touch_btn_autorun.png", Vector2(298, 753) * s, Vector2(96, 96) * s, "auto_run", 1.0)
	_icon_button("touch_btn_jump.png", Vector2(530, 1021) * s, Vector2(150, 150) * s, "jump", 1.0)
	_icon_button("touch_btn_attack.png", Vector2(380, 1091) * s, Vector2(140, 140) * s, "attack", 1.0)
	_icon_button("touch_btn_throw.png", Vector2(530, 861) * s, Vector2(128, 128) * s, "throw_club", 1.0)
	_icon_button("touch_btn_inventory.png", Vector2(380, 941) * s, Vector2(112, 112) * s, "inventory", 1.0)
	_icon_button("touch_btn_pause.png", Vector2(602, 22) * s, Vector2(96, 96) * s, "pause", 0.9)
	_text_button("SIMPLE", Vector2(view.x - 108, view.y - 70), Vector2(92, 36), func() -> void:
		full_deck = false
		_rebuild()
	)


func _landscape(view: Vector2) -> void:
	var s := view.x / 1280.0
	var y0 := view.y - 720.0 * s
	_pad(Vector2(40.0 * s, y0 + 464.0 * s), 220.0 * s)
	_icon_button("touch_btn_autorun.png", Vector2(280.0 * s, y0 + 584.0 * s), Vector2(96, 96) * s, "auto_run", 0.62)
	_icon_button("touch_btn_jump.png", Vector2(1104.0 * s, y0 + 544.0 * s), Vector2(140, 140) * s, "jump", 0.62)
	_icon_button("touch_btn_attack.png", Vector2(964.0 * s, y0 + 548.0 * s), Vector2(128, 128) * s, "attack", 0.62)
	_icon_button("touch_btn_throw.png", Vector2(1112.0 * s, y0 + 416.0 * s), Vector2(116, 116) * s, "throw_club", 0.62)
	_icon_button("touch_btn_inventory.png", Vector2(988.0 * s, y0 + 436.0 * s), Vector2(100, 100) * s, "inventory", 0.62)
	_icon_button("touch_btn_pause.png", Vector2(1184.0 * s, y0 + 56.0 * s), Vector2(72, 72) * s, "pause", 0.62)


func _pad(at: Vector2, size: float) -> void:
	pad_base = _icon("touch_pad_base.png", at, Vector2(size, size), 0.92 if RunState.portrait else 0.62)
	knob = _icon("touch_pad_knob.png", at + Vector2(size, size) * 0.25, Vector2(size, size) * 0.5, 0.95 if RunState.portrait else 0.75)
	pad_base.mouse_filter = Control.MOUSE_FILTER_STOP


func _input(event: InputEvent) -> void:
	if not visible_pad:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_press(touch.index, touch.position)
		elif touch.index == finger:
			_release()
	elif event is InputEventScreenDrag and (event as InputEventScreenDrag).index == finger:
		_drag((event as InputEventScreenDrag).position)
	elif event is InputEventMouseButton and wants_pad():
		var mouse := event as InputEventMouseButton
		if mouse.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse.pressed:
			_press(0, mouse.position)
		elif finger == 0:
			_release()
	elif event is InputEventMouseMotion and finger == 0:
		_drag((event as InputEventMouseMotion).position)


func _process(_delta: float) -> void:
	_sync_trade_button()
	if not holding_run:
		return
	var simple := RunState.portrait and not full_deck
	if simple:
		var go_left := last.x < origin.x - 18.0
		Input.action_press("move_left" if go_left else "move_right")
		Input.action_release("move_right" if go_left else "move_left")
		return
	if pad_base == null:
		return
	var center := pad_base.position + pad_base.size * 0.5
	var dx := last.x - center.x
	if dx < -12.0:
		Input.action_press("move_left")
		Input.action_release("move_right")
	elif dx > 12.0:
		Input.action_press("move_right")
		Input.action_release("move_left")
	else:
		Input.action_release("move_left")
		Input.action_release("move_right")


func _press(index: int, at: Vector2) -> void:
	if _over_button(at):
		return
	var view := get_viewport().get_visible_rect().size
	var on_zone := zone != null and Rect2(zone.position, zone.size).has_point(at)
	var on_pad := pad_base != null and Rect2(pad_base.position, pad_base.size).has_point(at)
	if RunState.portrait and not full_deck and not on_zone:
		return
	if full_deck or not RunState.portrait:
		if not on_pad and not on_zone:
			return
	finger = index
	origin = at
	last = at
	down_msec = Time.get_ticks_msec()
	dragged = false
	holding_run = true
	_move_knob(at)


func _drag(at: Vector2) -> void:
	last = at
	if at.distance_to(origin) > 14.0:
		dragged = true
	_move_knob(at)
	if at.y > origin.y + 28.0:
		Input.action_press("duck")
	else:
		Input.action_release("duck")


func _release() -> void:
	var held := Time.get_ticks_msec() - down_msec
	holding_run = false
	_clear_move()
	if RunState.portrait and not full_deck and not dragged and held < 240:
		context_tapped.emit()
	finger = -1
	dragged = false
	_move_knob(origin)


func _move_knob(at: Vector2) -> void:
	if knob == null or pad_base == null:
		return
	var center := pad_base.position + pad_base.size * 0.5
	var offset := (at - center).limit_length(pad_base.size.x * 0.28)
	knob.position = center + offset - knob.size * 0.5


func _clear_move() -> void:
	holding_run = false
	for action in ["move_left", "move_right", "duck"]:
		Input.action_release(action)


func _over_button(at: Vector2) -> bool:
	if trade_btn and trade_btn.visible and trade_btn.get_global_rect().has_point(at):
		return true
	for child in root.get_children():
		if child is BaseButton and (child as Control).get_global_rect().has_point(at):
			return true
	return false


func _sync_trade_button() -> void:
	if trade_btn == null:
		return
	var pack := PackHub.hub()
	var game := get_parent()
	var pack_open := game != null and game.get("pack_ui") != null and bool(game.get("pack_ui").get("open"))
	var playing := game != null and bool(game.get("playing"))
	var show := visible_pad and playing and pack != null and pack.near_campfire and not RunState.attract and not pack_open
	trade_btn.visible = show
	if not show:
		return
	var view := get_viewport().get_visible_rect().size
	if RunState.portrait:
		trade_btn.size = Vector2(96, 48)
		trade_btn.position = Vector2((view.x - 96.0) * 0.5, view.y - 140.0)
	else:
		trade_btn.size = Vector2(64, 32)
		trade_btn.position = Vector2(view.x - 84.0, view.y - 120.0)


func _open_trade() -> void:
	var game := get_parent()
	if game == null:
		return
	var ui = game.get("pack_ui")
	if ui:
		ui.set_open(true, true)


func _icon(file_name: String, at: Vector2, size: Vector2, alpha: float) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = load(ART + file_name)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.position = at
	rect.size = size
	rect.modulate = Color(1, 1, 1, alpha)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(rect)
	return rect


func _icon_button(file_name: String, at: Vector2, size: Vector2, action: String, alpha: float) -> void:
	var button := TextureButton.new()
	button.texture_normal = load(ART + file_name)
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.position = at
	button.size = size
	button.modulate = Color(1, 1, 1, alpha)
	button.focus_mode = Control.FOCUS_NONE
	if action == "auto_run":
		button.pressed.connect(func() -> void: RunState.auto_run = not RunState.auto_run)
	elif action == "pause":
		button.pressed.connect(func() -> void:
			var game := get_parent()
			if game and game.has_method("_toggle_pause"):
				game.call("_toggle_pause")
			else:
				get_tree().paused = not get_tree().paused
		)
	else:
		button.button_down.connect(func() -> void: Input.action_press(action))
		button.button_up.connect(func() -> void: Input.action_release(action))
	root.add_child(button)


func _text_button(text: String, at: Vector2, size: Vector2, cb: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.position = at
	button.size = size
	button.focus_mode = Control.FOCUS_NONE
	GameFont.paint_ui(button, 11, true)
	button.pressed.connect(cb)
	root.add_child(button)
