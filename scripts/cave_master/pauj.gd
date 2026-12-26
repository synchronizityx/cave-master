class_name Pauj
extends GameActor

## Pauj. Walk, sprint, jump, duck, slide, club, throws, and lava.

signal died
signal loadout_changed
signal jumped
signal landed
signal attacked
signal thrown(kind: String)
signal damaged(amount: int)

const CELL := Vector2(660, 156)
const ART_DIR := "res://assets/sprites/player/"

@export var walk_speed: float = 100.0
@export var sprint_speed: float = 168.0
@export var jump_velocity: float = -428.0
@export var ground_accel: float = 1500.0
@export var air_accel: float = 980.0
@export var ground_friction: float = 1700.0
@export var coyote_time: float = 0.15
@export var jump_buffer_time: float = 0.16
@export var jump_cut: float = 0.62
@export var momentum_carry: float = 0.22
@export var apex_hang: float = 0.55
@export var slide_friction: float = 380.0
@export var melee_damage: int = 1
@export var attack_cooldown: float = 0.34
@export var throw_cooldown: float = 0.30
@export var arrow_cooldown: float = 0.22
@export var hurt_invuln: float = 0.7
@export var art_scale: float = 0.36
@export var ice_friction: float = 0.28

var active: bool = true
var coyote: float = 0.0
var jump_buffer: float = 0.0
var stun: float = 0.0
var attack_left: float = 0.0
var throw_left: float = 0.0
var land_left: float = 0.0
var cooldown: float = 0.0
var ducking: bool = false
var sliding: bool = false
var slow: float = 1.0
var on_ice: bool = false
var lava_spray: float = 0.0
var was_on_floor: bool = false
var hitstopping: bool = false
var air_jump: bool = false
var jumps_left: int = 0
var plunging: bool = false
var climbing: bool = false
var slam_left: float = 0.0
var breath_held: bool = false
var carry_dir: int = 1
var carry_time: float = 0.0
var skidding: bool = false
var dust_cd: float = 0.0
var run_hold: float = 0.0
var wall_cling: bool = false
var wall_dir: int = 0
var ez_save_cd: float = 0.0
var ez_safe: Vector2 = Vector2.ZERO
var mount = null

var melee: Hitbox
var lava_box: Hitbox
var body_shape: CollisionShape2D
var anim: AnimatedSprite2D
var camera: Camera2D
var shake: float = 0.0


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	_build()
	max_health = 5
	super()
	health.setup(5)
	add_to_group("player")
	health.depleted.connect(_on_depleted)
	hurtbox.invulnerable_time = hurt_invuln
	melee.damage = melee_damage
	melee.monitoring = false
	lava_box.monitoring = false
	melee.struck.connect(_on_melee_hit)
	refresh_weapon()
	_apply_skin()
	Mode316.boot()
	Mode316.apply_hero(self)
	ez_safe = global_position


func _build() -> void:
	collision_layer = 2
	collision_mask = 1
	body_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 38)
	body_shape.shape = rect
	body_shape.position = Vector2(0, -19)
	add_child(body_shape)

	# GameActor still binds a Sprite2D. The real art is the AnimatedSprite2D.
	sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.visible = false
	add_child(sprite)

	anim = AnimatedSprite2D.new()
	anim.name = "Anim"
	anim.sprite_frames = classic_frames()
	anim.scale = Vector2(art_scale, art_scale)
	anim.position = Vector2(0, -((CELL.y * 0.5) - 4.0) * art_scale)
	add_child(anim)
	if anim.sprite_frames.has_animation("idle"):
		anim.play("idle")

	var health_node := Health.new()
	health_node.name = "Health"
	add_child(health_node)

	hurtbox = _make_hurtbox()
	add_child(hurtbox)

	melee = _make_hitbox("club", melee_damage, true)
	melee.name = "Melee"
	add_child(melee)

	lava_box = _make_hitbox("lava", 1, false)
	lava_box.name = "Lava"
	lava_box.knockback = Vector2(40, -20)
	add_child(lava_box)

	var shadow := Polygon2D.new()
	shadow.name = "Shadow"
	shadow.polygon = PackedVector2Array([
		Vector2(-10, -2), Vector2(10, -2), Vector2(8, 2), Vector2(-8, 2)
	])
	shadow.color = Color(0.08, 0.05, 0.03, 0.35)
	shadow.z_index = -1
	add_child(shadow)

	camera = Camera2D.new()
	camera.name = "Camera2D"
	camera.position_smoothing_enabled = false
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	add_child(camera)


var _classic_frames: SpriteFrames


func classic_frames() -> SpriteFrames:
	if _classic_frames == null:
		_classic_frames = _make_frames()
	return _classic_frames


func _make_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	_fill_frames(frames, "")
	_fill_frames(frames, "axe_")
	_add_strip(frames, "somersault", ART_DIR + "player_somersault.png", 12.0, true)
	_add_strip(frames, "plunge", ART_DIR + "player_plunge_attack.png", 12.0, false)
	_add_strip(frames, "climb", ART_DIR + "player_climb.png", 8.0, true)
	_add_strip(frames, "slide", ART_DIR + "player_slide.png", 10.0, true)
	_add_strip(frames, "overhead_slam", ART_DIR + "player_overhead_slam.png", 12.0, false)
	_add_strip(frames, "axe_spin", ART_DIR + "player_axe_spin.png", 12.0, false)
	_add_strip(frames, "axe_crouch_chop", ART_DIR + "player_axe_crouch_chop.png", 10.0, false)
	return frames


