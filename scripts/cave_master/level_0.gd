class_name Level0
extends LevelStage

## Sunny surface. Sit through the opening, then outrun the T-Rex.

const BOULDER := "res://assets/sprites/objects/boulder.png"
const LOG := "res://assets/sprites/objects/fallen_log.png"

var dino: Dino
var chase_on: bool = false


func _ready() -> void:
	level_width = 3200.0
	level_height = 270.0
	kill_y = 300.0
	ground_tex = load("res://assets/sprites/objects/stone_platform.png")
	platform_tex = ground_tex
	ground_art_visible = false
	panorama(0)
	solid(0, 220, 3200, 50, Color("c6a15a"))
	solid(-20, 0, 20, 270, Color("8a7040"))
	solid(3200, 0, 20, 270, Color("3a2a22"))
	solid(280, 198, 36, 22, Color("8d8474"), BOULDER)
	solid(540, 194, 42, 26, Color("8d8474"), BOULDER)
	solid(760, 196, 78, 24, Color("6b4424"), LOG)
	solid(1480, 196, 86, 24, Color("6b4424"), LOG)
	solid(2140, 196, 80, 24, Color("6b4424"), LOG)
	add_prop("crate", Vector2(168, 220))
	add_prop("crate", Vector2(980, 220))
	add_prop("crate", Vector2(1760, 220))
	drop_fangs(Vector2(210, 196), 6)
	var snake := Snake.new()
	snake.position = Vector2(430, 219)
	add_child(snake)
	add_item(Vector2(360, 188), "charm")
	add_item(Vector2(620, 176), "charm")
	add_item(Vector2(1100, 206), "berries")
	add_item(Vector2(1320, 206), "steak")
	add_item(Vector2(1880, 188), "charm")
	add_prop("campfire", Vector2(1600, 220))
	spawn_pauj(Vector2(48, 219))
	var trigger := Area2D.new()
	trigger.position = Vector2(1960, 200)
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
	add_exit(Vector2(3100, 188), Vector2(36, 52), Color("2a1c16"))
	dress_stage(0)


func begin_chase_intro() -> void:
	if dino:
		dino.roar()
	if pauj:
		pauj.shake = 0.35


func _start_chase(body: Node) -> void:
	if chase_on or not (body is Pauj):
		return
	chase_on = true
	dino.active = true
	dino.roar()
	dino.global_position = Vector2(pauj.global_position.x - 220.0, 220.0)
