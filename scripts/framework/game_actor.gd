class_name GameActor
extends CharacterBody2D

## Shared body for Cave Master and, later, Invasion X.
## Subclasses that build their own nodes must create Health, Sprite2D, and Hurtbox
## before calling super().

@export var gravity: float = 980.0
@export var max_health: int = 3

var health: Health
var sprite: Sprite2D
var hurtbox: Hurtbox
var facing: int = 1


func _ready() -> void:
	bind_nodes()
	health.setup(max_health)
	if not hurtbox.hit_received.is_connected(_on_hit):
		hurtbox.hit_received.connect(_on_hit)


func bind_nodes() -> void:
	health = get_node("Health") as Health
	sprite = get_node("Sprite2D") as Sprite2D
	hurtbox = get_node("Hurtbox") as Hurtbox


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta


func _on_hit(amount: int, knockback: Vector2) -> void:
	health.damage(amount)
	velocity = knockback
	var host := get_parent()
	GoreEngine.spray(host if host else self, global_position + Vector2(0, -10), knockback, amount)
