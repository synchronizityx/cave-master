class_name Pauj
extends GameActor

## Pauj. Walk, sprint, jump, duck, club, thrown club, arrowheads, shrunken-head lava.

signal died
signal loadout_changed

const WALK := 100.0
const SPRINT := 168.0
const JUMP := -318.0

var active: bool = true
var coyote: float = 0.0
var stun: float = 0.0
var attack_left: float = 0.0
var cooldown: float = 0.0
var ducking: bool = false
var slow: float = 1.0
var lava_spray: float = 0.0

var melee: Hitbox
var lava_box: Hitbox
var body_shape: CollisionShape2D
var club_sprite: Sprite2D
var camera: Camera2D


func _ready() -> void:
	_build()
	super()
	max_health = 5
	health.setup(5)
	add_to_group("player")
	health.depleted.connect(_on_depleted)
	melee.monitoring = false
	lava_box.monitoring = false


func _build() -> void:
	collision_layer = 2
	collision_mask = 1
	body_shape = CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12, 28)
	body_shape.shape = rect
	body_shape.position = Vector2(0, -14)
	add_child(body_shape)

	sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = load("res://assets/placeholders/pauj.png")
	sprite.position = Vector2(0, -16)
	add_child(sprite)

	club_sprite = Sprite2D.new()
	club_sprite.texture = load("res://assets/placeholders/club.png")
	club_sprite.visible = false
	club_sprite.z_index = 1
	add_child(club_sprite)

	var health_node := Health.new()
	health_node.name = "Health"
	add_child(health_node)

	hurtbox = _make_hurtbox()
	add_child(hurtbox)

	melee = _make_hitbox("club", 1, true)
	melee.name = "Melee"
	add_child(melee)

	lava_box = _make_hitbox("lava", 1, false)
	lava_box.name = "Lava"
	lava_box.knockback = Vector2(40, -20)
	add_child(lava_box)

	camera = Camera2D.new()
	camera.name = "Camera2D"
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	add_child(camera)


func _make_hurtbox() -> Hurtbox:
	var box := Hurtbox.new()
	box.name = "Hurtbox"
	box.collision_layer = 32
	box.collision_mask = 0
	box.monitoring = false
	box.monitorable = true
	box.invulnerable_time = 0.7
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(12, 26)
	shape.shape = rect
	shape.position = Vector2(0, -13)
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
	if not active or health.current <= 0:
		velocity.x = move_toward(velocity.x, 0.0, WALK * delta)
		apply_gravity(delta)
		move_and_slide()
		return
	if stun > 0.0:
		stun -= delta
		apply_gravity(delta)
		move_and_slide()
		return

	var axis := Input.get_axis("move_left", "move_right")
	var sprinting := Input.is_action_pressed("sprint")
	ducking = Input.is_action_pressed("duck") and is_on_floor()
	_apply_duck()
	var speed := (SPRINT if sprinting else WALK) * slow
	if ducking:
		speed *= 0.45
	velocity.x = axis * speed
	if axis != 0.0:
		facing = 1 if axis > 0.0 else -1
		sprite.flip_h = facing < 0
	apply_gravity(delta)
	if is_on_floor():
		coyote = 0.12
	else:
		coyote -= delta
	if Input.is_action_just_pressed("jump") and coyote > 0.0 and not ducking:
		velocity.y = JUMP
		coyote = 0.0
	if cooldown > 0.0:
		cooldown -= delta
	if Input.is_action_just_pressed("attack") and cooldown <= 0.0 and RunState.club_in_hand:
		_swing()
	elif Input.is_action_just_pressed("throw_club") and cooldown <= 0.0 and RunState.club_in_hand:
		_throw_club()
	elif Input.is_action_just_pressed("throw_arrow") and cooldown <= 0.0 and RunState.arrows > 0:
		_throw_arrow()
	move_and_slide()
	_try_ledge()


func _apply_duck() -> void:
	var rect := body_shape.shape as RectangleShape2D
	if ducking:
		rect.size = Vector2(12, 14)
		body_shape.position = Vector2(0, -7)
		sprite.position = Vector2(0, -8)
		sprite.scale = Vector2(1, 0.62)
	else:
		rect.size = Vector2(12, 28)
		body_shape.position = Vector2(0, -14)
		sprite.position = Vector2(0, -16)
		sprite.scale = Vector2.ONE


func _tick_attack(delta: float) -> void:
	melee.position = Vector2(16 * facing, -12)
	melee.knock_sign = facing
	club_sprite.visible = attack_left > 0.0 and RunState.club_in_hand
	club_sprite.position = Vector2(14 * facing, -12)
	club_sprite.flip_h = facing < 0
	if attack_left <= 0.0:
		return
	attack_left -= delta
	if attack_left <= 0.0:
		melee.monitoring = false


func _swing() -> void:
	attack_left = 0.16
	cooldown = 0.32
	melee.reset_hits()
	melee.monitoring = true


func _throw_club() -> void:
	RunState.club_in_hand = false
	cooldown = 0.28
	loadout_changed.emit()
	var shot := Flyer.new()
	shot.kind = "club"
	shot.texture_path = "res://assets/placeholders/club.png"
	shot.recoverable = true
	get_parent().add_child(shot)
	shot.global_position = global_position + Vector2(10 * facing, -16)
	shot.launch(facing, 210.0, -40.0)


func _throw_arrow() -> void:
	RunState.arrows -= 1
	cooldown = 0.22
	loadout_changed.emit()
	var shot := Flyer.new()
	shot.kind = "arrow"
	shot.texture_path = "res://assets/placeholders/arrow.png"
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
	stun = 0.12


func _on_depleted() -> void:
	active = false
	died.emit()


func _process(_delta: float) -> void:
	if hurtbox == null:
		return
	var hidden := hurtbox.is_invulnerable() and int(Time.get_ticks_msec() / 70.0) % 2 == 0
	sprite.modulate = Color(1, 0.55, 0.25) if lava_spray > 0.0 else Color.WHITE
	sprite.modulate.a = 0.35 if hidden else 1.0
	if not active:
		hurtbox.monitorable = false
