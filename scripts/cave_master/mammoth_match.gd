class_name MammothMatch
extends LevelStage

## Open-plain Woolly Mammoth table match.

const DIR := "res://assets/sprites/mode_316/"

var mammoth: CharacterBody2D
var pose: Sprite2D
var table: Sprite2D
var state: String = "idle"
var state_t: float = 0.0
var hp: int = 8
var table_live: bool = true


func _ready() -> void:
	level_width = 960.0
	level_height = 270.0
	kill_y = 300.0
	ground_tex = load("res://assets/sprites/tiles_pdf/l0_grassy_dirt_tiles.png")
	platform_tex = load("res://assets/sprites/objects/stone_platform.png")
	var bg := Sprite2D.new()
	bg.texture = load(DIR + "mammoth_plain_bg.png")
	bg.centered = false
	if bg.texture:
		var tex := bg.texture.get_size()
		if tex.x > 0.0 and tex.y > 0.0:
			bg.scale = Vector2(960.0 / tex.x, 270.0 / tex.y)
	bg.z_index = -20
	add_child(bg)
	solid(0, 220, 960, 50, Color("c6a15a"))
	solid(-20, 0, 20, 270, Color("8a7040"))
	solid(960, 0, 20, 270, Color("8a7040"))
	spawn_pauj(Vector2(80, 219))
	_spawn_mammoth()
	table = Mode316.spawn_prop(self, "ring_prop_table.png", Vector2(520, 204), Vector2(70, 28))
	Mode316.play_announcer("mammoth")
	AudioHub.play_theme_316()


func dress_stage(_stage: int) -> void:
	pass


func _spawn_mammoth() -> void:
	mammoth = CharacterBody2D.new()
	mammoth.position = Vector2(640, 219)
	mammoth.collision_layer = 4
	mammoth.collision_mask = 1
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(70, 54)
	shape.shape = rect
	shape.position = Vector2(0, -27)
	mammoth.add_child(shape)
	pose = Sprite2D.new()
	pose.texture = load(DIR + "mammoth_316_idle.png")
	_fit_pose()
	mammoth.add_child(pose)
	var hurt := Hurtbox.new()
	hurt.collision_layer = 64
	hurt.collision_mask = 0
	hurt.monitorable = true
	var hurt_shape := CollisionShape2D.new()
	var hurt_rect := RectangleShape2D.new()
	hurt_rect.size = Vector2(70, 54)
	hurt_shape.shape = hurt_rect
	hurt_shape.position = Vector2(0, -27)
	hurt.add_child(hurt_shape)
	mammoth.add_child(hurt)
	hurt.hit_received.connect(_on_mammoth_hurt)
	mammoth.add_to_group("enemy")
	add_child(mammoth)


func _fit_pose() -> void:
	if pose == null or pose.texture == null:
		return
	var tex := pose.texture.get_size()
	if tex.y > 0.0:
		var s := 78.0 / tex.y
		pose.scale = Vector2(s, s)
	pose.position = Vector2(0, -39)


func _physics_process(delta: float) -> void:
	super(delta)
	if mammoth == null or pauj == null:
		return
	state_t += delta
	match state:
		"idle":
			_set_pose("mammoth_316_idle.png")
			if state_t > 1.1:
				state = "telegraph"
				state_t = 0.0
		"telegraph":
			_set_pose("mammoth_316_charge.png")
			pose.modulate = Color(1.2, 0.7, 0.6) if int(state_t * 12.0) % 2 == 0 else Color.WHITE
			if state_t > 0.55:
				state = "charge"
				state_t = 0.0
				pose.modulate = Color.WHITE
		"charge":
			_set_pose("mammoth_316_charge.png")
			var dir := -1.0 if pauj.global_position.x < mammoth.global_position.x else 1.0
			mammoth.velocity = Vector2(dir * 150.0, 0)
			mammoth.move_and_slide()
			if mammoth.global_position.distance_to(pauj.global_position) < 36.0:
				pauj._on_hit(1, Vector2(dir * 180.0, -80.0))
				pauj.shake = 0.18
			if state_t > 1.3 or mammoth.global_position.x < 80.0 or mammoth.global_position.x > 880.0:
				state = "idle"
				state_t = 0.0
				mammoth.velocity = Vector2.ZERO
		"stunned":
			_set_pose("mammoth_316_stunned.png")
			if state_t > 1.6:
				state = "idle"
				state_t = 0.0
		"down":
			_set_pose("mammoth_316_knockdown.png")
			if state_t > 1.8:
				cleared.emit()


func _set_pose(file_name: String) -> void:
	if pose == null:
		return
	var path := DIR + file_name
	if pose.texture and pose.texture.resource_path == path:
		return
	pose.texture = load(path)
	_fit_pose()


func _on_mammoth_hurt(_amount: int, _knock: Vector2) -> void:
	if state == "down":
		return
	hp -= 1
	if hp <= 3:
		state = "stunned"
		state_t = 0.0
		Mode316.pop_crowd(self, mammoth.global_position)
	if hp <= 0 and table_live:
		_break_table()


func _break_table() -> void:
	table_live = false
	state = "down"
	state_t = 0.0
	if table:
		table.queue_free()
	Mode316.spawn_prop(self, "ring_prop_table_broken_left.png", Vector2(500, 208), Vector2(32, 24))
	Mode316.spawn_prop(self, "ring_prop_table_broken_right.png", Vector2(540, 208), Vector2(32, 24))
	Mode316.play_announcer("table")
	Mode316.play_announcer("mammoth")
	Mode316.pop_crowd(self, Vector2(520, 200))
	AudioHub.play_sfx("enemy_defeat.ogg", -1.0, 0.9, 1.0)
