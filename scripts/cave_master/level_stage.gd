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
var portrait_bits: Array[Sprite2D] = []
var ground_art_visible: bool = true
var portrait_ext: Sprite2D
var rift_room: TimeRiftRoom
var rift_return: Vector2 = Vector2.ZERO
var rift_saved_width: float = 480.0
var rift_saved_height: float = 270.0
var stage_nodes_hidden: Array[CanvasItem] = []
var attract_safe: Vector2 = Vector2.ZERO
var rift_cool: float = 0.0
var rift_portal_at: Vector2 = Vector2.ZERO


func solid(x: float, y: float, w: float, h: float, color: Color, prop_path: String = "") -> void:
	var wood := prop_path.ends_with("wood_platform.png") or prop_path.ends_with("wooden_bridge.png") or prop_path.ends_with("crumbling_ledge.png") or prop_path.ends_with("floating_stone_platform.png")
	var stone := prop_path.ends_with("stone_platform.png")
	var biome_ledge := prop_path == "" and h <= 36.0
	var boulder := prop_path.ends_with("boulder.png")
	var log := prop_path.ends_with("fallen_log.png")
	var collider_w := w
	var collider_h := h
	var collider_shift := Vector2.ZERO
	if (wood or stone or biome_ledge) and h <= 36.0:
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
		if (wood or stone or biome_ledge) and h <= 36.0:
			shape.one_way_collision = true
			shape.one_way_collision_margin = 2.0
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
		var tiled := prop_path.ends_with("stone_platform.png") or wood or prop_path.contains("/tiles_pdf/")
		var prop := Sprite2D.new()
		prop.texture = load(prop_path)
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
		var tex_size := tex.get_size()
		tile.centered = false
		tile.region_enabled = true
		tile.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		if tex_size.x > 0.0 and tex_size.y > 0.0:
			var sy := h / tex_size.y
			tile.region_rect = Rect2(0, 0, w / sy, tex_size.y)
			tile.scale = Vector2(sy, sy)
			tile.position = Vector2(-w * 0.5, (y + h) - body.position.y - h)
		else:
			tile.region_rect = Rect2(0, 0, w, collider_h)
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
	_add_sky_cap(stage)
	if RunState.portrait and (OS.has_feature("web") or OS.has_feature("mobile_tester")):
		_add_portrait_extension(stage)
	painted_backdrop(
		"res://assets/environments/level%d_bg.png" % stage,
		"res://assets/environments/level%d_fg.png" % stage
	)
	add_weather(stage)


func _add_sky_cap(stage: int) -> void:
	var path := "res://assets/environments/level%d_bg.png" % stage
	if not ResourceLoader.exists(path):
		return
	var tex := load(path) as Texture2D
	if tex == null:
		return
	var wash := Polygon2D.new()
	wash.polygon = PackedVector2Array([
		Vector2(-80, -280), Vector2(level_width + 80, -280),
		Vector2(level_width + 80, level_height + 80), Vector2(-80, level_height + 80)
	])
	wash.color = Color(0.14, 0.12, 0.11, 1)
	wash.z_index = -60
	add_child(wash)
	var tiles := int(ceil((level_width + 160.0) / 480.0)) + 1
	for i in tiles:
		var art := Sprite2D.new()
		art.texture = tex
		art.centered = false
		art.scale = Vector2(0.25, 0.25)
		art.position = Vector2(float(i) * 480.0 - 80.0, -270.0)
		art.z_index = -55
		add_child(art)
		sky_bits.append(art)
		var high := Sprite2D.new()
		high.texture = tex
		high.centered = false
		high.scale = Vector2(0.25, 0.25)
		high.position = Vector2(float(i) * 480.0 - 80.0, -540.0)
		high.z_index = -56
		add_child(high)
		sky_bits.append(high)


func _add_portrait_extension(stage: int) -> void:
	var path := "res://assets/ui/portrait/portrait_ext_level%d.png" % stage
	if not ResourceLoader.exists(path):
		return
	var art := Sprite2D.new()
	art.texture = load(path)
	art.centered = false
	var tex := art.texture.get_size()
	if tex.x > 0.0:
		var sx := 480.0 / tex.x
		art.scale = Vector2(sx, sx)
	art.position = Vector2(0, -220)
	art.z_index = -50
	art.visible = true
	add_child(art)
	portrait_ext = art


func _add_parallax(path: String, z: int, scroll: Vector2, repeat: Vector2) -> void:
	if not ResourceLoader.exists(path):
		return
	if RunState.portrait and (OS.has_feature("web") or OS.has_feature("mobile_tester")):
		_add_portrait_backdrop(path, z, scroll.x)
		return
	var layer := Parallax2D.new()
	layer.z_index = z
	layer.scroll_scale = scroll
	layer.repeat_size = repeat
	layer.repeat_times = 3
	var art := Sprite2D.new()
	art.texture = load(path)
	art.centered = false
	art.scale = Vector2(0.25, 0.25)
	layer.add_child(art)
	add_child(layer)


func _add_portrait_backdrop(path: String, z: int, scroll_x: float) -> void:
	for i in 3:
		var art := Sprite2D.new()
		art.texture = load(path)
		art.centered = false
		art.scale = Vector2(0.25, 0.25)
		art.z_index = z
		art.set_meta("scroll_x", scroll_x)
		art.set_meta("tile", i)
		add_child(art)
		portrait_bits.append(art)


