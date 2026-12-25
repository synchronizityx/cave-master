class_name Level4
extends LevelStage

## Toxic insectoid hive. Relics, mushrooms, chests, and elite reptoid squads.

const STONE := "res://assets/sprites/objects/stone_platform.png"
const WOOD := "res://assets/sprites/objects/wood_platform.png"
const SPIKES := "res://assets/sprites/objects/bone_spikes.png"
const CRYSTAL := "res://assets/sprites/objects/crystal_hazard.png"

var gate: StaticBody2D


func _ready() -> void:
	level_width = 7600.0
	level_height = 420.0
	kill_y = 440.0
	ground_tex = load("res://assets/sprites/tiles_pdf/l4_chitin_tiles.png")
	platform_tex = load("res://assets/sprites/tiles_pdf/l4_chitin_tiles.png")
	panorama(4)
	solid(0, 340, 280, 50, Color("2a3020"), STONE)
	add_prop("crate", Vector2(112, 340))
	drop_fangs(Vector2(146, 316), 8)
	solid(-20, 0, 20, 420, Color("1a2014"))
	solid(7600, 0, 20, 420, Color("1a2014"))
	solid(340, 300, 120, 32, Color("3a4430"), WOOD)
	solid(520, 260, 110, 16, Color("3a4430"), STONE)
	solid(690, 300, 130, 32, Color("3a4430"), WOOD)
	solid(880, 260, 120, 16, Color("3a4430"), STONE)
	solid(1060, 300, 130, 32, Color("3a4430"), WOOD)
	solid(1250, 250, 110, 16, Color("3a4430"), STONE)
	solid(1420, 300, 140, 32, Color("3a4430"), WOOD)
	solid(1620, 260, 120, 16, Color("3a4430"), STONE)
	solid(1800, 300, 140, 32, Color("3a4430"), WOOD)
	solid(2000, 250, 120, 16, Color("3a4430"), STONE)
	solid(2180, 300, 140, 32, Color("3a4430"), WOOD)
	gate = add_bridge(2380, 300, 150)
	solid(2590, 260, 120, 16, Color("3a4430"), STONE)
	solid(2770, 300, 140, 32, Color("3a4430"), WOOD)
	solid(2970, 340, 200, 50, Color("2a3020"), STONE)
	_extend_hive()
	solid(6800, 340, 800, 50, Color("2a3020"), STONE)
	add_hazard(Vector2(400, 292), Vector2(40, 16), 1, false, Color("d8d2c4"), SPIKES)
	add_hazard(Vector2(570, 240), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_hazard(Vector2(750, 292), Vector2(40, 16), 1, false, Color("d8d2c4"), SPIKES)
	add_hazard(Vector2(940, 240), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_hazard(Vector2(1480, 292), Vector2(40, 16), 1, false, Color("d8d2c4"), SPIKES)
	add_hazard(Vector2(2060, 230), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_prop("mushroom", Vector2(180, 340))
	solid(80, 250, 90, 16, Color("3a4430"), STONE)
	add_item(Vector2(120, 234), "charm")
	add_item(Vector2(560, 244), "poison")
	add_item(Vector2(920, 244), "water")
	add_prop("crate", Vector2(1120, 300))
	add_prop("chest", Vector2(1680, 260))
	add_prop("pod", Vector2(1860, 300))
	add_prop("wall", Vector2(1928, 300))
	add_item(Vector2(1860, 284), "steak")
	var plate := add_prop("plate", Vector2(2260, 300))
	plate.linked = gate
	add_prop("campfire", Vector2(3100, 340))
	add_prop("campfire", Vector2(6960, 340))
	add_item(Vector2(3280, 324), "berries")
	add_torch(Vector2(80, 340))
	add_torch(Vector2(200, 340))
	add_torch(Vector2(3200, 340))
	add_torch(Vector2(3600, 340))
	spawn_pauj(Vector2(48, 339))
	_spawn_reptoid(Vector2(160, 339))
	_spawn_snake(Vector2(740, 299))
	_spawn_reptoid(Vector2(1500, 299))
	_spawn_reptoid(Vector2(2100, 299))
	_spawn_reptoid(Vector2(2860, 299))
	_spawn_reptoid(Vector2(3400, 339))
	_spawn_bat(Vector2(1000, 200))
	_spawn_bat(Vector2(1900, 190))
	_spawn_bat(Vector2(2700, 200))
	_spawn_snake(Vector2(3500, 339))
	add_exit(Vector2(7480, 308), Vector2(36, 52), Color("2a1c16"))
	dress_stage(4)
	solid(3040, 220, 90, 16, Color("3a4430"), STONE)
	add_decor("res://assets/sprites/objects/glowing_rift_monolith.png", Vector2(3052, 220), Vector2(22, 34), -2)
	add_portal("rift_future", Vector2(3090, 220))


func _extend_hive() -> void:
	solid(3240, 300, 110, 32, Color("3a4430"), WOOD)
	solid(3440, 250, 90, 16, Color("3a4430"), STONE)
	solid(3620, 300, 120, 32, Color("3a4430"), WOOD)
	solid(3840, 240, 80, 16, Color("3a4430"), STONE)
	solid(4020, 300, 120, 32, Color("3a4430"), WOOD)
	solid(4240, 250, 90, 16, Color("3a4430"), STONE)
	solid(4440, 300, 130, 32, Color("3a4430"), "res://assets/sprites/objects/ancient_bone_bridge.png")
	solid(4680, 240, 80, 16, Color("3a4430"), STONE)
	solid(4860, 300, 120, 32, Color("3a4430"), WOOD)
	solid(5080, 250, 90, 16, Color("3a4430"), STONE)
	solid(5280, 300, 120, 32, Color("3a4430"), WOOD)
	solid(5500, 240, 80, 16, Color("3a4430"), STONE)
	solid(5680, 300, 130, 32, Color("3a4430"), WOOD)
	solid(5920, 250, 90, 16, Color("3a4430"), STONE)
	solid(6120, 300, 120, 32, Color("3a4430"), WOOD)
	solid(6340, 260, 90, 16, Color("3a4430"), STONE)
	solid(6540, 300, 140, 32, Color("3a4430"), WOOD)
	solid(6700, 320, 90, 16, Color("3a4430"), STONE)
	add_hazard(Vector2(3500, 292), Vector2(40, 16), 1, false, Color("d8d2c4"), SPIKES)
	add_hazard(Vector2(4300, 230), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_hazard(Vector2(5140, 292), Vector2(40, 16), 1, false, Color("d8d2c4"), SPIKES)
	add_hazard(Vector2(5980, 230), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_decor("res://assets/sprites/objects/obsidian_ruin_gate.png", Vector2(4500, 300), Vector2(34, 42), -2)
	add_decor("res://assets/sprites/objects/crystal_jump_pillar.png", Vector2(5340, 300), Vector2(16, 40), -2)
	_spawn_reptoid(Vector2(3680, 299))
	_spawn_reptoid(Vector2(4920, 299))
	_spawn_reptoid(Vector2(6180, 299))
	_spawn_snake(Vector2(5400, 299))
	_spawn_bat(Vector2(4000, 180))
	_spawn_bat(Vector2(5600, 170))
	add_foe("acid_ant_soldier", Vector2(4080, 299))
	add_foe("toxic_spitter_beetle", Vector2(5720, 299))
	add_foe("insectoid_drone", Vector2(4800, 180))
	add_item(Vector2(3860, 224), "charm")
	add_item(Vector2(6360, 244), "steak")


func _spawn_reptoid(at: Vector2) -> void:
	var foe := Reptoid.new()
	foe.position = at
	add_child(foe)


func _spawn_snake(at: Vector2) -> void:
	var snake := Snake.new()
	snake.position = at
	add_child(snake)


func _spawn_bat(at: Vector2) -> void:
	var bat := Bat.new()
	bat.position = at
	add_child(bat)
