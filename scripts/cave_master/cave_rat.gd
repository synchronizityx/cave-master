class_name CaveRat
extends GameActor

## Zone 1 critter. Patrols, flashes, then charges. A hit interrupts the charge.

enum State { PATROL, WINDUP, CHARGE }

@export var patrol_left: float = 300.0
@export var patrol_right: float = 400.0
@export var walk_speed: float = 38.0
@export var charge_speed: float = 125.0
@export var notice_range: float = 72.0
@export var windup_time: float = 0.34

var state: State = State.PATROL
var windup_left: float = 0.0
var charge_time: float = 0.0
var stun: float = 0.0

@onready var contact: Hitbox = $ContactHitbox


func _ready() -> void:
	super()
	health.depleted.connect(_die)


func _physics_process(delta: float) -> void:
	if health.current <= 0:
		return
	if global_position.y > 320.0:
		health.damage(health.current)
		return
	apply_gravity(delta)
	contact.knock_sign = facing
	if stun > 0.0:
		stun -= delta
		move_and_slide()
		return

	var player := get_tree().get_first_node_in_group("player") as Node2D
	match state:
		State.PATROL:
			_patrol(player)
		State.WINDUP:
			velocity.x = 0.0
			windup_left -= delta
			var flash := int(windup_left * 18.0) % 2 == 0
			sprite.modulate = Color(1, 0.35, 0.28) if flash else Color.WHITE
			if windup_left <= 0.0:
				state = State.CHARGE
				charge_time = 0.48
				sprite.modulate = Color.WHITE
				sprite.flip_h = facing < 0
		State.CHARGE:
			velocity.x = charge_speed * float(facing)
			charge_time -= delta
			if charge_time <= 0.0 or global_position.x < patrol_left or global_position.x > patrol_right:
				state = State.PATROL
	move_and_slide()


func _patrol(player: Node2D) -> void:
	velocity.x = walk_speed * float(facing)
	if global_position.x <= patrol_left:
		facing = 1
	elif global_position.x >= patrol_right:
		facing = -1
	sprite.flip_h = facing < 0
	if player == null:
		return
	var dx := player.global_position.x - global_position.x
	var dy := absf(player.global_position.y - global_position.y)
	if absf(dx) < notice_range and dy < 30.0:
		state = State.WINDUP
		windup_left = windup_time
		facing = 1 if dx >= 0.0 else -1
		sprite.flip_h = facing < 0
		velocity.x = 0.0


func _on_hit(amount: int, knockback: Vector2) -> void:
	super._on_hit(amount, knockback)
	if health.current <= 0:
		return
	stun = 0.16
	state = State.PATROL
	sprite.modulate = Color.WHITE


func _die() -> void:
	GoreEngine.gib(get_parent() if get_parent() else self, global_position)
	queue_free()
