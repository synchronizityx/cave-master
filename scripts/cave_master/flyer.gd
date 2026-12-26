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
var rest_time: float = 0.0
var recalling: bool = false
var _ray: PhysicsRayQueryParameters2D


func launch(dir: int, speed: float, lift: float) -> void:
	velocity = Vector2(speed * float(dir), lift)
	_build(dir)


func _build(dir: int) -> void:
	if (kind == "club" or kind == "axe") and ResourceLoader.exists(texture_path):
		var sheet := load(texture_path) as Texture2D
		if sheet and sheet.get_width() >= 256:
			var spin := AnimatedSprite2D.new()
			spin.name = "Spin"
			var frames := SpriteFrames.new()
			frames.add_animation("spin")
			frames.set_animation_speed("spin", 14.0)
			frames.set_animation_loop("spin", true)
			for i in 4:
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2(i * 64, 0, 64, 64)
				frames.add_frame("spin", atlas)
			spin.sprite_frames = frames
			spin.scale = Vector2(0.42, 0.42)
			spin.flip_h = dir < 0
			spin.play("spin")
			add_child(spin)
		else:
			var club := Sprite2D.new()
			club.texture = sheet
			club.scale = Vector2(0.55, 0.55)
			club.flip_h = dir < 0
			add_child(club)
	else:
		var sprite := Sprite2D.new()
		sprite.texture = load(texture_path)
		sprite.flip_h = dir < 0
		if sprite.texture:
			var tex := sprite.texture.get_size()
			if kind == "spear" and tex.x > 0.0:
				sprite.scale = Vector2(28.0 / tex.x, 10.0 / tex.y)
			elif kind == "arrow" and tex.x > 0.0:
				sprite.scale = Vector2(22.0 / tex.x, 8.0 / tex.y)
			elif kind == "knife" and tex.x > 0.0:
				sprite.scale = Vector2(20.0 / tex.x, 8.0 / tex.y)
			elif kind == "sling" and tex.x > 0.0:
				sprite.scale = Vector2(10.0 / tex.x, 10.0 / tex.y)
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
	if recoverable:
		add_to_group("recoverable_throw")


func _physics_process(delta: float) -> void:
	if recalling:
		_tick_recall(delta)
		return
	if landed:
		rest_time += delta
		_glint()
		_try_reclaim()
		if recoverable and (rest_time >= 3.5 or global_position.y > 860.0 or not _on_screen()):
			begin_recall()
		return
	if kind == "club" or kind == "axe" or kind == "sling":
		velocity.y += 576.0 * delta
	position += velocity * delta
	if kind == "arrow" or kind == "spear":
		_try_zip_anchor()
	if kind != "spear" and kind != "arrow" and kind != "knife" and get_node_or_null("Spin") == null:
		rotation += 7.2 * delta * signf(velocity.x)
	life -= delta
	if _land_on_floor() or life <= 0.0:
		if life <= 0.0:
			_snap_to_floor()
		_land()
	elif global_position.y > 900.0:
		if recoverable:
			begin_recall()
		else:
			_snap_to_floor()
			_land()


func _land_on_floor() -> bool:
	if velocity.y < 0.0:
		return false
	var hit := _floor_below(maxf(10.0, velocity.y * get_physics_process_delta_time() + 10.0))
	if hit.is_empty():
		return false
	global_position.y = float(hit.position.y) - 2.0
	return true


func _snap_to_floor() -> void:
	var hit := _floor_below(720.0)
	if hit.is_empty():
		hit = _floor_above(240.0)
	if not hit.is_empty():
		global_position.y = float(hit.position.y) - 2.0


func _floor_below(reach: float) -> Dictionary:
	var space := get_world_2d().direct_space_state
	if _ray == null:
		_ray = PhysicsRayQueryParameters2D.new()
		_ray.collision_mask = 1
	_ray.from = global_position + Vector2(0, -6)
	_ray.to = global_position + Vector2(0, reach)
	return space.intersect_ray(_ray)


func _floor_above(reach: float) -> Dictionary:
	var space := get_world_2d().direct_space_state
	if _ray == null:
		_ray = PhysicsRayQueryParameters2D.new()
		_ray.collision_mask = 1
	_ray.from = global_position
	_ray.to = global_position + Vector2(0, -reach)
	return space.intersect_ray(_ray)


func _on_struck() -> void:
	AudioHub.play_hit()
	if kind == "spear" and pierce > 0:
		pierce -= 1
		if pierce <= 0:
			queue_free()
	elif kind == "arrow" or kind == "knife" or kind == "sling":
		queue_free()
	else:
		_land()


func _land() -> void:
	if landed:
		return
	landed = true
	velocity = Vector2.ZERO
	rotation = 0.0
	var spin := get_node_or_null("Spin") as AnimatedSprite2D
	if spin:
		spin.stop()
		spin.frame = 0
	if hitbox:
		hitbox.monitoring = false
	if not recoverable:
		queue_free()


func _try_reclaim() -> void:
	var player := get_tree().get_first_node_in_group("player") as Pauj
	if player == null:
		return
	if global_position.distance_to(player.global_position) < 44.0:
		player.reclaim_club()
		AudioHub.play_pickup("club")
		queue_free()


func begin_recall() -> void:
	if not recoverable or recalling:
		return
	recalling = true
	landed = true
	var spin := get_node_or_null("Spin") as AnimatedSprite2D
	if spin:
		spin.stop()
		spin.frame = 0


func _try_zip_anchor() -> void:
	for node in get_tree().get_nodes_in_group("zip_anchor"):
		if node is Node2D and global_position.distance_to((node as Node2D).global_position) < 18.0:
			var stage := get_parent()
			var from := global_position
			var to := from + Vector2(signf(velocity.x) * 160.0, 36.0)
			EnvMech.deploy_zip(stage, from, to)
			queue_free()
			return


func _tick_recall(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Pauj
	if player == null:
		queue_free()
		return
	global_position = global_position.move_toward(player.global_position + Vector2(0, -12), 280.0 * delta)
	if global_position.distance_to(player.global_position) < 18.0:
		player.reclaim_club()
		AudioHub.play_pickup("club")
		queue_free()


func _glint() -> void:
	var pulse := 0.85 + 0.15 * sin(Time.get_ticks_msec() * 0.008)
	modulate = Color(pulse, pulse, 0.75 + 0.2 * pulse)


func _on_screen() -> bool:
	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return true
	var view := get_viewport().get_visible_rect().size
	var center := cam.get_screen_center_position()
	return absf(global_position.x - center.x) < view.x and absf(global_position.y - center.y) < view.y + 80.0