func _fill_frames(frames: SpriteFrames, prefix: String) -> void:
	var strips := {
		"idle": ["player_%sidle.png" % prefix, 6.0, true],
		"run": ["player_%srun.png" % prefix, 10.0, true],
		"crouch": ["player_%scrouch.png" % prefix, 1.0, false],
		"jump": ["player_%sjump.png" % prefix, 1.0, false],
		"fall": ["player_%sfall.png" % prefix, 1.0, false],
		"land": ["player_%sland.png" % prefix, 8.0, false],
		"attack": ["player_%sattack.png" % prefix, 12.0, false],
		"throw": ["player_%sthrow.png" % prefix, 10.0, false],
		"fire_breath": ["player_%sfire_breath.png" % prefix, 8.0, true],
		"hurt": ["player_%shurt.png" % prefix, 1.0, false],
		"death": ["player_%sdeath.png" % prefix, 1.0, false],
	}
	if prefix == "":
		strips["knockback"] = ["player_knockback.png", 6.0, false]
	else:
		strips["slam"] = ["player_axe_slam.png", 10.0, false]
		strips["ice_breath"] = ["player_axe_ice_breath.png", 8.0, true]
		strips["poison_breath"] = ["player_axe_poison_breath.png", 8.0, true]
		strips["water_breath"] = ["player_axe_water_breath.png", 8.0, true]
		strips["knockback"] = ["player_axe_hurt.png", 6.0, false]
	for anim_name in strips.keys():
		var spec: Array = strips[anim_name]
		var key: String = str(anim_name) if prefix == "" else "axe_" + str(anim_name)
		_add_strip(frames, key, ART_DIR + str(spec[0]), float(spec[1]), bool(spec[2]))


func refresh_weapon() -> void:
	if anim == null:
		return
	var next := "idle"
	if anim.sprite_frames and anim.sprite_frames.has_animation(_anim_name("idle")):
		anim.play(_anim_name("idle"))
	melee.damage = 2 if RunState.weapon != "club" else melee_damage
	melee.kind = "obsidian" if RunState.weapon == "obsidian" else ("axe" if RunState.weapon == "axe" else "club")
	var melee_shape := melee.get_child(0) as CollisionShape2D
	if melee_shape and melee_shape.shape is RectangleShape2D:
		var wide := Gauntlet.ez_mode
		var base := Vector2(30, 20) if RunState.weapon != "club" else Vector2(22, 16)
		(melee_shape.shape as RectangleShape2D).size = base + (Vector2(10, 6) if wide else Vector2.ZERO)
	loadout_changed.emit()


func _anim_name(base: String) -> String:
	if RunState.weapon == "axe" or RunState.weapon == "obsidian":
		var key := "axe_" + base
		if anim.sprite_frames and anim.sprite_frames.has_animation(key):
			return key
	return base


func _add_strip(frames: SpriteFrames, anim_name: String, path: String, fps: float, loop: bool) -> bool:
	if not ResourceLoader.exists(path):
		return false
	var sheet := load(path) as Texture2D
	if sheet == null:
		return false
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)
	var count := maxi(int(sheet.get_width() / CELL.x), 1)
	for i in count:
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(i * CELL.x, 0, CELL.x, CELL.y)
		atlas.filter_clip = true
		frames.add_frame(anim_name, atlas)
	return true


func _make_hurtbox() -> Hurtbox:
	var box := Hurtbox.new()
	box.name = "Hurtbox"
	box.collision_layer = 32
	box.collision_mask = 0
	box.monitoring = false
	box.monitorable = true
	box.invulnerable_time = hurt_invuln
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(14, 38)
	shape.shape = rect
	shape.position = Vector2(0, -19)
	box.add_child(shape)
	return box


func _make_hitbox(kind: String, damage: int, latch: bool) -> Hitbox:
	var box := Hitbox.new()
	box.kind = kind
	box.damage = damage
	box.latch_hits = latch
	box.collision_layer = 8
	box.collision_mask = 64 + 128 + 1024
	box.monitoring = false
	box.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(22, 16) if kind == "club" else Vector2(36, 12)
	shape.shape = rect
	box.add_child(shape)
	return box


func set_camera_limits(width: float, height: float) -> void:
	camera.limit_left = 0
	camera.limit_top = -180
	camera.limit_right = int(width)
	if RunState.portrait:
		camera.zoom = Vector2(2.15, 2.15)
		camera.limit_bottom = int(height + 420.0)
	else:
		camera.zoom = Vector2.ONE
		camera.limit_bottom = int(height)
	camera.make_current()


func warp_to(at: Vector2) -> void:
	global_position = at
	velocity = Vector2.ZERO
	reset_physics_interpolation()
	if camera:
		camera.reset_physics_interpolation()
		camera.force_update_scroll()


