class_name TimeRiftRoom
extends Node2D

## One mystery era. Return beacon sends Pauj home with a bonus.

signal returned

const FLOOR_Y := 220.0

var rift_id: String = "rift_pyramids"
var beacon: Area2D
var bumped: bool = false
var status: Label


func setup(id: String) -> void:
	rift_id = id
	_backdrop()
	_floor()
	_beacon()
	if rift_id == "rift_datacenter":
		_datacenter_gag()
	elif rift_id == "rift_1999":
		RunState.rift_peace = true


func _backdrop() -> void:
	_parallax("res://assets/environments/rifts/%s_bg.png" % rift_id, -30, Vector2(0.15, 0.05))
	_parallax("res://assets/environments/rifts/%s_fg.png" % rift_id, 20, Vector2(1.15, 0.08))


func _parallax(path: String, z: int, scroll: Vector2) -> void:
	if not ResourceLoader.exists(path):
		return
	var layer := Parallax2D.new()
	layer.z_index = z
	layer.scroll_scale = scroll
	layer.repeat_size = Vector2(480, 0)
	layer.repeat_times = 3
	var art := Sprite2D.new()
	art.texture = load(path)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.centered = false
	art.scale = Vector2(0.25, 0.25)
	layer.add_child(art)
	add_child(layer)


func _floor() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = Vector2(240, FLOOR_Y + 25)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(520, 50)
	shape.shape = rect
	body.add_child(shape)
	add_child(body)
	var wall_l := StaticBody2D.new()
	wall_l.collision_layer = 1
	wall_l.position = Vector2(-10, 135)
	var left := CollisionShape2D.new()
	var left_rect := RectangleShape2D.new()
	left_rect.size = Vector2(20, 270)
	left.shape = left_rect
	wall_l.add_child(left)
	add_child(wall_l)
	var wall_r := StaticBody2D.new()
	wall_r.collision_layer = 1
	wall_r.position = Vector2(490, 135)
	var right := CollisionShape2D.new()
	right.shape = left_rect
	wall_r.add_child(right)
	add_child(wall_r)


func _beacon() -> void:
	beacon = Area2D.new()
	beacon.position = Vector2(430, FLOOR_Y)
	beacon.collision_mask = 2
	beacon.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 48)
	shape.shape = rect
	shape.position = Vector2(0, -24)
	beacon.add_child(shape)
	var art := Sprite2D.new()
	art.texture = load("res://assets/sprites/rifts/rift_return_beacon.png")
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if art.texture:
		var tex := art.texture.get_size()
		if tex.x > 0.0 and tex.y > 0.0:
			art.scale = Vector2(28.0 / tex.x, 40.0 / tex.y)
	art.position = Vector2(0, -20)
	beacon.add_child(art)
	beacon.body_entered.connect(_on_return)
	add_child(beacon)


func _datacenter_gag() -> void:
	status = Label.new()
	status.text = "STATUS: THINKING (PROBABLY)"
	status.position = Vector2(150, 48)
	status.add_theme_font_size_override("font_size", 8)
	status.add_theme_color_override("font_color", Color(0.7, 0.95, 0.8, 0.7))
	add_child(status)
	var rack := StaticBody2D.new()
	rack.collision_layer = 1
	rack.position = Vector2(210, 168)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(70, 10)
	shape.shape = rect
	rack.add_child(shape)
	add_child(rack)
	var zone := Area2D.new()
	zone.position = Vector2(210, 176)
	zone.collision_mask = 2
	zone.monitorable = false
	var bump := CollisionShape2D.new()
	var bump_rect := RectangleShape2D.new()
	bump_rect.size = Vector2(64, 16)
	bump.shape = bump_rect
	zone.add_child(bump)
	zone.body_entered.connect(func(body: Node) -> void:
		if bumped or not (body is Pauj):
			return
		bumped = true
		AudioHub.play_voice("rift_bump.ogg")
	)
	add_child(zone)


func _on_return(body: Node) -> void:
	if body is Pauj:
		returned.emit()


func voice_file() -> String:
	match rift_id:
		"rift_pyramids":
			return "rift_pyramid.ogg"
		"rift_samurai":
			return "rift_samurai.ogg"
		"rift_future":
			return "rift_future.ogg"
		"rift_datacenter":
			return "rift_datacenter.ogg"
		_:
			return ""
