class_name Hazard
extends Area2D

## Spikes, swinging logs, and other contact dangers.

var damage: int = 1
var instant: bool = false


func setup(size: Vector2, hit_damage: int, kill: bool, color: Color) -> void:
	damage = hit_damage
	instant = kill
	collision_layer = 256
	collision_mask = 2
	monitoring = true
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	add_child(shape)
	var poly := Polygon2D.new()
	var half := size * 0.5
	poly.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	poly.color = color
	add_child(poly)
	body_entered.connect(_on_body)


func _on_body(body: Node) -> void:
	if not (body is Pauj):
		return
	var pauj := body as Pauj
	if instant:
		pauj.kill()
	elif pauj.hurtbox.receive_hit(damage, Vector2(-40 * pauj.facing, -80)):
		pass
