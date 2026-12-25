class_name StageTrap
extends Node2D

## PDF traps and interactables with trimmed opaque hitboxes.

var kind: String = "spike_pit"
var sprite: Sprite2D
var armed: bool = true
var clock: float = 0.0
var stand: float = 0.0
var linked: Node2D
var body: CollisionObject2D


func setup(trap_kind: String, floor_at: Vector2) -> void:
	kind = trap_kind
	position = floor_at
	_art()
	match kind:
		"spike_pit", "ice_spikes", "toxic_brambles", "obsidian_crystals":
			_hazard(Vector2(28, 12), false)
		"hanging_icicles":
			_drop_icicle()
		"crumbling_ledge":
			_crumble()
		"wood_ladder":
			_ladder()
		"stone_lever":
			_lever()
		"rolling_spiked_boulder":
			_roller()
		"insectoid_egg_sac":
			_nest()
		_:
			pass


func _art() -> void:
	var path := "res://assets/sprites/objects/%s.png" % kind
	if not ResourceLoader.exists(path):
		return
	var draw := _draw_size()
	if kind == "rolling_spiked_boulder" and ResourceLoader.exists("res://assets/sprites/enemies_anim/rolling_boulder_anim.png"):
		var spin := AnimatedSprite2D.new()
		var frames := SpriteFrames.new()
		frames.add_animation("roll")
		frames.set_animation_speed("roll", 10.0)
		frames.set_animation_loop("roll", true)
		var sheet := load("res://assets/sprites/enemies_anim/rolling_boulder_anim.png") as Texture2D
		for i in 4:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(i * 128, 0, 128, 96)
			frames.add_frame("roll", atlas)
		spin.sprite_frames = frames
		spin.scale = Vector2(draw.x / 128.0, draw.y / 96.0)
		spin.position = Vector2(0, -draw.y * 0.5)
		spin.play("roll")
		add_child(spin)
		sprite = Sprite2D.new()
		sprite.visible = false
		add_child(sprite)
		return
	sprite = Sprite2D.new()
	sprite.texture = load(path)
	var tex := sprite.texture.get_size()
	if tex.x > 0.0 and tex.y > 0.0:
		sprite.scale = Vector2(draw.x / tex.x, draw.y / tex.y)
	sprite.position = Vector2(0, -draw.y * 0.5)
	if kind == "hanging_icicles" or kind == "hanging_void_lanterns" or kind == "hanging_vines":
		sprite.position = Vector2(0, draw.y * 0.5)
	add_child(sprite)


func _draw_size() -> Vector2:
	match kind:
		"rolling_spiked_boulder":
			return Vector2(28, 26)
		"crumbling_ledge":
			return Vector2(48, 16)
		"wood_ladder":
			return Vector2(18, 56)
		"stone_lever":
			return Vector2(28, 16)
		"hanging_icicles":
			return Vector2(36, 28)
		"insectoid_egg_sac":
			return Vector2(28, 34)
		"spike_pit":
			return Vector2(36, 22)
		_:
			return Vector2(32, 20)


func _hazard(size: Vector2, kill: bool) -> void:
	var zone := Area2D.new()
	zone.collision_layer = 256
	zone.collision_mask = 2
	zone.monitorable = false
	zone.add_to_group("hazard")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = Vector2(0, -size.y * 0.5)
	zone.add_child(shape)
	zone.body_entered.connect(func(node: Node) -> void:
		if node is Pauj:
			(node as Pauj).hurtbox.receive_hit(1 if not kill else 5, Vector2(0, -40))
	)
	add_child(zone)


func _drop_icicle() -> void:
	var zone := Area2D.new()
	zone.collision_mask = 2
	zone.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 70)
	shape.shape = rect
	shape.position = Vector2(0, 36)
	zone.add_child(shape)
	zone.body_entered.connect(func(node: Node) -> void:
		if armed and node is Pauj:
			armed = false
			_hazard(Vector2(16, 18), false)
			var tween := create_tween()
			tween.tween_property(self, "position:y", position.y + 48.0, 0.28)
	)
	add_child(zone)


