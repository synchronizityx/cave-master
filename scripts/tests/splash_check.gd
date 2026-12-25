extends SceneTree

## Startup splash exists, is skippable, and does not touch saves.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	if not ResourceLoader.exists("res://assets/ui/gamer_rgnz_logo.png"):
		push_error("gamer logo missing")
		quit(1)
		return
	if not ResourceLoader.exists("res://assets/ui/rgn_official_logo.png"):
		push_error("RGN planet logo missing")
		quit(1)
		return
	if not ResourceLoader.exists("res://assets/audio/sfx/gamer_chime.ogg"):
		push_error("gamer chime missing")
		quit(1)
		return
	var splash := StartupSplash.new()
	get_root().add_child(splash)
	await process_frame
	if splash.HOLD < 4.4:
		push_error("splash hold is too short")
		quit(1)
		return
	if splash.logo == null or splash.logo.texture == null:
		push_error("splash logo not wired")
		quit(1)
		return
	if splash.planet == null or splash.planet.texture == null:
		push_error("splash planet logo not wired")
		quit(1)
		return
	splash.skip()
	await process_frame
	if is_instance_valid(splash) and not splash.done:
		push_error("splash skip failed")
		quit(1)
		return
	print("SPLASH_OK")
	if is_instance_valid(splash):
		splash.queue_free()
	AudioHub.shutdown()
	await create_timer(0.25).timeout
	quit(0)
