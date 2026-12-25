class_name Level1
extends LevelStage

## Descent and sunken jungle. Mushrooms, a swinging log, campfire, and the Man-Eater.

const STONE := "res://assets/sprites/objects/stone_platform.png"
const WOOD := "res://assets/sprites/objects/wood_platform.png"
const SPIKES := "res://assets/sprites/objects/bone_spikes.png"
const SWING := "res://assets/sprites/objects/swinging_log.png"

var boss: ManEater
var swing: Node2D
var swing_time: float = 0.0


func _ready() -> void:
	level_width = 6800.0
	level_height = 740.0
	kill_y = 760.0
	exit_open = false
	ground_tex = load("res://assets/sprites/tiles_pdf/l1_moss_stone_tiles.png")
	platform_tex = load("res://assets/sprites/tiles_pdf/l1_vine_ledges.png")
	panorama(1)
	solid(0, 100, 140, 16, Color("5d6b45"), STONE)
	add_prop("crate", Vector2(96, 100))
	drop_fangs(Vector2(70, 88), 8)
	solid(20, 190, 110, 32, Color("5d6b45"), WOOD)
	solid(150, 280, 120, 14, Color("5d6b45"), STONE)
	solid(10, 370, 150, 32, Color("5d6b45"), WOOD)
	solid(180, 450, 160, 16, Color("4e5c3c"), STONE)
	add_hazard(Vector2(70, 185), Vector2(36, 14), 1, false, Color("d8d2c4"), SPIKES)
	solid(0, 520, 6800, 40, Color("3e4a32"), STONE)
	solid(420, 430, 90, 32, Color("5d6b45"), WOOD)
	add_prop("mushroom", Vector2(470, 520))
	solid(520, 360, 100, 16, Color("5d6b45"), STONE)
	add_item(Vector2(560, 344), "charm")
	add_item(Vector2(300, 500), "berries")
	add_torch(Vector2(300, 520))
	add_torch(Vector2(900, 520))
	add_torch(Vector2(1600, 520))
	add_torch(Vector2(2300, 520))
	add_torch(Vector2(3000, 520))
	spawn_pauj(Vector2(48, 99))
	_spawn_snake(Vector2(640, 519))
	_spawn_snake(Vector2(1180, 519))
	_spawn_plant(Vector2(860, 519))
	_spawn_bat(Vector2(1280, 450))
	_spawn_bat(Vector2(1720, 430))
	_make_swing(Vector2(1080, 458))
	add_prop("crate", Vector2(1420, 520))
	add_item(Vector2(1540, 500), "spear", 4)
	add_prop("campfire", Vector2(1880, 520))
	add_smash(Vector2(2140, 470), Vector2(22, 100), WOOD, ["arrow", "spear", "lava"], Color("2f6b32"))
	add_item(Vector2(2360, 500), "totem")
	_extend_jungle()
	boss = ManEater.new()
	boss.position = Vector2(6260, 519)
	add_child(boss)
	boss.defeated.connect(_on_boss_down)
	add_exit(Vector2(6660, 488), Vector2(36, 52), Color("c4a15a"))
	dress_stage(1)


func _extend_jungle() -> void:
	solid(3520, 430, 100, 16, Color("5d6b45"), STONE)
	solid(3720, 360, 90, 16, Color("5d6b45"), STONE)
	solid(3940, 430, 110, 32, Color("5d6b45"), WOOD)
	solid(4180, 470, 140, 16, Color("4e5c3c"), "res://assets/sprites/objects/ancient_bone_bridge.png")
	solid(4480, 400, 90, 16, Color("5d6b45"), STONE)
	solid(4720, 450, 120, 16, Color("5d6b45"), STONE)
	add_decor("res://assets/sprites/objects/obsidian_ruin_gate.png", Vector2(4300, 520), Vector2(36, 44), -2)
	add_decor("res://assets/sprites/objects/crystal_jump_pillar.png", Vector2(4560, 520), Vector2(18, 40), -2)
	add_torch(Vector2(3600, 520))
	add_torch(Vector2(4400, 520))
	add_torch(Vector2(5200, 520))
	add_torch(Vector2(6000, 520))
	_spawn_snake(Vector2(3680, 519))
	_spawn_plant(Vector2(4100, 519))
	_spawn_snake(Vector2(4860, 519))
	_spawn_bat(Vector2(4500, 430))
	_spawn_bat(Vector2(5400, 420))
	add_item(Vector2(3760, 344), "charm")
	add_item(Vector2(5200, 500), "berries")
	add_prop("campfire", Vector2(5480, 520))
	add_prop("crate", Vector2(5720, 520))
	add_foe("jungle_spider", Vector2(5000, 430))
	add_foe("spitting_mudskipper", Vector2(5900, 519))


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
	var hazard := add_hazard(at + Vector2(0, 18), Vector2(58, 36), 1, false, Color("6b4424"), SWING)
	hazard.reparent(swing)
	hazard.position = Vector2(0, 18)
	if ResourceLoader.exists("res://assets/sprites/enemies_anim/swinging_log_anim.png"):
		var spin := AnimatedSprite2D.new()
		var frames := SpriteFrames.new()
		frames.add_animation("swing")
		frames.set_animation_speed("swing", 8.0)
		frames.set_animation_loop("swing", true)
		var sheet := load("res://assets/sprites/enemies_anim/swinging_log_anim.png") as Texture2D
		for i in 4:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(i * 142, 0, 142, 100)
			frames.add_frame("swing", atlas)
		spin.sprite_frames = frames
		spin.scale = Vector2(58.0 / 142.0, 36.0 / 100.0)
		spin.play("swing")
		swing.add_child(spin)
		spin.position = Vector2(0, 18)
	elif ResourceLoader.exists("res://assets/sprites/objects/spiked_swinging_log.png"):
		var art := Sprite2D.new()
		art.texture = load("res://assets/sprites/objects/spiked_swinging_log.png")
		var tex := art.texture.get_size()
		if tex.x > 0.0 and tex.y > 0.0:
			art.scale = Vector2(58.0 / tex.x, 36.0 / tex.y)
		swing.add_child(art)
		art.position = Vector2(0, 18)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if swing:
		swing_time += delta
		swing.rotation = sin(swing_time * 1.6) * 0.7


func _on_boss_down() -> void:
	exit_open = true