func add_torch(at: Vector2) -> void:
	var path := "res://assets/sprites/objects/torch.png"
	if not ResourceLoader.exists(path):
		return
	var torch := Sprite2D.new()
	torch.texture = load(path)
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
		tuft.position = Vector2(x, ground_y - 4.0)
		tuft.z_index = -1
		add_child(tuft)
		x += 46.0 + float(int(x) % 17)


func spawn_pauj(at: Vector2) -> void:
	pauj = Pauj.new()
	pauj.position = RunState.spawn_point(at)
	add_child(pauj)
	_snap_to_ground(pauj)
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
	var item := Pickup.new()
	item.position = at
	add_child(item)
	var tex_path := "res://assets/sprites/items/" + file
	if not ResourceLoader.exists(tex_path):
		tex_path = PackHub.hub().icon_path(kind) if PackHub.hub() else tex_path
	item.call_deferred("setup", kind, amount, tex_path)
	call_deferred("_snap_pickup", item)


func add_prop(kind: String, floor_at: Vector2) -> WorldProp:
	var prop := WorldProp.new()
	add_child(prop)
	prop.setup(kind, floor_at)
	call_deferred("_snap_to_ground", prop)
	return prop


func add_bridge(x: float, y: float, w: float) -> StaticBody2D:
	solid(x, y, w, 16, Color("5d6b45"), "res://assets/sprites/objects/wood_platform.png")
	var body := get_child(get_child_count() - 1) as StaticBody2D
	if body:
		body.visible = false
		body.collision_layer = 0
	return body


func drop_fangs(at: Vector2, amount: int) -> void:
	var total := maxi(amount, 1)
	var coins := 1 if total <= 2 else clampi(int(ceil(float(total) / 6.0)), 3, 8)
	var each := int(total / coins)
	var rem := total % coins
	for i in coins:
		var coin := FangPickup.new()
		coin.position = at + Vector2(float(i - coins / 2) * 7.0, -float(i % 3) * 4.0)
		add_child(coin)
		coin.call_deferred("setup", each + (1 if i < rem else 0))
		coin.set_meta("pop", Vector2(randf_range(-46.0, 46.0), randf_range(-90.0, -40.0)))
		call_deferred("_snap_pickup", coin)


func note_combo(at: Vector2, text: String) -> void:
	RunState.combo += 1
	RunState.combo_time = 1.6
	var mult := RunState.combo_mult()
	var tag := text if mult <= 1 else "%s  x%d!" % [text, mult]
	popup(at, tag)
	if pauj:
		pauj.shake = maxf(pauj.shake, 0.16 + 0.04 * float(mult))


func popup(at: Vector2, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.position = at + Vector2(-16, -28)
	GameFont.paint(label, 8)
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
	var sprite := "fx_flint_spark.png"
	if color.g > 0.7 and color.r < 0.7:
		sprite = "fx_slime_splash.png"
	elif color.b > 0.7:
		sprite = "fx_frost_shard.png"
	elif color.r > 0.8 and color.g < 0.55:
		sprite = "fx_lava_droplet.png"
	FxKit.burst(self, at, sprite, 10, color)


func leave_handprint(at: Vector2, three_finger: bool) -> void:
	var mark := Node2D.new()
	mark.position = at
	mark.z_index = -1
	mark.modulate = Color(1, 1, 1, 0.42)
	var palm := Polygon2D.new()
	palm.polygon = PackedVector2Array([
		Vector2(-5, -2), Vector2(5, -2), Vector2(6, 6), Vector2(-6, 6)
	])
	palm.color = Color(0.38, 0.28, 0.22, 0.55) if not three_finger else Color(0.28, 0.24, 0.22, 0.5)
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
	call_deferred("_snap_pickup", item)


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
	if portrait_ext:
		portrait_ext.visible = RunState.portrait and (OS.has_feature("web") or OS.has_feature("mobile_tester"))
		if pauj and pauj.camera:
			portrait_ext.position.x = pauj.camera.get_screen_center_position().x - 240.0
	if pauj and pauj.camera and not portrait_bits.is_empty():
		var cam := pauj.camera.get_screen_center_position()
		for bit in portrait_bits:
			var scroll_x := float(bit.get_meta("scroll_x"))
			var wide := bit.texture.get_size().x * bit.scale.x
			var tall := bit.texture.get_size().y * bit.scale.y
			var y := 0.0 if level_height <= 280.0 else cam.y - tall * 0.55
			var tile := int(bit.get_meta("tile"))
			bit.position = Vector2(cam.x - wide + float(tile) * wide, y)
	if has_meta("weather") and pauj and pauj.camera:
		var weather := get_meta("weather") as CPUParticles2D
		if weather:
			weather.position.x = pauj.camera.get_screen_center_position().x
	if pauj == null or sky_bits.is_empty():
		return
	var drift := pauj.global_position.x * 0.12
	for bit in sky_bits:
		bit.offset = Vector2(-drift, 0)


func _physics_process(delta: float) -> void:
	if rift_cool > 0.0:
		rift_cool = maxf(rift_cool - delta, 0.0)
	for node in get_tree().get_nodes_in_group("enemy"):
		if node is Node2D and (node as Node2D).global_position.y > kill_y + 12.0:
			node.queue_free()
	if pauj and pauj.is_on_floor() and pauj.health.current > 0:
		attract_safe = pauj.global_position
	if pauj:
		_water_drag()
		_reveal_secrets()
		_tick_acts()
	if pauj and pauj.global_position.y > kill_y and pauj.active:
		if RunState.attract and attract_safe != Vector2.ZERO:
			pauj.warp_to(attract_safe)
			Input.action_release("jump")
		else:
			pauj.kill(true)


func _tick_acts() -> void:
	if pauj == null or RunState.in_rift:
		return
	var act := Gauntlet.act_of(RunState.level_index, pauj.global_position.x)
	var seen := int(get_meta("act_seen", 0))
	if act <= seen:
		return
	set_meta("act_seen", act)
	var titles := ["", "THE LONG PATH", "GATHER YOUR STRENGTH", "THE GAUNTLET"]
	popup(pauj.global_position + Vector2(0, -48), titles[act])


func add_decor(path: String, at: Vector2, draw: Vector2, z: int = -1) -> Sprite2D:
	if not ResourceLoader.exists(path):
		return null
	var art := Sprite2D.new()
	art.texture = load(path)
	var tex := art.texture.get_size()
	if tex.x > 0.0 and tex.y > 0.0:
		art.scale = Vector2(draw.x / tex.x, draw.y / tex.y)
	art.position = at + Vector2(0, -draw.y * 0.5)
	art.z_index = z
	add_child(art)
	return art


func add_glow(at: Vector2, color: Color, energy: float = 0.65, scale: float = 0.42) -> void:
	var light := PointLight2D.new()
	var glow := GradientTexture2D.new()
	glow.width = 64
	glow.height = 64
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(0.5, 0.0)
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(color.r, color.g, color.b, 0.9), Color(color.r, color.g, color.b, 0.0)])
	glow.gradient = gradient
	light.texture = glow
	light.color = color
	light.energy = energy
	light.texture_scale = scale
	light.position = at
	add_child(light)