func _physics_process(delta: float) -> void:
	_tick_attack(delta)
	_tick_lava(delta)
	_tick_boosts(delta)
	if cooldown > 0.0:
		cooldown -= delta
	if throw_left > 0.0:
		throw_left -= delta
	if land_left > 0.0:
		land_left -= delta

	if mount != null and is_instance_valid(mount) and health.current > 0:
		_tick_mounted(delta)
		return
	if not active or health.current <= 0:
		velocity.x = move_toward(velocity.x, 0.0, ground_friction * delta)
		apply_gravity(delta)
		move_and_slide()
		_update_anim()
		return
	if stun > 0.0:
		stun -= delta
		apply_gravity(delta)
		move_and_slide()
		_update_anim()
		return
	if mount != null and is_instance_valid(mount):
		_tick_mounted(delta)
		return
	_try_board_mount()

	var axis := Input.get_axis("move_left", "move_right")
	if RunState.auto_run and axis == 0.0 and not Input.is_action_pressed("duck"):
		axis = float(facing if facing != 0 else 1)
	ducking = Input.is_action_pressed("duck") and is_on_floor()
	if ducking and (sliding or absf(velocity.x) > walk_speed * 0.85):
		sliding = true
	if not ducking:
		sliding = false
	_apply_duck()

	if axis != 0.0 and not ducking:
		run_hold = minf(run_hold + delta, 0.32)
	else:
		run_hold = 0.0
	var pace := lerpf(walk_speed, sprint_speed, clampf(run_hold / 0.28, 0.0, 1.0))
	var speed := pace * slow
	if RunState.feather > 0.0 or RunState.overclock > 0.0:
		speed *= 1.28
	skidding = false
	if sliding:
		velocity.x = move_toward(velocity.x, 0.0, slide_friction * delta)
	elif ducking:
		velocity.x = move_toward(velocity.x, axis * speed * 0.35, ground_friction * delta)
	else:
		var target := axis * speed
		var rate := ground_accel if is_on_floor() else air_accel
		if axis == 0.0 and is_on_floor():
			var slide := 0.42 if on_ice else 1.0
			rate = ground_friction * slide * (ice_friction if on_ice else 1.0)
			if absf(velocity.x) > walk_speed:
				skidding = true
		elif axis != 0.0 and signf(axis) != signf(velocity.x) and absf(velocity.x) > walk_speed * 0.6:
			skidding = true
			rate = ground_friction * (0.38 if on_ice else 0.72)
		elif is_on_floor() and on_ice:
			rate = ground_accel * 0.32
		elif is_on_floor():
			rate = ground_accel * 0.82
		velocity.x = move_toward(velocity.x, target, rate * delta)
	if axis != 0.0 and not sliding:
		facing = 1 if axis > 0.0 else -1
		carry_dir = facing
		carry_time = momentum_carry
	elif carry_time > 0.0:
		carry_time -= delta
	if skidding and is_on_floor():
		_puff_dust(delta)
		if dust_cd <= 0.0:
			AudioHub.play_sfx("skid_slide.ogg", -6.0, 0.94, 1.06)
	climbing = _try_ladder(delta)
	_try_lever()
	_try_wall_cling(delta)
	_ez_assist(delta)

	apply_gravity(delta)
	if not is_on_floor() and absf(velocity.y) < 46.0:
		velocity.y += gravity * (apex_hang - 1.0) * delta
	if is_on_floor():
		coyote = coyote_time
	else:
		coyote -= delta
	if Input.is_action_just_pressed("jump"):
		jump_buffer = jump_buffer_time
	else:
		jump_buffer -= delta
	if climbing:
		jump_buffer = 0.0
		coyote = 0.0
	elif jump_buffer > 0.0 and _wall_jump():
		pass
	elif jump_buffer > 0.0 and coyote > 0.0 and not ducking:
		velocity.y = jump_velocity * (1.08 if RunState.overclock > 0.0 else 1.0)
		if absf(velocity.x) < walk_speed * 0.55 and carry_time > 0.0:
			velocity.x = float(carry_dir) * maxf(absf(velocity.x), walk_speed)
		coyote = 0.0
		jump_buffer = 0.0
		jumps_left = 2 if (RunState.feather > 0.0 or RunState.overclock > 0.0) else 1
		air_jump = jumps_left > 0
		jumped.emit()
		AudioHub.play_jump()
	elif jump_buffer > 0.0 and jumps_left > 0 and not is_on_floor() and not ducking:
		velocity.y = jump_velocity * 0.92
		jumps_left -= 1
		air_jump = jumps_left > 0
		jump_buffer = 0.0
		jumped.emit()
		AudioHub.play_jump()
	if Input.is_action_just_released("jump") and velocity.y < jump_velocity * 0.35:
		velocity.y *= jump_cut

	if RunState.rift_peace:
		if Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("interact"):
			_pat_kid()
	elif Input.is_action_just_pressed("attack") and not RunState.club_in_hand:
		_recall_thrown()
	elif Input.is_action_just_pressed("attack") and cooldown <= 0.0 and RunState.club_in_hand:
		_ez_magnet()
		if not is_on_floor() and Input.is_action_pressed("duck"):
			_plunge()
		elif ducking and (RunState.weapon == "axe" or RunState.weapon == "obsidian"):
			_slam()
		elif not is_on_floor() and (RunState.weapon == "axe" or RunState.weapon == "obsidian"):
			_spin()
		elif Mode316.enabled:
			_wrestle()
		else:
			_swing()
	elif not RunState.rift_peace and Input.is_action_just_pressed("throw_club") and cooldown <= 0.0 and RunState.club_in_hand:
		_throw_club()
	elif not RunState.rift_peace and Input.is_action_just_pressed("throw_arrow") and cooldown <= 0.0 and (RunState.spears > 0 or RunState.arrows > 0):
		_throw_arrow()

	move_and_slide()
	_try_ledge()
	if is_on_floor() and not was_on_floor:
		land_left = 0.12
		landed.emit()
		if plunging:
			_plunge_impact()
	was_on_floor = is_on_floor()
	if is_on_floor():
		jumps_left = 0
		air_jump = false
		plunging = false
	_update_anim()
	Psychic.tick(self)


