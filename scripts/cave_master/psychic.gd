class_name Psychic
extends RefCounted

## SotN aura and afterimage, reserved for active Psychic Powers.


static func channel(hero: Pauj, kind: String) -> void:
	if hero == null:
		return
	Mode316.psychic_live = 0.55
	hero.anim.material = Gauntlet.rim_material()
	_afterimage(hero)
	match kind:
		"push":
			_push(hero)
		"glide":
			hero.velocity.y = minf(hero.velocity.y, -40.0)
			hero.velocity.x += float(hero.facing) * 80.0
		"pull":
			_pull(hero)
		_:
			_push(hero)
	AudioHub.play_sfx("pickup_powerup.ogg", -4.0, 1.1, 1.2)


static func tick(hero: Pauj) -> void:
	if hero == null or hero.anim == null:
		return
	if Mode316.psychic_live <= 0.0:
		if hero.anim.material == Gauntlet.rim_material():
			hero.anim.material = null
		return
	hero.anim.material = Gauntlet.rim_material()


static func _push(hero: Pauj) -> void:
	for node in hero.get_tree().get_nodes_in_group("enemy"):
		if node is Node2D and hero.global_position.distance_to((node as Node2D).global_position) < 70.0:
			if node is GameActor:
				(node as GameActor).velocity += Vector2(160.0 * float(hero.facing), -80.0)
	FxKit.burst(hero.get_parent(), hero.global_position + Vector2(16 * hero.facing, -16), "fx_stone_shard.png", 6)


static func _pull(hero: Pauj) -> void:
	for node in hero.get_tree().get_nodes_in_group("pickup"):
		if node is Node2D:
			var prize := node as Node2D
			if hero.global_position.distance_to(prize.global_position) < 120.0:
				prize.global_position = prize.global_position.lerp(hero.global_position, 0.45)


static func _afterimage(hero: Pauj) -> void:
	if hero.anim == null or hero.get_parent() == null:
		return
	var ghost := Sprite2D.new()
	if hero.anim.sprite_frames and hero.anim.sprite_frames.has_animation(hero.anim.animation):
		ghost.texture = hero.anim.sprite_frames.get_frame_texture(hero.anim.animation, hero.anim.frame)
	ghost.scale = hero.anim.scale
	ghost.flip_h = hero.anim.flip_h
	ghost.modulate = Color(0.7, 0.85, 1.2, 0.45)
	ghost.global_position = hero.global_position + hero.anim.position
	ghost.z_index = hero.z_index - 1
	hero.get_parent().add_child(ghost)
	var tween := hero.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.28)
	tween.tween_callback(ghost.queue_free)