func add_weather(stage: int) -> void:
	var bits := CPUParticles2D.new()
	bits.amount = 18
	bits.lifetime = 3.4
	bits.preprocess = 1.2
	bits.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	bits.emission_rect_extents = Vector2(260, 20)
	bits.position = Vector2(240, 20)
	bits.z_index = 8
	match stage:
		0:
			bits.direction = Vector2(0.2, 1)
			bits.gravity = Vector2(8, 12)
			bits.color = Color(1.0, 0.92, 0.55, 0.35)
			bits.initial_velocity_min = 6.0
			bits.initial_velocity_max = 14.0
		1:
			bits.direction = Vector2(0, 1)
			bits.gravity = Vector2(0, 40)
			bits.color = Color(0.7, 0.85, 0.9, 0.4)
			bits.initial_velocity_min = 18.0
			bits.initial_velocity_max = 36.0
		2:
			bits.direction = Vector2(0, -1)
			bits.gravity = Vector2(0, -18)
			bits.color = Color(1.0, 0.45, 0.15, 0.45)
			bits.position = Vector2(240, 240)
		3:
			bits.direction = Vector2(0.1, 1)
			bits.gravity = Vector2(4, 16)
			bits.color = Color(0.85, 0.95, 1.0, 0.5)
		4:
			bits.direction = Vector2(0.3, -0.2)
			bits.gravity = Vector2(6, -4)
			bits.color = Color(0.7, 0.85, 0.3, 0.4)
			bits.position = Vector2(240, 180)
		_:
			bits.direction = Vector2(0, -1)
			bits.gravity = Vector2(0, -8)
			bits.color = Color(0.55, 0.4, 0.85, 0.4)
			bits.position = Vector2(240, 200)
	var weather_tex := FxKit.weather_tex(stage)
	if weather_tex:
		bits.texture = weather_tex
		if stage <= 1:
			bits.scale_amount_min = 0.05
			bits.scale_amount_max = 0.09
			bits.color = Color(0.92, 0.82, 0.42, 0.28) if stage == 0 else Color(0.62, 0.82, 0.48, 0.26)
		else:
			bits.scale_amount_min = 0.16
			bits.scale_amount_max = 0.28
	add_child(bits)
	var follow := bits
	set_meta("weather", follow)


func add_foe(kind: String, at: Vector2) -> StageFoe:
	var foe := StageFoe.new()
	foe.setup(kind)
	foe.position = at
	add_child(foe)
	if foe.mode != "fly" and foe.mode != "hover" and foe.mode != "drop":
		_snap_to_ground(foe)
	return foe


func _floor_hit(from: Vector2, to: Vector2) -> Dictionary:
	var space := get_world_2d().direct_space_state
	var exclude: Array[RID] = []
	for _i in 8:
		var query := PhysicsRayQueryParameters2D.create(from, to, 1)
		query.exclude = exclude
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			return {}
		var col := hit.collider as Node
		if col != null and (col == self or is_ancestor_of(col)):
			return hit
		exclude.append(hit.rid)
	return {}


func _snap_to_ground(body: Node2D) -> void:
	if body == null or not is_instance_valid(body):
		return
	var hit := _floor_hit(body.global_position + Vector2(0, -8), body.global_position + Vector2(0, 48))
	if hit.is_empty():
		hit = _floor_hit(body.global_position + Vector2(0, -28), body.global_position + Vector2(0, 80))
	if not hit.is_empty():
		body.global_position.y = float(hit.position.y) - 1.0


func _snap_pickup(body: Node2D) -> void:
	if body == null or not is_instance_valid(body):
		return
	for dx in [0.0, -14.0, 14.0, -28.0, 28.0]:
		for reach in [96.0, 160.0, 260.0]:
			var hit := _floor_hit(body.global_position + Vector2(dx, -120), body.global_position + Vector2(dx, reach))
			if not hit.is_empty():
				body.global_position.x += dx
				body.global_position.y = float(hit.position.y) - 10.0
				return


