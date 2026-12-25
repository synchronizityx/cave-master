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
	_cameo()
	_relic()
	if rift_id == "rift_datacenter":
		_datacenter_gag()
	elif rift_id == "rift_1999":
		RunState.rift_peace = true


func _backdrop() -> void:
	_parallax("res://assets/environments/rifts/%s_bg.png" % rift_id, -30, Vector2(0.15, 0.05))
	_parallax("res://assets/environments/rifts/%s_fg.png" % rift_id, 20, Vector2(1.15, 0.08))


func _parallax(path: String, z: int, _scroll: Vector2) -> void:
	if not ResourceLoader.exists(path):
		return
	# Room sits thousands of pixels right of the stage. Camera-based Parallax2D
	# scroll shoved the 480-wide strips off-screen and left a silver void.
	var tex := load(path) as Texture2D
	if tex == null:
		return
	var drawn_h := tex.get_size().y * 0.25
	var floor_top := FLOOR_Y - drawn_h + 6.0
	for i in 2:
		var art := Sprite2D.new()
		art.texture = tex
		art.centered = false
		art.scale = Vector2(0.25, 0.25)
		art.position = Vector2(float(i) * 480.0 - 20.0, floor_top)
		art.z_index = z
		add_child(art)
	if z < 0:
		for i in 2:
			var cap := Sprite2D.new()
			cap.texture = tex
			cap.centered = false
			cap.scale = Vector2(0.25, 0.25)
			cap.position = Vector2(float(i) * 480.0 - 20.0, floor_top - drawn_h)
			cap.z_index = z - 1
			add_child(cap)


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
	var floor_path := "res://assets/sprites/tiles_pdf/l0_muddy_path.png"
	match rift_id:
		"rift_samurai":
			floor_path = "res://assets/sprites/tiles_pdf/l1_moss_stone_tiles.png"
		"rift_future", "rift_datacenter":
			floor_path = "res://assets/sprites/tiles_pdf/l5_ancient_dark_stone_tiles.png"
		"rift_1999":
			floor_path = "res://assets/sprites/objects/wood_platform.png"
	if ResourceLoader.exists(floor_path):
		var floor_tex := load(floor_path) as Texture2D
		if floor_tex:
			var tile := Sprite2D.new()
			tile.texture = floor_tex
			tile.centered = false
			tile.region_enabled = true
			tile.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
			var sy := 50.0 / maxf(floor_tex.get_size().y, 1.0)
			tile.scale = Vector2(sy, sy)
			tile.region_rect = Rect2(0, 0, 520.0 / sy, floor_tex.get_size().y)
			tile.position = Vector2(-20, FLOOR_Y)
			tile.z_index = 1
			add_child(tile)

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
	GameFont.paint_ui(status, 8)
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


func _cameo() -> void:
	var file := "cameo_pyramids.png"
	var draw := Vector2(52, 78)
	match rift_id:
		"rift_samurai":
			file = "cameo_samurai.png"
			draw = Vector2(78, 58)
		"rift_future":
			file = "cameo_future.png"
			draw = Vector2(62, 62)
		"rift_datacenter":
			file = "cameo_datacenter.png"
			draw = Vector2(50, 74)
		"rift_1999":
			file = "cameo_1999.png"
			draw = Vector2(64, 60)
	var path := "res://assets/sprites/rifts/cameos/" + file
	if not ResourceLoader.exists(path):
		return
	var art := Sprite2D.new()
	art.name = "Cameo"
	art.texture = load(path)
	var tex := art.texture.get_size()
	if tex.x > 0.0 and tex.y > 0.0:
		art.scale = Vector2(draw.x / tex.x, draw.y / tex.y)
	art.position = Vector2(168, FLOOR_Y - draw.y * 0.5)
	art.z_index = 2
	add_child(art)


func _relic() -> void:
	var relic_id := "scarab"
	var file := "relic_scarab_amulet.png"
	match rift_id:
		"rift_samurai":
			relic_id = "ronin"
			file = "relic_flint_katana_scroll.png"
		"rift_future":
			relic_id = "overclock"
			file = "relic_neon_battery.png"
		"rift_datacenter":
			relic_id = "silicon"
			file = "relic_blue_blink_chip.png"
		"rift_1999":
			relic_id = "floppy"
			file = "relic_crt_floppy.png"
	var path := "res://assets/sprites/rifts/relics/" + file
	if not ResourceLoader.exists(path):
		return
	var relic := RiftRelic.new()
	relic.position = Vector2(300, FLOOR_Y)
	add_child(relic)
	relic.setup(relic_id, path)


func _process(_delta: float) -> void:
	var cameo := get_node_or_null("Cameo") as Sprite2D
	if cameo:
		if not cameo.has_meta("base_y"):
			cameo.set_meta("base_y", cameo.position.y)
		cameo.position.y = float(cameo.get_meta("base_y")) + sin(Time.get_ticks_msec() * 0.004) * 2.0
		cameo.rotation = sin(Time.get_ticks_msec() * 0.002) * 0.03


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
