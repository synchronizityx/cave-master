class_name Hurtbox
extends Area2D

## Receives hits from a Hitbox. Invulnerability blocks the next hits for a short time.

signal hit_received(amount: int, knockback: Vector2)

@export var invulnerable_time: float = 0.55
var _invuln: float = 0.0


func _process(delta: float) -> void:
	if _invuln > 0.0:
		_invuln = maxf(_invuln - delta, 0.0)


func is_invulnerable() -> bool:
	return _invuln > 0.0


func grant(seconds: float) -> void:
	_invuln = maxf(_invuln, seconds)


func receive_hit(amount: int, knockback: Vector2) -> bool:
	if _invuln > 0.0 or amount <= 0:
		return false
	_invuln = invulnerable_time
	hit_received.emit(amount, knockback)
	return true
