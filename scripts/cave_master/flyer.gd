class_name Flyer
extends Node2D

## Thrown club or arrowhead. A club can be picked back up.

var kind: String = "arrow"
var texture_path: String = ""
var recoverable: bool = false
var velocity: Vector2 = Vector2.ZERO
var landed: bool = false
var life: float = 1.6
var hitbox: Hitbox
var pierce: int = 0


func launch(dir: int, speed: float, lift: float) -> void:
	velocity = Vector2(speed * float(dir), lift)
	_build(dir)


func _build(dir: int) -> void:
	if kind == "club" and ResourceLoader.exists(texture_path):
		var club := Sprite2D.new()
		club.texture = load(texture_path)
		club.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		club.scale = Vector2(0.55, 0.55)
		club.flip_h = dir < 0
		add_child(club)
	else:
		var sprite := Sprite2D.new()
		sprite.texture = load(texture_path)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.flip_h = dir < 0
		if kind == "spear" and sprite.texture:
			sprite.scale = Vector2(0.18, 0.18)
			sprite.rotation = 0.0
		add_child(sprite)
	hitbox = Hitbox.new()
	hitbox.kind = kind
	hitbox.damage = 1
	hitbox.latch_hits = true
	hitbox.knock_sign = dir
	hitbox.collision_layer = 8
	hitbox.collision_mask = 64 + 128 + 1024
	hitbox.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 8)
	shape.shape = rect
	hitbox.add_child(shape)
	add_child(hitbox)
	hitbox.struck.connect(_on_struck)


func _physics_process(delta: float) -> void:
	if landed:
		_try_reclaim()
		return
	if kind == "club":
		velocity.y += 640.0 * delta
	position += velocity * delta
	if kind != "spear":
		rotation += 8.0 * delta * signf(velocity.x)
	life -= delta
	if _blocked() or life <= 0.0 or global_position.y > 900.0:
		_land()


func _blocked() -> bool:
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + Vector2(0, 6), 1)
	return not space.intersect_ray(query).is_empty() and velocity.y >= 0.0


func _on_struck() -> void:
	AudioHub.play_hit()
	if kind == "spear" and pierce > 0:
		pierce -= 1
		if pierce <= 0:
			queue_free()
	elif kind == "arrow":
		queue_free()
	else:
		_land()


func _land() -> void:
	if landed:
		return
	landed = true
	velocity = Vector2.ZERO
	rotation = 0.0
	if hitbox:
		hitbox.monitoring = false
	if not recoverable:
		queue_free()


func _try_reclaim() -> void:
	var player := get_tree().get_first_node_in_group("player") as Pauj
	if player == null:
		return
	if global_position.distance_to(player.global_position) < 22.0:
		player.reclaim_club()
		AudioHub.play_pickup("club")
		queue_free()
