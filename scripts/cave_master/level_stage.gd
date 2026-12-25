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
var ground_tex: Texture2D
var platform_tex: Texture2D
var sky_bits: Array[Sprite2D] = []
var ground_art_visible: bool = true


func solid(x: float, y: float, w: float, h: float, color: Color, prop_path: String = "") -> void:
	var wood := prop_path.ends_with("wood_platform.png")
	var stone := prop_path.ends_with("stone_platform.png")
	var boulder := prop_path.ends_with("boulder.png")
	var log := prop_path.ends_with("fallen_log.png")
	var collider_w := w
	var collider_h := h
	var collider_shift := Vector2.ZERO
	if (wood or stone) and h <= 36.0:
		collider_h = minf(8.0, h)
	elif boulder:
		collider_w = w * 0.62
		collider_h = h * 0.78
		collider_shift = Vector2(0, (h - collider_h) * 0.5)
	elif log:
		collider_w = w * 0.78
		collider_h = h * 0.52
		collider_shift = Vector2(0, (h - collider_h) * 0.5)
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = Vector2(x + w * 0.5, y + collider_h * 0.5) + collider_shift
	var shape := CollisionShape2D.new()
	if log:
		var capsule := CapsuleShape2D.new()
		capsule.radius = collider_h * 0.5
		capsule.height = maxf(collider_w, collider_h)
		shape.shape = capsule
		shape.rotation = PI * 0.5
	else:
		var rect := RectangleShape2D.new()
		rect.size = Vector2(collider_w, collider_h)
		shape.shape = rect
	body.add_child(shape)
	var poly := Polygon2D.new()
	var half := Vector2(collider_w, collider_h) * 0.5
	poly.polygon = PackedVector2Array([
		Vector2(-half.x, -half.y), Vector2(half.x, -half.y),
		Vector2(half.x, half.y), Vector2(-half.x, half.y)
	])
	poly.color = color
	poly.visible = false
	body.add_child(poly)
	var tex: Texture2D = null
	if ground_art_visible and w >= 24.0:
		tex = ground_tex if h >= 28.0 else platform_tex
	elif not ground_art_visible and prop_path == "":
		poly.visible = false
	if prop_path != "" and ResourceLoader.exists(prop_path):
		poly.visible = false
		var tiled := prop_path.ends_with("stone_platform.png") or wood
		var prop := Sprite2D.new()
		prop.texture = load(prop_path)
		prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var tex_size := prop.texture.get_size()
		if tiled and tex_size.x > 0.0 and tex_size.y > 0.0:
			var sy := h / tex_size.y
			prop.centered = false
			prop.region_enabled = true
			prop.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
			prop.region_rect = Rect2(0, 0, w / sy, tex_size.y)
			prop.scale = Vector2(sy, sy)
			prop.position = Vector2(-w * 0.5, (y + h) - body.position.y - h)
		else:
			if tex_size.x > 0.0 and tex_size.y > 0.0:
				prop.scale = Vector2(w / tex_size.x, h / tex_size.y)
			prop.centered = true
			# Bottom of the sprite sits on y + h, even when the collider is only the top planks.
			prop.position = Vector2(0, (y + h) - body.position.y - h * 0.5)
		body.add_child(prop)
	elif tex != null:
		poly.visible = false
		var tile := Sprite2D.new()
		tile.texture = tex
		tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tile.centered = false
		tile.region_enabled = true
		tile.region_rect = Rect2(0, 0, w, collider_h)
		tile.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		tile.position = Vector2(-w * 0.5, -collider_h * 0.5)
		body.add_child(tile)
	add_child(body)


func paint(x: float, y: float, w: float, h: float, color: Color) -> void:
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([
		Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)
	])
	poly.color = color
	add_child(poly)


func backdrop(color: Color, texture_path: String = "") -> void:
	var wash := Polygon2D.new()
	var wide := maxf(level_width, 480.0)
	var tall := maxf(level_height, 270.0)
	wash.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(wide, 0), Vector2(wide, tall), Vector2(0, tall)
	])
	wash.color = color
	wash.z_index = -40
	add_child(wash)
	if texture_path == "" or not ResourceLoader.exists(texture_path):
		return
	var tex := load(texture_path) as Texture2D
	if tex == null:
		return
	var y := 0.0
	while y < level_height:
		var x := 0.0
		while x < level_width + 480.0:
			var art := Sprite2D.new()
			art.texture = tex
			art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			art.centered = false
			art.position = Vector2(x, y)
			art.z_index = -30
			add_child(art)
			sky_bits.append(art)
			x += tex.get_width()
		y += tex.get_height()


