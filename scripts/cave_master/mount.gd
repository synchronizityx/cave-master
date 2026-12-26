class_name Mount
extends CharacterBody2D

## Rideable prehistoric mount. Existing Jump / Attack / Move drive it.

const DIR := "res://assets/sprites/mounts/"

var kind: String = "ostrich"
var rider: Node
var art: Sprite2D
var frames: Array[AtlasTexture] = []
var anchors: Array[Vector2] = []
var frame_size: Vector2 = Vector2(144, 144)
var art_scale: float = 0.42
var pose: int = 0
var charge_left: float = 0.0
var spook_left: float = 0.0
var flap_t: float = 0.0
var mount_cool: float = 0.0


func setup(next_kind: String) -> void:
	kind = next_kind
	add_to_group("mount")
	collision_layer = 0
	collision_mask = 1
	_load_art()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 18) if kind != "triceratops" else Vector2(36, 22)
	shape.shape = rect
	shape.position = Vector2(0, -10)
	add_child(shape)
	art = Sprite2D.new()
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.centered = true
	add_child(art)
	_show_pose(0)


func _load_art() -> void:
	var path := DIR + "mount_ostrich_strip.png"
	var fw := 144.0
	var fh := 144.0
	art_scale = 0.40
	match kind:
		"pterodactyl":
			path = DIR + "mount_pterodactyl_strip.png"
			fw = 160.0
			fh = 128.0
			art_scale = 0.40
		"triceratops":
			path = DIR + "mount_triceratops_strip.png"
			fw = 192.0
			fh = 128.0
			art_scale = 0.46
	frame_size = Vector2(fw, fh)
	frames.clear()
	anchors.clear()
	var sheet := load(path) as Texture2D
	var manifest := _manifest_entry()
	for i in 3:
		var atlas := AtlasTexture.new()
		if sheet:
			atlas.atlas = sheet
			atlas.region = Rect2(fw * float(i), 0, fw, fh)
			atlas.filter_clip = true
		frames.append(atlas)
		anchors.append(_anchor_for(manifest, i, Vector2(fw * 0.5, fh * 0.62)))


func _manifest_entry() -> Dictionary:
	var path := DIR + "mounts_manifest.json"
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	for entry in (parsed as Dictionary).get("mounts", []):
		if typeof(entry) == TYPE_DICTIONARY and str((entry as Dictionary).get("id", "")) == kind:
			return entry
	return {}


func _anchor_for(manifest: Dictionary, index: int, fallback: Vector2) -> Vector2:
	var names: Array = manifest.get("frame_names", [])
	var saddle: Variant = manifest.get("saddle_anchor", {})
	if index < names.size() and typeof(saddle) == TYPE_DICTIONARY:
		var key := str(names[index])
		var pair: Variant = (saddle as Dictionary).get(key, [])
		if typeof(pair) == TYPE_ARRAY and (pair as Array).size() >= 2:
			return Vector2(float(pair[0]), float(pair[1]))
	return fallback


func nearby(who: Node2D) -> bool:
	return who != null and global_position.distance_to(who.global_position) < 36.0 and rider == null and spook_left <= 0.0


func board(who: Node) -> void:
	if who == null or rider != null:
		return
	rider = who
	who.set("mount", self)
	who.set("velocity", Vector2.ZERO)
	who.set("active", true)
	mount_cool = 0.18
	z_index = 3
	_seat_rider()


func buck() -> void:
	if rider == null:
		return
	var who := rider
	rider = null
	who.set("mount", null)
	(who as Node2D).global_position = global_position + Vector2(-10 * facing_sign(), -8)
	who.set("velocity", Vector2(-40 * facing_sign(), -160))
	var box: Variant = who.get("hurtbox")
	if box:
		box.grant(0.7)
	spook_left = 1.15
	_show_pose(2)
	_dust()


func dismount(leap: bool = false) -> void:
	if rider == null:
		return
	var who := rider
	rider = null
	who.set("mount", null)
	(who as Node2D).global_position = global_position + Vector2(0, -6)
	(who as Node2D).z_index = 0
	var face := int(who.get("facing"))
	if leap:
		who.set("velocity", Vector2(float(face) * 80.0, -220.0))
		who.set("plunging", true)
	else:
		who.set("velocity", Vector2(float(face) * 40.0, -80.0))
	mount_cool = 0.2


func facing_sign() -> int:
	return -1 if art and art.flip_h else 1


func _physics_process(delta: float) -> void:
	if mount_cool > 0.0:
		mount_cool -= delta
	if spook_left > 0.0:
		_tick_spook(delta)
		return
	if rider == null:
		velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
		if kind != "pterodactyl":
			velocity.y += 980.0 * delta
		move_and_slide()
		_show_pose(0)
		return
	_drive(delta)
	_seat_rider()


func _drive(delta: float) -> void:
	var axis := Input.get_axis("move_left", "move_right")
	var face := int(rider.get("facing"))
	if RunState.auto_run and axis == 0.0:
		axis = float(face if face != 0 else 1)
	if axis != 0.0:
		face = 1 if axis > 0.0 else -1
		rider.set("facing", face)
	art.flip_h = face < 0
	match kind:
		"pterodactyl":
			_drive_ptero(delta, axis)
		"triceratops":
			_drive_trike(delta, axis)
		_:
			_drive_ostrich(delta, axis)
	move_and_slide()
	if Input.is_action_just_pressed("interact") and mount_cool <= 0.0:
		dismount(false)


