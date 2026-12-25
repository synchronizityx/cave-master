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
@export var jump_velocity: float = -318.0
@export var ground_accel: float = 1500.0
@export var air_accel: float = 980.0
@export var ground_friction: float = 1700.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.10
@export var jump_cut: float = 0.45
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

var melee: Hitbox
var lava_box: Hitbox
var body_shape: CollisionShape2D
var anim: AnimatedSprite2D
var camera: Camera2D
var shake: float = 0.0


func _ready() -> void:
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
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anim.sprite_frames = _make_frames()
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
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	add_child(camera)


func _make_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	var strips := {
		"idle": ["player_idle.png", 6.0, true],
		"run": ["player_run.png", 10.0, true],
		"crouch": ["player_crouch.png", 1.0, false],
		"jump": ["player_jump.png", 1.0, false],
		"fall": ["player_fall.png", 1.0, false],
		"land": ["player_land.png", 8.0, false],
		"attack": ["player_attack.png", 12.0, false],
		"throw": ["player_throw.png", 10.0, false],
		"fire_breath": ["player_fire_breath.png", 8.0, true],
		"hurt": ["player_hurt.png", 1.0, false],
		"knockback": ["player_knockback.png", 6.0, false],
		"death": ["player_death.png", 1.0, false],
	}
	var loaded := false
	for anim_name in strips.keys():
		var spec: Array = strips[anim_name]
		if _add_strip(frames, anim_name, ART_DIR + str(spec[0]), float(spec[1]), bool(spec[2])):
			loaded = true
	return frames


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
	box.collision_mask = 64 + 128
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
	camera.limit_top = 0
	camera.limit_right = int(width)
	camera.limit_bottom = int(height)
	camera.make_current()


func _physics_process(delta: float) -> void:
	_tick_attack(delta)
	_tick_lava(delta)
	if cooldown > 0.0:
		cooldown -= delta
	if throw_left > 0.0:
		throw_left -= delta
	if land_left > 0.0:
		land_left -= delta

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

	var axis := Input.get_axis("move_left", "move_right")
	var sprinting := Input.is_action_pressed("sprint")
	ducking = Input.is_action_pressed("duck") and is_on_floor()
	if ducking and (sliding or absf(velocity.x) > walk_speed * 0.85):
		sliding = true
	if not ducking:
		sliding = false
	_apply_duck()

	var speed := (sprint_speed if sprinting else walk_speed) * slow
	if sliding:
		velocity.x = move_toward(velocity.x, 0.0, slide_friction * delta)
	elif ducking:
		velocity.x = move_toward(velocity.x, axis * speed * 0.35, ground_friction * delta)
	else:
		var target := axis * speed
		var rate := ground_accel if is_on_floor() else air_accel
		if axis == 0.0 and is_on_floor():
			rate = ground_friction * (ice_friction if on_ice else 1.0)
		elif is_on_floor() and on_ice:
			rate = ground_accel * 0.45
		velocity.x = move_toward(velocity.x, target, rate * delta)
	if axis != 0.0 and not sliding:
		facing = 1 if axis > 0.0 else -1

	apply_gravity(delta)
	if is_on_floor():
		coyote = coyote_time
	else:
		coyote -= delta
	if Input.is_action_just_pressed("jump"):
		jump_buffer = jump_buffer_time
	else:
		jump_buffer -= delta
	if jump_buffer > 0.0 and coyote > 0.0 and not ducking:
		velocity.y = jump_velocity
		coyote = 0.0
		jump_buffer = 0.0
		jumped.emit()
	if Input.is_action_just_released("jump") and velocity.y < jump_velocity * 0.35:
		velocity.y *= jump_cut

	if Input.is_action_just_pressed("attack") and cooldown <= 0.0 and RunState.club_in_hand:
		_swing()
	elif Input.is_action_just_pressed("throw_club") and cooldown <= 0.0 and RunState.club_in_hand:
		_throw_club()
	elif Input.is_action_just_pressed("throw_arrow") and cooldown <= 0.0 and RunState.arrows > 0:
		_throw_arrow()

	move_and_slide()
	_try_ledge()
	if is_on_floor() and not was_on_floor:
		land_left = 0.12
		landed.emit()
	was_on_floor = is_on_floor()
	_update_anim()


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
	melee.position = Vector2(18 * facing, -18)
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
	attacked.emit()


