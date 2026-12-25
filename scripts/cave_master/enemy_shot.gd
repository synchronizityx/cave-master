class_name EnemyShot
extends Area2D

## Readable enemy projectile. Slow enough to weave, bright enough to read.

var velocity: Vector2 = Vector2.ZERO
var damage: int = 1
var life: float = 2.4
var tint: Color = Color("f0d48a")
var deflectable: bool = true
var from_player: bool = false


func launch(dir: Vector2, speed: float, shot_tint: Color, shot_damage: int = 1) -> void:
	velocity = dir.normalized() * speed
	tint = shot_tint
	damage = shot_damage
	collision_layer = 1024
	collision_mask = 2 + 4
	monitoring = true
	monitorable = true
	add_to_group("enemy_shot")
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	shape.shape = circle
	add_child(shape)
	var texture := FxKit.shot_tex(tint)
	if texture:
		var art := Sprite2D.new()
		art.texture = texture
		var size := texture.get_size()
		if size.x > 0.0:
			art.scale = Vector2(14.0 / size.x, 14.0 / size.y)
		art.flip_h = velocity.x < 0.0
		add_child(art)
	body_entered.connect(_on_body)
	area_entered.connect(_on_area)


func _physics_process(delta: float) -> void:
	position += velocity * delta
	life -= delta
	rotation = velocity.angle()
	if life <= 0.0:
		queue_free()


func deflect(dir: int) -> void:
	if not deflectable or from_player:
		return
	if RunState.silicon > 0:
		RunState.silicon -= 1
	from_player = true
	collision_mask = 4 + 64
	velocity = Vector2(160.0 * float(dir), -20.0)
	modulate = Color(1.4, 1.2, 0.6)
	var stage := get_parent()
	if stage and stage.has_method("burst"):
		stage.burst(global_position, Color("fff1a8"))
		stage.note_combo(global_position, "DEFLECT")


func _on_body(body: Node) -> void:
	if from_player:
		if body is Critter:
			var foe := body as Critter
			foe.health.damage(damage + 1)
			foe.flash(Color(1.4, 1.2, 0.6))
			GoreEngine.spray(foe.get_parent() if foe.get_parent() else foe, foe.global_position + Vector2(0, -10), Vector2(signf(velocity.x) * 80.0, -40.0), damage + 1)
			queue_free()
		return
	if body is Pauj:
		if RunState.silicon > 0:
			deflect(1 if velocity.x < 0.0 else -1)
			return
		(body as Pauj).hurtbox.receive_hit(damage, Vector2(signf(velocity.x) * 80.0, -50.0))
		queue_free()


func _on_area(area: Area2D) -> void:
	if from_player and area is Hurtbox:
		(area as Hurtbox).receive_hit(damage + 1, Vector2(signf(velocity.x) * 90.0, -40.0))
		queue_free()
