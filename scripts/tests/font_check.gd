extends SceneTree

## Confirms Cinzel titles and Alegreya UI faces load and can shape text.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for _boot in 4:
		await process_frame
	if not ResourceLoader.exists("res://assets/ui/fonts/Cinzel.ttf"):
		push_error("Cinzel.ttf missing")
		quit(1)
		return
	if not ResourceLoader.exists("res://assets/ui/fonts/Alegreya.ttf"):
		push_error("Alegreya.ttf missing")
		quit(1)
		return
	if GameFont.regular() == null or GameFont.display_bold() == null:
		push_error("adventure fonts failed to load")
		quit(1)
		return
	var label := Label.new()
	label.text = "CAVE MASTER  v0.5.315b"
	GameFont.paint_title(label, 14)
	get_root().add_child(label)
	await process_frame
	if label.get_theme_font("font") == null:
		push_error("label font missing")
		quit(1)
		return
	print("FONT_OK")
	label.queue_free()
	AudioHub.shutdown()
	await process_frame
	await create_timer(0.25).timeout
	quit(0)
