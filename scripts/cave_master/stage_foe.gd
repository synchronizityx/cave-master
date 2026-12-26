class_name StageFoe
extends Critter

## Native PDF stage enemies. Each kind keeps a readable tell and a trimmed body.

var kind: String = "raptor"
var home: Vector2 = Vector2.ZERO
var clock: float = 0.0
var tell: float = 0.0
var voice_cd: float = 0.0
var mode: String = "walk"
var art_path: String = ""
var body_size: Vector2 = Vector2(24, 18)
var hp: int = 2
var voice: String = ""


func setup(foe_kind: String) -> void:
	kind = foe_kind


func _ready() -> void:
	_configure()
	var strip := _anim_strip()
	if strip.path != "" and ResourceLoader.exists(strip.path):
		art_path = strip.path
		build_sheet(strip.path, strip.cell, strip.frames, 8.0, _fit_scale(), body_size, hp, 1)
	else:
		build_actor(art_path, body_size, hp, 1, 1, Vector2.ZERO, _fit_scale())
	if mode == "fly" or mode == "hover" or mode == "drop":
		collision_mask = 0
	super()
	home = global_position
	if sprite:
		sprite.position = Vector2(0, -body_size.y * 0.5)


func _configure() -> void:
	match kind:
		"raptor":
			art_path = "res://assets/sprites/enemies/raptor.png"
			body_size = Vector2(28, 18)
			hp = 2
			mode = "chase"
			voice = "enemy_reptoid_snarl.ogg"
		"pterodactyl":
			art_path = "res://assets/sprites/enemies/pterodactyl.png"
			body_size = Vector2(30, 14)
			hp = 2
			mode = "fly"
			voice = "enemy_bat_screech.ogg"
		"jungle_spider":
			art_path = "res://assets/sprites/enemies/jungle_spider.png"
			body_size = Vector2(24, 22)
			hp = 2
			mode = "drop"
			voice = "enemy_snake_hiss.ogg"
		"spitting_mudskipper":
			art_path = "res://assets/sprites/enemies/spitting_mudskipper.png"
			body_size = Vector2(24, 16)
			hp = 2
			mode = "spit"
			voice = "enemy_snake_hiss.ogg"
		"fire_salamander":
			art_path = "res://assets/sprites/enemies/fire_salamander.png"
			body_size = Vector2(28, 12)
			hp = 2
			mode = "chase"
			voice = "enemy_reptoid_snarl.ogg"
		"obsidian_imp":
			art_path = "res://assets/sprites/enemies/obsidian_imp.png"
			body_size = Vector2(22, 22)
			hp = 3
			mode = "melee"
			voice = "enemy_reptoid_snarl.ogg"
		"magma_crawler":
			art_path = "res://assets/sprites/enemies/magma_crawler.png"
			body_size = Vector2(28, 18)
			hp = 3
			mode = "spit"
			voice = "enemy_snake_hiss.ogg"
		"fire_elemental":
			art_path = "res://assets/sprites/enemies/fire_elemental.png"
			body_size = Vector2(18, 26)
			hp = 2
			mode = "hover"
			voice = "enemy_plant_chomp.ogg"
		"frost_spider":
			art_path = "res://assets/sprites/enemies/frost_spider.png"
			body_size = Vector2(26, 18)
			hp = 2
			mode = "chase"
			voice = "enemy_ice_golem.ogg"
		"frost_leech_slug":
			art_path = "res://assets/sprites/enemies/frost_leech_slug.png"
			body_size = Vector2(26, 14)
			hp = 2
			mode = "walk"
			voice = "enemy_ice_golem.ogg"
		"ice_worm":
			art_path = "res://assets/sprites/enemies/ice_worm.png"
			body_size = Vector2(22, 28)
			hp = 3
			mode = "burrow"
			voice = "enemy_ice_golem.ogg"
		"acid_ant_soldier":
			art_path = "res://assets/sprites/enemies/acid_ant_soldier.png"
			body_size = Vector2(26, 16)
			hp = 2
			mode = "spit"
			voice = "enemy_snake_hiss.ogg"
		"swarming_wasp":
			art_path = "res://assets/sprites/enemies/swarming_wasp.png"
			body_size = Vector2(22, 20)
			hp = 1
			mode = "fly"
			voice = "enemy_bat_screech.ogg"
		"toxic_spitter_beetle":
			art_path = "res://assets/sprites/enemies/toxic_spitter_beetle.png"
			body_size = Vector2(30, 14)
			hp = 3
			mode = "spit"
			voice = "enemy_snake_hiss.ogg"
		"insectoid_drone":
			art_path = "res://assets/sprites/enemies/insectoid_drone.png"
			body_size = Vector2(22, 20)
			hp = 2
			mode = "fly"
			voice = "enemy_bat_screech.ogg"
		"abyssal_crawler":
			art_path = "res://assets/sprites/enemies/abyssal_crawler.png"
			body_size = Vector2(28, 14)
			hp = 3
			mode = "chase"
			voice = "enemy_reptoid_snarl.ogg"
		"spore_mushroom":
			art_path = "res://assets/sprites/enemies/maneater_plant.png"
			body_size = Vector2(22, 24)
			hp = 2
			mode = "spit"
			voice = "enemy_plant_chomp.ogg"
		_:
			art_path = "res://assets/sprites/enemies/raptor.png"


