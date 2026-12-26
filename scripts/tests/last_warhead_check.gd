extends SceneTree

## Last Warhead loads, credits use game characters, and Cave Master saves stay untouched.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	var save_path := "user://savegame.json"
	var score_path := "user://highscores.json"
	var save_before := _stamp(save_path)
	var score_before := _stamp(score_path)
	var packed := load("res://scenes/last_warhead.tscn") as PackedScene
	if packed == null:
		push_error("last warhead scene missing")
		quit(1)
		return
	var game := packed.instantiate()
	get_root().add_child(game)
	for _i in 8:
		await process_frame
	var credits: Array = game.get("CREDIT_ROLL")
	var joined := "\n".join(PackedStringArray(credits))
	for name in ["SOLID SNAKE", "WARIO", "PONG", "BOWSER", "KIRBY", "RGN STUDIOZ"]:
		if joined.find(name) < 0:
			push_error("credits missing " + name)
			quit(1)
			return
	if int(game.get("wave")) < 1 or game.get("extras") == null:
		push_error("last warhead waves missing")
		quit(1)
		return
	if game.get("crew") == null or game.get("disarm_banner") == null:
		push_error("last warhead disarm crew missing")
		quit(1)
		return
	var banner := game.get("disarm_banner") as Label
	if banner == null or banner.text.find("DISARM THE WARHEAD") < 0:
		push_error("last warhead disarm banner missing")
		quit(1)
		return
	if not ResourceLoader.exists("res://assets/last_warhead/disposal_crew.png"):
		push_error("disposal crew art missing")
		quit(1)
		return
	if _stamp(save_path) != save_before or _stamp(score_path) != score_before:
		push_error("last warhead touched Cave Master saves or scores")
		quit(1)
		return
	print("LAST_WARHEAD_OK")
	AudioHub.shutdown()
	game.queue_free()
	await create_timer(0.25).timeout
	quit(0)


func _stamp(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path)