func _throw_club() -> void:
	RunState.club_in_hand = false
	cooldown = throw_cooldown
	throw_left = 0.36
	loadout_changed.emit()
	thrown.emit("club")
	var shot := Flyer.new()
	shot.kind = "club"
	shot.texture_path = "res://assets/sprites/player/player_club_projectile_single.png"
	shot.recoverable = true
	get_parent().add_child(shot)
	shot.global_position = global_position + Vector2(10 * facing, -16)
	shot.launch(facing, 210.0, -40.0)


func _throw_arrow() -> void:
	RunState.arrows -= 1
	cooldown = arrow_cooldown
	throw_left = 0.28
	loadout_changed.emit()
	thrown.emit("arrow")
	var shot := Flyer.new()
	shot.kind = "arrow"
	shot.texture_path = "res://assets/world/arrow.png"
	shot.recoverable = false
	get_parent().add_child(shot)
	shot.global_position = global_position + Vector2(12 * facing, -16)
	shot.launch(facing, 280.0, 0.0)


func _tick_lava(delta: float) -> void:
	var spraying := active and Input.is_action_pressed("lava") and RunState.lava > 0.0
	lava_box.monitoring = spraying
	lava_box.knock_sign = facing
	lava_box.position = Vector2(22 * facing, -14)
	if spraying:
		RunState.lava = maxf(RunState.lava - delta, 0.0)
		lava_spray = 0.08
		loadout_changed.emit()
	elif lava_spray > 0.0:
		lava_spray -= delta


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
	elif attack_left > 0.0:
		next = "attack"
	elif throw_left > 0.0:
		next = "throw"
	elif lava_spray > 0.0:
		next = "fire_breath"
	elif ducking:
		next = "crouch"
	elif not is_on_floor() and velocity.y < 0.0:
		next = "jump"
	elif not is_on_floor():
		next = "fall"
	elif land_left > 0.0:
		next = "land"
	elif absf(velocity.x) > 12.0:
		next = "run"
	if not anim.sprite_frames.has_animation(next):
		next = "idle" if anim.sprite_frames.has_animation("idle") else next
	if anim.animation != next:
		anim.play(next)


func reclaim_club() -> void:
	RunState.club_in_hand = true
	loadout_changed.emit()


func kill() -> void:
	if health.current <= 0:
		return
	health.damage(health.current)


func _on_hit(amount: int, knockback: Vector2) -> void:
	if not active:
		return
	super._on_hit(amount, knockback)
	stun = 0.16
	shake = 0.12
	damaged.emit(amount)
	_hitstop()


func _on_melee_hit() -> void:
	shake = 0.08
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
	active = false
	died.emit()


func _process(delta: float) -> void:
	if anim == null:
		return
	camera.position.x = move_toward(camera.position.x, 28.0 * float(facing), 90.0 * delta)
	if shake > 0.0:
		shake -= delta
		camera.offset = Vector2(randf_range(-1.5, 1.5), randf_range(-1.0, 1.0))
	else:
		camera.offset = Vector2.ZERO
	var flash := hurtbox != null and hurtbox.is_invulnerable() and int(Time.get_ticks_msec() / 70.0) % 2 == 0
	anim.modulate = Color(1.0, 0.45, 0.35) if flash else Color.WHITE
	if lava_spray > 0.0 and not flash:
		anim.modulate = Color(1.0, 0.72, 0.4)
	if not active and hurtbox:
		hurtbox.monitorable = false


func _exit_tree() -> void:
	if hitstopping:
		Engine.time_scale = 1.0
