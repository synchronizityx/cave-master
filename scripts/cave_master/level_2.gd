class_name Level2
extends LevelStage

## Magma caverns. Axe, fire pepper, spore pods, and a pressure-plate bridge.

const STONE := ""
const GEYSER := "res://assets/sprites/objects/lava_geyser.png"

var bridge: StaticBody2D


func _ready() -> void:
	level_width = 7200.0
	level_height = 270.0
	kill_y = 290.0
	ground_tex = load("res://assets/sprites/tiles_pdf/l2_obsidian_blocks.png")
	platform_tex = load("res://assets/sprites/tiles_pdf/l2_cracked_basalt.png")
	panorama(2)
	solid(0, 220, 320, 50, Color("3a2420"), STONE)
	solid(-20, 0, 20, 270, Color("2a1814"))
	solid(7200, 0, 20, 270, Color("2a1814"))
	solid(380, 196, 110, 16, Color("4a3028"), STONE)
	solid(550, 168, 100, 16, Color("4a3028"), STONE)
	solid(710, 196, 130, 16, Color("4a3028"), STONE)
	solid(900, 176, 110, 16, Color("4a3028"), STONE)
	solid(1070, 200, 150, 16, Color("4a3028"), STONE)
	solid(1280, 172, 120, 16, Color("4a3028"), STONE)
	solid(1460, 196, 200, 16, Color("4a3028"), STONE)
	solid(1660, 168, 110, 16, Color("4a3028"), STONE)
	solid(1830, 196, 130, 16, Color("4a3028"), STONE)
	solid(2020, 176, 120, 16, Color("4a3028"), STONE)
	solid(2144, 204, 60, 12, Color("4a3028"), STONE)
	solid(2200, 200, 150, 16, Color("4a3028"), STONE)
	solid(2200, 208, 150, 40, Color("3a2420"))
	bridge = add_bridge(2410, 196, 140)
	solid(2610, 176, 120, 16, Color("4a3028"), STONE)
	solid(2790, 196, 140, 16, Color("4a3028"), STONE)
	solid(2990, 168, 110, 16, Color("4a3028"), STONE)
	solid(3160, 220, 200, 50, Color("3a2420"), STONE)
	_extend_magma()
	solid(6760, 220, 440, 50, Color("3a2420"), STONE)
	add_hazard(Vector2(430, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(770, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(1140, 166), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(1520, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(1890, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(2260, 166), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_prop("crate", Vector2(118, 220))
	drop_fangs(Vector2(150, 196), 8)
	add_item(Vector2(200, 206), "axe")
	add_item(Vector2(600, 152), "fire")
	add_item(Vector2(980, 160), "charm")
	add_prop("pod", Vector2(1320, 172))
	add_prop("wall", Vector2(1388, 172))
	add_item(Vector2(1340, 156), "obsidian")
	var plate := add_prop("plate", Vector2(2280, 200))
	plate.linked = bridge
	add_prop("campfire", Vector2(3240, 220))
	add_prop("campfire", Vector2(6900, 220))
	add_torch(Vector2(80, 220))
	add_torch(Vector2(220, 220))
	add_torch(Vector2(3300, 220))
	add_torch(Vector2(3480, 220))
	spawn_pauj(Vector2(48, 219))
	_spawn_reptoid(Vector2(180, 219))
	_spawn_reptoid(Vector2(1140, 199))
	_spawn_reptoid(Vector2(2860, 195))
	_spawn_reptoid(Vector2(3280, 219))
	_spawn_bat(Vector2(980, 120))
	_spawn_bat(Vector2(1700, 110))
	_spawn_bat(Vector2(2500, 120))
	add_exit(Vector2(7080, 188), Vector2(36, 52), Color("2a1c16"))
	dress_stage(2)
	solid(3460, 132, 80, 16, Color("4a3028"), STONE)
	add_decor("res://assets/sprites/objects/glowing_rift_monolith.png", Vector2(3472, 132), Vector2(22, 34), -2)
	add_portal("rift_1999", Vector2(3510, 132))


func _extend_magma() -> void:
	solid(3420, 196, 110, 16, Color("4a3028"), STONE)
	solid(3600, 168, 90, 16, Color("4a3028"), STONE)
	solid(3760, 196, 100, 16, Color("4a3028"), STONE)
	solid(3940, 160, 80, 16, Color("4a3028"), STONE)
	solid(4100, 196, 110, 16, Color("4a3028"), "res://assets/sprites/objects/ancient_bone_bridge.png")
	solid(4300, 172, 90, 16, Color("4a3028"), STONE)
	solid(4480, 196, 100, 16, Color("4a3028"), STONE)
	solid(4660, 156, 80, 16, Color("4a3028"), STONE)
	solid(4840, 196, 110, 16, Color("4a3028"), STONE)
	solid(5040, 168, 90, 16, Color("4a3028"), STONE)
	solid(5220, 196, 120, 16, Color("4a3028"), STONE)
	solid(5440, 160, 80, 16, Color("4a3028"), STONE)
	solid(5620, 196, 110, 16, Color("4a3028"), STONE)
	solid(5820, 172, 90, 16, Color("4a3028"), STONE)
	solid(6000, 196, 120, 16, Color("4a3028"), STONE)
	solid(6220, 168, 90, 16, Color("4a3028"), STONE)
	solid(6400, 196, 140, 16, Color("4a3028"), STONE)
	solid(6620, 176, 100, 16, Color("4a3028"), STONE)
	add_hazard(Vector2(3680, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(4560, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(5520, 166), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(6300, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_decor("res://assets/sprites/objects/obsidian_ruin_gate.png", Vector2(4180, 196), Vector2(34, 42), -2)
	add_decor("res://assets/sprites/objects/crystal_jump_pillar.png", Vector2(5080, 196), Vector2(16, 36), -2)
	_spawn_reptoid(Vector2(3820, 195))
	_spawn_reptoid(Vector2(4900, 195))
	_spawn_reptoid(Vector2(6080, 195))
	_spawn_bat(Vector2(4400, 110))
	_spawn_bat(Vector2(5700, 120))
	add_foe("fire_salamander", Vector2(3640, 167))
	add_foe("obsidian_imp", Vector2(5260, 195))
	add_foe("magma_crawler", Vector2(5860, 171))
	add_item(Vector2(3960, 204), "charm")
	add_item(Vector2(5460, 144), "steak")


func _spawn_reptoid(at: Vector2) -> void:
	var foe := Reptoid.new()
	foe.position = at
	add_child(foe)


func _spawn_bat(at: Vector2) -> void:
	var bat := Bat.new()
	bat.position = at
	add_child(bat)