func add_miniboss(kind: String, at: Vector2) -> MiniBoss:
	var boss := MiniBoss.new()
	boss.setup(kind)
	boss.position = at
	add_child(boss)
	_snap_to_ground(boss)
	boss.health_changed.connect(func(current: int, maximum: int) -> void:
		var game := get_parent()
		if game and game.has_method("_on_boss_changed"):
			game.call("_on_boss_changed", current, maximum)
	)
	return boss


func add_fauna(kind: String, at: Vector2) -> void:
	var critter := AmbientFauna.new()
	add_child(critter)
	critter.setup(kind, at)
	if kind != "spectral_serpent":
		call_deferred("_snap_to_ground", critter)


func add_trap(kind: String, at: Vector2) -> StageTrap:
	var trap := StageTrap.new()
	add_child(trap)
	trap.setup(kind, at)
	return trap


func add_portal(rift_id: String, at: Vector2) -> TimePortal:
	var portal := TimePortal.new()
	add_child(portal)
	portal.setup(rift_id, at)
	return portal


func enter_rift(rift_id: String, from: Vector2) -> void:
	if rift_room or pauj == null:
		return
	rift_return = from
	rift_portal_at = from
	rift_saved_width = level_width
	rift_saved_height = level_height
	RunState.in_rift = true
	rift_cool = 0.0
	if not RunState.rift_find_played:
		RunState.rift_find_played = true
		AudioHub.play_voice("rift_find.ogg")
	AudioHub.play_voice("rift_family.ogg")
	_hide_stage_for_rift()
	rift_room = TimeRiftRoom.new()
	rift_room.position = Vector2(rift_saved_width + 640.0, 0)
	add_child(rift_room)
	rift_room.setup(rift_id)
	rift_room.returned.connect(_leave_rift)
	pauj.warp_to(rift_room.position + Vector2(48, TimeRiftRoom.FLOOR_Y - 1.0))
	if pauj.camera:
		pauj.camera.limit_left = int(rift_room.position.x)
		pauj.camera.limit_right = int(rift_room.position.x + 480.0)
		pauj.camera.limit_top = -180
		pauj.camera.limit_bottom = 270
	var voice := rift_room.voice_file()
	if voice != "":
		AudioHub.play_voice(voice)


func _leave_rift() -> void:
	RunState.in_rift = false
	RunState.rift_peace = false
	rift_cool = 1.5
	if rift_room == null or pauj == null:
		return
	var rift_id := rift_room.rift_id
	RunState.rifts_found[rift_id] = true
	AudioHub.play_voice("rift_return.ogg")
	if RunState.rifts_found.size() >= RunState.RIFT_ALL_THRESHOLD and not RunState.rift_all_played:
		RunState.rift_all_played = true
		AudioHub.play_voice("rift_all3.ogg")
	var back := _rift_exit_point()
	drop_fangs(back + Vector2(0, -16), 24)
	RunState.add_score(400)
	popup(back, "RIFT BONUS")
	pauj.warp_to(back)
	level_width = rift_saved_width
	level_height = rift_saved_height
	pauj.set_camera_limits(level_width, level_height)
	rift_room.queue_free()
	rift_room = null
	_show_stage_after_rift()


func _rift_exit_point() -> Vector2:
	var origin := rift_portal_at if rift_portal_at != Vector2.ZERO else rift_return
	var left := origin + Vector2(-56, 0)
	var right := origin + Vector2(56, 0)
	var space := get_world_2d().direct_space_state
	var left_hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(left + Vector2(0, -10), left + Vector2(0, 36), 1))
	if not left_hit.is_empty():
		return Vector2(left.x, float(left_hit.position.y) - 1.0)
	var right_hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(right + Vector2(0, -10), right + Vector2(0, 36), 1))
	if not right_hit.is_empty():
		return Vector2(right.x, float(right_hit.position.y) - 1.0)
	return origin + Vector2(-56, 0)


func _hide_stage_for_rift() -> void:
	stage_nodes_hidden.clear()
	for child in get_children():
		if child == pauj or child == rift_room:
			continue
		if child is CanvasItem and (child as CanvasItem).visible:
			(child as CanvasItem).visible = false
			stage_nodes_hidden.append(child as CanvasItem)


func _show_stage_after_rift() -> void:
	for node in stage_nodes_hidden:
		if is_instance_valid(node):
			node.visible = true
	stage_nodes_hidden.clear()