func _apply_duck() -> void:
	var rect := body_shape.shape as RectangleShape2D
	var hurt_shape := hurtbox.get_child(0) as CollisionShape2D
	var hurt_rect := hurt_shape.shape as RectangleShape2D
	if ducking:
		rect.size = Vector2(14, 18)
		body_shape.position = Vector2(0, -9)
		hurt_rect.size = Vector2(14, 18)
		hurt_shape.position = Vector2(0, -9)
	else:
		rect.size = Vector2(14, 38)
		body_shape.position = Vector2(0, -19)
		hurt_rect.size = Vector2(14, 38)
		hurt_shape.position = Vector2(0, -19)


func _tick_attack(delta: float) -> void:
	melee.position = Vector2((22 if Gauntlet.ez_mode else 18) * facing, -18)
	melee.knock_sign = facing
	if attack_left <= 0.0:
		return
	attack_left -= delta
	if attack_left <= 0.0:
		melee.monitoring = false


func _swing() -> void:
	attack_left = 0.18
	cooldown = attack_cooldown
	melee.reset_hits()
	melee.monitoring = true
	if RunState.ronin > 0.0:
		melee.damage = maxi(melee.damage, 3)
	attacked.emit()
	AudioHub.play_attack()
	FxKit.slash(get_parent(), global_position, facing)


func _slam() -> void:
	slam_left = 0.22
	attack_left = 0.22
	cooldown = attack_cooldown + 0.08
	melee.reset_hits()
	melee.monitoring = true
	melee.damage = 3
	attacked.emit()
	AudioHub.play_attack()
	FxKit.burst(get_parent(), global_position + Vector2(8 * facing, -4), "fx_stone_shard.png", 7)


func _spin() -> void:
	attack_left = 0.24
	cooldown = attack_cooldown
	melee.reset_hits()
	melee.monitoring = true
	melee.damage = 2
	attacked.emit()
	AudioHub.play_attack()
	FxKit.slash(get_parent(), global_position, facing)


func _plunge() -> void:
	plunging = true
	attack_left = 0.28
	cooldown = attack_cooldown
	velocity.y = maxf(velocity.y, 280.0)
	melee.reset_hits()
	melee.monitoring = true
	melee.damage = 3
	melee.position = Vector2(0, -4)
	attacked.emit()
	AudioHub.play_attack()


func _plunge_impact() -> void:
	plunging = false
	shake = 0.16
	FxKit.burst(get_parent(), global_position + Vector2(0, -2), "fx_dust_puff.png", 8)
	FxKit.burst(get_parent(), global_position, "fx_stone_shard.png", 6)
	_hitstop()


func _throw_club() -> void:
	RunState.club_in_hand = false
	cooldown = throw_cooldown
	throw_left = 0.36
	loadout_changed.emit()
	thrown.emit("club")
	AudioHub.play_throw()
	var shot := Flyer.new()
	shot.kind = "club"
	shot.texture_path = "res://assets/sprites/projectiles/thrown_club_spin.png"
	if RunState.weapon == "axe" or RunState.weapon == "obsidian":
		shot.texture_path = "res://assets/sprites/projectiles/thrown_axe_spin.png"
	shot.recoverable = true
	get_parent().add_child(shot)
	shot.global_position = global_position + Vector2(10 * facing, -16)
	shot.launch(facing, 210.0, -40.0)


func _throw_arrow() -> void:
	cooldown = arrow_cooldown
	throw_left = 0.28
	var shot := Flyer.new()
	if RunState.spears > 0:
		RunState.spears -= 1
		shot.kind = "spear"
		shot.texture_path = "res://assets/sprites/projectiles/bone_spear_flight.png"
		shot.pierce = 2
		thrown.emit("spear")
		AudioHub.play_throw()
	else:
		RunState.arrows -= 1
		shot.kind = "arrow"
		shot.texture_path = "res://assets/sprites/projectiles/flint_arrow.png"
		thrown.emit("arrow")
		AudioHub.play_sfx("club_whoosh.ogg", -3.0, 0.90, 1.10)
	loadout_changed.emit()
	shot.recoverable = false
	get_parent().add_child(shot)
	shot.global_position = global_position + Vector2(12 * facing, -16)
	if shot.velocity == Vector2.ZERO:
		shot.launch(facing, 340.0 if shot.kind == "spear" else 280.0, 0.0)


func throw_special(kind: String) -> void:
	cooldown = arrow_cooldown
	throw_left = 0.28
	var shot := Flyer.new()
	shot.kind = kind
	shot.recoverable = false
	match kind:
		"knife":
			shot.texture_path = "res://assets/sprites/projectiles/flint_knife_flight.png"
		"sling":
			shot.texture_path = "res://assets/sprites/projectiles/stone_sling_shot.png"
		_:
			shot.kind = "club"
			shot.texture_path = "res://assets/sprites/projectiles/thrown_axe_spin.png"
			shot.recoverable = true
	thrown.emit(kind)
	AudioHub.play_throw()
	get_parent().add_child(shot)
	shot.global_position = global_position + Vector2(12 * facing, -16)
	shot.launch(facing, 300.0 if kind != "sling" else 260.0, -20.0 if kind == "sling" else 0.0)


