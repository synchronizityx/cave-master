extends Node

## Keyboard, mouse, and Xbox map for Cave Master.


func _ready() -> void:
	_bind("move_left", [KEY_A, KEY_LEFT])
	_bind("move_right", [KEY_D, KEY_RIGHT])
	_bind("jump", [KEY_SPACE, KEY_W, KEY_UP])
	_bind("duck", [KEY_S, KEY_DOWN])
	_bind("sprint", [KEY_SHIFT])
	_bind("auto_run", [KEY_R])
	_bind("pause", [KEY_P])
	_bind("save_exit", [KEY_ESCAPE])
	_bind("attack", [KEY_J, KEY_Z])
	_bind("throw_club", [KEY_K, KEY_X])
	_bind("throw_arrow", [KEY_L])
	_bind("lava", [KEY_U])
	_bind("restart", [KEY_0])
	_bind("mute", [KEY_M])
	_bind("skip", [KEY_SPACE, KEY_ENTER, KEY_J, KEY_Z])
	_bind("inventory", [KEY_TAB, KEY_I])
	_bind("interact", [KEY_E, KEY_F])
	_bind("continue_game", [KEY_C])
	_bind("screenshot", [KEY_F12])
	_bind("quick_heal", [KEY_H])
	_bind("cheats", [KEY_F9])
	_bind("stage_select", [KEY_S])
	_bind("confirm", [KEY_ENTER, KEY_SPACE])
	_bind("hotbar_1", [KEY_1])
	_bind("hotbar_2", [KEY_2])
	_bind("hotbar_3", [KEY_3])
	_bind("hotbar_4", [KEY_4])
	_bind("hotbar_5", [KEY_5])
	_bind("hotbar_6", [KEY_6])
	_bind("hotbar_prev", [])
	_bind("hotbar_next", [])
	_mouse("throw_club", MOUSE_BUTTON_RIGHT)
	_joy("move_left", JOY_BUTTON_DPAD_LEFT)
	_joy("move_right", JOY_BUTTON_DPAD_RIGHT)
	_joy("jump", JOY_BUTTON_DPAD_UP)
	_joy("duck", JOY_BUTTON_DPAD_DOWN)
	_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_joy("jump", JOY_BUTTON_A)
	_joy("attack", JOY_BUTTON_X)
	_joy("throw_club", JOY_BUTTON_B)
	_axis("lava", JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_joy("interact", JOY_BUTTON_Y)
	_joy("inventory", JOY_BUTTON_BACK)
	_joy("save_exit", JOY_BUTTON_START)
	_axis("auto_run", JOY_AXIS_TRIGGER_LEFT, 1.0)
	_joy("hotbar_prev", JOY_BUTTON_LEFT_SHOULDER)
	_joy("quick_heal", JOY_BUTTON_RIGHT_SHOULDER)
	_joy("confirm", JOY_BUTTON_A)
	_joy("skip", JOY_BUTTON_A)
	_joy("continue_game", JOY_BUTTON_Y)


func _bind(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	else:
		InputMap.action_erase_events(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)


func _joy(action: String, button: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventJoypadButton.new()
	event.button_index = button
	InputMap.action_add_event(action, event)


func _axis(action: String, axis: int, value: float) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	InputMap.action_add_event(action, event)


func _mouse(action: String, button: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventMouseButton.new()
	event.button_index = button
	InputMap.action_add_event(action, event)