func _anim_strip() -> Dictionary:
	match kind:
		"spitting_mudskipper":
			return {"path": "res://assets/sprites/enemies_anim/mudskipper_anim.png", "cell": Vector2(208, 100), "frames": 4}
		"fire_salamander":
			return {"path": "res://assets/sprites/enemies_anim/fire_salamander_anim.png", "cell": Vector2(180, 122), "frames": 4}
		"obsidian_imp":
			return {"path": "res://assets/sprites/enemies_anim/obsidian_imp_anim.png", "cell": Vector2(152, 122), "frames": 4}
		"magma_crawler":
			return {"path": "res://assets/sprites/enemies_anim/magma_crawler_anim.png", "cell": Vector2(224, 152), "frames": 4}
		"frost_spider":
			return {"path": "res://assets/sprites/enemies_anim/frost_spider_anim.png", "cell": Vector2(528, 148), "frames": 4}
		"frost_leech_slug":
			return {"path": "res://assets/sprites/enemies_anim/frost_leech_anim.png", "cell": Vector2(154, 116), "frames": 4}
		"acid_ant_soldier":
			return {"path": "res://assets/sprites/enemies_anim/acid_ant_anim.png", "cell": Vector2(188, 110), "frames": 4}
		"toxic_spitter_beetle":
			return {"path": "res://assets/sprites/enemies_anim/toxic_spitter_anim.png", "cell": Vector2(288, 136), "frames": 5}
		"spore_mushroom":
			return {"path": "res://assets/sprites/enemies_anim/spore_mushroom_anim.png", "cell": Vector2(130, 114), "frames": 4}
		_:
			return {"path": "", "cell": Vector2.ZERO, "frames": 1}


func _fit_scale() -> float:
	if not ResourceLoader.exists(art_path):
		return 0.2
	var tex := load(art_path) as Texture2D
	if tex == null:
		return 0.2
	var strip := _anim_strip()
	var size: Vector2 = strip.cell if strip.path == art_path else tex.get_size()
	if size.x <= 0.0 or size.y <= 0.0:
		return 0.2
	return minf(body_size.x / size.x, body_size.y / size.y) * 1.15


