class_name Bat
extends Critter

var home: Vector2
var clock: float = 0.0


func _ready() -> void:
	if ResourceLoader.exists("res://assets/sprites/enemies_anim/cave_bat_anim.png"):
		build_sheet("res://assets/sprites/enemies_anim/cave_bat_anim.png", Vector2(200, 148), 4, 8.0, 0.18, Vector2(20, 14), 1, 1)
	else:
		build_sheet("res://assets/sprites/enemies/cave_bat.png", Vector2(144, 96), 2, 8.0, 0.25, Vector2(20, 14), 1, 1)
	collision_mask = 0
	super()
	home = global_position
	if anim:
		anim.position = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if dead:
		return
	clock += delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player and absf(player.global_position.x - home.x) < 120.0:
		if clock < 0.05 or fmod(clock, 2.2) < delta:
			AudioHub.play_sfx("enemy_bat_screech.ogg", -7.0, 0.96, 1.08)
		global_position.x = home.x + sin(clock * 2.2) * 36.0
		global_position.y = home.y + sin(clock * 4.0) * 16.0
	else:
		global_position = home
	try_spit(delta, 140.0, 92.0, Color("7ad8ff"))
