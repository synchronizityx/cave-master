class_name Pickup
extends Area2D

## Weapons, relics, heals, and bone charms.

const ITEMS := "res://assets/sprites/items/"

var kind: String = "charm"
var amount: float = 1.0
var bob: float = 0.0


func setup(pickup_kind: String, pickup_amount: float, texture_path: String) -> void:
	kind = pickup_kind
	amount = pickup_amount
	collision_layer = 512
	collision_mask = 2
	monitoring = true
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 16)
	shape.shape = rect
	add_child(shape)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = load(texture_path)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if sprite.texture:
		var tex_size := sprite.texture.get_size()
		var target := _draw_size()
		if tex_size.x > 0.0 and tex_size.y > 0.0:
			sprite.scale = Vector2(target.x / tex_size.x, target.y / tex_size.y)
	add_child(sprite)
	body_entered.connect(_on_body)


func _draw_size() -> Vector2:
	match kind:
		"axe", "spear", "obsidian":
			return Vector2(26, 28)
		"fire", "ice", "poison", "water":
			return Vector2(18, 24)
		"steak", "meat":
			return Vector2(23, 22)
		"berries":
			return Vector2(18, 19)
		"totem", "feather":
			return Vector2(15, 21)
		_:
			return Vector2(12, 18)


func _process(delta: float) -> void:
	bob += delta
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite:
		sprite.position.y = sin(bob * 5.2) * 2.5
		sprite.modulate = Color(1.15, 1.1, 0.85) if int(bob * 6.0) % 2 == 0 else Color.WHITE


func _on_body(body: Node) -> void:
	if not (body is Pauj):
		return
	var pauj := body as Pauj
	var label := "+1"
	match kind:
		"arrows":
			RunState.arrows += int(amount)
			label = "ARROWS"
		"spear":
			RunState.spears += int(amount)
			label = "SPEAR"
		"axe":
			RunState.weapon = "axe"
			pauj.refresh_weapon()
			label = "STONE AXE"
		"obsidian":
			RunState.weapon = "obsidian"
			pauj.refresh_weapon()
			label = "OBSIDIAN"
		"fire", "ice", "poison", "water":
			RunState.breath = kind
			RunState.breath_charge = maxf(RunState.breath_charge, 6.0)
			label = kind.to_upper()
		"lava":
			RunState.breath = "fire"
			RunState.breath_charge += amount
			label = "FIRE"
		"steak", "meat":
			pauj.health.heal(pauj.health.maximum)
			label = "FULL"
		"berries":
			pauj.health.heal(1)
			label = "+1"
		"totem":
			RunState.shield = 7.0
			label = "SHIELD"
		"feather":
			RunState.feather = 9.0
			label = "FEATHER"
		"charm":
			RunState.charms += 1
			label = "CHARM"
		"club":
			pauj.reclaim_club()
			label = "CLUB"
	pauj.loadout_changed.emit()
	AudioHub.play_pickup(kind)
	var stage := get_parent()
	if stage and stage.has_method("popup"):
		stage.popup(global_position, label)
		stage.burst(global_position, Color("f0d48a"))
	queue_free()
