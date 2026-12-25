class_name FxKit
extends RefCounted

## Hand-inked sprite FX. Replaces untextured squares, diamonds, and ColorRect shards.

const ROOT := "res://assets/sprites/fx/"
static var slash_shader: Shader


static func tex(name: String) -> Texture2D:
	var path := ROOT + name
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


static func burst(host: Node, at: Vector2, sprite_name: String, amount: int = 8, tint: Color = Color.WHITE) -> void:
	if host == null:
		return
	var texture := tex(sprite_name)
	if texture == null:
		return
	var bits := CPUParticles2D.new()
	bits.texture = texture
	bits.emitting = true
	bits.one_shot = true
	bits.amount = amount
	bits.lifetime = 0.38
	bits.explosiveness = 0.92
	bits.direction = Vector2(0, -1)
	bits.spread = 180.0
	bits.initial_velocity_min = 18.0
	bits.initial_velocity_max = 52.0
	bits.gravity = Vector2(0, 70)
	bits.scale_amount_min = 0.18
	bits.scale_amount_max = 0.32
	bits.color = tint
	bits.position = at
	bits.z_index = 11
	host.add_child(bits)
	host.get_tree().create_timer(0.55).timeout.connect(bits.queue_free)


static func puff(host: Node, at: Vector2, sprite_name: String = "fx_dust_puff.png", draw: float = 16.0) -> void:
	if host == null:
		return
	var texture := tex(sprite_name)
	if texture == null:
		return
	var art := Sprite2D.new()
	art.texture = texture
	var size := texture.get_size()
	if size.x > 0.0:
		art.scale = Vector2(draw / size.x, draw / size.y)
	art.global_position = at
	art.z_index = 6
	host.add_child(art)
	var tween := art.create_tween()
	tween.tween_property(art, "modulate:a", 0.0, 0.24)
	tween.parallel().tween_property(art, "scale", art.scale * 1.25, 0.24)
	tween.tween_callback(art.queue_free)


static func slash(host: Node, at: Vector2, facing: int) -> void:
	_slash_puff(host, at + Vector2(10.0 * float(facing), -16.0), facing)
	burst(host, at + Vector2(12.0 * float(facing), -14.0), "fx_flint_spark.png", 6)


static func _slash_puff(host: Node, at: Vector2, facing: int) -> void:
	if host == null:
		return
	var texture := tex("fx_blade_slash.png")
	if texture == null:
		return
	var art := Sprite2D.new()
	art.texture = texture
	var size := texture.get_size()
	if size.x > 0.0:
		art.scale = Vector2(32.0 / size.x, 32.0 / size.y)
	art.flip_h = facing < 0
	art.global_position = at
	art.z_index = 6
	var mat := ShaderMaterial.new()
	mat.shader = _slash_feather()
	art.material = mat
	host.add_child(art)
	var tween := art.create_tween()
	tween.tween_property(art, "modulate:a", 0.0, 0.24)
	tween.parallel().tween_property(art, "scale", art.scale * 1.25, 0.24)
	tween.tween_callback(art.queue_free)


static func _slash_feather() -> Shader:
	if slash_shader:
		return slash_shader
	slash_shader = Shader.new()
	slash_shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float edge = smoothstep(1.0, 0.82, UV.x) * smoothstep(0.0, 0.08, UV.x);
	COLOR = vec4(tex.rgb, tex.a * edge);
}
"""
	return slash_shader


static func weather_tex(stage: int) -> Texture2D:
	match stage:
		2:
			return tex("fx_lava_droplet.png")
		3:
			return tex("fx_frost_shard.png")
		4:
			return tex("fx_slime_splash.png")
		5:
			return tex("fx_rift_mote.png")
		_:
			return tex("fx_dust_puff.png")


static func shot_tex(tint: Color) -> Texture2D:
	if tint.g > 0.7 and tint.r < 0.75:
		return tex("fx_enemy_shot_acid.png")
	if tint.b > 0.7 and tint.r < 0.7:
		return tex("fx_enemy_shot_ice.png")
	if tint.b > 0.55 and tint.r > 0.45:
		return tex("fx_enemy_shot_energy.png")
	return tex("fx_enemy_shot_fire.png")
