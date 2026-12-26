class_name Critter
extends GameActor

## Shared enemy shell. Snakes, bats, plants, reptoids, and bosses build on this.

var contact: Hitbox
var dead: bool = false
var anim: AnimatedSprite2D
var spit_cd: float = 0.8
var spit_tell: float = 0.0
var spit_speed: float = 86.0
var spit_tint: Color = Color("f0d48a")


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
		anim.sprite_frames = _sheet_frames(texture_path, cell, frames, fps)
		anim.scale = Vector2(art_scale, art_scale)
		anim.position = Vector2(0, -cell.y * art_scale * 0.5)
		anim.play("idle")
		add_child(anim)
	else:
		sprite_node.visible = true
		sprite_node.texture = load(texture_path)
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
	_apply_rim()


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


func try_spit(delta: float, reach: float, speed: float, tint: Color) -> void:
	spit_speed = speed
	spit_tint = tint
	spit_cd -= delta
	if spit_tell > 0.0:
		spit_tell -= delta
		flash(tint)
		if spit_tell <= 0.0:
			_fire_spit()
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or spit_cd > 0.0:
		return
	if absf(player.global_position.x - global_position.x) > reach:
		return
	facing = 1 if player.global_position.x >= global_position.x else -1
	face_player()
	spit_tell = 0.38
	spit_cd = 1.7


func _fire_spit() -> void:
	var shot := EnemyShot.new()
	get_parent().add_child(shot)
	shot.global_position = global_position + Vector2(14.0 * float(facing), -16.0)
	shot.launch(Vector2(float(facing), 0.0), spit_speed, spit_tint, 1)


func _ready() -> void:
	super()
	health.depleted.connect(_die)


func _on_hit(amount: int, knockback: Vector2) -> void:
	var bump := knockback
	if Mode316.enabled:
		bump *= 1.85
		bump.y = minf(bump.y, -120.0)
	super._on_hit(amount, bump)
	flash(Color(1.0, 0.45, 0.4))
	AudioHub.play_sfx("enemy_hit.ogg", -3.0, 0.92, 1.08)
	if Mode316.enabled and anim:
		anim.rotation = 0.7 * signf(bump.x if bump.x != 0.0 else 1.0)
		var tween := create_tween()
		tween.tween_property(anim, "rotation", 0.0, 0.28)


func _apply_rim() -> void:
	var mat := Gauntlet.rim_material()
	if anim:
		anim.material = mat
	else:
		var spr := sprite if sprite else get_node_or_null("Sprite2D") as Sprite2D
		if spr:
			spr.material = mat


func _die() -> void:
	dead = true
	var stage := get_parent()
	GoreEngine.gib(stage if stage else self, global_position)
	var mini := is_in_group("miniboss")
	var boss := self is ManEater or self is IceGolem or self is AbyssalBoss or mini
	AudioHub.play_sfx("enemy_defeat.ogg", -2.0, 0.94, 1.06)
	if stage and stage.has_method("note_combo"):
		stage.note_combo(global_position, "KO")
	RunState.add_combo_score(2500 if mini else (4000 if boss else 150))
	if stage and stage.has_method("drop_fangs"):
		stage.drop_fangs(global_position + Vector2(0, -18), randi_range(200, 500) if boss else randi_range(15, 40))
		if stage.has_method("add_item") and randf() < 0.5:
			stage.add_item(global_position + Vector2(0, -22), "steak" if randf() < 0.35 else "berries")
	queue_free()
