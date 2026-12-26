class_name Snake
extends Critter

var strike: float = 0.0


func _ready() -> void:
	if ResourceLoader.exists("res://assets/sprites/enemies_anim/coiled_viper_anim.png"):
		build_sheet("res://assets/sprites/enemies_anim/coiled_viper_anim.png", Vector2(336, 148), 4, 7.0, 0.16, Vector2(26, 16), 2, 1)
	else:
		build_sheet("res://assets/sprites/enemies/jungle_snake.png", Vector2(184, 104), 2, 6.0, 0.25, Vector2(26, 16), 2, 1)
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
		face_player()
		if strike <= 0.0:
			var pace := 58.0 if has_meta("tutorial") else 72.0
			velocity.x = pace * float(facing)
			strike = 1.15 if has_meta("tutorial") else 0.95
			flash(Color(1, 0.5, 0.4))
			AudioHub.play_sfx("enemy_snake_hiss.ogg", -5.0, 0.94, 1.06)
		else:
			flash(Color.WHITE)
	try_spit(delta, 150.0, 78.0, Color("7dff6a"))
	move_and_slide()
