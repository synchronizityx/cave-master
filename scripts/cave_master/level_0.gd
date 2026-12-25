class_name Level0
extends LevelStage

## Sunny surface and T-Rex chase. Duck the logs, break the boulder, then run.

const BOULDER := "res://assets/sprites/objects/boulder.png"
const LOG := "res://assets/sprites/objects/fallen_log.png"
const MEAT := "res://assets/sprites/objects/meat_pickup.png"

var dino: Dino
var chase_on: bool = false


func _ready() -> void:
	level_width = 2400.0
	level_height = 270.0
	kill_y = 300.0
	ground_tex = load("res://assets/sprites/objects/stone_platform.png")
	platform_tex = ground_tex
	ground_art_visible = false
	painted_backdrop(
		"res://assets/environments/level0_bg.png",
		"res://assets/environments/level0_fg.png",
		Vector2(0.15, 0.0),
		Vector2(1.15, 1.0),
		Vector2(480, 0),
		Vector2(480, 0)
	)
	solid(0, 220, 2400, 50, Color("c6a15a"))
	solid(-20, 0, 20, 270, Color("8a7040"))
	solid(2400, 0, 20, 270, Color("3a2a22"))
	solid(260, 198, 36, 22, Color("8d8474"), BOULDER)
	solid(520, 194, 42, 26, Color("8d8474"), BOULDER)
	# Log bottoms sit 26 px above the floor so a duck clears them.
	solid(700, 154, 78, 40, Color("6b4424"), LOG)
	solid(1680, 154, 86, 40, Color("6b4424"), LOG)
	add_smash(Vector2(900, 220 - 11), Vector2(28, 22), BOULDER, ["club", "lava"], Color("8a8478"))
	add_pickup(Vector2(1040, 206), "meat", 2, MEAT)
	add_pickup(Vector2(1120, 206), "arrows", 8, "res://assets/world/arrows.png")
	add_smash(Vector2(1180, 220 - 14), Vector2(22, 28), LOG, ["arrow"], Color("6b4424"))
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
	add_exit(Vector2(2320, 188), Vector2(36, 52), Color("2a1c16"))


func _start_chase(body: Node) -> void:
	if chase_on or not (body is Pauj):
		return
	chase_on = true
	dino.active = true
	dino.roar()
	dino.global_position = Vector2(pauj.global_position.x - 220.0, 220.0)