func dress_stage(stage: int) -> void:
	_dress_pdf(stage)
	PdfDress.dress(self, stage)
	match stage:
		0:
			add_decor("res://assets/sprites/objects/ancient_tree_gnarled.png", Vector2(120, 220), Vector2(46, 58), -3)
			add_decor("res://assets/sprites/objects/fern_tree.png", Vector2(640, 220), Vector2(36, 56), -3)
			add_decor("res://assets/sprites/objects/jungle_fern_clump.png", Vector2(250, 220), Vector2(28, 24))
			add_decor("res://assets/sprites/objects/tropical_palm_bush.png", Vector2(860, 220), Vector2(30, 30))
			add_decor("res://assets/sprites/objects/swamp_cattails.png", Vector2(1040, 220), Vector2(16, 28))
			add_decor("res://assets/sprites/objects/ancient_stump.png", Vector2(1320, 220), Vector2(28, 26))
			add_fauna("small_raptor_compie", Vector2(300, 218))
			add_fauna("small_raptor_compie", Vector2(1500, 218))
			add_foe("raptor", Vector2(980, 219))
			add_foe("pterodactyl", Vector2(1680, 140))
			add_decor("res://assets/sprites/objects/glowing_rift_monolith.png", Vector2(1748, 188), Vector2(22, 34), -2)
			add_portal("rift_pyramids", Vector2(1760, 188))
			add_trap("spike_pit", Vector2(1240, 220))
			solid(1880, 136, 90, 16, Color("6b4424"), "res://assets/sprites/objects/wooden_bridge.png")
		1:
			add_decor("res://assets/sprites/objects/jungle_stone_pillar.png", Vector2(240, 520), Vector2(16, 40), -2)
			add_decor("res://assets/sprites/objects/jungle_stone_arch.png", Vector2(760, 520), Vector2(36, 42), -2)
			add_decor("res://assets/sprites/objects/hanging_vines.png", Vector2(500, 360), Vector2(28, 36), -1)
			add_decor("res://assets/sprites/objects/jungle_fern_clump.png", Vector2(980, 520), Vector2(28, 24))
			add_fauna("giant_snail_shell", Vector2(400, 518))
			add_fauna("cave_caterpillar", Vector2(1320, 518))
			add_foe("jungle_spider", Vector2(720, 430))
			add_foe("spitting_mudskipper", Vector2(1040, 519))
			add_miniboss("giant_lilypad_trap", Vector2(1680, 519))
			add_trap("wood_ladder", Vector2(360, 520))
			add_trap("crumbling_ledge", Vector2(1480, 430))
			var lever := add_trap("stone_lever", Vector2(1760, 520))
			var secret := add_bridge(1820, 470, 90)
			lever.linked = secret
			add_decor("res://assets/sprites/objects/glowing_rift_monolith.png", Vector2(1860, 470), Vector2(22, 34), -2)
			add_portal("rift_pyramids", Vector2(1888, 470))
		2:
			add_decor("res://assets/sprites/objects/obsidian_crystals.png", Vector2(260, 220), Vector2(28, 36), -2)
			add_decor("res://assets/sprites/objects/smelter_pot.png", Vector2(3180, 220), Vector2(24, 34), -2)
			add_glow(Vector2(260, 190), Color("ff6a2a"), 0.7, 0.5)
			add_glow(Vector2(3180, 190), Color("ff8a3a"), 0.75, 0.48)
			add_foe("fire_salamander", Vector2(590, 167))
			add_foe("obsidian_imp", Vector2(950, 175))
			add_foe("magma_crawler", Vector2(1520, 195))
			add_foe("fire_elemental", Vector2(1900, 120))
			add_miniboss("magma_goliath", Vector2(2660, 175))
			add_trap("obsidian_crystals", Vector2(820, 196))
			add_trap("rolling_spiked_boulder", Vector2(2100, 176))
		3:
			add_decor("res://assets/sprites/objects/frosted_mushrooms.png", Vector2(200, 340), Vector2(28, 24), -2)
			add_decor("res://assets/sprites/objects/glowing_ice_fungi.png", Vector2(2860, 340), Vector2(26, 30), -2)
			add_decor("res://assets/sprites/objects/frozen_bones.png", Vector2(3040, 340), Vector2(22, 32), -2)
			add_glow(Vector2(2860, 310), Color("9ad8ff"), 0.7, 0.46)
			add_fauna("cave_caterpillar", Vector2(160, 338))
			add_foe("frost_spider", Vector2(590, 259))
			add_foe("frost_leech_slug", Vector2(1120, 309))
			add_foe("ice_worm", Vector2(1880, 319))
			add_miniboss("frost_wight_shaman", Vector2(2470, 279))
			add_miniboss("yeti_brute", Vector2(2920, 339))
			add_trap("hanging_icicles", Vector2(900, 40))
			add_trap("ice_spikes", Vector2(1700, 280))
		4:
			add_decor("res://assets/sprites/objects/purple_spore_caps.png", Vector2(220, 340), Vector2(28, 30), -2)
			add_glow(Vector2(220, 310), Color("c070e0"), 0.6, 0.44)
			add_fauna("toxic_larva", Vector2(300, 338))
			add_fauna("acid_worker_ant", Vector2(1500, 298))
			add_fauna("cave_caterpillar", Vector2(3000, 338))
			add_foe("acid_ant_soldier", Vector2(740, 299))
			add_foe("swarming_wasp", Vector2(1100, 200))
			add_foe("toxic_spitter_beetle", Vector2(1654, 259))
			add_foe("insectoid_drone", Vector2(2300, 190))
			add_miniboss("brood_mother_scavenger", Vector2(2640, 259))
			add_trap("toxic_brambles", Vector2(1280, 300))
			add_trap("insectoid_egg_sac", Vector2(1980, 300))
		_:
			add_decor("res://assets/sprites/objects/hanging_void_lanterns.png", Vector2(520, 80), Vector2(30, 28), -1)
			add_decor("res://assets/sprites/objects/broken_statue.png", Vector2(760, 340), Vector2(30, 34), -2)
			add_decor("res://assets/sprites/objects/shadowy_arch.png", Vector2(1320, 340), Vector2(34, 42), -2)
			add_decor("res://assets/sprites/objects/demonic_altar.png", Vector2(1680, 340), Vector2(32, 38), -2)
			add_glow(Vector2(520, 100), Color("8a6cff"), 0.7, 0.5)
			add_glow(Vector2(1680, 310), Color("a050c0"), 0.65, 0.46)
			add_fauna("spectral_serpent", Vector2(900, 250))
			add_foe("abyssal_crawler", Vector2(640, 339))
			add_miniboss("shadow_beast", Vector2(1100, 339))
			add_miniboss("reptoid_master_lance", Vector2(1500, 339))
			solid(980, 280, 80, 16, Color("3a3438"), "res://assets/sprites/objects/floating_stone_platform.png")
			add_trap("spike_pit", Vector2(400, 340))
	_apply_gauntlet(stage)
	_fill_acts(stage)
	_plant_hints(stage)
	_spawn_mounts(stage)


