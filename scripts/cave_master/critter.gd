class_name Critter
extends GameActor

## Shared enemy shell. Snakes, bats, plants, reptoids, and bosses build on this.

var contact: Hitbox
var dead: bool = false
var anim: AnimatedSprite2D


func build_critter(texture_path: String, body: Vector2, hp: int, touch_damage: int) -> void:
	build_actor(texture_path, body, hp, touch_damage, 1, Vector2.ZERO, 1.0)


func build_sheet(texture_path: String, cell: Vector2, frames: int, fps: float, scale: float, body: Vector2, hp: int, touch_damage: int) -> void:
	build_actor(texture_path, body, hp, touch_damage, frames, cell, scale, fps)


func build_actor(texture_path: String, body: Vector2, hp: int, touch_damage: int, frames: int, cell: Vector2, art_scale: float, fps: float = 6.0) -> void:
	max_health = hp
	collision_layer = 4
	collision_mask = 1
	var sprite_node := Sprite2D.new()
	sprite_node.name = "Sprite2D"
	sprite_node.visible = false
	add_child(sprite_node)
	if frames > 1 and ResourceLoader.exists(texture_path):
		anim = AnimatedSprite2D.new()
		anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		anim.sprite_frames = _sheet_frames(texture_path, cell, frames, fps)
		anim.scale = Vector2(art_scale, art_scale)
		anim.position = Vector2(0, -cell.y * art_scale * 0.5)
		anim.play("idle")
		add_child(anim)
	else:
		sprite_node.visible = true
		sprite_node.texture = load(texture_path)
		sprite_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite_node.scale = Vector2(art_scale, art_scale)
		if sprite_node.texture and art_scale == 1.0:
			var tex_size := sprite_node.texture.get_size()
			if tex_size.x > 0.0 and tex_size.y > 0.0:
				var fit := maxf(body.x / tex_size.x, body.y / tex_size.y)
				sprite_node.scale = Vector2(fit, fit)
		if sprite_node.texture:
			var drawn := sprite_node.texture.get_size() * sprite_node.scale.y
			sprite_node.position = Vector2(0, -drawn.y * 0.5)
		else:
			sprite_node.position = Vector2(0, -body.y * 0.5)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = body
	shape.shape = rect
	shape.position = Vector2(0, -body.y * 0.5)
	add_child(shape)
	var health_node := Health.new()
	health_node.name = "Health"
	add_child(health_node)
	var hurt := Hurtbox.new()
	hurt.name = "Hurtbox"
	hurt.collision_layer = 64
	hurt.collision_mask = 0
	hurt.monitoring = false
	hurt.monitorable = true
	hurt.invulnerable_time = 0.25
	var hurt_shape := CollisionShape2D.new()
	var hurt_rect := RectangleShape2D.new()
	hurt_rect.size = body
	hurt_shape.shape = hurt_rect
	hurt_shape.position = Vector2(0, -body.y * 0.5)
	hurt.add_child(hurt_shape)
	add_child(hurt)
	contact = Hitbox.new()
	contact.name = "Contact"
	contact.kind = "enemy"
	contact.damage = touch_damage
	contact.collision_layer = 16
	contact.collision_mask = 32
	contact.monitorable = false
	var contact_shape := CollisionShape2D.new()
	var contact_rect := RectangleShape2D.new()
	contact_rect.size = body
	contact_shape.shape = contact_rect
	contact_shape.position = Vector2(0, -body.y * 0.5)
	contact.add_child(contact_shape)
	add_child(contact)
	add_to_group("enemy")


func _sheet_frames(path: String, cell: Vector2, frames: int, fps: float) -> SpriteFrames:
	var sheet := load(path) as Texture2D
	var sprite_frames := SpriteFrames.new()
	sprite_frames.add_animation("idle")
	sprite_frames.set_animation_speed("idle", fps)
	sprite_frames.set_animation_loop("idle", true)
	for i in frames:
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(i * cell.x, 0, cell.x, cell.y)
		atlas.filter_clip = true
		sprite_frames.add_frame("idle", atlas)
	return sprite_frames


func face_player() -> void:
	if anim:
		anim.flip_h = facing < 0
	elif sprite:
		sprite.flip_h = facing < 0


func flash(color: Color) -> void:
	if anim:
		anim.modulate = color
	elif sprite:
		sprite.modulate = color


func _ready() -> void:
	super()
	health.depleted.connect(_die)


func _die() -> void:
	dead = true
	queue_free()
