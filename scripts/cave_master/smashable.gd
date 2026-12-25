class_name Smashable
extends Area2D

## Rock, vine, or thorn wall. accepts lists the hit kinds that break it.

var accepts: Array = ["club"]
var broken: bool = false


func setup(size: Vector2, texture_path: String, kinds: Array, tint: Color) -> void:
	accepts = kinds
	add_to_group("smashable")
	collision_layer = 128
	collision_mask = 0
	monitoring = false
	monitorable = true
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	add_child(shape)
	if texture_path != "":
		var sprite := Sprite2D.new()
		sprite.texture = load(texture_path)
		add_child(sprite)
	else:
		add_child(_quad(size, tint))
	# Solid until broken, so the path stays shut.
	var body := StaticBody2D.new()
	body.name = "Block"
	body.collision_layer = 1
	body.collision_mask = 0
	var body_shape := CollisionShape2D.new()
	var body_rect := RectangleShape2D.new()
	body_rect.size = size
	body_shape.shape = body_rect
	body.add_child(body_shape)
	add_child(body)


func _quad(size: Vector2, color: Color) -> Polygon2D:
	var poly := Polygon2D.new()
	var half := size * 0.5
	poly.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	poly.color = color
	return poly


func smash(kind: String) -> bool:
	if broken or not accepts.has(kind):
		return false
	broken = true
	queue_free()
	return true
