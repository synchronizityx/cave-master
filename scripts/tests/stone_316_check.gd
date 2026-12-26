extends SceneTree

## v0.5.316 checks: 316 Mode, Real Signs default, voice queue, rift threshold, ice-on-lava.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for _boot in 8:
		await process_frame
	if RunState.RIFT_ALL_THRESHOLD != 5:
		_fail("RIFT_ALL_THRESHOLD must be 5")
		return
	Gauntlet.boot()
	Mode316.boot()
	if Mode316.real_signs:
		_fail("Real Signs must default OFF")
		return
	var signs := Mode316.active_signs()
	if signs.size() != 7:
		_fail("active sign set must have 7 signs")
		return
	for spicy in ["crowd_sign_69.png", "crowd_sign_420.png", "crowd_sign_187.png"]:
		if signs.has(spicy):
			_fail("default signs leaked spicy art")
			return
	for clean in ["crowd_sign_ugh.png", "crowd_sign_bonk.png", "crowd_sign_mammoth.png"]:
		if not signs.has(clean):
			_fail("default signs missing " + clean)
			return
	if PdfDress.count_placed_paths() != 215:
		_fail("pdf props manifest count")
		return
	for path in [
		"res://assets/audio/music/theme_316.wav",
		"res://assets/audio/ambient/bg_ambient_surface.ogg",
		"res://assets/audio/voice/vine_climb.ogg",
		"res://assets/audio/announcer_316/ann_intro.ogg",
		"res://assets/sprites/mode_316/snowflake_strip.png",
		"res://assets/sprites/mode_316/xmas_garland.png",
		"res://assets/sprites/mode_316/mammoth_plain_bg.png",
		"res://assets/sprites/mounts/mount_pterodactyl_strip.png",
		"res://assets/sprites/mounts/mount_triceratops_strip.png",
		"res://assets/sprites/mounts/mount_ostrich_strip.png",
		"res://assets/sprites/mounts/psychic_icons_strip.png",
		"res://assets/sprites/mounts/mount_whistle_icons.png",
	]:
		if not ResourceLoader.exists(path):
			_fail("missing " + path)
			return
	AudioHub.play_voice("rift_find.ogg")
	await process_frame
	if not AudioHub.voice_playing():
		_fail("rift_find did not start")
		return
	AudioHub.play_voice("rift_return.ogg")
	if AudioHub.queued_voices() < 1:
		_fail("voice queue did not hold rift_return")
		return
	AudioHub.stop_voice()
	var packed := load("res://scenes/game.tscn") as PackedScene
	var game := packed.instantiate()
	get_root().add_child(game)
	for _i in 12:
		await process_frame
	game.set("playing", false)
	game.call("_show_title")
	await process_frame
	var version := game.get("version_label") as Label
	if version == null or version.text != "Cave Master v0.5.316a — Stone Age 3:16 Edition":
		_fail("version string mismatch")
		return
	game.call("_ask_316_mode", 0, true)
	await process_frame
	if game.get("mode_layer") == null:
		_fail("316 MODE ask missing")
		return
	var title := game.get("title_layer") as CanvasLayer
	if title != null and title.visible:
		_fail("316 MODE ask left the title menu visible")
		return
	game.call("_finish_316_mode", false)
	await process_frame
	if Mode316.enabled:
		_fail("NO did not turn 316 Mode off")
		return
	if game.get("tutorial_layer") == null:
		_fail("tutorial ask missing after 316 MODE")
		return
	game.call("_finish_tutorial", false)
	for _boot in 12:
		await physics_frame
	if bool(game.get("playing")) != true:
		_fail("classic run did not start after NO")
		return
	Mode316.set_enabled(true)
	game.call("_begin_run", 2, false)
	for _j in 20:
		await physics_frame
	var level := game.get("level") as LevelStage
	if level == null or not level.has_meta("lava_gap"):
		_fail("magma lava gap missing")
		return
	var gap: Vector2 = level.get_meta("lava_gap")
	if not EnvMech.freeze_lava(level, gap):
		_fail("ice breath did not freeze lava")
		return
	if not level.has_meta("lava_frozen"):
		_fail("frozen lava platform missing")
		return
	if Gauntlet.ez_mode:
		_fail("EZ Mode must default OFF")
		return
	Gauntlet.set_ez_mode(true)
	if level.pauj == null:
		_fail("EZ Mode pauj missing")
		return
	var safe := level.pauj.global_position
	level.pauj.ez_safe = safe
	level.pauj.global_position.y = 340.0
	level.pauj.kill(true)
	await physics_frame
	await physics_frame
	if level.pauj.health.current <= 0 or not level.pauj.active:
		_fail("EZ Mode did not save Pauj from a pit fall")
		Gauntlet.set_ez_mode(false)
		return
	if level.pauj.global_position.y > 300.0:
		_fail("EZ Mode left Pauj in the pit")
		Gauntlet.set_ez_mode(false)
		return
	Input.action_press("move_right")
	await physics_frame
	await physics_frame
	var still_player := Input.is_action_pressed("move_right")
	Input.action_release("move_right")
	if not still_player:
		_fail("EZ Mode stole player input")
		Gauntlet.set_ez_mode(false)
		return
	Gauntlet.set_ez_mode(false)
	print("STONE_316_OK")
	AudioHub.shutdown()
	game.queue_free()
	for _free in 8:
		await process_frame
	await create_timer(0.25).timeout
	quit(0)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
