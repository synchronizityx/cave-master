extends SceneTree

## Loads every stage and checks that Pauj lands.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	var packed := load("res://scenes/game.tscn") as PackedScene
	if packed == null:
		push_error("game scene failed")
		quit(1)
		return
	var game := packed.instantiate()
	get_root().add_child(game)
	for _boot in 12:
		await process_frame
	if not _audio_ready():
		quit(1)
		return
	if game.has_method("_begin_run") and not bool(game.get("playing")):
		game.call("_begin_run", 0)
	for _i in 180:
		await process_frame
	if not _landed(game, "level 0"):
		quit(1)
		return
	var walked := game.get("level") as LevelStage
	var start_x: float = walked.pauj.global_position.x
	Input.action_press("move_right")
	for _walk in 90:
		await process_frame
	Input.action_release("move_right")
	if walked.pauj.global_position.x < start_x + 20.0 or walked.pauj.health.current <= 0:
		push_error("level 0 walk failed at %s" % walked.pauj.global_position)
		quit(1)
		return
	for stage in [1, 2, 3, 4, 5]:
		game.start_level(stage)
		for _j in 180:
			await process_frame
		if not _landed(game, "level %d" % stage):
			quit(1)
			return
	print("LEVELS_OK")
	AudioHub.shutdown()
	game.queue_free()
	for _free in 8:
		await process_frame
	await create_timer(0.25).timeout
	quit(0)


func _audio_ready() -> bool:
	var files := [
		"res://assets/audio/theme_song.ogg",
		"res://assets/audio/voice/pro_1.ogg",
		"res://assets/audio/voice/pro_2.ogg",
		"res://assets/audio/voice/pro_3.ogg",
		"res://assets/audio/voice/lv1.ogg",
		"res://assets/audio/voice/lv2.ogg",
		"res://assets/audio/voice/lv3.ogg",
		"res://assets/audio/voice/lv4.ogg",
		"res://assets/audio/voice/lv5.ogg",
		"res://assets/audio/voice/dth_1.ogg",
		"res://assets/audio/voice/dth_2.ogg",
		"res://assets/audio/voice/dth_3.ogg",
		"res://assets/audio/voice/sec_1.ogg",
		"res://assets/audio/sfx/pauj_jump_1.ogg",
		"res://assets/audio/sfx/pauj_jump_2.ogg",
		"res://assets/audio/sfx/pauj_attack_1.ogg",
		"res://assets/audio/sfx/pauj_attack_2.ogg",
		"res://assets/audio/sfx/pauj_throw.ogg",
		"res://assets/audio/sfx/pauj_hurt_1.ogg",
		"res://assets/audio/sfx/pauj_hurt_2.ogg",
		"res://assets/audio/sfx/pauj_death.ogg",
		"res://assets/audio/sfx/pauj_breath_fire.ogg",
		"res://assets/audio/sfx/club_whoosh.ogg",
		"res://assets/audio/sfx/club_hit.ogg",
		"res://assets/audio/sfx/trex_roar.ogg",
		"res://assets/audio/sfx/pickup_charm.ogg",
		"res://assets/audio/sfx/pickup_powerup.ogg",
		"res://assets/audio/sfx/crate_smash.ogg",
		"res://assets/audio/sfx/explosion_spore.ogg",
		"res://assets/audio/sfx/bounce_mushroom.ogg",
		"res://assets/audio/sfx/campfire_checkpoint.ogg",
		"res://assets/audio/sfx/blade_swing_axe.ogg",
		"res://assets/audio/sfx/blade_swing_dagger.ogg",
		"res://assets/audio/sfx/blade_throw_shuriken.ogg",
		"res://assets/audio/sfx/blade_draw_equip.ogg",
		"res://assets/audio/sfx/blade_crit_slice.ogg",
	]
	for path in files:
		if not ResourceLoader.exists(path) or load(path) == null:
			push_error("audio missing %s" % path)
			return false
	if AudioServer.get_bus_index("Music") < 0 or AudioServer.get_bus_index("Voice") < 0 or AudioServer.get_bus_index("SFX") < 0:
		push_error("audio buses missing")
		return false
	return true


func _landed(game: Node, label: String) -> bool:
	var level := game.get("level") as LevelStage
	if level == null or level.pauj == null:
		push_error("%s missing Pauj" % label)
		return false
	if not level.pauj.is_on_floor():
		push_error("%s Pauj not on floor at %s vel %s" % [label, level.pauj.global_position, level.pauj.velocity])
		return false
	return true
