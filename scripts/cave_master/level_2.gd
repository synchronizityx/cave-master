class_name Level2
extends LevelStage

## Magma caverns. Axe, fire pepper, spore pods, and a pressure-plate bridge.

const STONE := "res://assets/sprites/objects/stone_platform.png"
const GEYSER := "res://assets/sprites/objects/lava_geyser.png"

var bridge: StaticBody2D


func _ready() -> void:
	level_width = 3600.0
	level_height = 270.0
	kill_y = 290.0
	ground_tex = load(STONE)
	platform_tex = load(STONE)
	panorama(2)
	solid(0, 220, 320, 50, Color("3a2420"), STONE)
	solid(-20, 0, 20, 270, Color("2a1814"))
	solid(3600, 0, 20, 270, Color("2a1814"))
	solid(380, 196, 110, 16, Color("4a3028"), STONE)
	solid(550, 168, 100, 16, Color("4a3028"), STONE)
	solid(710, 196, 130, 16, Color("4a3028"), STONE)
	solid(900, 176, 110, 16, Color("4a3028"), STONE)
	solid(1070, 200, 150, 16, Color("4a3028"), STONE)
	solid(1280, 172, 120, 16, Color("4a3028"), STONE)
	solid(1460, 196, 140, 16, Color("4a3028"), STONE)
	solid(1660, 168, 110, 16, Color("4a3028"), STONE)
	solid(1830, 196, 130, 16, Color("4a3028"), STONE)
	solid(2020, 176, 120, 16, Color("4a3028"), STONE)
	solid(2200, 200, 150, 16, Color("4a3028"), STONE)
	bridge = add_bridge(2410, 196, 140)
	solid(2610, 176, 120, 16, Color("4a3028"), STONE)
	solid(2790, 196, 140, 16, Color("4a3028"), STONE)
	solid(2990, 168, 110, 16, Color("4a3028"), STONE)
	solid(3160, 220, 440, 50, Color("3a2420"), STONE)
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
	add_item(Vector2(1410, 140), "obsidian")
	var plate := add_prop("plate", Vector2(2280, 200))
	plate.linked = bridge
	add_prop("campfire", Vector2(3240, 220))
	add_torch(Vector2(80, 220))
	add_torch(Vector2(220, 220))
	add_torch(Vector2(3300, 220))
	add_torch(Vector2(3480, 220))
	spawn_pauj(Vector2(48, 219))
	_spawn_reptoid(Vector2(180, 219))
	_spawn_reptoid(Vector2(1140, 199))
	_spawn_reptoid(Vector2(2860, 195))
	_spawn_reptoid(Vector2(3380, 219))
	_spawn_bat(Vector2(980, 120))
	_spawn_bat(Vector2(1700, 110))
	_spawn_bat(Vector2(2500, 120))
	add_exit(Vector2(3480, 188), Vector2(36, 52), Color("2a1c16"))
	dress_stage(2)


func _spawn_reptoid(at: Vector2) -> void:
	var foe := Reptoid.new()
	foe.position = at
	add_child(foe)


func _spawn_bat(at: Vector2) -> void:
	var bat := Bat.new()
	bat.position = at
	add_child(bat)
