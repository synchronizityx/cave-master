class_name WorldProp
extends Node2D

## Campfires, crates, chests, mushrooms, plates, pods, and cracked walls.

signal opened
signal pressed

const ITEMS := "res://assets/sprites/items/"

var kind: String = "crate"
var spent: bool = false
var linked: Node2D
var hits_left: int = 1
var sprite: Sprite2D
var block: StaticBody2D


func setup(prop_kind: String, floor_at: Vector2) -> void:
	kind = prop_kind
	position = floor_at
	_build_art()
	match kind:
		"crate":
			hits_left = 1
			_add_block(Vector2(18, 18))
			_add_smash(["club", "axe", "obsidian", "lava", "spear"])
		"chest":
			_add_block(Vector2(26, 18))
			_add_smash(["club", "axe", "obsidian", "lava"])
		"wall":
			_add_block(Vector2(26, 34))
			_add_smash(["obsidian", "lava", "spore", "axe"])
		"pod":
			_add_smash(["club", "axe", "obsidian", "lava", "spear"])
		"mushroom":
			_add_block(Vector2(22, 8), Vector2(0, -30))
			_add_bounce()
		"plate":
			_add_plate()
		"campfire":
			_add_campfire()


func _build_art() -> void:
	var path := ITEMS + _file_for(kind)
	sprite = Sprite2D.new()
	sprite.texture = load(path)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var scale := 0.24
	match kind:
		"wall":
			scale = 0.30
		"chest":
			scale = 0.25
		"campfire", "mushroom":
			scale = 0.26
		"plate":
			scale = 0.22
	sprite.scale = Vector2(scale, scale)
	if sprite.texture:
		sprite.position = Vector2(0, -sprite.texture.get_height() * scale * 0.5)
	add_child(sprite)


func _file_for(prop_kind: String) -> String:
	match prop_kind:
		"crate":
			return "breakable_crate.png"
		"chest":
			return "treasure_chest.png"
		"wall":
			return "cracked_wall.png"
		"pod":
			return "explosive_spore_pod.png"
		"mushroom":
			return "bounce_mushroom.png"
		"plate":
			return "pressure_plate.png"
		_:
			return "healing_campfire.png"


func _add_block(size: Vector2, offset: Vector2 = Vector2.ZERO) -> void:
	block = StaticBody2D.new()
	block.collision_layer = 1
	block.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position = offset if offset != Vector2.ZERO else Vector2(0, -size.y * 0.5)
	block.add_child(shape)
	add_child(block)


func _add_smash(kinds: Array) -> void:
	var hurt := Smashable.new()
	hurt.position = Vector2(0, -16)
	add_child(hurt)
	hurt.setup(Vector2(22, 24), "", kinds, Color.WHITE)
	hurt.broken_open.connect(_on_smashed)


func _add_bounce() -> void:
	var zone := Area2D.new()
	zone.collision_mask = 2
	zone.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(26, 10)
	shape.shape = rect
	shape.position = Vector2(0, -34)
	zone.add_child(shape)
	zone.body_entered.connect(_on_bounce)
	add_child(zone)


func _add_plate() -> void:
	var zone := Area2D.new()
	zone.collision_mask = 2
	zone.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 8)
	shape.shape = rect
	shape.position = Vector2(0, -6)
	zone.add_child(shape)
	zone.body_entered.connect(_on_plate)
	add_child(zone)


func _add_campfire() -> void:
	var zone := Area2D.new()
	zone.collision_mask = 2
	zone.monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 28)
	shape.shape = rect
	shape.position = Vector2(0, -16)
	zone.add_child(shape)
	zone.body_entered.connect(_on_campfire)
	zone.body_exited.connect(_on_campfire_leave)
	add_child(zone)
	var light := PointLight2D.new()
	var glow := GradientTexture2D.new()
	glow.width = 64
	glow.height = 64
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(0.5, 0.0)
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(1, 0.7, 0.3, 0.85), Color(1, 0.4, 0.1, 0)])
	glow.gradient = gradient
	light.texture = glow
	light.energy = 0.8
	light.texture_scale = 0.5
	light.position = Vector2(0, -18)
	add_child(light)