func _spawn_mounts(stage: int) -> void:
	var floor_y := 220.0
	if stage == 1:
		floor_y = 520.0
	elif stage >= 3:
		floor_y = 340.0
	match stage:
		0:
			load("res://scripts/cave_master/mount.gd").spawn(self, "ostrich", Vector2(1080, floor_y))
			load("res://scripts/cave_master/mount.gd").spawn(self, "pterodactyl", Vector2(1860, 150))
		1:
			load("res://scripts/cave_master/mount.gd").spawn(self, "triceratops", Vector2(980, floor_y))
			load("res://scripts/cave_master/mount.gd").spawn(self, "ostrich", Vector2(1540, floor_y))
		2:
			load("res://scripts/cave_master/mount.gd").spawn(self, "triceratops", Vector2(1360, floor_y))
			load("res://scripts/cave_master/mount.gd").spawn(self, "pterodactyl", Vector2(1980, 128))
		3:
			load("res://scripts/cave_master/mount.gd").spawn(self, "ostrich", Vector2(1280, floor_y))
		4:
			load("res://scripts/cave_master/mount.gd").spawn(self, "triceratops", Vector2(1420, floor_y))
		_:
			load("res://scripts/cave_master/mount.gd").spawn(self, "pterodactyl", Vector2(1180, 250))
			load("res://scripts/cave_master/mount.gd").spawn(self, "triceratops", Vector2(1560, floor_y))


func _apply_gauntlet(stage: int) -> void:
	Gauntlet.boot()
	var bounds: Array = Gauntlet.act_bounds(stage)
	var floor_y := 220.0
	if stage == 1:
		floor_y = 520.0
	elif stage >= 3:
		floor_y = 340.0
	var start := float(bounds[0])
	var width := level_width - start - 80.0
	if width > 40.0:
		solid(start, floor_y, width, 18.0, Color("3a3228"))
	add_prop("campfire", Vector2(float(bounds[1]) - 40.0, floor_y))
	if stage == 0:
		drop_fangs(Vector2(180, floor_y - 24.0), 6)
		add_item(Vector2(300, floor_y - 16.0), "berries")
	elif stage == 1:
		drop_fangs(Vector2(220, floor_y - 24.0), 4)
	var slot := 0
	for child in get_children():
		if child is MiniBoss:
			(child as Node2D).position = Vector2(float(bounds[1]) + 180.0 + float(slot) * 220.0, floor_y - 1.0)
			if (child as MiniBoss).defeated.is_connected(_on_miniboss_down) == false:
				(child as MiniBoss).defeated.connect(_on_miniboss_down)
			slot += 1
	set_meta("act_seen", 0)
	set_meta("miniboss_down", slot == 0)


func _fill_acts(stage: int) -> void:
	var bounds: Array = Gauntlet.act_bounds(stage)
	var floor_y := 220.0
	if stage == 1:
		floor_y = 520.0
	elif stage >= 3:
		floor_y = 340.0
	var a2 := float(bounds[0]) + 80.0
	var mid := float(bounds[1]) - 180.0
	match stage:
		0:
			add_prop("crate", Vector2(860, floor_y))
			add_foe("raptor", Vector2(1120, floor_y - 1.0))
			add_trap("spike_pit", Vector2(1360, floor_y))
			add_prop("crate", Vector2(1520, floor_y))
			add_fauna("small_raptor_compie", Vector2(1680, floor_y - 2.0))
			add_foe("pterodactyl", Vector2(1920, 140))
			solid(a2, 188, 90, 16, Color("6b4424"), "res://assets/sprites/objects/wooden_bridge.png")
			add_foe("raptor", Vector2(a2 + 140.0, floor_y - 1.0))
			add_prop("crate", Vector2(a2 + 260.0, floor_y))
			add_trap("spike_pit", Vector2(a2 + 380.0, floor_y))
			add_foe("raptor", Vector2(mid - 80.0, floor_y - 1.0))
			add_item(Vector2(a2 + 200.0, floor_y - 28.0), "charm")
		1:
			add_prop("crate", Vector2(980, floor_y))
			_spawn_stage_snake(Vector2(1240, floor_y - 1.0))
			add_foe("jungle_spider", Vector2(1460, 430))
			add_prop("crate", Vector2(1680, floor_y))
			add_trap("crumbling_ledge", Vector2(1860, 430))
			add_foe("spitting_mudskipper", Vector2(a2 + 80.0, floor_y - 1.0))
			add_prop("crate", Vector2(a2 + 220.0, floor_y))
			_spawn_stage_snake(Vector2(a2 + 360.0, floor_y - 1.0))
			add_foe("jungle_spider", Vector2(mid - 40.0, 430))
			add_item(Vector2(a2 + 160.0, floor_y - 28.0), "berries")
		2:
			add_foe("fire_salamander", Vector2(1180, 195))
			add_prop("crate", Vector2(1420, 196))
			add_foe("obsidian_imp", Vector2(1680, 175))
			add_foe("magma_crawler", Vector2(1980, 195))
			add_prop("crate", Vector2(a2 + 40.0, floor_y))
			add_foe("fire_salamander", Vector2(a2 + 180.0, floor_y - 1.0))
			add_trap("obsidian_crystals", Vector2(a2 + 320.0, floor_y - 24.0))
			add_foe("obsidian_imp", Vector2(mid - 60.0, floor_y - 1.0))
			add_item(Vector2(a2 + 240.0, floor_y - 28.0), "fire")
		3:
			add_foe("frost_spider", Vector2(1180, 279))
			add_prop("crate", Vector2(1420, floor_y))
			add_foe("frost_leech_slug", Vector2(1680, floor_y - 1.0))
			add_trap("ice_spikes", Vector2(1960, 280))
			add_foe("ice_worm", Vector2(a2 + 120.0, floor_y - 1.0))
			add_prop("crate", Vector2(a2 + 260.0, floor_y))
			add_foe("frost_spider", Vector2(mid - 80.0, 279))
			add_item(Vector2(a2 + 200.0, floor_y - 28.0), "ice")
		4:
			add_foe("acid_ant_soldier", Vector2(1180, 299))
			add_prop("crate", Vector2(1420, floor_y))
			add_foe("swarming_wasp", Vector2(1680, 200))
			add_trap("toxic_brambles", Vector2(1960, 300))
			add_foe("insectoid_drone", Vector2(a2 + 140.0, 190))
			add_prop("crate", Vector2(a2 + 280.0, floor_y))
			add_foe("toxic_spitter_beetle", Vector2(mid - 40.0, 259))
			add_item(Vector2(a2 + 200.0, floor_y - 28.0), "poison")
		_:
			add_foe("abyssal_crawler", Vector2(980, floor_y - 1.0))
			add_prop("crate", Vector2(1240, floor_y))
			add_trap("spike_pit", Vector2(1480, floor_y))
			add_foe("abyssal_crawler", Vector2(a2 + 80.0, floor_y - 1.0))
			add_prop("crate", Vector2(a2 + 220.0, floor_y))
			add_fauna("spectral_serpent", Vector2(mid - 60.0, 250))
			add_item(Vector2(a2 + 160.0, floor_y - 28.0), "charm")


