class_name EnvMech
extends RefCounted

## Literal PDF environmental mechanics for every biome.


static func install(stage: LevelStage, index: int, floor_y: float) -> void:
	if stage == null:
		return
	_vines(stage, floor_y)
	_bridges(stage, floor_y)
	_zip_anchors(stage, floor_y)
	_walls(stage, floor_y)
	_secrets(stage, floor_y)
	_falls(stage, index, floor_y)
	_spores(stage, index, floor_y)
	if index == 2:
		_lava_gaps(stage)
		stage.add_item(Vector2(420, floor_y - 16.0), "ice_shrunken_head")
		stage.add_item(Vector2(2420, floor_y - 16.0), "ice_shrunken_head")
	if index == 1:
		stage.add_item(Vector2(860, floor_y - 16.0), "lava_shrunken_head")


static func _vines(stage: LevelStage, floor_y: float) -> void:
	for i in 3:
		var at := Vector2(260.0 + float(i) * 420.0, floor_y - 70.0)
		var vine := Area2D.new()
		vine.position = at
		vine.collision_mask = 2
		vine.monitorable = false
		vine.add_to_group("vine")
		vine.add_to_group("ladder")
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(16, 90)
		shape.shape = rect
		vine.add_child(shape)
		stage.add_child(vine)
		var art := "res://assets/sprites/pdf_props/ledge_vine_draped_0%d.png" % (1 + (i % 2))
		if ResourceLoader.exists(art):
			stage.add_decor(art, at + Vector2(0, 40), Vector2(18, 72), -1)


static func _bridges(stage: LevelStage, floor_y: float) -> void:
	var at := Vector2(980, floor_y)
	stage.solid(at.x, at.y, 86, 12, Color("6b4424"), "res://assets/sprites/pdf_props/bridge_wood_segment_top.png")
	var zone := Area2D.new()
	zone.position = at + Vector2(43, -6)
	zone.collision_mask = 2
	zone.add_to_group("sag_bridge")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(86, 18)
	shape.shape = rect
	zone.add_child(shape)
	stage.add_child(zone)
	var art := stage.add_decor("res://assets/sprites/pdf_props/bridge_rope_01.png", at + Vector2(43, 0), Vector2(86, 16), 0)
	zone.body_entered.connect(func(body: Node) -> void:
		if body is Pauj and art:
			art.position.y += 3.0
			AudioHub.play_sfx("skid_slide.ogg", -10.0, 0.7, 0.8)
	)
	zone.body_exited.connect(func(body: Node) -> void:
		if body is Pauj and art:
			art.position.y -= 3.0
	)


static func _zip_anchors(stage: LevelStage, floor_y: float) -> void:
	for i in 2:
		var at := Vector2(1500.0 + float(i) * 220.0, floor_y - 78.0)
		var anchor := Area2D.new()
		anchor.position = at
		anchor.collision_layer = 128
		anchor.collision_mask = 0
		anchor.monitorable = true
		anchor.monitoring = false
		anchor.add_to_group("zip_anchor")
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(14, 14)
		shape.shape = rect
		anchor.add_child(shape)
		stage.add_child(anchor)
		stage.add_decor("res://assets/sprites/pdf_props/bridge_rope_02.png", at + Vector2(0, 8), Vector2(16, 16), -1)


static func deploy_zip(stage: Node, from: Vector2, to: Vector2) -> void:
	if stage == null:
		return
	var line := Line2D.new()
	line.width = 2.0
	line.default_color = Color("d8c48a")
	line.add_point(from)
	line.add_point(to)
	line.z_index = 3
	stage.add_child(line)
	var zone := Area2D.new()
	zone.position = (from + to) * 0.5
	zone.collision_mask = 2
	zone.add_to_group("zip_line")
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(absf(to.x - from.x) + 8.0, 16)
	shape.shape = rect
	zone.add_child(shape)
	stage.add_child(zone)
	zone.body_entered.connect(func(body: Node) -> void:
		if body is Pauj:
			(body as Pauj).velocity = (to - from).normalized() * 190.0
	)


