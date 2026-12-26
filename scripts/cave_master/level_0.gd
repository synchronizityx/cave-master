class_name Level0
extends LevelStage

## Sunny surface. Sit through the opening, then outrun the T-Rex.

const BOULDER := "res://assets/sprites/objects/boulder.png"
const LOG := "res://assets/sprites/objects/fallen_log.png"

var dino: Dino
var chase_on: bool = false


func _ready() -> void:
	level_width = 6400.0
	level_height = 270.0
	kill_y = 300.0
	ground_tex = load("res://assets/sprites/tiles_pdf/l0_grassy_dirt_tiles.png")
	platform_tex = load("res://assets/sprites/objects/stone_platform.png")
	ground_art_visible = true
	panorama(0)
	solid(0, 220, 6400, 50, Color("c6a15a"))
	solid(-20, 0, 20, 270, Color("8a7040"))
	solid(6400, 0, 20, 270, Color("3a2a22"))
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
	snake.set_meta("tutorial", true)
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
	dino.speed = 92.0
	dino.position = Vector2(-80, 220)
	add_child(dino)
	_extend_surface()
	add_exit(Vector2(6300, 188), Vector2(36, 52), Color("2a1c16"))
	dress_stage(0)


func _extend_surface() -> void:
	solid(3480, 196, 86, 24, Color("6b4424"), LOG)
	solid(3920, 194, 42, 26, Color("8d8474"), BOULDER)
	solid(4380, 196, 80, 24, Color("6b4424"), LOG)
	solid(4920, 198, 36, 22, Color("8d8474"), BOULDER)
	solid(5380, 196, 78, 24, Color("6b4424"), LOG)
	solid(5860, 188, 90, 16, Color("6b4424"), "res://assets/sprites/objects/ancient_bone_bridge.png")
	add_decor("res://assets/sprites/objects/obsidian_ruin_gate.png", Vector2(4560, 220), Vector2(36, 44), -2)
	add_decor("res://assets/sprites/objects/crystal_jump_pillar.png", Vector2(5120, 220), Vector2(18, 36), -2)
	add_prop("crate", Vector2(3720, 220))
	add_item(Vector2(4100, 206), "berries")
	add_item(Vector2(4680, 188), "charm")
	add_prop("campfire", Vector2(5200, 220))
	add_foe("raptor", Vector2(4040, 219))
	add_foe("pterodactyl", Vector2(5600, 140))
	add_fauna("small_raptor_compie", Vector2(4780, 218))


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
	dino.global_position = Vector2(pauj.global_position.x - 280.0, 220.0)
