class_name Bat
extends Critter

var home: Vector2
var clock: float = 0.0


func _ready() -> void:
	build_critter("res://assets/placeholders/bat.png", Vector2(16, 10), 1, 1)
	collision_mask = 0
	super()
	home = global_position


func _physics_process(delta: float) -> void:
	if dead:
		return
	clock += delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and absf(player.global_position.x - home.x) < 120.0:
		global_position.x = home.x + sin(clock * 2.2) * 36.0
		global_position.y = home.y + sin(clock * 4.0) * 16.0
	else:
		global_position = home
