class_name Level5
extends LevelStage

## Abyssal sanctum. Approach, overlord fight, then the silent handprint wall.

signal boss_changed(current: int, maximum: int)
signal handprints_ready

const STONE := "res://assets/sprites/objects/stone_platform.png"
const SPIKES := "res://assets/sprites/objects/bone_spikes.png"
const CRYSTAL := "res://assets/sprites/objects/crystal_hazard.png"

var boss: AbyssalBoss
var reveal_done: bool = false


func _ready() -> void:
	level_width = 2800.0
	level_height = 420.0
	kill_y = 440.0
	exit_open = false
	ground_tex = load(STONE)
	platform_tex = load(STONE)
	panorama(5)
	solid(0, 340, 2800, 50, Color("2a2428"), STONE)
	solid(-20, 0, 20, 420, Color("1a1418"))
	solid(2800, 0, 20, 420, Color("1a1418"))
	solid(420, 290, 120, 16, Color("3a3438"), STONE)
	solid(640, 250, 110, 16, Color("3a3438"), STONE)
	solid(860, 290, 130, 16, Color("3a3438"), STONE)
	add_hazard(Vector2(500, 332), Vector2(40, 16), 1, false, Color("d8d2c4"), SPIKES)
	add_hazard(Vector2(760, 230), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_item(Vector2(680, 234), "charm")
	add_prop("crate", Vector2(128, 340))
	drop_fangs(Vector2(164, 316), 10)
	add_item(Vector2(200, 324), "berries")
	add_prop("chest", Vector2(1040, 340))
	add_prop("campfire", Vector2(1180, 340))
	add_torch(Vector2(80, 340))
	add_torch(Vector2(300, 340))
	add_torch(Vector2(980, 340))
	add_torch(Vector2(1400, 340))
	add_torch(Vector2(1800, 340))
	add_torch(Vector2(2200, 340))
	add_torch(Vector2(2600, 340))
	spawn_pauj(Vector2(48, 339))
	_spawn_reptoid(Vector2(360, 339))
	_spawn_reptoid(Vector2(900, 339))
	boss = AbyssalBoss.new()
	boss.position = Vector2(1980, 339)
	add_child(boss)
	boss.health.changed.connect(_on_boss_health)
	boss.defeated.connect(_on_boss_down)
	boss_changed.emit(boss.health.current, boss.health.maximum)
	dress_stage(5)


func _spawn_reptoid(at: Vector2) -> void:
	var foe := Reptoid.new()
	foe.position = at
	add_child(foe)


func _on_boss_health(current: int, maximum: int) -> void:
	boss_changed.emit(current, maximum)


func _on_boss_down() -> void:
	leave_handprint(Vector2(2480, 300), false)
	leave_handprint(Vector2(2510, 300), true)
	handprints_ready.emit()


func finish_reveal() -> void:
	if reveal_done:
		return
	reveal_done = true
	cleared.emit()
