class_name AbyssalBoss
extends Critter

signal defeated

var tell: float = 0.0
var phase: int = 0


func _ready() -> void:
	if ResourceLoader.exists("res://assets/sprites/bosses/reptoid_agility_anim.png"):
		build_sheet("res://assets/sprites/bosses/reptoid_agility_anim.png", Vector2(306, 130), 7, 8.0, 0.42, Vector2(46, 78), 22, 1)
	else:
		build_actor("res://assets/sprites/enemies/abyssal_boss.png", Vector2(46, 78), 22, 1, 1, Vector2.ZERO, 0.40)
	super()
	health.depleted.connect(func() -> void: defeated.emit())
	health.changed.connect(_on_health)
	var contact_shape := contact.get_child(0) as CollisionShape2D
	(contact_shape.shape as RectangleShape2D).size = Vector2(36, 36)
	contact.monitoring = false
	AudioHub.play_sfx("enemy_boss_roar.ogg", -1.0, 0.96, 1.02)


func _on_health(current: int, maximum: int) -> void:
	if current <= maximum / 2:
		phase = 1


func _physics_process(delta: float) -> void:
	if dead:
		return
	apply_gravity(delta)
	tell -= delta
	var player := get_tree().get_first_node_in_group("player") as Pauj
	velocity.x = 0.0
	contact.monitoring = false
	if player:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
		var windup := 0.55 if phase == 0 else 0.32
		var recover := 1.7 if phase == 0 else 1.15
		if tell > windup:
			flash(Color(0.75, 0.45, 1.0))
			velocity.x = (22.0 if phase == 0 else 38.0) * float(facing)
		elif tell > 0.0:
			flash(Color(1.0, 0.85, 0.35))
		else:
			contact.monitoring = true
			contact.position = Vector2(28 * facing, -42)
			flash(Color(1.0, 0.4, 0.55))
			if phase == 1 and player.global_position.distance_to(global_position) < 80.0:
				player.hurtbox.receive_hit(1, Vector2(-90 * facing, -70))
			tell = recover
	try_spit(delta, 240.0, 90.0 if phase == 0 else 108.0, Color("c48cff"))
	_pose()
	move_and_slide()


func _pose() -> void:
	if anim == null:
		return
	var path := "res://assets/sprites/bosses/reptoid_agility_anim.png"
	var cell := Vector2(306, 130)
	var frames := 7
	if health.current <= 4:
		path = "res://assets/sprites/bosses/reptoid_damage_anim.png"
		cell = Vector2(176, 114)
		frames = 5
	elif contact.monitoring:
		path = "res://assets/sprites/bosses/reptoid_blades_anim.png"
		cell = Vector2(168, 96)
		frames = 6
	elif spit_tell > 0.0:
		path = "res://assets/sprites/bosses/reptoid_biome_anim.png"
		cell = Vector2(334, 86)
		frames = 5
	elif phase == 1:
		path = "res://assets/sprites/bosses/reptoid_arcane_anim.png"
		cell = Vector2(292, 102)
		frames = 5
	if not ResourceLoader.exists(path):
		return
	if anim.sprite_frames and anim.sprite_frames.has_meta("strip") and str(anim.sprite_frames.get_meta("strip")) == path:
		return
	anim.sprite_frames = _sheet_frames(path, cell, frames, 8.0)
	anim.sprite_frames.set_meta("strip", path)
	anim.scale = Vector2(0.42, 0.42)
	anim.position = Vector2(0, -cell.y * 0.42 * 0.5)
	anim.play("idle")
