class_name TimePortal
extends Area2D

## Hidden purple time tear. Four 128px frames, looping.

var rift_id: String = "rift_pyramids"
var sprite: Sprite2D
var clock: float = 0.0
var frame: int = 0
var rider: Pauj
var prompt: Label


func setup(id: String, at: Vector2) -> void:
	rift_id = id
	position = at
	collision_layer = 0
	collision_mask = 2
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 40)
	shape.shape = rect
	shape.position = Vector2(0, -20)
	add_child(shape)
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/rifts/purple_time_portal.png")
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, 128, 128)
	sprite.scale = Vector2(0.28, 0.28)
	sprite.position = Vector2(0, -18)
	add_child(sprite)
	prompt = Label.new()
	prompt.position = Vector2(-52, -74)
	prompt.size = Vector2(104, 16)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(prompt, 8, true)
	prompt.add_theme_color_override("font_color", Color("f0d8ff"))
	prompt.add_theme_color_override("font_outline_color", Color("1a100c"))
	prompt.add_theme_constant_override("outline_size", 3)
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt.visible = false
	add_child(prompt)
	body_entered.connect(_on_body)
	body_exited.connect(_on_leave)


func _process(delta: float) -> void:
	clock += delta
	if clock >= 0.11:
		clock = 0.0
		frame = (frame + 1) % 4
		if sprite:
			sprite.region_rect = Rect2(frame * 128, 0, 128, 128)
	if prompt:
		var touchy := OS.has_feature("web") or OS.has_feature("mobile_tester")
		prompt.text = "Tap  Enter Rift" if touchy else "E / Y  Enter Rift"
		prompt.visible = rider != null and not RunState.in_rift and not RunState.attract


func _on_body(body: Node) -> void:
	if body is Pauj:
		rider = body as Pauj


func _on_leave(body: Node) -> void:
	if body is Pauj and rider == body:
		rider = null
