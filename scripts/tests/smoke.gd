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
	quit(0)


func _landed(game: Node, label: String) -> bool:
	var level := game.get("level") as LevelStage
	if level == null or level.pauj == null:
		push_error("%s missing Pauj" % label)
		return false
	if not level.pauj.is_on_floor():
		push_error("%s Pauj not on floor at %s vel %s" % [label, level.pauj.global_position, level.pauj.velocity])
		return false
	return true
