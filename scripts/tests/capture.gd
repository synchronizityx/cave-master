extends SceneTree

## Saves a few frames so the slice can be checked without playing by hand.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	var packed := load("res://scenes/game.tscn") as PackedScene
	var game := packed.instantiate()
	get_root().add_child(game)
	for _boot in 8:
		await process_frame
	await _save("user://title.png")
	if game.has_method("_begin_run"):
		game.call("_begin_run", 0)
	for _i in 40:
		await process_frame
	await _save("user://level0.png")
	Input.action_press("move_right")
	for _walk in 180:
		await process_frame
	Input.action_release("move_right")
	await _save("user://level0_walk.png")
	for stage in [1, 2, 3, 4, 5]:
		game.start_level(stage)
		for _j in 40:
			await process_frame
		await _save("user://level%d.png" % stage)
	print("CAPTURE_OK")
	quit(0)


func _save(path: String) -> void:
	await process_frame
	await process_frame
	var image := get_root().get_viewport().get_texture().get_image()
	if image == null:
		push_error("no viewport image")
		return
	image.save_png(path)
	print("SAVED ", path)