func _tick_lava(delta: float) -> void:
	var charge := RunState.breath_charge if RunState.breath != "" else RunState.lava
	var power_held := Input.is_action_pressed("lava") or (Input.is_action_pressed("interact") and not near_interactable())
	var spraying := active and power_held and charge > 0.0
	if active and Input.is_action_just_pressed("interact") and not near_interactable() and charge <= 0.0 and Mode316.psychic_ready():
		Psychic.channel(self, Mode316.psychic_kind())
	if spraying and not breath_held:
		AudioHub.play_breath(RunState.breath if RunState.breath != "" else "fire")
	breath_held = spraying
	lava_box.monitoring = spraying
	lava_box.knock_sign = facing
	lava_box.position = Vector2(22 * facing, -14)
	lava_box.kind = RunState.breath if RunState.breath != "" else "lava"
	lava_box.damage = 1
	lava_box.knockback = Vector2(120, -40) if RunState.breath == "water" else Vector2(40, -20)
	if spraying:
		if RunState.breath != "":
			RunState.breath_charge = maxf(RunState.breath_charge - delta, 0.0)
		else:
			RunState.lava = maxf(RunState.lava - delta, 0.0)
		lava_spray = 0.08
		loadout_changed.emit()
		if RunState.breath == "ice":
			var stage := get_parent()
			if stage is LevelStage:
				EnvMech.freeze_lava(stage as LevelStage, global_position + Vector2(28 * facing, 0))
		if RunState.breath == "water":
			for cloud in get_tree().get_nodes_in_group("spore_cloud"):
				if cloud is Node2D and global_position.distance_to((cloud as Node2D).global_position) < 48.0:
					cloud.queue_free()
	elif lava_spray > 0.0:
		lava_spray -= delta


func _tick_boosts(delta: float) -> void:
	if RunState.shield > 0.0:
		RunState.shield = maxf(RunState.shield - delta, 0.0)
	if RunState.feather > 0.0:
		RunState.feather = maxf(RunState.feather - delta, 0.0)
	if RunState.ronin > 0.0:
		RunState.ronin = maxf(RunState.ronin - delta, 0.0)
	if RunState.overclock > 0.0:
		RunState.overclock = maxf(RunState.overclock - delta, 0.0)
	if slam_left > 0.0:
		slam_left -= delta
		if slam_left <= 0.0:
			melee.damage = 2 if RunState.weapon != "club" else melee_damage


func _try_ledge() -> void:
	if is_on_floor() or velocity.y < 0.0 or ducking:
		return
	var axis := Input.get_axis("move_left", "move_right")
	if axis == 0.0:
		return
	var space := get_world_2d().direct_space_state
	var from := global_position + Vector2(8 * axis, -26)
	var to := from + Vector2(10 * axis, 0)
	var query := PhysicsRayQueryParameters2D.create(from, to, 1)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return
	var lip := global_position + Vector2(10 * axis, -30)
	var down := PhysicsRayQueryParameters2D.create(lip, lip + Vector2(0, 16), 1)
	var top := space.intersect_ray(down)
	if top.is_empty():
		return
	global_position.y = top.position.y
	velocity = Vector2.ZERO


func _update_anim() -> void:
	if anim == null or anim.sprite_frames == null:
		return
	anim.flip_h = facing < 0
	var next := "idle"
	if health != null and health.current <= 0:
		next = "death"
	elif stun > 0.0:
		next = "knockback" if absf(velocity.x) > 20.0 else "hurt"
	elif plunging:
		next = "plunge"
	elif slam_left > 0.0:
		next = "axe_crouch_chop" if anim.sprite_frames.has_animation("axe_crouch_chop") else "slam"
	elif Mode316.enabled and attack_left > 0.0 and not is_on_floor() and anim.sprite_frames.has_animation("dive"):
		next = "dive"
	elif Mode316.enabled and attack_left > 0.0:
		next = "chair" if anim.sprite_frames.has_animation("chair") else "attack"
	elif attack_left > 0.0 and not is_on_floor() and (RunState.weapon == "axe" or RunState.weapon == "obsidian"):
		next = "axe_spin"
	elif attack_left > 0.0 and RunState.weapon == "club":
		next = "overhead_slam" if anim.sprite_frames.has_animation("overhead_slam") else "attack"
	elif attack_left > 0.0:
		next = "attack"
	elif throw_left > 0.0:
		next = "throw"
	elif lava_spray > 0.0:
		next = _breath_anim()
	elif climbing:
		next = "climb"
	elif sliding:
		next = "slide"
	elif ducking:
		next = "crouch"
	elif not is_on_floor() and jumps_left < (2 if (RunState.feather > 0.0 or RunState.overclock > 0.0) else 1) and anim.sprite_frames.has_animation("somersault"):
		next = "somersault"
	elif not is_on_floor() and velocity.y < 0.0:
		next = "jump"
	elif not is_on_floor():
		next = "fall"
	elif land_left > 0.0:
		next = "land"
	elif skidding:
		next = "slide"
	elif absf(velocity.x) > 12.0:
		next = "run"
	next = _anim_name(next)
	if not anim.sprite_frames.has_animation(next):
		next = _anim_name("idle") if anim.sprite_frames.has_animation(_anim_name("idle")) else next
	if anim.animation != next:
		anim.play(next)
	if next.ends_with("run"):
		anim.speed_scale = clampf(absf(velocity.x) / walk_speed, 0.75, 1.55)
	else:
		anim.speed_scale = 1.0


func _breath_anim() -> String:
	match RunState.breath:
		"ice":
			return "ice_breath"
		"poison":
			return "poison_breath"
		"water":
			return "water_breath"
		_:
			return "fire_breath"


func context_action(upper_half: bool = false) -> void:
	if not active or cooldown > 0.0:
		return
	if _strike_ready():
		if Mode316.enabled:
			_wrestle()
		else:
			_swing()
		return
	if not upper_half and not _jump_context():
		return
	jump_buffer = jump_buffer_time
	if coyote > 0.0 and not ducking:
		velocity.y = jump_velocity
		if absf(velocity.x) < walk_speed * 0.55 and carry_time > 0.0:
			velocity.x = float(carry_dir) * maxf(absf(velocity.x), walk_speed)
		coyote = 0.0
		jump_buffer = 0.0
		jumps_left = 2 if (RunState.feather > 0.0 or RunState.overclock > 0.0) else 1
		air_jump = jumps_left > 0
		jumped.emit()
		AudioHub.play_jump()
	elif jumps_left > 0 and not is_on_floor():
		velocity.y = jump_velocity * 0.92
		jumps_left -= 1
		air_jump = jumps_left > 0
		jump_buffer = 0.0
		jumped.emit()
		AudioHub.play_jump()