func painted_backdrop(bg_path: String, fg_path: String, bg_scroll: Vector2 = Vector2(0.15, 0.05), fg_scroll: Vector2 = Vector2(1.15, 0.08), bg_repeat: Vector2 = Vector2(480, 0), fg_repeat: Vector2 = Vector2(480, 0)) -> void:
	_add_parallax(bg_path, -30, bg_scroll, bg_repeat)
	_add_parallax(fg_path, 20, fg_scroll, fg_repeat)


func panorama(stage: int) -> void:
	painted_backdrop(
		"res://assets/environments/level%d_bg.png" % stage,
		"res://assets/environments/level%d_fg.png" % stage
	)


func _add_parallax(path: String, z: int, scroll: Vector2, repeat: Vector2) -> void:
	if not ResourceLoader.exists(path):
		return
	var layer := Parallax2D.new()
	layer.z_index = z
	layer.scroll_scale = scroll
	layer.repeat_size = repeat
	layer.repeat_times = 3
	var art := Sprite2D.new()
	art.texture = load(path)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.centered = false
	art.scale = Vector2(0.25, 0.25)
	layer.add_child(art)
	add_child(layer)


func add_torch(at: Vector2) -> void:
	var path := "res://assets/sprites/objects/torch.png"
	if not ResourceLoader.exists(path):
		return
	var torch := Sprite2D.new()
	torch.texture = load(path)
	torch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tex_size := torch.texture.get_size()
	if tex_size.x > 0.0 and tex_size.y > 0.0:
		torch.scale = Vector2(18.0 / tex_size.x, 46.0 / tex_size.y)
	torch.position = at + Vector2(0, -23)
	add_child(torch)
	var light := PointLight2D.new()
	var glow := GradientTexture2D.new()
	glow.width = 64
	glow.height = 64
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(0.5, 0.0)
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(1, 0.82, 0.45, 0.9), Color(1, 0.55, 0.2, 0)])
	glow.gradient = gradient
	light.texture = glow
	light.color = Color("ffb15a")
	light.energy = 0.7
	light.texture_scale = 0.45
	light.position = at + Vector2(0, -36)
	add_child(light)


func add_ice(x: float, y: float, w: float, h: float) -> void:
	var ice := Area2D.new()
	ice.position = Vector2(x + w * 0.5, y + h * 0.5)
	ice.collision_mask = 2
	ice.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w, h)
	shape.shape = rect
	ice.add_child(shape)
	ice.body_entered.connect(func(body: Node) -> void:
		if body is Pauj:
			(body as Pauj).on_ice = true
	)
	ice.body_exited.connect(func(body: Node) -> void:
		if body is Pauj:
			(body as Pauj).on_ice = false
	)
	add_child(ice)


func scatter_tufts(ground_y: float, texture_path: String) -> void:
	if not ResourceLoader.exists(texture_path):
		return
	var tex := load(texture_path) as Texture2D
	var x := 24.0
	while x < level_width - 24.0:
		var tuft := Sprite2D.new()
		tuft.texture = tex
		tuft.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tuft.position = Vector2(x, ground_y - 4.0)
		tuft.z_index = -1
		add_child(tuft)
		x += 46.0 + float(int(x) % 17)


func spawn_pauj(at: Vector2) -> void:
	pauj = Pauj.new()
	pauj.position = RunState.spawn_point(at)
	add_child(pauj)
	pauj.set_camera_limits(level_width, level_height)
	pauj.died.connect(func() -> void: failed.emit())


func add_item(at: Vector2, kind: String, amount: float = 1.0) -> void:
	var file := "bone_charm_pickup.png"
	match kind:
		"axe":
			file = "stone_axe_pickup.png"
		"spear":
			file = "bone_spear_pickup.png"
		"obsidian":
			file = "obsidian_club_pickup.png"
		"fire":
			file = "fire_pepper_pickup.png"
		"ice":
			file = "frost_crystal_pickup.png"
		"poison":
			file = "venom_sac_pickup.png"
		"water":
			file = "aqua_pearl_pickup.png"
		"steak":
			file = "dino_steak_pickup.png"
		"berries":
			file = "cave_berries_pickup.png"
		"totem":
			file = "amber_totem_pickup.png"
		"feather":
			file = "raptor_feather_pickup.png"
		"meat":
			file = "dino_steak_pickup.png"
	add_pickup(at, kind, amount, "res://assets/sprites/items/" + file)