func _drive_ptero(delta: float, axis: float) -> void:
	flap_t += delta
	var speed := 168.0
	velocity.x = move_toward(velocity.x, axis * speed, 520.0 * delta)
	if Input.is_action_pressed("jump"):
		velocity.y = move_toward(velocity.y, -120.0, 420.0 * delta)
		_show_pose(0 if int(flap_t * 8.0) % 2 == 0 else 1)
	else:
		velocity.y = move_toward(velocity.y, 28.0, 180.0 * delta)
		_show_pose(1)
	if Input.is_action_just_pressed("attack"):
		velocity.y = 240.0
		_show_pose(2)
		_dive_hit()
	if Input.is_action_just_pressed("jump") and global_position.y < 190.0:
		dismount(true)


func _drive_trike(delta: float, axis: float) -> void:
	velocity.y += 1100.0 * delta
	if charge_left > 0.0:
		charge_left -= delta
		velocity.x = float(int(rider.get("facing"))) * 210.0
		_show_pose(2)
		_plow()
	else:
		var speed := 92.0
		velocity.x = move_toward(velocity.x, axis * speed, 380.0 * delta)
		_show_pose(1 if absf(velocity.x) > 12.0 else 0)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -210.0
	if Input.is_action_just_pressed("attack"):
		charge_left = 0.38
		_plow()


func _drive_ostrich(delta: float, axis: float) -> void:
	velocity.y += 860.0 * delta
	var speed := 210.0
	velocity.x = move_toward(velocity.x, axis * speed, 700.0 * delta)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = -340.0
		_show_pose(1)
	elif not is_on_floor():
		_show_pose(1)
	else:
		_show_pose(0 if absf(velocity.x) < 20.0 else 0)
	if Input.is_action_just_pressed("attack") and is_on_floor():
		velocity.y = -280.0
		_show_pose(1)


func _tick_spook(delta: float) -> void:
	spook_left -= delta
	velocity.x = float(facing_sign()) * 260.0
	velocity.y += 980.0 * delta
	_show_pose(2)
	move_and_slide()
	if spook_left <= 0.0:
		queue_free()


func _seat_rider() -> void:
	if rider == null or art == null:
		return
	var anchor := anchors[pose] if pose < anchors.size() else frame_size * 0.5
	var local := (anchor - frame_size * 0.5) * art_scale
	if art.flip_h:
		local.x = -local.x
	var saddle := global_position + art.position + local
	(rider as Node2D).global_position = saddle + Vector2(0, 16)
	(rider as Node2D).z_index = 4
	rider.set("velocity", velocity)
	rider.set("facing", facing_sign())
	var anim: Variant = rider.get("anim")
	if anim:
		anim.flip_h = facing_sign() < 0


func _show_pose(index: int) -> void:
	pose = clampi(index, 0, maxi(frames.size() - 1, 0))
	if art == null or frames.is_empty():
		return
	art.texture = frames[pose]
	art.scale = Vector2(art_scale, art_scale)
	art.position = Vector2(0, -frame_size.y * art_scale * 0.5)


func _plow() -> void:
	var host := get_parent()
	if host == null:
		return
	for child in host.get_children():
		if not (child is Node2D):
			continue
		if global_position.distance_to((child as Node2D).global_position) >= 34.0:
			continue
		if child.has_method("smash"):
			child.call("smash", "club")
		elif child.get("hurtbox"):
			child.get("hurtbox").receive_hit(2, Vector2(float(facing_sign()) * 180.0, -80.0))
		elif child.is_in_group("hazard") and not bool(child.get("instant")):
			child.queue_free()


func _dive_hit() -> void:
	var host := get_parent()
	if host == null:
		return
	for child in host.get_children():
		if child is Node2D and child.get("hurtbox") and global_position.distance_to((child as Node2D).global_position) < 36.0:
			child.get("hurtbox").receive_hit(2, Vector2(float(facing_sign()) * 120.0, 80.0))


func _dust() -> void:
	var puff := Polygon2D.new()
	puff.polygon = PackedVector2Array([Vector2(-10, 0), Vector2(10, 0), Vector2(6, -8), Vector2(-6, -8)])
	puff.color = Color(0.72, 0.62, 0.42, 0.55)
	puff.position = global_position
	var host := get_parent()
	if host:
		host.add_child(puff)
		var tween := puff.create_tween()
		tween.tween_property(puff, "modulate:a", 0.0, 0.4)
		tween.tween_callback(puff.queue_free)


static func spawn(host: Node, next_kind: String, at: Vector2) -> Node:
	if host == null:
		return null
	var mount = load("res://scripts/cave_master/mount.gd").new()
	mount.position = at
	mount.collision_layer = 0
	mount.collision_mask = 1
	host.add_child(mount)
	mount.setup(next_kind)
	return mount


static func call_kind(who: Node, next_kind: String) -> void:
	if who == null:
		return
	var current: Variant = who.get("mount")
	if current and current.has_method("dismount"):
		current.dismount(false)
	var host := who.get_parent()
	var body := who as Node2D
	var face := int(who.get("facing"))
	var mount := spawn(host, next_kind, body.global_position + Vector2(28 * face, 0))
	if mount:
		mount.board(who)
