extends SceneTree

## Runs the attract bot and reports how far the demo gets.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	var packed := load("res://scenes/game.tscn") as PackedScene
	var game := packed.instantiate()
	get_root().add_child(game)
	for _boot in 8:
		await process_frame
	game.call("_begin_run", 0, true)
	var reached := 0
	var elapsed := 0.0
	while elapsed < 90.0:
		await process_frame
		elapsed += 1.0 / 60.0
		reached = maxi(reached, int(RunState.level_index))
		if bool(game.get("won")):
			print("ATTRACT_OK stage=%d t=%.1f" % [reached, elapsed])
			quit(0)
			return
	var level := game.get("level") as LevelStage
	var x := 0.0
	if level and level.pauj:
		x = level.pauj.global_position.x
	print("ATTRACT_PROGRESS stage=%d x=%.1f deaths=%d" % [reached, x, RunState.total_deaths])
	quit(0 if reached >= 1 or x > 800.0 else 1)
