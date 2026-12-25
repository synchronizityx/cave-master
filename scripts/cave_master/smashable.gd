class_name Smashable
extends Area2D

## Rock, vine, crate, or secret wall. accepts lists the hit kinds that break it.

signal broken_open(kind: String)

var accepts: Array = ["club"]
var broken: bool = false


func setup(size: Vector2, texture_path: String, kinds: Array, tint: Color) -> void:
	accepts = kinds
	add_to_group("smashable")
	collision_layer = 128
	collision_mask = 0
	monitoring = false
	monitorable = true
	var inset := Vector2(size.x * 0.80, size.y * 0.78)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = inset
	shape.shape = rect
	shape.position = Vector2(0, (size.y - inset.y) * 0.5)
	add_child(shape)
	if texture_path != "" and ResourceLoader.exists(texture_path):
		var sprite := Sprite2D.new()
		sprite.texture = load(texture_path)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if sprite.texture:
			var tex_size := sprite.texture.get_size()
			if tex_size.x > 0.0 and tex_size.y > 0.0:
				sprite.scale = Vector2(size.x / tex_size.x, size.y / tex_size.y)
		add_child(sprite)
	if get_parent() is WorldProp:
		return
	var body := StaticBody2D.new()
	body.name = "Block"
	body.collision_layer = 1
	body.collision_mask = 0
	var body_shape := CollisionShape2D.new()
	var body_rect := RectangleShape2D.new()
	body_rect.size = inset
	body_shape.shape = body_rect
	body_shape.position = Vector2(0, (size.y - inset.y) * 0.5)
	body.add_child(body_shape)
	add_child(body)


func smash(kind: String) -> bool:
	if broken or not accepts.has(kind):
		return false
	broken = true
	broken_open.emit(kind)
	var stage := get_parent()
	if stage and stage.has_method("burst"):
		stage.burst(global_position, Color("c8b090"))
	if get_parent() is WorldProp:
		visible = false
		monitoring = false
		monitorable = false
		var block := get_node_or_null("Block")
		if block:
			block.queue_free()
	else:
		queue_free()
	return true
