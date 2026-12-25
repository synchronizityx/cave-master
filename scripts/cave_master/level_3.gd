class_name Level3
extends LevelStage

## Pure ice cavern. Slippery floors, crystals, spikes, and the Ice Golem.

const STONE := "res://assets/sprites/objects/stone_platform.png"
const SPIKES := "res://assets/sprites/objects/bone_spikes.png"
const CRYSTAL := "res://assets/sprites/objects/crystal_hazard.png"
const MEAT := "res://assets/sprites/objects/meat_pickup.png"

var boss: IceGolem


func _ready() -> void:
	level_width = 2500.0
	level_height = 420.0
	kill_y = 440.0
	exit_open = false
	ground_tex = load(STONE)
	platform_tex = load(STONE)
	painted_backdrop(
		"res://assets/environments/level3_bg.png",
		"res://assets/environments/level3_fg.png",
		Vector2(0.15, 0.10),
		Vector2(1.15, 0.15),
		Vector2(480, 270),
		Vector2(480, 0)
	)
	solid(0, 340, 280, 50, Color("8eb4c8"), STONE)
	add_ice(0, 328, 280, 16)
	solid(-20, 0, 20, 420, Color("6a90a4"))
	solid(2500, 0, 20, 420, Color("6a90a4"))
	solid(340, 300, 110, 16, Color("9ec4d4"), STONE)
	add_ice(340, 288, 110, 16)
	solid(510, 260, 100, 16, Color("9ec4d4"), STONE)
	add_ice(510, 248, 100, 16)
	solid(670, 300, 120, 16, Color("9ec4d4"), STONE)
	add_ice(670, 288, 120, 16)
	solid(850, 270, 100, 16, Color("9ec4d4"), STONE)
	add_ice(850, 258, 100, 16)
	solid(1010, 310, 130, 16, Color("9ec4d4"), STONE)
	add_ice(1010, 298, 130, 16)
	solid(1200, 270, 110, 16, Color("9ec4d4"), STONE)
	add_ice(1200, 258, 110, 16)
	solid(1370, 310, 130, 16, Color("9ec4d4"), STONE)
	add_ice(1370, 298, 130, 16)
	solid(1560, 280, 110, 16, Color("9ec4d4"), STONE)
	add_ice(1560, 268, 110, 16)
	solid(1730, 320, 180, 16, Color("9ec4d4"), STONE)
	add_ice(1730, 308, 180, 16)
	solid(1960, 340, 540, 50, Color("8eb4c8"), STONE)
	add_ice(1960, 328, 540, 16)
	add_hazard(Vector2(400, 292), Vector2(40, 16), 1, false, Color("d8e8f0"), SPIKES)
	add_hazard(Vector2(730, 280), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_hazard(Vector2(1070, 302), Vector2(40, 16), 1, false, Color("d8e8f0"), SPIKES)
	add_hazard(Vector2(1430, 290), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_pickup(Vector2(560, 246), "meat", 2, MEAT)
	add_pickup(Vector2(1250, 256), "arrows", 6, "res://assets/world/arrows.png")
	add_torch(Vector2(80, 340))
	add_torch(Vector2(2100, 340))
	add_torch(Vector2(2360, 340))
	spawn_pauj(Vector2(48, 339))
	_spawn_reptoid(Vector2(180, 339))
	_spawn_reptoid(Vector2(1060, 309))
	_spawn_bat(Vector2(800, 200))
	_spawn_bat(Vector2(1400, 190))
	boss = IceGolem.new()
	boss.position = Vector2(2140, 339)
	add_child(boss)
	boss.defeated.connect(_on_boss_down)
	add_exit(Vector2(2380, 308), Vector2(36, 52), Color("2a1c16"))


func _spawn_reptoid(at: Vector2) -> void:
	var foe := Reptoid.new()
	foe.position = at
	add_child(foe)


func _spawn_bat(at: Vector2) -> void:
	var bat := Bat.new()
	bat.position = at
	add_child(bat)


func _on_boss_down() -> void:
	exit_open = true
