class_name GoreEngine
extends RefCounted

## Blood spray, ground pools, and death gibs. On by default until a later version.

const BLOOD := Color(0.52, 0.04, 0.06, 0.92)
const BLOOD_DARK := Color(0.28, 0.02, 0.03, 0.88)
const BLOOD_WET := Color(0.72, 0.08, 0.10, 0.78)
const MAX_POOLS := 48

static var pools: Array[Node] = []


static func live() -> bool:
	return RunState.gore


static func spray(host: Node, at: Vector2, knockback: Vector2, amount: int = 1) -> void:
	if not live() or host == null or not is_instance_valid(host):
		return
	var dir := knockback.normalized() if knockback.length() > 1.0 else Vector2(0, -1)
	_burst(host, at, dir, 8 + amount * 3, BLOOD, 0.42)
	_burst(host, at + Vector2(0, -2), dir, 4 + amount, BLOOD_WET, 0.28)
	_mist(host, at)
	_chunks(host, at, dir, 2 + amount)
	_stain(host, at + Vector2(randf_range(-6, 6), 10), 0.55)


static func gib(host: Node, at: Vector2) -> void:
	if not live() or host == null or not is_instance_valid(host):
		return
	_burst(host, at + Vector2(0, -10), Vector2(0, -1), 18, BLOOD, 0.55)
	_burst(host, at + Vector2(0, -8), Vector2(0, -1), 10, BLOOD_DARK, 0.7)
	_mist(host, at + Vector2(0, -12))
	_chunks(host, at + Vector2(0, -10), Vector2(0, -1), 7)
	_stain(host, at + Vector2(0, 2), 1.0)
	_stain(host, at + Vector2(randf_range(-10, 10), 4), 0.7)


static func _burst(host: Node, at: Vector2, dir: Vector2, amount: int, tint: Color, life: float) -> void:
	var texture := FxKit.tex("fx_lava_droplet.png")
	if texture == null:
		texture = FxKit.tex("fx_dust_puff.png")
	if texture == null:
		return
	var bits := CPUParticles2D.new()
	bits.texture = texture
	bits.emitting = true
	bits.one_shot = true
	bits.amount = amount
	bits.lifetime = life
	bits.explosiveness = 0.94
	bits.direction = dir
	bits.spread = 68.0
	bits.initial_velocity_min = 28.0
	bits.initial_velocity_max = 78.0
	bits.gravity = Vector2(0, 160)
	bits.scale_amount_min = 0.14
	bits.scale_amount_max = 0.34
	bits.color = tint
	bits.position = at
	bits.z_index = 12
	host.add_child(bits)
	host.get_tree().create_timer(life + 0.2).timeout.connect(bits.queue_free)


static func _mist(host: Node, at: Vector2) -> void:
	var texture := FxKit.tex("fx_dust_puff.png")
	if texture == null:
		return
	var mist := Sprite2D.new()
	mist.texture = texture
	var size := texture.get_size()
	if size.x > 0.0:
		mist.scale = Vector2(18.0 / size.x, 14.0 / size.y)
	mist.modulate = Color(0.62, 0.05, 0.07, 0.55)
	mist.global_position = at
	mist.z_index = 11
	host.add_child(mist)
	var tween := mist.create_tween()
	tween.tween_property(mist, "modulate:a", 0.0, 0.28)
	tween.parallel().tween_property(mist, "scale", mist.scale * 1.45, 0.28)
	tween.tween_callback(mist.queue_free)


static func _chunks(host: Node, at: Vector2, dir: Vector2, count: int) -> void:
	for i in count:
		var chunk := Polygon2D.new()
		var w := randf_range(1.6, 3.4)
		var h := randf_range(1.2, 2.8)
		chunk.polygon = PackedVector2Array([
			Vector2(-w, -h * 0.4), Vector2(w * 0.7, -h), Vector2(w, h * 0.5), Vector2(-w * 0.5, h)
		])
		chunk.color = BLOOD_DARK if i % 2 == 0 else BLOOD
		chunk.global_position = at
		chunk.z_index = 12
		host.add_child(chunk)
		var dest := at + dir * randf_range(10, 28) + Vector2(randf_range(-16, 16), randf_range(-18, 8))
		var tween := chunk.create_tween()
		tween.tween_property(chunk, "global_position", dest, 0.18)
		tween.tween_property(chunk, "global_position", dest + Vector2(randf_range(-4, 4), 16), 0.22)
		tween.parallel().tween_property(chunk, "modulate:a", 0.0, 0.34)
		tween.tween_callback(chunk.queue_free)


static func _stain(host: Node, at: Vector2, scale: float) -> void:
	_trim_pools()
	var pool := Polygon2D.new()
	var rx := 7.0 * scale
	var ry := 2.4 * scale
	pool.polygon = PackedVector2Array([
		Vector2(-rx, 0), Vector2(-rx * 0.4, -ry), Vector2(rx * 0.5, -ry * 0.8),
		Vector2(rx, 0.2), Vector2(rx * 0.3, ry), Vector2(-rx * 0.6, ry * 0.7)
	])
	pool.color = Color(0.34, 0.03, 0.04, 0.62)
	pool.global_position = at
	pool.z_index = 1
	host.add_child(pool)
	pools.append(pool)
	var tween := pool.create_tween()
	tween.tween_interval(4.5)
	tween.tween_property(pool, "modulate:a", 0.0, 2.2)
	tween.tween_callback(pool.queue_free)


static func _trim_pools() -> void:
	var kept: Array[Node] = []
	for node in pools:
		if is_instance_valid(node):
			kept.append(node)
	pools = kept
	while pools.size() >= MAX_POOLS:
		var old: Node = pools.pop_front()
		if is_instance_valid(old):
			old.queue_free()