func _physics_process(delta: float) -> void:
	if dead:
		return
	clock += delta
	voice_cd = maxf(voice_cd - delta, 0.0)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	match mode:
		"fly":
			_fly(delta, player)
		"hover":
			_hover(player)
		"drop":
			_drop(delta, player)
		"burrow":
			_burrow(delta, player)
		"spit":
			_ground(delta, player, 18.0)
			try_spit(delta, 150.0, 80.0, _spit_tint())
		"melee":
			_melee(delta, player)
		"chase":
			_ground(delta, player, 54.0)
		_:
			_ground(delta, player, 22.0)
	if player and absf(player.global_position.x - global_position.x) < 140.0:
		_voice()


func _ground(delta: float, player: Node2D, speed: float) -> void:
	apply_gravity(delta)
	velocity.x = 0.0
	if player and absf(player.global_position.x - global_position.x) < 170.0:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
		if absf(player.global_position.x - global_position.x) > 20.0:
			velocity.x = speed * float(facing)
		if is_on_floor() and not _ground_ahead(facing):
			velocity.x = 0.0
	move_and_slide()


func _melee(delta: float, player: Node2D) -> void:
	apply_gravity(delta)
	velocity.x = 0.0
	contact.monitoring = false
	if player and absf(player.global_position.x - global_position.x) < 150.0:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
		tell -= delta
		if absf(player.global_position.x - global_position.x) > 28.0:
			velocity.x = 36.0 * float(facing)
			flash(Color.WHITE)
		elif tell <= 0.0:
			contact.monitoring = true
			flash(Color(1.0, 0.7, 0.4))
			tell = 0.85
		else:
			flash(Color(1.0, 0.85, 0.55))
		if is_on_floor() and not _ground_ahead(facing):
			velocity.x = 0.0
	move_and_slide()


func _ground_ahead(face: int) -> bool:
	var space := get_world_2d().direct_space_state
	var from := global_position + Vector2((body_size.x * 0.5 + 6.0) * float(face), 2.0)
	var to := from + Vector2(0, 28.0)
	return not space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1)).is_empty()


func _fly(delta: float, player: Node2D) -> void:
	var target := home
	if player and absf(player.global_position.x - home.x) < 150.0:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
		target = player.global_position + Vector2(-18.0 * float(facing), -28.0 + sin(clock * 3.4) * 10.0)
	else:
		target = home + Vector2(sin(clock * 1.6) * 28.0, sin(clock * 2.4) * 10.0)
	global_position = global_position.move_toward(target, 70.0 * delta)


func _hover(player: Node2D) -> void:
	global_position = home + Vector2(sin(clock * 1.4) * 16.0, sin(clock * 2.2) * 12.0)
	if player:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
	try_spit(get_physics_process_delta_time(), 140.0, 70.0, Color("ff8a3a"))


func _drop(delta: float, player: Node2D) -> void:
	if player and absf(player.global_position.x - home.x) < 40.0 and global_position.y < home.y + 70.0:
		global_position.y += 90.0 * delta
		flash(Color(1.0, 0.7, 0.55))
	elif global_position.y > home.y + 2.0 and (player == null or absf(player.global_position.x - home.x) > 70.0):
		global_position.y = move_toward(global_position.y, home.y, 40.0 * delta)
		flash(Color.WHITE)


func _burrow(delta: float, player: Node2D) -> void:
	apply_gravity(delta)
	var hidden := fmod(clock, 2.6) < 0.9
	visible = not hidden
	contact.monitoring = not hidden
	hurtbox.monitorable = not hidden
	velocity.x = 0.0
	if player and not hidden:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
		if absf(player.global_position.x - global_position.x) < 120.0:
			velocity.x = 40.0 * float(facing)
	move_and_slide()


func _spit_tint() -> Color:
	match kind:
		"magma_crawler":
			return Color("ff7a32")
		"acid_ant_soldier", "toxic_spitter_beetle":
			return Color("b6e04a")
		_:
			return Color("7dff6a")


func _voice() -> void:
	if voice == "" or voice_cd > 0.0:
		return
	voice_cd = 2.4
	AudioHub.play_sfx(voice, -6.0, 0.94, 1.06)