func _spawn_stage_snake(at: Vector2) -> void:
	var snake := Snake.new()
	snake.position = at
	add_child(snake)


func try_enter_nearby_rift() -> bool:
	if pauj == null or rift_room:
		return false
	for child in get_children():
		if child is TimePortal and (child as TimePortal).rider == pauj:
			enter_rift((child as TimePortal).rift_id, (child as TimePortal).global_position)
			return true
	return false


func _on_miniboss_down() -> void:
	set_meta("miniboss_down", true)
	Gauntlet.add_xp(30)


func _dress_pdf(stage: int) -> void:
	match stage:
		0:
			add_decor("res://assets/sprites/objects_pdf/l0_sapling.png", Vector2(420, 220), Vector2(18, 26), -2)
			add_decor("res://assets/sprites/objects_pdf/hazard_flint_torch.png", Vector2(1540, 220), Vector2(14, 26), -1)
			add_item(Vector2(720, 206), "hatchet")
			add_item(Vector2(1410, 206), "simple_torch")
			_zip_line(Vector2(1760, 150), Vector2(1960, 188))
			solid(980, 168, 80, 16, Color("6b4424"), "res://assets/sprites/objects/wood_platform.png")
			solid(1180, 220, 70, 16, Color("c6a15a"))
		1:
			add_decor("res://assets/sprites/objects_pdf/l1_waterfall_segment.png", Vector2(620, 300), Vector2(36, 48), -2)
			add_hazard(Vector2(900, 512), Vector2(48, 16), 1, false, Color("3a6a88"), "res://assets/sprites/objects_pdf/l1_water_pit.png")
			add_decor("res://assets/sprites/objects_pdf/l1_palm_leaves.png", Vector2(1180, 520), Vector2(28, 24), -2)
			add_item(Vector2(540, 506), "flint_spear")
			add_item(Vector2(1320, 506), "water_gourd")
			_burn_barrier(Vector2(1540, 500), Vector2(36, 28))
		2:
			add_hazard(Vector2(1180, 214), Vector2(64, 14), 1, false, Color("c44a18"), "res://assets/sprites/objects_pdf/l2_magma_stream.png")
			add_hazard(Vector2(1880, 200), Vector2(28, 36), 1, false, Color("e06020"), "res://assets/sprites/objects_pdf/l2_magma_geyser.png")
			add_hazard(Vector2(2460, 206), Vector2(40, 22), 1, true, Color("2a2228"), "res://assets/sprites/objects_pdf/l2_obsidian_spikes.png")
			add_item(Vector2(740, 206), "throwing_axe")
			add_item(Vector2(3010, 206), "obsidian_spear")
			_updraft(Vector2(1680, 180))
			solid(1540, 132, 90, 16, Color("4a3028"), "res://assets/sprites/tiles_pdf/l2_cracked_basalt.png")
		3:
			add_decor("res://assets/sprites/tiles_pdf/l3_slick_ice_chute.png", Vector2(1320, 340), Vector2(22, 40), -1)
			add_item(Vector2(590, 244), "purified_water")
			add_item(Vector2(2100, 326), "frosted_bone_mask")
			_slide_chute(Vector2(1280, 300), Vector2(1480, 340))
		4:
			add_hazard(Vector2(980, 328), Vector2(44, 18), 1, false, Color("6aaa30"), "res://assets/sprites/objects_pdf/l4_acid_pool.png")
			add_decor("res://assets/sprites/objects_pdf/l4_acid_rocks.png", Vector2(1760, 340), Vector2(28, 30), -2)
			add_item(Vector2(860, 326), "poisoned_dart_tip")
			add_item(Vector2(2220, 326), "herb_pouch")
			_burn_barrier(Vector2(1420, 320), Vector2(34, 26))
			add_foe("spore_mushroom", Vector2(1880, 339))
		_:
			add_decor("res://assets/sprites/objects_pdf/l5_chains_pulleys.png", Vector2(880, 340), Vector2(24, 34), -1)
			add_smash(Vector2(1240, 318), Vector2(40, 22), "res://assets/sprites/objects_pdf/hazard_secret_wall.png", ["obsidian", "axe"], Color("3a3438"))
			add_decor("res://assets/sprites/objects_pdf/hazard_pressure_plate.png", Vector2(1560, 340), Vector2(22, 10), 1)
			add_hazard(Vector2(1880, 80), Vector2(22, 22), 1, false, Color("6a6058"), "res://assets/sprites/objects_pdf/hazard_falling_boulder.png")
			add_item(Vector2(700, 326), "flint_throwing_knife")
			add_item(Vector2(1720, 326), "ancestral_skull_relic")
			add_pickup(Vector2(1980, 326), "arrow_cache", 6, "res://assets/sprites/objects_pdf/hazard_arrowhead_cache.png")
			solid(2100, 250, 90, 16, Color("3a3438"), "res://assets/sprites/objects/floating_stone_platform.png")
			add_foe("spore_mushroom", Vector2(1680, 339))