func _on_smashed(kind_hit: String) -> void:
	if spent:
		return
	spent = true
	var stage := get_parent()
	if stage and stage.has_method("burst"):
		stage.burst(global_position + Vector2(0, -16), Color("d8b070"))
	if kind == "pod":
		AudioHub.play_spore()
		_detonate()
	elif kind == "crate":
		AudioHub.play_smash()
		_drop_loot()
		_drop_fangs(randi_range(5, 20))
		if stage and stage.has_method("note_combo"):
			stage.note_combo(global_position, "SMASH")
		RunState.add_score(50)
	elif kind == "chest":
		AudioHub.play_pickup("chest")
		_drop_loot()
		_drop_loot()
		_drop_fangs(randi_range(50, 150))
		_drop_relic()
		if stage and stage.has_method("popup"):
			stage.popup(global_position, "CHEST")
	elif kind == "wall":
		AudioHub.play_smash()
		_drop_fangs(randi_range(12, 28))
		_drop_relic()
		if stage and stage.has_method("popup"):
			stage.popup(global_position, "SECRET")
	opened.emit()
	queue_free()


func _drop_fangs(amount: int) -> void:
	var stage := get_parent()
	if stage and stage.has_method("drop_fangs"):
		stage.drop_fangs(global_position + Vector2(0, -18), amount)


func _drop_relic() -> void:
	var relics := ["gemstone", "fossilized_trilobite", "golden_cave_idol", "ancient_bone", "medicinal_roots", "raw_haunch"]
	PackHub.hub().add_item(relics[randi() % relics.size()], 1)


func _drop_loot() -> void:
	var stage := get_parent()
	if stage == null or not stage.has_method("add_pickup"):
		return
	var roll := randi() % 4
	match roll:
		0:
			stage.add_pickup(global_position + Vector2(0, -20), "berries", 1, ITEMS + "cave_berries_pickup.png")
		1:
			stage.add_pickup(global_position + Vector2(0, -20), "charm", 1, ITEMS + "bone_charm_pickup.png")
		2:
			stage.add_pickup(global_position + Vector2(0, -20), "steak", 1, ITEMS + "dino_steak_pickup.png")
		_:
			stage.add_pickup(global_position + Vector2(0, -20), "totem", 1, ITEMS + "amber_totem_pickup.png")


func _detonate() -> void:
	var stage := get_parent()
	if stage and stage.has_method("burst"):
		stage.burst(global_position, Color("f0a040"))
	for node in get_tree().get_nodes_in_group("smashable"):
		if node is Smashable and global_position.distance_to((node as Node2D).global_position) < 56.0:
			(node as Smashable).smash("spore")
	for node in get_tree().get_nodes_in_group("enemy"):
		if node is Critter and global_position.distance_to((node as Node2D).global_position) < 52.0:
			(node as Critter).health.damage(2)


func _on_bounce(body: Node) -> void:
	if body is Pauj and (body as Pauj).velocity.y >= 0.0:
		(body as Pauj).velocity.y = -500.0
		AudioHub.play_bounce()
		if sprite:
			sprite.scale.y = 0.18
			var tween := create_tween()
			tween.tween_property(sprite, "scale:y", 0.26, 0.16)


func _on_plate(body: Node) -> void:
	if spent or not (body is Pauj):
		return
	spent = true
	if sprite:
		sprite.position.y += 2.0
	if linked:
		linked.visible = true
		linked.process_mode = Node.PROCESS_MODE_INHERIT
		if linked is CollisionObject2D:
			(linked as CollisionObject2D).collision_layer = 1
	pressed.emit()


func _on_campfire(body: Node) -> void:
	if not (body is Pauj):
		return
	var pauj := body as Pauj
	pauj.health.heal(pauj.health.maximum)
	RunState.save_checkpoint(Vector2(global_position.x + 18.0, global_position.y - 1.0))
	AudioHub.play_campfire()
	var stage := get_parent()
	if stage and stage.has_method("leave_handprint"):
		stage.leave_handprint(global_position + Vector2(-22, -28), false)
	PackHub.hub().near_campfire = true
	if stage and stage.has_method("popup"):
		stage.popup(global_position, "REST  E TRADE")


func _on_campfire_leave(body: Node) -> void:
	if body is Pauj:
		PackHub.hub().near_campfire = false