func add_prop(kind: String, floor_at: Vector2) -> WorldProp:
	var prop := WorldProp.new()
	add_child(prop)
	prop.setup(kind, floor_at)
	return prop


func add_bridge(x: float, y: float, w: float) -> StaticBody2D:
	solid(x, y, w, 16, Color("5d6b45"), "res://assets/sprites/objects/wood_platform.png")
	var body := get_child(get_child_count() - 1) as StaticBody2D
	if body:
		body.visible = false
		body.collision_layer = 0
	return body


func drop_fangs(at: Vector2, amount: int) -> void:
	var coin := FangPickup.new()
	coin.position = at
	add_child(coin)
	coin.setup(amount)


func note_combo(at: Vector2, text: String) -> void:
	RunState.combo += 1
	RunState.combo_time = 1.4
	popup(at, "%s  x%d" % [text, RunState.combo])
	if pauj:
		pauj.shake = maxf(pauj.shake, 0.16)


func popup(at: Vector2, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.position = at + Vector2(-16, -28)
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", Color("fff4d0"))
	label.add_theme_color_override("font_outline_color", Color("1a100c"))
	label.add_theme_constant_override("outline_size", 2)
	label.z_index = 12
	add_child(label)
	var tween := create_tween()
	tween.tween_property(label, "position:y", label.position.y - 14.0, 0.45)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.45)
	tween.tween_callback(label.queue_free)


func burst(at: Vector2, color: Color) -> void:
	var bits := CPUParticles2D.new()
	bits.emitting = true
	bits.one_shot = true
	bits.amount = 10
	bits.lifetime = 0.35
	bits.explosiveness = 0.9
	bits.direction = Vector2(0, -1)
	bits.spread = 180.0
	bits.initial_velocity_min = 20.0
	bits.initial_velocity_max = 54.0
	bits.gravity = Vector2(0, 80)
	bits.color = color
	bits.position = at
	bits.z_index = 11
	add_child(bits)
	get_tree().create_timer(0.5).timeout.connect(bits.queue_free)


func leave_handprint(at: Vector2, three_finger: bool) -> void:
	var mark := Node2D.new()
	mark.position = at
	mark.z_index = 2
	var palm := Polygon2D.new()
	palm.polygon = PackedVector2Array([
		Vector2(-5, -2), Vector2(5, -2), Vector2(6, 6), Vector2(-6, 6)
	])
	palm.color = Color(0.72, 0.38, 0.18, 0.85) if not three_finger else Color(0.45, 0.28, 0.22, 0.9)
	mark.add_child(palm)
	var fingers := 3 if three_finger else 4
	for i in fingers:
		var finger := Polygon2D.new()
		var x := -4.5 + float(i) * (3.2 if three_finger else 2.6)
		finger.polygon = PackedVector2Array([
			Vector2(x, -2), Vector2(x + 2.0, -2), Vector2(x + 1.6, -9), Vector2(x + 0.3, -9)
		])
		finger.color = palm.color
		mark.add_child(finger)
	add_child(mark)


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


func add_hazard(at: Vector2, size: Vector2, damage: int, kill: bool, color: Color, texture_path: String = "") -> Hazard:
	var item := Hazard.new()
	item.position = at
	add_child(item)
	item.setup(size, damage, kill, color, texture_path)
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
	poly.visible = false
	gate.add_child(poly)
	var mouth_path := "res://assets/sprites/objects/cave_mouth.png"
	if ResourceLoader.exists(mouth_path):
		var mouth := Sprite2D.new()
		mouth.texture = load(mouth_path)
		mouth.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var tex_size := mouth.texture.get_size()
		var draw := Vector2(96, 64)
		if tex_size.x > 0.0 and tex_size.y > 0.0:
			mouth.scale = Vector2(draw.x / tex_size.x, draw.y / tex_size.y)
		mouth.position = Vector2(0, size.y * 0.5 - draw.y * 0.5)
		gate.add_child(mouth)
		poly.visible = false
		rect.size = Vector2(36, 52)
	gate.body_entered.connect(_on_exit)
	add_child(gate)


func _on_exit(body: Node) -> void:
	if body is Pauj and exit_open and (body as Pauj).health.current > 0:
		cleared.emit()


func _process(_delta: float) -> void:
	if pauj == null or sky_bits.is_empty():
		return
	var drift := pauj.global_position.x * 0.12
	for bit in sky_bits:
		bit.offset = Vector2(-drift, 0)


func _physics_process(_delta: float) -> void:
	if pauj and pauj.global_position.y > kill_y and pauj.active:
		pauj.kill(true)
