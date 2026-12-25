class_name TouchPad
extends CanvasLayer

## Portrait uses one thumb. Landscape keeps a two-thumb pad. Hidden on desktop.

signal layout_toggled

var root: Control
var visible_pad: bool = false
var hint: Label
var ring: ColorRect
var toggle: Button
var finger: int = -1
var origin: Vector2 = Vector2.ZERO
var last: Vector2 = Vector2.ZERO
var down_msec: int = 0
var last_tap_msec: int = 0
var dragged: bool = false
var long_fired: bool = false


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	hint = Label.new()
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color("fff6e4"))
	hint.add_theme_color_override("font_outline_color", Color("1a100c"))
	hint.add_theme_constant_override("outline_size", 2)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hint)
	ring = ColorRect.new()
	ring.color = Color(0.95, 0.86, 0.55, 0.28)
	ring.size = Vector2(54, 54)
	ring.visible = false
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ring)
	toggle = Button.new()
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.add_theme_font_size_override("font_size", 10)
	toggle.pressed.connect(func() -> void: layout_toggled.emit())
	root.add_child(toggle)
	_rebuild()
	set_pad_visible(false)


func set_pad_visible(on: bool) -> void:
	visible_pad = on
	root.visible = on
	_rebuild()


func wants_pad() -> bool:
	if OS.has_feature("mobile"):
		return true
	if OS.has_feature("web"):
		return DisplayServer.is_touchscreen_available()
	return DisplayServer.is_touchscreen_available()


func refresh_layout() -> void:
	_clear_actions()
	_rebuild()


func _rebuild() -> void:
	for child in root.get_children():
		if child is Button and child != toggle:
			child.queue_free()
	var view := get_viewport().get_visible_rect().size
	toggle.visible = false
	toggle.text = "LANDSCAPE" if RunState.portrait else "PORTRAIT"
	toggle.position = Vector2(view.x - 92.0, 32.0)
	toggle.size = Vector2(84, 22)
	if RunState.portrait:
		hint.text = "ONE THUMB\nDrag move   Up jump   Down duck\nTap hit   Double tap throw   Hold pack"
		hint.position = Vector2(24, view.y - 168.0)
		hint.size = Vector2(view.x - 48.0, 56)
		hint.visible = visible_pad
	else:
		hint.visible = false
		_button("◀", Vector2(8, view.y - 56.0), Vector2(48, 46), "move_left")
		_button("▶", Vector2(60, view.y - 56.0), Vector2(48, 46), "move_right")
		_button("▼", Vector2(34, view.y - 106.0), Vector2(48, 42), "duck")
		_button("JUMP", Vector2(view.x - 212.0, view.y - 56.0), Vector2(50, 46), "jump")
		_button("HIT", Vector2(view.x - 158.0, view.y - 56.0), Vector2(50, 46), "attack")
		_button("THROW", Vector2(view.x - 104.0, view.y - 56.0), Vector2(48, 46), "throw_club")
		_button("PACK", Vector2(view.x - 52.0, view.y - 56.0), Vector2(44, 46), "inventory")
		_button("SPEAR", Vector2(view.x - 158.0, view.y - 106.0), Vector2(50, 42), "throw_arrow")
		_button("BREATH", Vector2(view.x - 104.0, view.y - 106.0), Vector2(48, 42), "lava")
		_button("USE", Vector2(view.x - 52.0, view.y - 106.0), Vector2(44, 42), "interact")


func _input(event: InputEvent) -> void:
	if not visible_pad or not RunState.portrait:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_press(touch.index, touch.position)
		elif touch.index == finger:
			_release()
	elif event is InputEventScreenDrag and (event as InputEventScreenDrag).index == finger:
		_drag((event as InputEventScreenDrag).position)
	elif event is InputEventMouseButton and DisplayServer.is_touchscreen_available():
		var mouse := event as InputEventMouseButton
		if mouse.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse.pressed:
			_press(0, mouse.position)
		elif finger == 0:
			_release()
	elif event is InputEventMouseMotion and finger == 0 and DisplayServer.is_touchscreen_available():
		_drag((event as InputEventMouseMotion).position)


func _process(_delta: float) -> void:
	if finger < 0 or long_fired or not RunState.portrait:
		return
	if Time.get_ticks_msec() - down_msec >= 480 and not dragged:
		long_fired = true
		Input.action_press("inventory")
		Input.action_release("inventory")


func _press(index: int, at: Vector2) -> void:
	var view := get_viewport().get_visible_rect().size
	if at.y < view.y * 0.42:
		return
	if toggle.get_global_rect().has_point(at):
		return
	finger = index
	origin = at
	last = at
	down_msec = Time.get_ticks_msec()
	dragged = false
	long_fired = false
	ring.visible = true
	ring.position = at - ring.size * 0.5


func _drag(at: Vector2) -> void:
	last = at
	ring.position = at - ring.size * 0.5
	var delta := at - origin
	if delta.length() > 12.0:
		dragged = true
	_clear_actions()
	if delta.x > 16.0:
		Input.action_press("move_right")
		if delta.x > 52.0:
			Input.action_press("sprint")
	elif delta.x < -16.0:
		Input.action_press("move_left")
		if delta.x < -52.0:
			Input.action_press("sprint")
	if delta.y < -24.0:
		Input.action_press("jump")
	elif delta.y > 24.0:
		Input.action_press("duck")


func _release() -> void:
	var held := Time.get_ticks_msec() - down_msec
	var moved := last.distance_to(origin)
	_clear_actions()
	ring.visible = false
	if not long_fired and not dragged and held < 240 and moved < 14.0:
		var now := Time.get_ticks_msec()
		if now - last_tap_msec <= 280:
			Input.action_press("throw_club")
			Input.action_release("throw_club")
			last_tap_msec = 0
		else:
			Input.action_press("attack")
			Input.action_release("attack")
			last_tap_msec = now
	finger = -1
	dragged = false
	long_fired = false


func _clear_actions() -> void:
	for action in ["move_left", "move_right", "jump", "duck", "sprint"]:
		Input.action_release(action)


func _button(text: String, at: Vector2, size: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = text
	button.position = at
	button.size = size
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 10)
	button.add_theme_color_override("font_color", Color("fff6e4"))
	button.add_theme_color_override("font_pressed_color", Color("1a100c"))
	var idle := StyleBoxFlat.new()
	idle.bg_color = Color(0.08, 0.06, 0.05, 0.62)
	idle.border_color = Color("f4efe4")
	idle.set_border_width_all(1)
	var pressed := idle.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.92, 0.82, 0.55, 0.88)
	button.add_theme_stylebox_override("normal", idle)
	button.add_theme_stylebox_override("hover", idle)
	button.add_theme_stylebox_override("pressed", pressed)
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))
	root.add_child(button)
