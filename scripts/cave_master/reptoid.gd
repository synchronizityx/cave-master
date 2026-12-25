class_name Reptoid
extends Critter

## Spear warrior. Walks toward Pauj and thrusts on a short tell.

var home_x: float = 0.0
var thrust: float = 0.0


func _ready() -> void:
	build_sheet("res://assets/sprites/enemies/reptoid_warrior.png", Vector2(276, 168), 2, 6.0, 0.32, Vector2(22, 44), 3, 1)
	super()
	home_x = global_position.x
	var contact_shape := contact.get_child(0) as CollisionShape2D
	(contact_shape.shape as RectangleShape2D).size = Vector2(26, 14)
	contact.position = Vector2(26, -24)


func _physics_process(delta: float) -> void:
	if dead:
		return
	apply_gravity(delta)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	velocity.x = 0.0
	contact.monitoring = false
	if player and absf(player.global_position.x - global_position.x) < 160.0:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
		thrust -= delta
		if absf(player.global_position.x - global_position.x) > 36.0:
			velocity.x = 42.0 * float(facing)
		elif thrust <= 0.0:
			contact.monitoring = true
			contact.position = Vector2(26 * facing, -24)
			flash(Color(1, 0.7, 0.45))
			thrust = 0.9
			AudioHub.play_sfx("enemy_reptoid_snarl.ogg", -5.0, 0.94, 1.06)
		else:
			flash(Color.WHITE)
	try_spit(delta, 170.0, 96.0, Color("ffb24a"))
	move_and_slide()
