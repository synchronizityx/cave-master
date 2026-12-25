class_name Level2
extends LevelStage

## Magma caverns. Timed geysers, reptoid warriors, bats, and a cave-mouth exit.

const STONE := "res://assets/sprites/objects/stone_platform.png"
const GEYSER := "res://assets/sprites/objects/lava_geyser.png"
const MEAT := "res://assets/sprites/objects/meat_pickup.png"


func _ready() -> void:
	level_width = 2400.0
	level_height = 270.0
	kill_y = 290.0
	ground_tex = load(STONE)
	platform_tex = load(STONE)
	painted_backdrop(
		"res://assets/environments/level2_bg.png",
		"res://assets/environments/level2_fg.png",
		Vector2(0.15, 0.10),
		Vector2(1.15, 0.15),
		Vector2(480, 270),
		Vector2(480, 0)
	)
	solid(0, 220, 300, 50, Color("3a2420"), STONE)
	solid(-20, 0, 20, 270, Color("2a1814"))
	solid(2400, 0, 20, 270, Color("2a1814"))
	solid(360, 196, 100, 16, Color("4a3028"), STONE)
	solid(520, 168, 90, 16, Color("4a3028"), STONE)
	solid(670, 196, 120, 16, Color("4a3028"), STONE)
	solid(850, 176, 100, 16, Color("4a3028"), STONE)
	solid(1010, 200, 140, 16, Color("4a3028"), STONE)
	solid(1210, 172, 110, 16, Color("4a3028"), STONE)
	solid(1380, 196, 130, 16, Color("4a3028"), STONE)
	solid(1570, 168, 100, 16, Color("4a3028"), STONE)
	solid(1730, 196, 120, 16, Color("4a3028"), STONE)
	solid(1910, 176, 140, 16, Color("4a3028"), STONE)
	solid(2100, 220, 300, 50, Color("3a2420"), STONE)
	add_hazard(Vector2(410, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(730, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(1080, 166), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(1440, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_hazard(Vector2(1790, 162), Vector2(34, 68), 1, false, Color("e06020"), GEYSER)
	add_torch(Vector2(80, 220))
	add_torch(Vector2(220, 220))
	add_torch(Vector2(2160, 220))
	add_torch(Vector2(2300, 220))
	add_pickup(Vector2(560, 154), "meat", 2, MEAT)
	add_pickup(Vector2(1260, 158), "arrows", 6, "res://assets/world/arrows.png")
	add_pickup(Vector2(1960, 162), "meat", 2, MEAT)
	spawn_pauj(Vector2(48, 219))
	_spawn_reptoid(Vector2(180, 219))
	_spawn_reptoid(Vector2(1070, 199))
	_spawn_reptoid(Vector2(2220, 219))
	_spawn_bat(Vector2(980, 120))
	_spawn_bat(Vector2(1500, 110))
	add_exit(Vector2(2280, 188), Vector2(36, 52), Color("2a1c16"))


func _spawn_reptoid(at: Vector2) -> void:
	var foe := Reptoid.new()
	foe.position = at
	add_child(foe)


func _spawn_bat(at: Vector2) -> void:
	var bat := Bat.new()
	bat.position = at
	add_child(bat)
