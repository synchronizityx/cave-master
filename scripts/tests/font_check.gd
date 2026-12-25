extends SceneTree

## Confirms the bundled Cinzel face loads and can shape UI text.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for _boot in 4:
		await process_frame
	if not ResourceLoader.exists("res://assets/ui/fonts/Cinzel.ttf"):
		push_error("Cinzel.ttf missing")
		quit(1)
		return
	var font := GameFont.regular()
	if font == null:
		push_error("Cinzel failed to load")
		quit(1)
		return
	var label := Label.new()
	label.text = "CAVE MASTER  v0.5.1"
	GameFont.paint(label, 14, true)
	get_root().add_child(label)
	await process_frame
	if label.get_theme_font("font") == null:
		push_error("label font missing")
		quit(1)
		return
	print("FONT_OK")
	quit(0)
