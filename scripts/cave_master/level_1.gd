class_name Level1
extends LevelStage

## Descent and sunken jungle. Shaft, snakes, a vine gate, lava, and the man-eater.

var boss: ManEater
var swing: Node2D
var swing_time: float = 0.0


func _ready() -> void:
	level_width = 2600.0
	level_height = 740.0
	kill_y = 760.0
	exit_open = false
	backdrop(Color("1a2420"))
	# Drop shaft.
	solid(0, 100, 140, 16, Color("5d6b45"))
	solid(20, 190, 110, 14, Color("5d6b45"))
	solid(150, 280, 120, 14, Color("5d6b45"))
	solid(10, 370, 150, 14, Color("5d6b45"))
	solid(180, 450, 160, 16, Color("4e5c3c"))
	add_hazard(Vector2(70, 182), Vector2(36, 10), 1, false, Color("d8d2c4"))
	# Jungle floor and a mud drag.
	solid(0, 520, 2600, 40, Color("3e4a32"))
	paint(0, 512, 2600, 8, Color("6d8a45"))
	var mud := Area2D.new()
	mud.position = Vector2(620, 508)
	mud.collision_mask = 2
	mud.monitorable = false
	var mud_shape := CollisionShape2D.new()
	var mud_rect := RectangleShape2D.new()
	mud_rect.size = Vector2(180, 16)
	mud_shape.shape = mud_rect
	mud.add_child(mud_shape)
	var mud_poly := Polygon2D.new()
	mud_poly.polygon = PackedVector2Array([Vector2(-90, -8), Vector2(90, -8), Vector2(90, 8), Vector2(-90, 8)])
	mud_poly.color = Color("3d5c62")
	mud.add_child(mud_poly)
	mud.body_entered.connect(_enter_mud)
	mud.body_exited.connect(_leave_mud)
	add_child(mud)
	# Upper shortcut ledge with extra arrows.
	solid(980, 430, 90, 12, Color("5d6b45"))
	add_pickup(Vector2(1020, 416), "arrows", 6, "res://assets/placeholders/arrows.png")
	spawn_pauj(Vector2(48, 99))
	_spawn_snake(Vector2(430, 519))
	_spawn_snake(Vector2(860, 519))
	_spawn_plant(Vector2(760, 519))
	_spawn_bat(Vector2(1180, 450))
	_spawn_bat(Vector2(1320, 430))
	_make_swing(Vector2(1080, 470))
	add_pickup(Vector2(1240, 500), "arrows", 4, "res://assets/placeholders/arrows.png")
	add_smash(Vector2(1480, 470), Vector2(18, 100), "", ["arrow", "lava"], Color("2f6b32"))
	add_pickup(Vector2(1680, 500), "lava", 4.0, "res://assets/placeholders/head.png")
	add_smash(Vector2(1860, 460), Vector2(22, 120), "", ["lava"], Color("6a3030"))
	boss = ManEater.new()
	boss.position = Vector2(2260, 519)
	add_child(boss)
	boss.defeated.connect(_on_boss_down)
	add_exit(Vector2(2500, 480), Vector2(28, 70), Color("c4a15a"))


func _spawn_snake(at: Vector2) -> void:
	var snake := Snake.new()
	snake.position = at
	add_child(snake)


func _spawn_plant(at: Vector2) -> void:
	var plant := Plant.new()
	plant.position = at
	add_child(plant)


func _spawn_bat(at: Vector2) -> void:
	var bat := Bat.new()
	bat.position = at
	add_child(bat)


func _make_swing(at: Vector2) -> void:
	swing = Node2D.new()
	swing.position = at
	add_child(swing)
	var hazard := add_hazard(at + Vector2(0, 28), Vector2(54, 12), 1, false, Color("6b4424"))
	hazard.reparent(swing)
	hazard.position = Vector2(0, 28)


func _enter_mud(body: Node) -> void:
	if body is Pauj:
		(body as Pauj).slow = 0.7


func _leave_mud(body: Node) -> void:
	if body is Pauj:
		(body as Pauj).slow = 1.0


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if swing:
		swing_time += delta
		swing.rotation = sin(swing_time * 1.6) * 0.7
	if pauj and pauj.slow < 1.0:
		# Mud only lasts while overlapping. Re-apply next frame if still inside.
		pass


func _on_boss_down() -> void:
	exit_open = true