func _zip_line(from: Vector2, to: Vector2) -> void:
	var zone := Area2D.new()
	zone.position = (from + to) * 0.5
	zone.collision_mask = 2
	zone.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(absf(to.x - from.x), 18)
	shape.shape = rect
	zone.add_child(shape)
	add_child(zone)
	zone.body_entered.connect(func(body: Node) -> void:
		if body is Pauj:
			(body as Pauj).velocity = (to - from).normalized() * 180.0
	)


func _updraft(at: Vector2) -> void:
	var zone := Area2D.new()
	zone.position = at
	zone.collision_mask = 2
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 70)
	shape.shape = rect
	zone.add_child(shape)
	add_child(zone)
	zone.body_entered.connect(func(body: Node) -> void:
		if body is Pauj:
			(body as Pauj).velocity.y = -260.0
	)
	FxKit.burst(self, at, "fx_lava_droplet.png", 4)


func _burn_barrier(at: Vector2, size: Vector2) -> void:
	add_smash(at, size, "res://assets/sprites/objects/toxic_brambles.png", ["fire", "lava", "club", "axe", "obsidian"], Color("3a5a28"))


func _slide_chute(from: Vector2, to: Vector2) -> void:
	solid(from.x, from.y, to.x - from.x, 16, Color("9ad0e8"), "res://assets/sprites/tiles_pdf/l3_slick_ice_chute.png")
	var zone := Area2D.new()
	zone.position = (from + to) * 0.5
	zone.collision_mask = 2
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(absf(to.x - from.x), 20)
	shape.shape = rect
	zone.add_child(shape)
	add_child(zone)
	zone.body_entered.connect(func(body: Node) -> void:
		if body is Pauj:
			(body as Pauj).on_ice = true
			(body as Pauj).velocity.x = 160.0
	)


func _water_drag() -> void:
	if pauj == null:
		return
	for node in get_children():
		if not (node is Hazard):
			continue
		var hazard := node as Hazard
		if hazard.sprite == null or hazard.sprite.texture == null:
			continue
		var path := str(hazard.sprite.texture.resource_path)
		if not path.ends_with("l1_water_pit.png"):
			continue
		if absf(pauj.global_position.x - hazard.global_position.x) < 28.0 and absf(pauj.global_position.y - hazard.global_position.y) < 22.0:
			pauj.velocity.x *= 0.72
			pauj.slow = minf(pauj.slow, 0.62)


func _reveal_secrets() -> void:
	if not RunState.reveal_secrets:
		return
	for node in get_tree().get_nodes_in_group("smashable"):
		if node is CanvasItem:
			(node as CanvasItem).modulate = Color(1.25, 1.15, 0.7)


func _plant_hints(stage: int) -> void:
	var floor_y := 220.0
	if stage == 1:
		floor_y = 520.0
	elif stage >= 3:
		floor_y = 340.0
	_hint_at(Vector2(90, floor_y - 36.0), "Move →", "move")
	_hint_at(Vector2(260, floor_y - 36.0), "Jump", "jump")
	_hint_at(Vector2(400, floor_y - 36.0), "Duck ↓", "duck")
	_hint_at(Vector2(520, floor_y - 36.0), "Attack", "attack")
	_hint_at(Vector2(700, floor_y - 36.0), "Throw", "throw")
	_hint_at(Vector2(1580, floor_y - 36.0), "Trade", "trade")
	if stage == 0:
		_hint_at(Vector2(1980, floor_y - 36.0), "Run!", "run")


func _hint_at(at: Vector2, text: String, kind: String) -> void:
	var mark := Marker2D.new()
	mark.position = at
	mark.add_to_group("hint_spot")
	mark.set_meta("hint", text)
	mark.set_meta("kind", kind)
	mark.set_meta("done", false)
	var label := Label.new()
	label.text = text
	label.position = Vector2(-36, -30)
	label.size = Vector2(72, 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(label, 9, true)
	label.add_theme_color_override("font_color", Color("fff6e4"))
	label.add_theme_color_override("font_outline_color", Color("1a100c"))
	label.add_theme_constant_override("outline_size", 3)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.visible = false
	mark.add_child(label)
	mark.set_meta("label", label)
	add_child(mark)