func _jump_context() -> bool:
	if not is_on_floor():
		return true
	var space := get_world_2d().direct_space_state
	var face := facing
	var gap_from := global_position + Vector2(16 * face, -2)
	var gap_to := gap_from + Vector2(0, 46)
	if space.intersect_ray(PhysicsRayQueryParameters2D.create(gap_from, gap_to, 1)).is_empty():
		return true
	var wall_from := global_position + Vector2(10 * face, -22)
	var wall_to := wall_from + Vector2(28 * face, 0)
	if not space.intersect_ray(PhysicsRayQueryParameters2D.create(wall_from, wall_to, 1)).is_empty():
		return true
	for node in get_tree().get_nodes_in_group("hazard"):
		if node is Node2D and _ahead_of(node as Node2D, face, 40.0, 32.0):
			return true
	return false


func _strike_ready() -> bool:
	var face := facing
	for node in get_tree().get_nodes_in_group("enemy"):
		if node is Node2D and _ahead_of(node as Node2D, face, 42.0, 36.0):
			return true
	for node in get_tree().get_nodes_in_group("smashable"):
		if node is Smashable and not (node as Smashable).broken and _ahead_of(node as Node2D, face, 36.0, 32.0):
			return true
	for node in get_tree().get_nodes_in_group("enemy_shot"):
		if node is Node2D and _ahead_of(node as Node2D, face, 40.0, 30.0):
			return true
	return false


func _ahead_of(other: Node2D, face: int, reach: float, height: float) -> bool:
	var dx := (other.global_position.x - global_position.x) * float(face)
	var dy := absf(other.global_position.y - global_position.y)
	return dx > -6.0 and dx < reach and dy < height


func _puff_dust(delta: float) -> void:
	dust_cd -= delta
	if dust_cd > 0.0:
		return
	dust_cd = 0.08
	FxKit.puff(get_parent(), global_position + Vector2(-6.0 * float(facing), -2), "fx_dust_puff.png", 14.0)


func _try_ladder(delta: float) -> bool:
	var climbing := false
	for node in get_tree().get_nodes_in_group("ladder"):
		if node is Area2D and (node as Area2D).overlaps_body(self):
			climbing = true
			break
	if not climbing:
		return false
	if not Mode316.vine_voiced:
		for node in get_tree().get_nodes_in_group("vine"):
			if node is Area2D and (node as Area2D).overlaps_body(self):
				Mode316.vine_voiced = true
				AudioHub.play_voice("vine_climb.ogg")
				break
	var climb := Input.get_axis("duck", "jump")
	if climb != 0.0:
		velocity.y = -climb * 70.0
		velocity.x *= 0.4
	elif not is_on_floor():
		velocity.y = minf(velocity.y, 20.0)
	return true


func _pat_kid() -> void:
	cooldown = 0.45
	attacked.emit()
	AudioHub.play_voice("fam_pat_grunt.ogg")


func _try_board_mount() -> void:
	if not Input.is_action_just_pressed("interact"):
		return
	var stage := get_parent()
	if stage == null:
		return
	for child in stage.get_children():
		if child.has_method("nearby") and child.has_method("board") and child.nearby(self):
			child.board(self)
			return


func _tick_mounted(delta: float) -> void:
	_tick_attack(delta)
	_tick_lava(delta)
	_tick_boosts(delta)
	if cooldown > 0.0:
		cooldown -= delta
	_update_anim()
	Psychic.tick(self)


func _try_lever() -> void:
	if not Input.is_action_just_pressed("interact"):
		return
	for node in get_tree().get_nodes_in_group("lever"):
		if node is Area2D and global_position.distance_to((node as Node2D).global_position) < 28.0:
			var trap := (node as Node).get_parent()
			if trap and trap.has_method("pull"):
				trap.pull()


func reclaim_club() -> void:
	RunState.club_in_hand = true
	loadout_changed.emit()


func _recall_thrown() -> void:
	for node in get_tree().get_nodes_in_group("recoverable_throw"):
		if node is Flyer:
			(node as Flyer).begin_recall()
	for node in get_parent().get_children():
		if node is Flyer and (node as Flyer).recoverable:
			(node as Flyer).begin_recall()


func _apply_skin() -> void:
	Gauntlet.boot()
	modulate = Gauntlet.skin_tint()


func kill(force: bool = false) -> void:
	if health.current <= 0:
		return
	if RunState.attract and not force:
		return
	if Gauntlet.ez_mode:
		_ez_rescue()
		return
	health.damage(health.current)


func _on_hit(amount: int, knockback: Vector2) -> void:
	if not active or RunState.shield > 0.0 or RunState.attract or RunState.god_mode or Gauntlet.god_mode:
		return
	if Gauntlet.ez_mode:
		_ez_shrug(knockback)
		return
	if mount != null and is_instance_valid(mount):
		if mount.kind == "ostrich":
			mount.buck()
			return
		if mount.kind == "triceratops":
			amount = maxi(amount - 1, 0)
			if amount <= 0:
				hurtbox.grant(0.35)
				return
	super._on_hit(amount, knockback)
	stun = 0.16
	shake = 0.12
	damaged.emit(amount)
	AudioHub.play_hurt()
	_hitstop()


