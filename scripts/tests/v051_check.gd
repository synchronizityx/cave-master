extends SceneTree

## v0.5.1 asset, save, score, and stage-length checks.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for _boot in 8:
		await process_frame
	if not _assets_ready():
		quit(1)
		return
	var packed := load("res://scenes/game.tscn") as PackedScene
	var game := packed.instantiate()
	get_root().add_child(game)
	for _i in 10:
		await process_frame
	var widths := [6400.0, 6800.0, 7200.0, 7200.0, 7600.0, 5600.0]
	for stage in 6:
		game.start_level(stage)
		for _j in 24:
			await process_frame
		var level := game.get("level") as LevelStage
		if level == null or level.pauj == null:
			push_error("stage %d missing" % stage)
			quit(1)
			return
		if absf(level.level_width - widths[stage]) > 1.0:
			push_error("stage %d width %.1f" % [stage, level.level_width])
			quit(1)
			return
		if not level.pauj.is_on_floor():
			push_error("stage %d Pauj not grounded at %s" % [stage, level.pauj.global_position])
			quit(1)
			return
	var save := SaveHub.hub()
	if save == null:
		push_error("save hub missing")
		quit(1)
		return
	if save.qualifies(0) or not save.qualifies(10):
		push_error("qualifies() rejected a valid first-board score")
		quit(1)
		return
	RunState.begin_run()
	RunState.winters_seen = true
	RunState.level_index = 1
	if not save.write_save():
		push_error("save write failed")
		quit(1)
		return
	RunState.winters_seen = false
	save.apply_save(save.read_save())
	if not RunState.winters_seen:
		push_error("winters_seen did not persist")
		quit(1)
		return
	print("V051_OK")
	AudioHub.shutdown()
	game.queue_free()
	for _free in 8:
		await process_frame
	await create_timer(0.25).timeout
	quit(0)


func _assets_ready() -> bool:
	var files := [
		"res://assets/audio/sfx/blade_swing_axe.ogg",
		"res://assets/audio/sfx/blade_swing_dagger.ogg",
		"res://assets/audio/sfx/blade_throw_shuriken.ogg",
		"res://assets/audio/sfx/blade_draw_equip.ogg",
		"res://assets/audio/sfx/blade_crit_slice.ogg",
		"res://assets/audio/voice/rift_pyramid.ogg",
		"res://assets/audio/voice/rift_samurai.ogg",
		"res://assets/audio/voice/rift_future.ogg",
		"res://assets/audio/voice/rift_datacenter.ogg",
		"res://assets/audio/voice/rift_find.ogg",
		"res://assets/audio/voice/rift_return.ogg",
		"res://assets/audio/voice/rift_all3.ogg",
		"res://assets/audio/voice/rift_bump.ogg",
		"res://assets/audio/voice/fam_pat_grunt.ogg",
		"res://assets/sprites/rifts/purple_time_portal.png",
		"res://assets/sprites/rifts/rift_return_beacon.png",
		"res://assets/environments/rifts/rift_pyramids_bg.png",
		"res://assets/environments/rifts/rift_pyramids_fg.png",
		"res://assets/environments/rifts/rift_samurai_bg.png",
		"res://assets/environments/rifts/rift_samurai_fg.png",
		"res://assets/environments/rifts/rift_future_bg.png",
		"res://assets/environments/rifts/rift_future_fg.png",
		"res://assets/environments/rifts/rift_datacenter_bg.png",
		"res://assets/environments/rifts/rift_datacenter_fg.png",
		"res://assets/environments/rifts/rift_1999_bg.png",
		"res://assets/environments/rifts/rift_1999_fg.png",
		"res://assets/sprites/objects/ancient_bone_bridge.png",
		"res://assets/sprites/objects/obsidian_ruin_gate.png",
		"res://assets/sprites/objects/crystal_jump_pillar.png",
		"res://assets/sprites/objects/glowing_rift_monolith.png",
	]
	for path in files:
		if not ResourceLoader.exists(path) or load(path) == null:
			push_error("missing %s" % path)
			return false
	return true
