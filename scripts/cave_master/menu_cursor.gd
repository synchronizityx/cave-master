class_name MenuCursor
extends CanvasLayer

## Destiny-style bone/gold ring cursor for PC and gamepad menus.

var ring: Node2D
var pos: Vector2 = Vector2(240, 135)
var hidden_for_touch: bool = false
var snap_slow: float = 1.0


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	ring = _Ring.new()
	add_child(ring)
	visible = false


func _process(delta: float) -> void:
	var menu_up := _menu_open()
	var touch := OS.has_feature("mobile_tester") or OS.has_feature("web") or hidden_for_touch
	visible = menu_up and not touch and DisplayServer.get_name() != "headless"
	if not visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var mouse := get_viewport().get_mouse_position()
	var view := get_viewport().get_visible_rect().size
	if view.x > 0.0:
		mouse = Vector2(mouse.x / view.x * 480.0, mouse.y / view.y * (854.0 if RunState.portrait else 270.0))
	var stick := Input.get_vector("move_left", "move_right", "jump", "duck")
	if stick.length() > 0.2:
		pos += stick * 140.0 * delta * snap_slow
	else:
		pos = pos.lerp(mouse, 0.45)
	pos.x = clampf(pos.x, 4.0, 476.0)
	pos.y = clampf(pos.y, 4.0, 850.0 if RunState.portrait else 266.0)
	snap_slow = 1.0
	var hover := _hover_target()
	if hover != Vector2.INF:
		pos = pos.lerp(hover, 0.22)
		snap_slow = 0.45
	ring.position = pos
	if Input.is_action_just_pressed("confirm"):
		_click_hover()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		hidden_for_touch = true
	elif event is InputEventMouseButton and not (OS.has_feature("mobile_tester") or OS.has_feature("web")):
		hidden_for_touch = false


func _menu_open() -> bool:
	var tree := get_tree()
	if tree == null:
		return false
	if tree.paused:
		return true
	var game := tree.get_first_node_in_group("game")
	if game == null:
		game = get_parent()
	if game and game.get("title_layer") != null:
		return true
	if game and game.get("tutorial_layer") != null:
		return true
	return false


func _hover_target() -> Vector2:
	var best := Vector2.INF
	var best_d := 28.0
	for node in get_tree().get_nodes_in_group("menu_hot"):
		if node is Control:
			var rect := (node as Control).get_global_rect()
			var center := rect.get_center()
			var d := pos.distance_to(center)
			if d < best_d:
				best_d = d
				best = center
	if best == Vector2.INF:
		for node in _buttons(get_tree().root):
			var rect := node.get_global_rect()
			var center := rect.get_center()
			var d := pos.distance_to(center)
			if d < best_d:
				best_d = d
				best = center
	return best


func _buttons(node: Node) -> Array[Control]:
	var out: Array[Control] = []
	if node is Button or node is TextureRect:
		out.append(node as Control)
	for child in node.get_children():
		out.append_array(_buttons(child))
	return out


func _click_hover() -> void:
	var hover := _hover_target()
	if hover == Vector2.INF:
		return
	for node in _buttons(get_tree().root):
		if node.get_global_rect().has_point(hover) and node is Button and not (node as Button).disabled:
			(node as Button).emit_signal("pressed")
			return


class _Ring extends Node2D:
	func _draw() -> void:
		draw_arc(Vector2.ZERO, 9.0, 0.0, TAU, 28, Color("e8d2a0"), 2.0, true)
		draw_circle(Vector2.ZERO, 2.0, Color("fff4d8"))
