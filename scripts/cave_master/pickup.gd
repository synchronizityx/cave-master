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
	rect.size = Vector2(22, 18) if pickup_kind == "meat" else Vector2(14, 14)
	shape.shape = rect
	add_child(shape)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = load(texture_path)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if pickup_kind == "meat" and sprite.texture:
		var tex_size := sprite.texture.get_size()
		if tex_size.x > 0.0 and tex_size.y > 0.0:
			sprite.scale = Vector2(24.0 / tex_size.x, 16.0 / tex_size.y)
	add_child(sprite)
	body_entered.connect(_on_body)


func _process(_delta: float) -> void:
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite:
		sprite.position.y = sin(Time.get_ticks_msec() / 180.0) * 2.0


func _on_body(body: Node) -> void:
	if not (body is Pauj):
		return
	if kind == "arrows":
		RunState.arrows += int(amount)
	elif kind == "lava":
		RunState.lava += amount
	elif kind == "club":
		(body as Pauj).reclaim_club()
	elif kind == "meat":
		(body as Pauj).health.heal(2)
	(body as Pauj).loadout_changed.emit()
	queue_free()
