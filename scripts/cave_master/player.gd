class_name CavePlayer
extends GameActor

## The caveman. Move, jump, a bone swing, and a few thrown bones.

signal bones_changed(count: int)
signal died

@export var move_speed: float = 120.0
@export var jump_velocity: float = -300.0
@export var throw_speed: float = 230.0
@export var bones: int = 3
@export var bone_scene: PackedScene
@export var attack_time: float = 0.16
@export var attack_cooldown: float = 0.34

var active: bool = true
var coyote: float = 0.0
var stun: float = 0.0
var attack_left: float = 0.0
var cooldown: float = 0.0

@onready var melee: Hitbox = $MeleeHitbox
@onready var swing_sprite: Sprite2D = $SwingSprite


func _ready() -> void:
	super()
	add_to_group("player")
	melee.monitoring = false
	health.depleted.connect(_on_depleted)
	bones_changed.emit(bones)


func _process(_delta: float) -> void:
	if swing_sprite:
		swing_sprite.visible = attack_left > 0.0
		swing_sprite.position = Vector2(12 * facing, -8)
		swing_sprite.rotation = -0.9 * facing
		swing_sprite.flip_h = facing < 0
	if not active:
		hurtbox.monitorable = false
	var hidden := hurtbox.is_invulnerable() and int(Time.get_ticks_msec() / 70.0) % 2 == 0
	sprite.modulate.a = 0.35 if hidden else 1.0


func _physics_process(delta: float) -> void:
	_place_melee()
	if attack_left > 0.0:
		attack_left -= delta
		if attack_left <= 0.0:
			melee.monitoring = false
	if not active or health.current <= 0:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
		apply_gravity(delta)
		move_and_slide()
		return
	if stun > 0.0:
		stun -= delta
		apply_gravity(delta)
		move_and_slide()
		return

	var axis := Input.get_axis("move_left", "move_right")
	velocity.x = axis * move_speed
	if axis != 0.0:
		facing = 1 if axis > 0.0 else -1
		sprite.flip_h = facing < 0
	apply_gravity(delta)
	if is_on_floor():
		coyote = 0.12
	else:
		coyote -= delta
	if Input.is_action_just_pressed("jump") and coyote > 0.0:
		velocity.y = jump_velocity
		coyote = 0.0
	if cooldown > 0.0:
		cooldown -= delta
	if Input.is_action_just_pressed("attack") and cooldown <= 0.0 and attack_left <= 0.0:
		_swing()
	elif Input.is_action_just_pressed("throw") and cooldown <= 0.0 and bones > 0 and bone_scene != null:
		_throw_bone()
	move_and_slide()


func _place_melee() -> void:
	melee.position = Vector2(16 * facing, -10)
	melee.knock_sign = facing


func _swing() -> void:
	attack_left = attack_time
	cooldown = attack_cooldown
	melee.reset_hits()
	melee.monitoring = true
	_place_melee()


func _throw_bone() -> void:
	bones -= 1
	bones_changed.emit(bones)
	cooldown = attack_cooldown
	var bone := bone_scene.instantiate()
	var host: Node = get_tree().current_scene
	if host == null:
		host = get_parent()
	host.add_child(bone)
	bone.global_position = global_position + Vector2(8 * facing, -12)
	bone.launch(facing, throw_speed)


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
	GoreEngine.gib(get_parent() if get_parent() else self, global_position)
	died.emit()
