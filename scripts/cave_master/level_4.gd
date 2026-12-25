class_name Level4
extends LevelStage

## Abyssal sanctum. A tiered arena and the cloaked overlord.

signal boss_changed(current: int, maximum: int)

const STONE := "res://assets/sprites/objects/stone_platform.png"
const WOOD := "res://assets/sprites/objects/wood_platform.png"
const SPIKES := "res://assets/sprites/objects/bone_spikes.png"
const CRYSTAL := "res://assets/sprites/objects/crystal_hazard.png"
const MEAT := "res://assets/sprites/objects/meat_pickup.png"

var boss: AbyssalBoss


func _ready() -> void:
	level_width = 1800.0
	level_height = 420.0
	kill_y = 440.0
	exit_open = false
	ground_tex = load(STONE)
	platform_tex = load(STONE)
	painted_backdrop(
		"res://assets/environments/level4_bg.png",
		"res://assets/environments/level4_fg.png",
		Vector2(0.15, 0.10),
		Vector2(1.15, 0.15),
		Vector2(480, 270),
		Vector2(480, 0)
	)
	solid(0, 340, 260, 50, Color("2a3020"), STONE)
	solid(-20, 0, 20, 420, Color("1a2014"))
	solid(1800, 0, 20, 420, Color("1a2014"))
	solid(320, 300, 110, 32, Color("3a4430"), WOOD)
	solid(490, 260, 100, 16, Color("3a4430"), STONE)
	solid(650, 300, 120, 32, Color("3a4430"), WOOD)
	solid(830, 260, 110, 16, Color("3a4430"), STONE)
	solid(1000, 300, 120, 32, Color("3a4430"), WOOD)
	solid(1180, 340, 620, 50, Color("2a3020"), STONE)
	add_hazard(Vector2(370, 292), Vector2(40, 16), 1, false, Color("d8d2c4"), SPIKES)
	add_hazard(Vector2(540, 240), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_hazard(Vector2(710, 292), Vector2(40, 16), 1, false, Color("d8d2c4"), SPIKES)
	add_hazard(Vector2(880, 240), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_pickup(Vector2(540, 246), "meat", 2, MEAT)
	add_pickup(Vector2(880, 246), "meat", 2, MEAT)
	add_pickup(Vector2(1060, 286), "arrows", 8, "res://assets/world/arrows.png")
	add_torch(Vector2(80, 340))
	add_torch(Vector2(200, 340))
	add_torch(Vector2(1280, 340))
	add_torch(Vector2(1600, 340))
	spawn_pauj(Vector2(48, 339))
	_spawn_reptoid(Vector2(160, 339))
	_spawn_reptoid(Vector2(1300, 339))
	boss = AbyssalBoss.new()
	boss.position = Vector2(1520, 339)
	add_child(boss)
	boss.health.changed.connect(_on_boss_health)
	boss.defeated.connect(_on_boss_down)
	boss_changed.emit(boss.health.current, boss.health.maximum)


func _spawn_reptoid(at: Vector2) -> void:
	var foe := Reptoid.new()
	foe.position = at
	add_child(foe)


func _on_boss_health(current: int, maximum: int) -> void:
	boss_changed.emit(current, maximum)


func _on_boss_down() -> void:
	exit_open = true
	cleared.emit()
