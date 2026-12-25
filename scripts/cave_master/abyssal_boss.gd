class_name AbyssalBoss
extends Critter

signal defeated

var tell: float = 0.0
var phase: int = 0


func _ready() -> void:
	build_actor("res://assets/sprites/enemies/abyssal_boss.png", Vector2(46, 78), 22, 1, 1, Vector2.ZERO, 0.40)
	super()
	health.depleted.connect(func() -> void: defeated.emit())
	health.changed.connect(_on_health)
	var contact_shape := contact.get_child(0) as CollisionShape2D
	(contact_shape.shape as RectangleShape2D).size = Vector2(36, 36)
	contact.monitoring = false
	AudioHub.play_sfx("enemy_boss_roar.ogg", -1.0, 0.96, 1.02)


func _on_health(current: int, maximum: int) -> void:
	if current <= maximum / 2:
		phase = 1


func _physics_process(delta: float) -> void:
	if dead:
		return
	apply_gravity(delta)
	tell -= delta
	var player := get_tree().get_first_node_in_group("player") as Pauj
	velocity.x = 0.0
	contact.monitoring = false
	if player:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
		var windup := 0.55 if phase == 0 else 0.32
		var recover := 1.7 if phase == 0 else 1.15
		if tell > windup:
			flash(Color(0.75, 0.45, 1.0))
			velocity.x = (22.0 if phase == 0 else 38.0) * float(facing)
		elif tell > 0.0:
			flash(Color(1.0, 0.85, 0.35))
		else:
			contact.monitoring = true
			contact.position = Vector2(28 * facing, -42)
			flash(Color(1.0, 0.4, 0.55))
			if phase == 1 and player.global_position.distance_to(global_position) < 80.0:
				player.hurtbox.receive_hit(1, Vector2(-90 * facing, -70))
			tell = recover
	try_spit(delta, 240.0, 90.0 if phase == 0 else 108.0, Color("c48cff"))
	move_and_slide()
