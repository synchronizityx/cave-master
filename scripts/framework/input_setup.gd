extends Node

## Keyboard map for Cave Master.


func _ready() -> void:
	_bind("move_left", [KEY_A, KEY_LEFT])
	_bind("move_right", [KEY_D, KEY_RIGHT])
	_bind("jump", [KEY_SPACE, KEY_W, KEY_UP])
	_bind("duck", [KEY_S, KEY_DOWN])
	_bind("sprint", [KEY_SHIFT])
	_bind("attack", [KEY_J, KEY_Z])
	_bind("throw_club", [KEY_K, KEY_X])
	_bind("throw_arrow", [KEY_L])
	_bind("lava", [KEY_U])
	_bind("restart", [KEY_R])
	_bind("mute", [KEY_M])
	_bind("skip", [KEY_SPACE, KEY_ENTER, KEY_J, KEY_Z])


func _bind(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	else:
		InputMap.action_erase_events(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
