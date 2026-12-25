class_name MiniBoss
extends Critter

## Mid-stage PDF mini-boss with a readable tell, health bar, and a big payout.

signal health_changed(current: int, maximum: int)
signal defeated

var kind: String = "giant_lilypad_trap"
var home: Vector2 = Vector2.ZERO
var clock: float = 0.0
var tell: float = 0.0
var art_path: String = ""
var body_size: Vector2 = Vector2(48, 36)
var title: String = "MINI-BOSS"
var roared: bool = false


func setup(boss_kind: String) -> void:
	kind = boss_kind


func _ready() -> void:
	_configure()
	var strip := _anim_strip()
	if strip.path != "" and ResourceLoader.exists(strip.path):
		art_path = strip.path
		build_sheet(strip.path, strip.cell, strip.frames, 7.0, _fit_scale(), body_size, 10, 1)
	else:
		build_actor(art_path, body_size, 10, 1, 1, Vector2.ZERO, _fit_scale())
	super()
	home = global_position
	add_to_group("miniboss")
	health.changed.connect(_on_health)
	health.depleted.connect(_announce)
	if sprite:
		sprite.position = Vector2(0, -body_size.y * 0.5)


func _configure() -> void:
	match kind:
		"giant_lilypad_trap":
			art_path = "res://assets/sprites/minibosses/giant_lilypad_trap.png"
			body_size = Vector2(56, 24)
			title = "LILY-PAD TRAP"
		"magma_goliath":
			art_path = "res://assets/sprites/minibosses/magma_goliath.png"
			body_size = Vector2(40, 42)
			title = "MAGMA GOLIATH"
		"frost_wight_shaman":
			art_path = "res://assets/sprites/minibosses/frost_wight_shaman.png"
			body_size = Vector2(34, 44)
			title = "FROST SHAMAN"
		"yeti_brute":
			art_path = "res://assets/sprites/minibosses/yeti_brute.png"
			body_size = Vector2(36, 36)
			title = "YETI BRUTE"
		"brood_mother_scavenger":
			art_path = "res://assets/sprites/minibosses/brood_mother_scavenger.png"
			body_size = Vector2(54, 34)
			title = "BROOD MOTHER"
		"shadow_beast":
			art_path = "res://assets/sprites/minibosses/shadow_beast.png"
			body_size = Vector2(46, 44)
			title = "SHADOW BEAST"
		"reptoid_master_lance":
			art_path = "res://assets/sprites/minibosses/reptoid_master_lance.png"
			body_size = Vector2(56, 24)
			title = "REPTOID MASTER"
		_:
			art_path = "res://assets/sprites/minibosses/giant_lilypad_trap.png"


func _anim_strip() -> Dictionary:
	match kind:
		"giant_lilypad_trap":
			return {"path": "res://assets/sprites/minibosses_anim/lily_pad_trap_anim.png", "cell": Vector2(222, 158), "frames": 5}
		"magma_goliath":
			return {"path": "res://assets/sprites/minibosses_anim/magma_goliath_anim.png", "cell": Vector2(208, 178), "frames": 5}
		"frost_wight_shaman":
			return {"path": "res://assets/sprites/minibosses_anim/frost_wight_shaman_anim.png", "cell": Vector2(212, 194), "frames": 5}
		"brood_mother_scavenger":
			return {"path": "res://assets/sprites/minibosses_anim/brood_mother_anim.png", "cell": Vector2(222, 190), "frames": 5}
		"yeti_brute":
			return {"path": "res://assets/sprites/enemies_anim/yeti_ape_anim.png", "cell": Vector2(128, 116), "frames": 4}
		"reptoid_master_lance":
			return {"path": "res://assets/sprites/bosses/reptoid_lance_anim.png", "cell": Vector2(178, 102), "frames": 6}
		_:
			return {"path": "", "cell": Vector2.ZERO, "frames": 1}