static func _walls(stage: LevelStage, floor_y: float) -> void:
	# Shaft faces stay climbable; a 48px floor gap keeps the run path open.
	stage.solid(1880, floor_y - 112.0, 16, 64, Color("4a4038"))
	stage.solid(1960, floor_y - 112.0, 16, 64, Color("4a4038"))


static func _secrets(stage: LevelStage, floor_y: float) -> void:
	stage.add_smash(Vector2(1320, floor_y - 18.0), Vector2(28, 36), "res://assets/sprites/objects_pdf/hazard_secret_wall.png", ["obsidian", "axe", "club", "ice", "fire", "lava"], Color("3a3438"))
	stage.add_item(Vector2(1348, floor_y - 16.0), "bone_charm")


static func _falls(stage: LevelStage, index: int, floor_y: float) -> void:
	var path := "res://assets/sprites/objects_pdf/hazard_falling_boulder.png"
	if index == 3:
		path = "res://assets/sprites/objects/crystal_hazard.png"
	stage.add_hazard(Vector2(1680, floor_y - 140.0), Vector2(18, 18), 1, false, Color("8a8078"), path)


static func _spores(stage: LevelStage, index: int, floor_y: float) -> void:
	if index != 1 and index != 4:
		return
	var pod := stage.add_smash(Vector2(1120, floor_y - 12.0), Vector2(22, 22), "res://assets/sprites/objects/purple_spore_caps.png", ["club", "axe", "obsidian", "water", "fire"], Color("6a3a78"))
	if pod:
		pod.broken_open.connect(func(_kind: String) -> void:
			spore_cloud(stage, pod.global_position)
		)


static func spore_cloud(stage: Node, at: Vector2) -> void:
	if stage == null:
		return
	var cloud := Area2D.new()
	cloud.position = at
	cloud.collision_mask = 2
	cloud.add_to_group("spore_cloud")
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 22.0
	shape.shape = circle
	cloud.add_child(shape)
	var puff := Sprite2D.new()
	if ResourceLoader.exists("res://assets/sprites/fx/fx_dust_puff.png"):
		puff.texture = load("res://assets/sprites/fx/fx_dust_puff.png")
	puff.modulate = Color(0.55, 0.85, 0.35, 0.7)
	puff.scale = Vector2(1.6, 1.6)
	cloud.add_child(puff)
	stage.add_child(cloud)
	cloud.body_entered.connect(func(body: Node) -> void:
		if body is Pauj and RunState.breath != "water":
			(body as Pauj).health.damage(1)
	)
	var tween := stage.create_tween()
	tween.tween_interval(2.4)
	tween.tween_callback(cloud.queue_free)


static func _lava_gaps(stage: LevelStage) -> void:
	stage.add_hazard(Vector2(2480, 214), Vector2(70, 14), 1, false, Color("c44a18"), "res://assets/sprites/objects_pdf/l2_magma_stream.png")
	stage.set_meta("lava_gap", Vector2(2480, 214))


static func freeze_lava(stage: LevelStage, at: Vector2) -> bool:
	if stage == null:
		return false
	if not stage.has_meta("lava_gap"):
		return false
	var gap: Vector2 = stage.get_meta("lava_gap")
	if absf(at.x - gap.x) > 90.0:
		return false
	if stage.has_meta("lava_frozen"):
		return true
	stage.set_meta("lava_frozen", true)
	stage.solid(gap.x - 36.0, gap.y, 72, 12, Color("9ad0e8"), "res://assets/sprites/tiles_pdf/l3_glacial_ice_tiles.png")
	if not Mode316.ice_hinted:
		Mode316.ice_hinted = true
		AudioHub.play_voice("act_hint_ice_lava.ogg")
	return true
