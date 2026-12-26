class_name Level5
extends LevelStage

## Abyssal sanctum. Approach, overlord fight, then the silent handprint wall.

signal boss_changed(current: int, maximum: int)
signal handprints_ready

const STONE := ""
const SPIKES := "res://assets/sprites/objects/bone_spikes.png"
const CRYSTAL := "res://assets/sprites/objects/crystal_hazard.png"

var boss: AbyssalBoss
var reveal_done: bool = false
var boss_bar_live: bool = false


func _ready() -> void:
	level_width = 5600.0
	level_height = 420.0
	kill_y = 440.0
	exit_open = false
	ground_tex = load("res://assets/sprites/tiles_pdf/l5_ancient_dark_stone_tiles.png")
	platform_tex = load("res://assets/sprites/tiles_pdf/l5_ancient_dark_stone_tiles.png")
	panorama(5)
	solid(0, 340, 5600, 50, Color("2a2428"), STONE)
	solid(-20, 0, 20, 420, Color("1a1418"))
	solid(5600, 0, 20, 420, Color("1a1418"))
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
	_extend_sanctum()
	boss = AbyssalBoss.new()
	boss.position = Vector2(4780, 339)
	add_child(boss)
	boss.health.changed.connect(_on_boss_health)
	boss.defeated.connect(_on_boss_down)
	dress_stage(5)
	solid(1660, 230, 90, 16, Color("3a3438"), STONE)
	add_decor("res://assets/sprites/objects/glowing_rift_monolith.png", Vector2(1672, 230), Vector2(22, 34), -2)
	add_portal("rift_datacenter", Vector2(1710, 230))


func _extend_sanctum() -> void:
	solid(2920, 290, 110, 16, Color("3a3438"), STONE)
	solid(3140, 250, 90, 16, Color("3a3438"), STONE)
	solid(3340, 290, 120, 16, Color("3a3438"), STONE)
	solid(3560, 240, 80, 16, Color("3a3438"), STONE)
	solid(3760, 290, 120, 16, Color("3a3438"), "res://assets/sprites/objects/ancient_bone_bridge.png")
	solid(4000, 250, 90, 16, Color("3a3438"), STONE)
	solid(4220, 290, 130, 16, Color("3a3438"), STONE)
	add_hazard(Vector2(3200, 332), Vector2(40, 16), 1, false, Color("d8d2c4"), SPIKES)
	add_hazard(Vector2(3600, 220), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_hazard(Vector2(4168, 332), Vector2(40, 16), 1, false, Color("d8d2c4"), SPIKES)
	solid(4096, 300, 70, 16, Color("3a3438"), STONE)
	add_decor("res://assets/sprites/objects/obsidian_ruin_gate.png", Vector2(3480, 340), Vector2(34, 42), -2)
	add_decor("res://assets/sprites/objects/crystal_jump_pillar.png", Vector2(3880, 340), Vector2(16, 40), -2)
	add_torch(Vector2(3000, 340))
	add_torch(Vector2(3600, 340))
	add_torch(Vector2(4200, 340))
	add_torch(Vector2(5000, 340))
	add_torch(Vector2(5400, 340))
	_spawn_reptoid(Vector2(3100, 339))
	_spawn_reptoid(Vector2(3900, 339))
	add_foe("abyssal_crawler", Vector2(4390, 339))
	add_miniboss("shadow_beast", Vector2(4480, 339))
	add_item(Vector2(3160, 234), "charm")
	add_prop("campfire", Vector2(4560, 340))


func _spawn_reptoid(at: Vector2) -> void:
	var foe := Reptoid.new()
	foe.position = at
	add_child(foe)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if boss and pauj and not boss_bar_live and pauj.position.x >= boss.position.x - 420.0:
		boss_bar_live = true
		boss_changed.emit(boss.health.current, boss.health.maximum)


func _on_boss_health(current: int, maximum: int) -> void:
	if boss_bar_live:
		boss_changed.emit(current, maximum)


func _on_boss_down() -> void:
	leave_handprint(Vector2(5280, 300), false)
	leave_handprint(Vector2(5310, 300), true)
	handprints_ready.emit()


func finish_reveal() -> void:
	if reveal_done:
		return
	reveal_done = true
	cleared.emit()
