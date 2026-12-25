class_name Hitbox
extends Area2D

## Damages Hurtbox nodes and smashes objects in the smashable group.
## kind is club, arrow, lava, or enemy. Smashables decide which kinds they accept.

signal struck

@export var damage: int = 1
@export var knockback: Vector2 = Vector2(90, -70)
@export var latch_hits: bool = false
@export var kind: String = "club"
var knock_sign: int = 1
var _latched: Dictionary = {}


func reset_hits() -> void:
	_latched.clear()


func _physics_process(_delta: float) -> void:
	if not monitoring:
		return
	for area in get_overlapping_areas():
		_try_hit(area)


func _try_hit(area: Area2D) -> void:
	var id := area.get_instance_id()
	if latch_hits and _latched.has(id):
		return
	if area.is_in_group("smashable") and area.has_method("smash"):
		if area.smash(kind):
			if latch_hits:
				_latched[id] = true
			struck.emit()
		return
	if area is EnemyShot:
		(area as EnemyShot).deflect(knock_sign)
		AudioHub.play_sfx("projectile_deflect.ogg", -1.0, 0.96, 1.04)
		if latch_hits:
			_latched[id] = true
		struck.emit()
		return
	if not (area is Hurtbox):
		return
	var hurt := area as Hurtbox
	var push := Vector2(knockback.x * float(knock_sign), knockback.y)
	if not hurt.receive_hit(damage, push):
		return
	if latch_hits:
		_latched[id] = true
	struck.emit()
