class_name Pickup
extends Area2D

var kind: String = "arrows"
var amount: float = 5.0


func setup(pickup_kind: String, pickup_amount: float, texture_path: String) -> void:
	kind = pickup_kind
	amount = pickup_amount
	collision_layer = 512
	collision_mask = 2
	monitoring = true
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 14)
	shape.shape = rect
	add_child(shape)
	var sprite := Sprite2D.new()
	sprite.texture = load(texture_path)
	add_child(sprite)
	body_entered.connect(_on_body)


func _on_body(body: Node) -> void:
	if not (body is Pauj):
		return
	if kind == "arrows":
		RunState.arrows += int(amount)
	elif kind == "lava":
		RunState.lava += amount
	elif kind == "club":
		(body as Pauj).reclaim_club()
	(body as Pauj).loadout_changed.emit()
	queue_free()