func _crumble() -> void:
	body = StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(42, 8)
	shape.shape = rect
	shape.position = Vector2(0, -8)
	shape.one_way_collision = true
	body.add_child(shape)
	add_child(body)
	var zone := Area2D.new()
	zone.collision_mask = 2
	zone.monitorable = false
	var stand_shape := CollisionShape2D.new()
	var stand_rect := RectangleShape2D.new()
	stand_rect.size = Vector2(40, 10)
	stand_shape.shape = stand_rect
	stand_shape.position = Vector2(0, -14)
	zone.add_child(stand_shape)
	zone.body_entered.connect(func(node: Node) -> void:
		if node is Pauj:
			stand = 0.55
	)
	add_child(zone)


func _ladder() -> void:
	var zone := Area2D.new()
	zone.name = "Ladder"
	zone.collision_mask = 2
	zone.monitorable = false
	zone.add_to_group("ladder")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 54)
	shape.shape = rect
	shape.position = Vector2(0, -27)
	zone.add_child(shape)
	add_child(zone)


func _lever() -> void:
	var zone := Area2D.new()
	zone.collision_mask = 2
	zone.monitorable = false
	zone.add_to_group("lever")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(22, 16)
	shape.shape = rect
	shape.position = Vector2(0, -8)
	zone.add_child(shape)
	add_child(zone)


func pull() -> void:
	if not armed:
		return
	armed = false
	if sprite:
		sprite.flip_h = true
	if linked:
		linked.visible = true
		if linked is CollisionObject2D:
			(linked as CollisionObject2D).collision_layer = 1
	AudioHub.play_sfx("ui_confirm.ogg", -4.0, 1.0, 1.0)


func _roller() -> void:
	body = CharacterBody2D.new()
	body.collision_layer = 256
	body.collision_mask = 1
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 10.0
	shape.shape = circle
	shape.position = Vector2(0, -10)
	body.add_child(shape)
	add_child(body)
	var zone := Area2D.new()
	zone.collision_layer = 256
	zone.collision_mask = 2
	zone.monitorable = false
	zone.add_to_group("hazard")
	var hit := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(18, 18)
	hit.shape = rect
	hit.position = Vector2(0, -10)
	zone.add_child(hit)
	zone.body_entered.connect(func(node: Node) -> void:
		if node is Pauj:
			(node as Pauj).hurtbox.receive_hit(1, Vector2(-80, -40))
	)
	body.add_child(zone)


func _nest() -> void:
	var hurt := Smashable.new()
	hurt.position = Vector2(0, -16)
	add_child(hurt)
	hurt.setup(Vector2(24, 28), "", ["club", "axe", "obsidian", "lava", "spear"], Color.WHITE)
	hurt.broken_open.connect(func(_kind: String) -> void:
		var stage := get_parent()
		if stage and stage.has_method("drop_fangs"):
			stage.drop_fangs(global_position + Vector2(0, -18), randi_range(20, 40))
		if stage and stage.has_method("burst"):
			stage.burst(global_position, Color("c8a0e0"))
		queue_free()
	)


func _physics_process(delta: float) -> void:
	clock += delta
	if kind == "crumbling_ledge" and stand > 0.0:
		stand -= delta
		if sprite:
			sprite.position.x = sin(clock * 40.0) * 1.2
		if stand <= 0.0 and body:
			body.collision_layer = 0
			var tween := create_tween()
			tween.tween_property(self, "modulate:a", 0.0, 0.25)
			tween.tween_callback(queue_free)
	if kind == "rolling_spiked_boulder" and body is CharacterBody2D:
		var roller := body as CharacterBody2D
		roller.velocity = Vector2(-46.0, 80.0)
		roller.move_and_slide()
		var roller_art := get_child(0) as Node2D
		if roller_art:
			roller_art.rotation -= delta * 3.2
		position.x = roller.global_position.x
		roller.position = Vector2.ZERO
		if position.x < 20.0:
			queue_free()