func near_interactable() -> bool:
	var pack := PackHub.hub()
	if pack and pack.near_campfire:
		return true
	for node in get_tree().get_nodes_in_group("lever"):
		if node is Node2D and global_position.distance_to((node as Node2D).global_position) < 28.0:
			return true
	var stage := get_parent()
	if stage:
		for child in stage.get_children():
			if child is TimePortal and (child as TimePortal).rider == self:
				return true
			if child.has_method("nearby") and child.has_method("board") and child.nearby(self):
				return true
	return false


func _wrestle() -> void:
	var move := Mode316.next_move()
	attack_left = 0.22
	cooldown = attack_cooldown
	melee.reset_hits()
	melee.monitoring = true
	melee.damage = 2
	attacked.emit()
	AudioHub.play_attack()
	var host := get_parent()
	match move:
		"clothesline":
			velocity.x = float(facing) * 210.0
			Mode316.play_announcer("intro")
		"chair":
			if host:
				Mode316.spawn_prop(host, "ring_prop_folding_chair.png", global_position + Vector2(18 * facing, -16), Vector2(22, 26))
			Mode316.play_announcer("chair")
		"table":
			if host:
				var table := Mode316.spawn_prop(host, "ring_prop_table.png", global_position + Vector2(22 * facing, -8), Vector2(40, 18))
				var left := Mode316.spawn_prop(host, "ring_prop_table_broken_left.png", table.position + Vector2(-10, 4), Vector2(18, 16))
				var right := Mode316.spawn_prop(host, "ring_prop_table_broken_right.png", table.position + Vector2(10, 4), Vector2(18, 16))
				left.visible = false
				right.visible = false
				var tween := create_tween()
				tween.tween_interval(0.16)
				tween.tween_callback(func() -> void:
					if is_instance_valid(table):
						table.queue_free()
					if is_instance_valid(left):
						left.visible = true
					if is_instance_valid(right):
						right.visible = true
				)
			Mode316.play_announcer("table")
		"stunner":
			Mode316.play_announcer("stunner")
			shake = 0.22
			FxKit.burst(host if host else self, global_position + Vector2(10 * facing, -12), "fx_stone_shard.png", 8)
			_hitstop()
		"elbow":
			if host:
				Mode316.spawn_prop(host, "ring_prop_ladder.png", global_position + Vector2(16 * facing, -20), Vector2(16, 36))
			velocity.y = -220.0
			velocity.x = float(facing) * 140.0
			attack_left = 0.32
			Mode316.play_announcer("elbow")
		"beer":
			if host:
				Mode316.spawn_prop(host, "ring_prop_beer_mugs.png", global_position + Vector2(14 * facing, -18), Vector2(24, 16))
				Mode316.yellow_snow(host, global_position + Vector2(8 * facing, 0))
			Mode316.play_announcer("beer")
	if host:
		Mode316.pop_crowd(host, global_position)
	FxKit.slash(host if host else self, global_position, facing)


func _try_wall_cling(_delta: float) -> void:
	wall_cling = false
	wall_dir = 0
	if is_on_floor() or climbing:
		return
	var axis := Input.get_axis("move_left", "move_right")
	if axis == 0.0:
		return
	var space := get_world_2d().direct_space_state
	var from := global_position + Vector2(8 * axis, -20)
	var to := from + Vector2(14 * axis, 0)
	if space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1)).is_empty():
		return
	wall_cling = true
	wall_dir = 1 if axis > 0.0 else -1
	velocity.y = minf(velocity.y, 70.0)
	velocity.x = float(wall_dir) * 12.0
	facing = wall_dir


func _wall_jump() -> bool:
	if not wall_cling or wall_dir == 0:
		return false
	velocity = Vector2(float(-wall_dir) * 160.0, jump_velocity * 0.92)
	facing = -wall_dir
	jump_buffer = 0.0
	coyote = 0.0
	wall_cling = false
	jumped.emit()
	AudioHub.play_jump()
	return true


func _on_melee_hit() -> void:
	shake = 0.08
	if slam_left > 0.0 and (RunState.weapon == "axe" or RunState.weapon == "obsidian"):
		AudioHub.play_crit()
	else:
		AudioHub.play_hit()
	_hitstop()


func _hitstop() -> void:
	if hitstopping:
		return
	hitstopping = true
	Engine.time_scale = 0.08
	await get_tree().create_timer(0.04, true, true).timeout
	Engine.time_scale = 1.0
	hitstopping = false


func _on_depleted() -> void:
	if Gauntlet.ez_mode:
		health.setup(maxi(health.maximum, 5))
		_ez_rescue()
		return
	active = false
	GoreEngine.gib(get_parent() if get_parent() else self, global_position)
	AudioHub.play_death()
	died.emit()


func _ez_assist(delta: float) -> void:
	if ez_save_cd > 0.0:
		ez_save_cd = maxf(ez_save_cd - delta, 0.0)
	if not Gauntlet.ez_mode or not active:
		return
	if is_on_floor() and health.current > 0:
		ez_safe = global_position
	_ez_widen_melee()
	var axis := Input.get_axis("move_left", "move_right")
	if RunState.auto_run and axis == 0.0:
		axis = float(facing if facing != 0 else 1)
	var face := 1 if axis > 0.0 else (-1 if axis < 0.0 else facing)
	if axis != 0.0 and is_on_floor() and (_ez_pit_ahead(face) or _ez_hazard_ahead(face) or _ez_step_ahead(face)):
		_ez_hop(face)
	elif not is_on_floor() and (_ez_hazard_near() or global_position.y > 292.0):
		_ez_rescue()
	elif _ez_hazard_near():
		_ez_hop(face)


