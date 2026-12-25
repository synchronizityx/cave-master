class_name Snake
extends Critter

var strike: float = 0.0


func _ready() -> void:
	build_critter("res://assets/placeholders/snake.png", Vector2(24, 12), 2, 1)
	super()


func _physics_process(delta: float) -> void:
	if dead:
		return
	apply_gravity(delta)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	velocity.x = 0.0
	if player and absf(player.global_position.x - global_position.x) < 46.0:
		strike -= delta
		facing = 1 if player.global_position.x >= global_position.x else -1
		sprite.flip_h = facing < 0
		if strike <= 0.0:
			velocity.x = 90.0 * float(facing)
			strike = 0.7
			sprite.modulate = Color(1, 0.5, 0.4)
		else:
			sprite.modulate = Color.WHITE
	move_and_slide()
