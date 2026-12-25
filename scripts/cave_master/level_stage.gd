class_name LevelStage
extends Node2D

## Shared level builder. A stage places ground, hazards, and Pauj, then reports the exit.

signal cleared
signal failed

var level_width: float = 480.0
var level_height: float = 270.0
var kill_y: float = 320.0
var pauj: Pauj
var exit_open: bool = true


func solid(x: float, y: float, w: float, h: float, color: Color) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = Vector2(x + w * 0.5, y + h * 0.5)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w, h)
	shape.shape = rect
	body.add_child(shape)
	var poly := Polygon2D.new()
	var half := Vector2(w, h) * 0.5
	poly.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	poly.color = color
	body.add_child(poly)
	add_child(body)


func paint(x: float, y: float, w: float, h: float, color: Color) -> void:
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([
		Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)
	])
	poly.color = color
	add_child(poly)


func backdrop(color: Color) -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	var rect := ColorRect.new()
	rect.color = color
	rect.size = Vector2(480, 270)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	add_child(layer)


func spawn_pauj(at: Vector2) -> void:
	pauj = Pauj.new()
	pauj.position = at
	add_child(pauj)
	pauj.set_camera_limits(level_width, level_height)
	pauj.died.connect(func() -> void: failed.emit())


func add_smash(at: Vector2, size: Vector2, texture_path: String, kinds: Array, tint: Color) -> Smashable:
	var item := Smashable.new()
	item.position = at
	add_child(item)
	item.setup(size, texture_path, kinds, tint)
	return item


func add_pickup(at: Vector2, kind: String, amount: float, texture_path: String) -> void:
	var item := Pickup.new()
	item.position = at
	add_child(item)
	item.setup(kind, amount, texture_path)


func add_hazard(at: Vector2, size: Vector2, damage: int, kill: bool, color: Color) -> Hazard:
	var item := Hazard.new()
	item.position = at
	add_child(item)
	item.setup(size, damage, kill, color)
	return item


func add_exit(at: Vector2, size: Vector2, color: Color) -> void:
	var gate := Area2D.new()
	gate.position = at
	gate.collision_layer = 0
	gate.collision_mask = 2
	gate.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	gate.add_child(shape)
	var poly := Polygon2D.new()
	var half := size * 0.5
	poly.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	poly.color = color
	gate.add_child(poly)
	gate.body_entered.connect(_on_exit)
	add_child(gate)


func _on_exit(body: Node) -> void:
	if body is Pauj and exit_open and (body as Pauj).health.current > 0:
		cleared.emit()


func _physics_process(_delta: float) -> void:
	if pauj and pauj.global_position.y > kill_y and pauj.active:
		pauj.kill()
