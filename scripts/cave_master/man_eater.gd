class_name ManEater
extends Critter

signal defeated

var lash: float = 0.0


func _ready() -> void:
	build_critter("res://assets/placeholders/maneater.png", Vector2(48, 40), 8, 1)
	super()
	health.depleted.connect(_announce)


func _physics_process(delta: float) -> void:
	if dead:
		return
	lash -= delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		facing = 1 if player.global_position.x >= global_position.x else -1
		sprite.flip_h = facing < 0
	var striking := lash < 0.28
	contact.monitoring = striking
	sprite.modulate = Color(1, 0.55, 0.45) if striking else Color.WHITE
	if lash <= 0.0:
		lash = 1.6
		if player and absf(player.global_position.x - global_position.x) < 70.0:
			contact.position.x = 18 * facing


func _announce() -> void:
	defeated.emit()
