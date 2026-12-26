extends SceneTree

## v0.5.2 render, title gate, rift return, beetle footing, and camera checks.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for _boot in 8:
		await process_frame
	if str(ProjectSettings.get_setting("display/window/stretch/mode")) != "canvas_items":
		push_error("stretch mode is not canvas_items")
		quit(1)
		return
	if str(ProjectSettings.get_setting("display/window/stretch/scale_mode")) != "fractional":
		push_error("scale mode is not fractional")
		quit(1)
		return
	if int(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter")) != 2:
		push_error("default texture filter is not linear mipmaps")
		quit(1)
		return
	var packed := load("res://scenes/game.tscn") as PackedScene
	var game := packed.instantiate()
	get_root().add_child(game)
	for _i in 12:
		await process_frame
	game.start_level(4)
	for _j in 36:
		await physics_frame
	var level := game.get("level") as LevelStage
	if level == null or level.pauj == null:
		push_error("level 4 missing")
		quit(1)
		return
	if level.pauj.camera.process_callback != Camera2D.CAMERA2D_PROCESS_PHYSICS:
		push_error("camera is not on the physics callback")
		quit(1)
		return
	var beetle: StageFoe = null
	for node in level.get_tree().get_nodes_in_group("enemy"):
		if node is StageFoe and (node as StageFoe).kind == "toxic_spitter_beetle" and absf((node as Node2D).global_position.x - 1654.0) < 40.0:
			beetle = node as StageFoe
			break
	if beetle == null:
		push_error("level 4 beetle missing")
		quit(1)
		return
	if beetle.global_position.y > 300.0 or not beetle.is_on_floor():
		push_error("beetle left solid ground at %s" % beetle.global_position)
		quit(1)
		return
	game.start_level(1)
	for _k in 20:
		await physics_frame
	level = game.get("level") as LevelStage
	level.enter_rift("rift_pyramids", Vector2(1888, 470))
	for _r in 8:
		await physics_frame
	if not RunState.in_rift:
		push_error("rift did not open")
		quit(1)
		return
	level.call("_leave_rift")
	for _s in 10:
		await physics_frame
	if RunState.in_rift:
		push_error("rift return left in_rift set")
		quit(1)
		return
	if level.pauj.global_position.distance_to(Vector2(1888, 470)) < 36.0:
		push_error("rift return landed back in the portal at %s" % level.pauj.global_position)
		quit(1)
		return
	game.set("playing", false)
	game.call("_show_title")
	await process_frame
	Input.action_press("jump")
	await process_frame
	Input.action_release("jump")
	Input.action_press("attack")
	await process_frame
	Input.action_release("attack")
	if bool(game.get("playing")):
		push_error("title started from jump or attack")
		quit(1)
		return
	var version := game.get("version_label") as Label
	if version == null or version.text != "Cave Master v0.5.316a — Stone Age 3:16 Edition":
		push_error("version string mismatch")
		quit(1)
		return
	print("V052_OK")
	AudioHub.shutdown()
	game.queue_free()
	for _free in 8:
		await process_frame
	await create_timer(0.25).timeout
	quit(0)