func _fit_scale() -> float:
	if not ResourceLoader.exists(art_path):
		return 0.28
	var tex := load(art_path) as Texture2D
	if tex == null:
		return 0.28
	var strip := _anim_strip()
	var size: Vector2 = strip.cell if strip.path == art_path else tex.get_size()
	if size.x <= 0.0 or size.y <= 0.0:
		return 0.28
	return minf(body_size.x / size.x, body_size.y / size.y) * 1.2


func _physics_process(delta: float) -> void:
	if dead:
		return
	clock += delta
	tell -= delta
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player:
		facing = 1 if player.global_position.x >= global_position.x else -1
		face_player()
		if not roared and absf(player.global_position.x - global_position.x) < 180.0:
			roared = true
			if DisplayServer.get_name() != "headless":
				AudioHub.play_sfx("enemy_boss_roar.ogg", -2.0, 0.96, 1.04)
	contact.monitoring = false
	match kind:
		"giant_lilypad_trap", "brood_mother_scavenger":
			_chomp(player)
		"frost_wight_shaman":
			_cast(delta, player)
		"reptoid_master_lance", "shadow_beast":
			_lunge(delta, player)
		_:
			_slam(delta, player)


func _chomp(player: Node2D) -> void:
	var open := tell < 0.32
	if player and absf(player.global_position.x - global_position.x) < 70.0:
		contact.monitoring = open
	flash(Color(1.0, 0.55, 0.45) if open else Color(1.0, 0.82, 0.55) if tell < 0.7 else Color.WHITE)
	if tell <= 0.0:
		tell = 1.45
		if kind == "brood_mother_scavenger":
			try_spit(0.0, 180.0, 78.0, Color("b6e04a"))
		elif kind == "giant_lilypad_trap":
			AudioHub.play_sfx("enemy_plant_chomp.ogg", -3.0, 0.94, 1.06)


func _cast(delta: float, player: Node2D) -> void:
	apply_gravity(delta)
	velocity.x = 0.0
	flash(Color(0.7, 0.9, 1.0) if tell < 0.4 else Color.WHITE)
	if tell <= 0.0 and player:
		tell = 1.5
		try_spit(0.0, 200.0, 88.0, Color("9ad8ff"))
		AudioHub.play_sfx("enemy_ice_golem.ogg", -4.0, 0.96, 1.04)
	move_and_slide()


func _lunge(delta: float, player: Node2D) -> void:
	apply_gravity(delta)
	velocity.x = 0.0
	if player and absf(player.global_position.x - global_position.x) < 180.0:
		if tell < 0.28:
			velocity.x = 120.0 * float(facing)
			contact.monitoring = true
			flash(Color(1.0, 0.6, 0.4))
		elif tell < 0.7:
			flash(Color(1.0, 0.85, 0.5))
		else:
			flash(Color.WHITE)
			if absf(player.global_position.x - global_position.x) > 30.0:
				velocity.x = 34.0 * float(facing)
	if tell <= 0.0:
		tell = 1.35
		AudioHub.play_sfx("enemy_reptoid_snarl.ogg", -3.0, 0.94, 1.06)
	move_and_slide()


func _slam(delta: float, player: Node2D) -> void:
	apply_gravity(delta)
	velocity.x = 0.0
	if player and absf(player.global_position.x - global_position.x) < 170.0:
		if tell < 0.26:
			contact.monitoring = true
			flash(Color(1.0, 0.5, 0.35))
		elif tell < 0.65:
			flash(Color(1.0, 0.82, 0.45))
		else:
			flash(Color.WHITE)
			if absf(player.global_position.x - global_position.x) > 28.0:
				velocity.x = 28.0 * float(facing)
	if tell <= 0.0:
		tell = 1.4
		if kind == "yeti_brute":
			AudioHub.play_sfx("enemy_ice_golem.ogg", -3.0, 0.92, 1.02)
	move_and_slide()


func _on_health(current: int, maximum: int) -> void:
	health_changed.emit(current, maximum)


func _announce() -> void:
	defeated.emit()
