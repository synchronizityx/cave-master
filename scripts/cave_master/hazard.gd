class_name Hazard
extends Area2D

## Spikes, swinging logs, geysers, and other contact dangers.

var damage: int = 1
var instant: bool = false
var timed: bool = false
var clock: float = 0.0
var sprite: Sprite2D


func setup(size: Vector2, hit_damage: int, kill: bool, color: Color, texture_path: String = "") -> void:
	damage = hit_damage
	instant = kill
	add_to_group("hazard")
	collision_layer = 256
	collision_mask = 2
	monitoring = true
	monitorable = false
	var inset := Vector2(size.x * 0.78, size.y * 0.70)
	if texture_path.ends_with("lava_geyser.png"):
		inset = Vector2(size.x * 0.50, size.y * 0.85)
		timed = true
	elif texture_path.ends_with("bone_spikes.png"):
		inset = Vector2(size.x * 0.82, size.y * 0.65)
	elif texture_path.ends_with("crystal_hazard.png"):
		inset = Vector2(size.x * 0.70, size.y * 0.72)
	elif texture_path.ends_with("swinging_log.png") or texture_path.ends_with("spiked_swinging_log.png"):
		inset = Vector2(size.x * 0.72, size.y * 0.52)
	elif texture_path.ends_with("spike_pit.png") or texture_path.ends_with("ice_spikes.png"):
		inset = Vector2(size.x * 0.74, size.y * 0.58)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = inset
	shape.shape = rect
	# Keep the forgiving hitbox seated on the same surface as the art.
	shape.position = Vector2(0, (size.y - inset.y) * 0.5)
	add_child(shape)
	var poly := Polygon2D.new()
	var half := size * 0.5
	poly.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	poly.color = color
	poly.visible = false
	add_child(poly)
	if texture_path != "" and ResourceLoader.exists(texture_path):
		sprite = Sprite2D.new()
		sprite.texture = load(texture_path)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if sprite.texture:
			var tex_size := sprite.texture.get_size()
			if tex_size.x > 0.0 and tex_size.y > 0.0:
				sprite.scale = Vector2(size.x / tex_size.x, size.y / tex_size.y)
		add_child(sprite)
		poly.visible = false
	body_entered.connect(_on_body)


func _physics_process(delta: float) -> void:
	if not timed:
		return
	clock += delta
	var live := fmod(clock, 2.2) < 0.9
	monitoring = live
	if sprite:
		sprite.modulate = Color.WHITE if live else Color(0.55, 0.35, 0.3, 0.85)


func _on_body(body: Node) -> void:
	if not (body is Pauj):
		return
	var pauj := body as Pauj
	if instant:
		pauj.kill()
	elif pauj.hurtbox.receive_hit(damage, Vector2(-40 * pauj.facing, -80)):
		pass
