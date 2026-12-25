class_name Plant
extends Critter

var snap: float = 0.0


func _ready() -> void:
	if ResourceLoader.exists("res://assets/sprites/enemies_anim/piranha_plant_anim.png"):
		build_sheet("res://assets/sprites/enemies_anim/piranha_plant_anim.png", Vector2(144, 118), 4, 7.0, 0.22, Vector2(22, 32), 3, 1)
	else:
		build_actor("res://assets/sprites/enemies/maneater_plant.png", Vector2(22, 32), 3, 1, 1, Vector2.ZERO, 0.18)
	super()


func _physics_process(delta: float) -> void:
	if dead:
		return
	snap -= delta
	var open := snap < 0.35
	contact.monitoring = open
	flash(Color(1, 0.7, 0.7) if open else Color.WHITE)
	if snap <= 0.0:
		snap = 1.3
		AudioHub.play_sfx("enemy_plant_chomp.ogg", -5.0, 0.94, 1.06)
	try_spit(delta, 130.0, 74.0, Color("d46cff"))
