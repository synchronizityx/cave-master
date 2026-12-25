class_name Level3
extends LevelStage

## Pure ice cavern. Slippery ledges, frost crystal, feather, and the Ice Golem.

const STONE := "res://assets/sprites/objects/stone_platform.png"
const SPIKES := "res://assets/sprites/objects/bone_spikes.png"
const CRYSTAL := "res://assets/sprites/objects/crystal_hazard.png"

@export var ice_slip: float = 0.28

var boss: IceGolem


func _ready() -> void:
	level_width = 7200.0
	level_height = 420.0
	kill_y = 440.0
	exit_open = false
	ground_tex = load("res://assets/sprites/tiles_pdf/l3_glacial_ice_tiles.png")
	platform_tex = load("res://assets/sprites/tiles_pdf/l3_glacial_ice_tiles.png")
	panorama(3)
	solid(0, 340, 300, 50, Color("8eb4c8"), STONE)
	add_prop("crate", Vector2(118, 340))
	drop_fangs(Vector2(150, 316), 8)
	add_ice(0, 328, 300, 16)
	solid(-20, 0, 20, 420, Color("6a90a4"))
	solid(7200, 0, 20, 420, Color("6a90a4"))
	_ice_ledge(360, 300, 120)
	_ice_ledge(540, 260, 110)
	_ice_ledge(710, 300, 130)
	_ice_ledge(900, 270, 110)
	_ice_ledge(1070, 310, 140)
	_ice_ledge(1270, 270, 120)
	_ice_ledge(1450, 310, 140)
	_ice_ledge(1650, 280, 120)
	_ice_ledge(1830, 320, 150)
	_ice_ledge(2040, 280, 120)
	_ice_ledge(2220, 320, 140)
	_ice_ledge(2420, 280, 120)
	_ice_ledge(2600, 320, 140)
	solid(2800, 340, 200, 50, Color("8eb4c8"), STONE)
	add_ice(2800, 328, 200, 16)
	_extend_ice()
	solid(6400, 340, 800, 50, Color("8eb4c8"), STONE)
	add_ice(6400, 328, 800, 16)
	add_hazard(Vector2(420, 292), Vector2(40, 16), 1, false, Color("d8e8f0"), SPIKES)
	add_hazard(Vector2(770, 280), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_hazard(Vector2(1130, 302), Vector2(40, 16), 1, false, Color("d8e8f0"), SPIKES)
	add_hazard(Vector2(1510, 290), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_hazard(Vector2(2100, 272), Vector2(40, 16), 1, false, Color("d8e8f0"), SPIKES)
	add_item(Vector2(590, 244), "ice")
	add_item(Vector2(1320, 254), "feather")
	add_item(Vector2(1900, 304), "charm")
	add_prop("campfire", Vector2(2920, 340))
	add_prop("campfire", Vector2(6560, 340))
	add_torch(Vector2(80, 340))
	add_torch(Vector2(3000, 340))
	add_torch(Vector2(3400, 340))
	spawn_pauj(Vector2(48, 339))
	if pauj:
		pauj.ice_friction = ice_slip
	_spawn_reptoid(Vector2(180, 339))
	_spawn_reptoid(Vector2(1140, 309))
	_spawn_reptoid(Vector2(2680, 319))
	_spawn_bat(Vector2(800, 200))
	_spawn_bat(Vector2(1600, 190))
	_spawn_bat(Vector2(2300, 200))
	boss = IceGolem.new()
	boss.position = Vector2(6780, 339)
	add_child(boss)
	boss.defeated.connect(_on_boss_down)
	add_exit(Vector2(7080, 308), Vector2(36, 52), Color("2a1c16"))
	dress_stage(3)
	_ice_ledge(2860, 220, 90)
	add_decor("res://assets/sprites/objects/glowing_rift_monolith.png", Vector2(2872, 220), Vector2(22, 34), -2)
	add_portal("rift_samurai", Vector2(2910, 220))


func _extend_ice() -> void:
	_ice_ledge(3080, 300, 110)
	_ice_ledge(3280, 260, 90)
	_ice_ledge(3460, 300, 100)
	_ice_ledge(3660, 250, 80)
	_ice_ledge(3840, 300, 110)
	_ice_ledge(4040, 270, 90)
	_ice_ledge(4240, 310, 120)
	_ice_ledge(4460, 260, 80)
	_ice_ledge(4640, 300, 110)
	_ice_ledge(4860, 250, 80)
	_ice_ledge(5040, 300, 120)
	_ice_ledge(5260, 270, 90)
	_ice_ledge(5460, 310, 110)
	_ice_ledge(5680, 260, 80)
	_ice_ledge(5860, 300, 120)
	_ice_ledge(6080, 280, 100)
	_ice_ledge(6280, 310, 90)
	add_hazard(Vector2(3320, 252), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_hazard(Vector2(4500, 252), Vector2(40, 16), 1, false, Color("d8e8f0"), SPIKES)
	add_hazard(Vector2(5720, 252), Vector2(36, 40), 1, false, Color("7ad0e0"), CRYSTAL)
	add_decor("res://assets/sprites/objects/crystal_jump_pillar.png", Vector2(3900, 300), Vector2(16, 40), -2)
	add_decor("res://assets/sprites/objects/obsidian_ruin_gate.png", Vector2(5100, 340), Vector2(34, 42), -2)
	_spawn_reptoid(Vector2(3500, 299))
	_spawn_reptoid(Vector2(4700, 299))
	_spawn_reptoid(Vector2(5900, 299))
	_spawn_bat(Vector2(4100, 190))
	_spawn_bat(Vector2(5400, 180))
	add_foe("frost_spider", Vector2(3320, 259))
	add_foe("frost_leech_slug", Vector2(4280, 309))
	add_foe("ice_worm", Vector2(5500, 309))
	add_item(Vector2(3680, 234), "charm")
	add_item(Vector2(6080, 264), "berries")


func _ice_ledge(x: float, y: float, w: float) -> void:
	solid(x, y, w, 16, Color("9ec4d4"), STONE)
	add_ice(x, y - 12, w, 16)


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
