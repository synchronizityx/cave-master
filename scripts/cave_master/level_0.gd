class_name Level0
extends LevelStage

## Sunny surface and dino chase. Duck the logs, break the rock, then run.

var dino: Dino
var chase_on: bool = false


func _ready() -> void:
	level_width = 2400.0
	level_height = 270.0
	kill_y = 300.0
	backdrop(Color("e7c98a"))
	solid(0, 220, 2400, 50, Color("c6a15a"))
	paint(0, 214, 2400, 6, Color("d7c07a"))
	solid(-20, 0, 20, 270, Color("8a7040"))
	solid(2400, 0, 20, 270, Color("3a2a22"))
	# Small rocks teach the jump.
	solid(260, 204, 28, 16, Color("8d8474"))
	solid(520, 200, 36, 20, Color("8d8474"))
	# Fallen logs sit at head height. Duck to pass.
	solid(700, 188, 70, 16, Color("6b4424"))
	solid(1680, 188, 80, 16, Color("6b4424"))
	add_smash(Vector2(900, 204), Vector2(22, 22), "res://assets/placeholders/rock.png", ["club", "lava"], Color("8a8478"))
	add_pickup(Vector2(1040, 206), "arrows", 8, "res://assets/placeholders/arrows.png")
	add_smash(Vector2(1180, 196), Vector2(16, 28), "", ["arrow"], Color("6b4424"))
	spawn_pauj(Vector2(48, 219))
	var trigger := Area2D.new()
	trigger.position = Vector2(1280, 200)
	trigger.collision_mask = 2
	trigger.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(24, 40)
	shape.shape = rect
	trigger.add_child(shape)
	trigger.body_entered.connect(_start_chase)
	add_child(trigger)
	dino = Dino.new()
	dino.position = Vector2(-80, 220)
	add_child(dino)
	add_exit(Vector2(2320, 190), Vector2(36, 60), Color("2a1c16"))


func _start_chase(body: Node) -> void:
	if chase_on or not (body is Pauj):
		return
	chase_on = true
	dino.active = true
	dino.global_position = Vector2(pauj.global_position.x - 220.0, 220.0)
