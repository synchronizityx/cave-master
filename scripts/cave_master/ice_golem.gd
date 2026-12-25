class_name IceGolem
extends Critter

signal defeated

var slam: float = 0.0


func _ready() -> void:
	build_actor("res://assets/sprites/enemies/ice_golem.png", Vector2(38, 58), 10, 1, 1, Vector2.ZERO, 0.33)
	super()
	health.depleted.connect(func() -> void: defeated.emit())
	var contact_shape := contact.get_child(0) as CollisionShape2D
	(contact_shape.shape as RectangleShape2D).size = Vector2(28, 28)
	contact.monitoring = false


func _physics_process(delta: float) -> void:
	if dead:
		return
	apply_gravity(delta)
	slam -= delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	velocity.x = 0.0
	contact.monitoring = false
	if player:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
		if absf(player.global_position.x - global_position.x) < 150.0:
			velocity.x = 28.0 * float(facing)
		if slam < 0.35 and absf(player.global_position.x - global_position.x) < 48.0:
			contact.monitoring = true
			contact.position = Vector2(22 * facing, -26)
			flash(Color(0.7, 0.9, 1.0))
		else:
			flash(Color.WHITE)
		if slam <= 0.0:
			slam = 1.5
			AudioHub.play_sfx("enemy_ice_golem.ogg", -4.0, 0.94, 1.04)
	try_spit(delta, 180.0, 82.0, Color("b8f4ff"))
	move_and_slide()
