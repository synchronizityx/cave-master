class_name ManEater
extends Critter

signal defeated

var lash: float = 0.0


func _ready() -> void:
	build_actor("res://assets/sprites/enemies/maneater_plant.png", Vector2(48, 56), 8, 1, 1, Vector2.ZERO, 0.36)
	super()
	health.depleted.connect(_announce)
	contact.position = Vector2(20, -34)
	var contact_shape := contact.get_child(0) as CollisionShape2D
	(contact_shape.shape as RectangleShape2D).size = Vector2(34, 32)


func _physics_process(delta: float) -> void:
	if dead:
		return
	lash -= delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
	var striking := lash < 0.28
	contact.monitoring = striking
	flash(Color(1, 0.55, 0.45) if striking else Color.WHITE)
	if lash <= 0.0:
		lash = 1.6
		contact.position.x = 20 * facing
	try_spit(delta, 200.0, 80.0, Color("ff6ad4"))


func _announce() -> void:
	defeated.emit()
