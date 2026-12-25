class_name Level1
extends LevelStage

## Descent and sunken jungle. Shaft, snakes, bats, a swinging log, and the Man-Eater.

const STONE := "res://assets/sprites/objects/stone_platform.png"
const WOOD := "res://assets/sprites/objects/wood_platform.png"
const SPIKES := "res://assets/sprites/objects/bone_spikes.png"
const SWING := "res://assets/sprites/objects/swinging_log.png"
const MEAT := "res://assets/sprites/objects/meat_pickup.png"

var boss: ManEater
var swing: Node2D
var swing_time: float = 0.0


func _ready() -> void:
	level_width = 2600.0
	level_height = 740.0
	kill_y = 760.0
	exit_open = false
	ground_tex = load(STONE)
	platform_tex = load(STONE)
	painted_backdrop(
		"res://assets/environments/level1_bg.png",
		"res://assets/environments/level1_fg.png",
		Vector2(0.15, 0.10),
		Vector2(1.15, 0.15),
		Vector2(480, 270),
		Vector2(480, 0)
	)
	solid(0, 100, 140, 16, Color("5d6b45"), STONE)
	solid(20, 190, 110, 32, Color("5d6b45"), WOOD)
	solid(150, 280, 120, 14, Color("5d6b45"), STONE)
	solid(10, 370, 150, 32, Color("5d6b45"), WOOD)
	solid(180, 450, 160, 16, Color("4e5c3c"), STONE)
	add_hazard(Vector2(70, 185), Vector2(36, 14), 1, false, Color("d8d2c4"), SPIKES)
	solid(0, 520, 2600, 40, Color("3e4a32"), STONE)
	solid(980, 430, 90, 32, Color("5d6b45"), WOOD)
	add_pickup(Vector2(1020, 416), "meat", 2, MEAT)
	add_torch(Vector2(300, 520))
	add_torch(Vector2(900, 520))
	add_torch(Vector2(1600, 520))
	add_torch(Vector2(2100, 520))
	spawn_pauj(Vector2(48, 99))
	_spawn_snake(Vector2(430, 519))
	_spawn_snake(Vector2(860, 519))
	_spawn_plant(Vector2(760, 519))
	_spawn_bat(Vector2(1180, 450))
	_spawn_bat(Vector2(1320, 430))
	_make_swing(Vector2(1080, 458))
	add_pickup(Vector2(1240, 500), "arrows", 4, "res://assets/world/arrows.png")
	add_smash(Vector2(1480, 470), Vector2(22, 100), WOOD, ["arrow", "lava"], Color("2f6b32"))
	add_pickup(Vector2(1680, 500), "lava", 4.0, "res://assets/world/lava.png")
	add_smash(Vector2(1860, 460), Vector2(24, 120), "res://assets/sprites/objects/crystal_hazard.png", ["lava"], Color("6a3030"))
	boss = ManEater.new()
	boss.position = Vector2(2260, 519)
	add_child(boss)
	boss.defeated.connect(_on_boss_down)
	add_exit(Vector2(2500, 488), Vector2(36, 52), Color("c4a15a"))


func _spawn_snake(at: Vector2) -> void:
	var snake := Snake.new()
	snake.position = at
	add_child(snake)


func _spawn_plant(at: Vector2) -> void:
	var plant := Plant.new()
	plant.position = at
	add_child(plant)


func _spawn_bat(at: Vector2) -> void:
	var bat := Bat.new()
	bat.position = at
	add_child(bat)


func _make_swing(at: Vector2) -> void:
	swing = Node2D.new()
	swing.position = at
	add_child(swing)
	# Lowest swing point stays 26 px above the floor at y = 520.
	var hazard := add_hazard(at + Vector2(0, 18), Vector2(58, 36), 1, false, Color("6b4424"), SWING)
	hazard.reparent(swing)
	hazard.position = Vector2(0, 18)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if swing:
		swing_time += delta
		swing.rotation = sin(swing_time * 1.6) * 0.7


func _on_boss_down() -> void:
	exit_open = true
