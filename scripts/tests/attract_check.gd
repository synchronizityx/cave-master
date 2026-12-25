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
	var started := Time.get_ticks_msec()
	var elapsed := 0.0
	var next_print := 30.0
	while elapsed < 720.0:
		await process_frame
		elapsed = float(Time.get_ticks_msec() - started) / 1000.0
		reached = maxi(reached, int(RunState.level_index))
		if elapsed >= next_print:
			var probe := game.get("level") as LevelStage
			var px := 0.0
			if probe and probe.pauj:
				px = probe.pauj.global_position.x
			print("ATTRACT_TICK t=%.0f stage=%d x=%.1f score=%d" % [elapsed, RunState.level_index, px, RunState.score])
			next_print += 30.0
		if bool(game.get("won")) and not bool(game.get("entering_score")):
			var bot := game.get("attract_bot") as AttractBot
			var save := SaveHub.hub()
			var entered := false
			var top := ""
			if save:
				var rows := save.load_scores()
				if not rows.is_empty():
					top = str(rows[0].get("initials", ""))
				for row in rows:
					if int(row.get("score", 0)) == RunState.score:
						entered = true
						top = str(row.get("initials", ""))
			if save and save.qualifies(RunState.score) and not entered:
				if bot == null or not bot.score_finished():
					continue
				continue
			print("ATTRACT_OK stage=%d t=%.1f score=%d name=%s" % [reached, elapsed, RunState.score, top])
			AudioHub.shutdown()
			game.queue_free()
			await create_timer(0.25).timeout
			quit(0)
			return
	var level := game.get("level") as LevelStage
	var x := 0.0
	if level and level.pauj:
		x = level.pauj.global_position.x
	print("ATTRACT_PROGRESS stage=%d x=%.1f deaths=%d score=%d" % [reached, x, RunState.total_deaths, RunState.score])
	AudioHub.shutdown()
	game.queue_free()
	await create_timer(0.25).timeout
	quit(1)