func _ez_hop(face: int) -> void:
	if ez_save_cd > 0.0:
		return
	ez_save_cd = 0.28
	velocity.y = jump_velocity * 0.78
	if absf(velocity.x) < walk_speed * 0.7:
		velocity.x = float(face) * walk_speed
	FxKit.puff(get_parent() if get_parent() else self, global_position + Vector2(0, -2), "fx_dust_puff.png", 12.0)
	jumped.emit()


func _ez_rescue() -> void:
	if ez_save_cd > 0.0 and global_position.y < 292.0:
		return
	ez_save_cd = 0.34
	if ez_safe != Vector2.ZERO:
		warp_to(ez_safe)
	velocity = Vector2(float(facing) * 40.0, jump_velocity * 0.55)
	if hurtbox:
		hurtbox.grant(0.7)
	FxKit.puff(get_parent() if get_parent() else self, global_position + Vector2(0, -2), "fx_dust_puff.png", 14.0)
	if health and health.current <= 0:
		health.setup(maxi(health.maximum, 5))


func _ez_shrug(knockback: Vector2) -> void:
	if hurtbox:
		hurtbox.grant(0.85)
	velocity = Vector2(knockback.x * 0.35, minf(knockback.y, -40.0))
	stun = 0.0
	shake = 0.08
	if anim:
		anim.modulate = Color(1.2, 1.15, 0.7)
	FxKit.burst(get_parent() if get_parent() else self, global_position + Vector2(0, -12), "fx_stone_shard.png", 5)
	for node in get_tree().get_nodes_in_group("enemy"):
		if node is GameActor and global_position.distance_to((node as Node2D).global_position) < 64.0:
			var foe := node as GameActor
			foe.velocity += Vector2(signf(foe.global_position.x - global_position.x) * 160.0, -90.0)
	AudioHub.play_sfx("pickup_powerup.ogg", -8.0, 1.2, 1.3)


func _ez_widen_melee() -> void:
	if melee == null:
		return
	var melee_shape := melee.get_child(0) as CollisionShape2D
	if melee_shape and melee_shape.shape is RectangleShape2D:
		var base := Vector2(30, 20) if RunState.weapon != "club" else Vector2(22, 16)
		(melee_shape.shape as RectangleShape2D).size = base + Vector2(10, 6)


func _ez_magnet() -> void:
	if not Gauntlet.ez_mode:
		return
	var best: Node2D = null
	var best_d := 58.0
	for node in get_tree().get_nodes_in_group("enemy"):
		if node is Node2D:
			var foe := node as Node2D
			var d := global_position.distance_to(foe.global_position)
			if d < best_d:
				best_d = d
				best = foe
	if best:
		facing = 1 if best.global_position.x >= global_position.x else -1
		melee.position = Vector2(22 * facing, -18)


func _ez_pit_ahead(face: int) -> bool:
	if get_world_2d() == null:
		return false
	var space := get_world_2d().direct_space_state
	var from := global_position + Vector2(16.0 * float(face), -4.0)
	var to := from + Vector2(0, 28)
	return space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1)).is_empty()


func _ez_step_ahead(face: int) -> bool:
	if get_world_2d() == null:
		return false
	var space := get_world_2d().direct_space_state
	var from := global_position + Vector2(10.0 * float(face), -8.0)
	var to := from + Vector2(14.0 * float(face), 0)
	if space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1)).is_empty():
		return false
	var high := global_position + Vector2(10.0 * float(face), -28.0)
	return space.intersect_ray(PhysicsRayQueryParameters2D.create(high, high + Vector2(14.0 * float(face), 0), 1)).is_empty()


func _ez_hazard_ahead(face: int) -> bool:
	for node in get_tree().get_nodes_in_group("hazard"):
		if node is Node2D:
			var hazard := node as Node2D
			var dx := hazard.global_position.x - global_position.x
			if signf(dx) == float(face) and absf(dx) < 34.0 and absf(hazard.global_position.y - global_position.y) < 28.0:
				return true
	return false


func _ez_hazard_near() -> bool:
	for node in get_tree().get_nodes_in_group("hazard"):
		if node is Node2D and global_position.distance_to((node as Node2D).global_position) < 22.0:
			return true
	return false


func _process(delta: float) -> void:
	if anim == null:
		return
	var look := 54.0 if RunState.portrait else 28.0
	camera.position.x = move_toward(camera.position.x, look * float(facing), 90.0 * delta)
	var view_shift := Vector2(0.0, 18.0 if RunState.portrait else 0.0)
	if shake > 0.0:
		shake -= delta
		camera.offset = view_shift + Vector2(randf_range(-1.5, 1.5), randf_range(-1.0, 1.0))
	else:
		camera.offset = view_shift
	var flash := hurtbox != null and hurtbox.is_invulnerable() and int(Time.get_ticks_msec() / 70.0) % 2 == 0
	anim.modulate = Color(1.0, 0.45, 0.35) if flash else Color.WHITE
	if lava_spray > 0.0 and not flash:
		anim.modulate = Color(1.0, 0.72, 0.4)
	elif RunState.shield > 0.0 and not flash:
		anim.modulate = Color(1.0, 0.86, 0.4)
	if not active and hurtbox:
		hurtbox.monitorable = false
	var shadow := get_node_or_null("Shadow") as CanvasItem
	if shadow:
		shadow.visible = is_on_floor()


func _exit_tree() -> void:
	if hitstopping:
		Engine.time_scale = 1.0
