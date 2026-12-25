class_name TimePortal
extends Area2D

## Hidden purple time tear. Four 128px frames, looping.

var rift_id: String = "rift_pyramids"
var sprite: Sprite2D
var clock: float = 0.0
var frame: int = 0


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
	body_entered.connect(_on_body)


func _process(delta: float) -> void:
	clock += delta
	if clock >= 0.11:
		clock = 0.0
		frame = (frame + 1) % 4
		if sprite:
			sprite.region_rect = Rect2(frame * 128, 0, 128, 128)


func _on_body(body: Node) -> void:
	if not (body is Pauj) or RunState.in_rift or RunState.attract:
		return
	var stage := get_parent()
	if stage and "rift_cool" in stage and float(stage.get("rift_cool")) > 0.0:
		return
	if stage and stage.has_method("enter_rift"):
		stage.call_deferred("enter_rift", rift_id, global_position)
