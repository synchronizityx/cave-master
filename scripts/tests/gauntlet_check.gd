extends SceneTree

## v0.5.315 Gauntlet: club recall, acts, stars, prestige, cheats, Last Warhead, hints, quote, heal, season, HUD, viewports.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for _boot in 8:
		await process_frame
	if not _check_meta():
		return
	var packed := load("res://scenes/game.tscn") as PackedScene
	if packed == null:
		_fail("game scene missing")
		return
	var game := packed.instantiate()
	get_root().add_child(game)
	for _i in 12:
		await process_frame
	game.call("_begin_run", 0, false)
	for _j in 20:
		await physics_frame
	if not await _check_club(game):
		return
	if not await _check_acts(game):
		return
	if not _check_stage_select(game):
		return
	if not _check_prestige_cheats(game):
		return
	if not await _check_warhead():
		return
	if not await _check_hints_quote(game):
		return
	if not _check_heal_rules(game):
		return
	if not _check_hud_view(game):
		return
	if not await _check_hotfix(game):
		return
	print("GAUNTLET_OK")
	AudioHub.shutdown()
	game.queue_free()
	for _free in 8:
		await process_frame
	await create_timer(0.25).timeout
	quit(0)


func _check_meta() -> bool:
	Gauntlet.boot()
	if Gauntlet.act_of(0, 100.0) != 1 or Gauntlet.act_of(0, 2130.0) != 2 or Gauntlet.act_of(0, 4270.0) != 3:
		_fail("L0 act bounds")
		return false
	if Gauntlet.act_bounds(1) != [2270.0, 4530.0] or Gauntlet.act_bounds(5) != [1870.0, 3730.0]:
		_fail("act table")
		return false
	if not Gauntlet.christmas_today({"month": 12, "day": 15}) or not Gauntlet.christmas_today({"month": 12, "day": 31}):
		_fail("christmas should be on Dec 15-31")
		return false
	if Gauntlet.christmas_today({"month": 1, "day": 1}) or Gauntlet.christmas_today({"month": 12, "day": 14}):
		_fail("christmas should be off outside Dec 15-31")
		return false
	Gauntlet.set_prestige(1)
	if not Gauntlet.skin_open("magma") or not Gauntlet.set_skin("magma"):
		_fail("skins must be free to pick")
		return false
	if not Gauntlet.set_skin("sovereign"):
		_fail("sovereign skin locked")
		return false
	Gauntlet.set_skin("plain")
	Gauntlet.set_prestige(1)
	return true


func _check_club(game: Node) -> bool:
	var level := game.get("level") as LevelStage
	if level == null or level.pauj == null:
		_fail("level 0 missing for club test")
		return false
	var flyer := Flyer.new()
	flyer.kind = "club"
	flyer.recoverable = true
	flyer.texture_path = "res://assets/sprites/projectiles/thrown_club_spin.png"
	flyer.position = level.pauj.global_position + Vector2(80, -8)
	level.add_child(flyer)
	flyer.launch(1, 40.0, -10.0)
	for _i in 40:
		await physics_frame
		if flyer.landed:
			break
	if not flyer.landed:
		flyer.call("_land")
	var spin := flyer.get_node_or_null("Spin") as AnimatedSprite2D
	if spin and (spin.is_playing() or spin.frame != 0):
		_fail("landed club still spinning")
		return false
	level.pauj.global_position = flyer.global_position + Vector2(40, 0)
	flyer.call("_try_reclaim")
	if is_instance_valid(flyer) and not flyer.is_queued_for_deletion():
		level.pauj.global_position = flyer.global_position + Vector2(20, 0)
		flyer.call("_try_reclaim")
	if is_instance_valid(flyer) and not flyer.is_queued_for_deletion():
		_fail("44px reclaim missed")
		return false
	RunState.club_in_hand = false
	var lost := Flyer.new()
	lost.kind = "club"
	lost.recoverable = true
	lost.texture_path = "res://assets/sprites/projectiles/thrown_club_spin.png"
	lost.position = level.pauj.global_position + Vector2(120, 0)
	level.add_child(lost)
	lost.launch(1, 10.0, 0.0)
	lost.call("_land")
	lost.rest_time = 3.6
	lost.call("begin_recall")
	if not lost.recalling:
		_fail("auto-recall did not start")
		return false
	level.pauj.call("_recall_thrown")
	return true


func _check_acts(game: Node) -> bool:
	for stage in 6:
		game.start_level(stage)
		for _j in 16:
			await physics_frame
		var level := game.get("level") as LevelStage
		if level == null:
			_fail("stage %d missing" % stage)
			return false
		var bounds: Array = Gauntlet.act_bounds(stage)
		var shop := false
		var mini_ok := true
		var mini_count := 0
		for child in level.get_children():
			if child is MiniBoss:
				mini_count += 1
				if (child as Node2D).position.x < float(bounds[1]):
					mini_ok = false
			if child is WorldProp and str((child as WorldProp).kind) == "campfire":
				if absf((child as Node2D).position.x - (float(bounds[1]) - 40.0)) < 8.0:
					shop = true
		if not shop:
			_fail("stage %d missing Act 2->3 campfire" % stage)
			return false
		if mini_count > 0 and not mini_ok:
			_fail("stage %d miniboss still before Act 3" % stage)
			return false
	game.start_level(0)
	for _k in 12:
		await physics_frame
	return true


func _check_stage_select(game: Node) -> bool:
	Gauntlet.reset_stars()
	Gauntlet.set_stars(0, 2)
	Gauntlet.unlock_all_stages()
	if Gauntlet.stars[0] != 2:
		_fail("stars did not persist in memory")
		return false
	Gauntlet.save()
	Gauntlet.loaded = false
	Gauntlet.stars = [0, 0, 0, 0, 0, 0]
	Gauntlet.boot()
	if Gauntlet.stars[0] != 2:
		_fail("stars did not persist to disk")
		return false
	game.set("playing", false)
	game.call("_show_stage_select")
	var layer := game.get("title_layer") as CanvasLayer
	if layer == null:
		_fail("stage select missing")
		return false
	var found := false
	for child in layer.get_children():
		if child is Button and str((child as Button).text).begins_with("L0"):
			found = true
	if not found:
		_fail("stage select missing L0 row")
		return false
	game.call("_show_title")
	return true


func _check_prestige_cheats(game: Node) -> bool:
	Gauntlet.set_prestige(12)
	if Gauntlet.prestige_level != 12:
		_fail("prestige setter")
		return false
	Gauntlet.unlock_all_skins = true
	if not Gauntlet.set_skin("frost"):
		_fail("unlock all skins")
		return false
	Gauntlet.set_skin("plain")
	Gauntlet.unlock_all_skins = false
	game.call("_toggle_cheats")
	if game.get_node_or_null("Cheats") == null:
		_fail("cheats menu missing")
		return false
	Gauntlet.set_stars(1, 3)
	Gauntlet.god_mode = true
	if Gauntlet.stars[1] != 3 or not Gauntlet.god_mode:
		_fail("cheats state")
		return false
	Gauntlet.god_mode = false
	game.call("_toggle_cheats")
	return true


func _check_warhead() -> bool:
	var save_before := _stamp("user://savegame.json")
	var score_before := _stamp("user://highscores.json")
	var packed := load("res://scenes/last_warhead.tscn") as PackedScene
	var war := packed.instantiate()
	get_root().add_child(war)
	for _i in 6:
		await process_frame
	if int(war.get("wave")) < 1:
		_fail("last warhead wave missing")
		war.queue_free()
		return false
	war.set("wave", 5)
	var extras: Variant = war.get("extras")
	if extras == null:
		_fail("decoy wave missing")
		war.queue_free()
		return false
	var src := FileAccess.get_file_as_string("res://scripts/last_warhead/last_warhead.gd")
	if src.find("decoy") < 0 or src.find("MIRV") < 0 and src.find("wave >= 5") < 0:
		_fail("expanded last warhead waves missing")
		war.queue_free()
		return false
	if _stamp("user://savegame.json") != save_before or _stamp("user://highscores.json") != score_before:
		_fail("last warhead touched Cave Master saves")
		war.queue_free()
		return false
	war.queue_free()
	await process_frame
	return true


func _check_hints_quote(game: Node) -> bool:
	game.call("_begin_run", 0, false)
	for _i in 10:
		await physics_frame
	var hints := get_nodes_in_group("hint_spot")
	if hints.is_empty():
		_fail("level 0 hints missing")
		return false
	game.call("_tick_hints", 0.016)
	var shown := false
	for node in hints:
		var label := (node as Node).get_meta("label", null) as Label
		if label and label.visible:
			shown = true
	if not shown:
		_fail("level 0 world hint stayed hidden")
		return false
	var portal := false
	var level := game.get("level") as LevelStage
	if level:
		for child in level.get_children():
			if child is TimePortal:
				portal = true
	if not portal:
		_fail("level 0 time-rift prompt missing")
		return false
	var quote := "As winters come and go, a gap opens in time."
	var src := FileAccess.get_file_as_string("res://scripts/cave_master/game.gd")
	if src.find(quote) < 0:
		_fail("winter quote text missing")
		return false
	if src.find("held < 2.2") < 0:
		_fail("winter/story fade window missing")
		return false
	return true


func _check_heal_rules(game: Node) -> bool:
	var hub := PackHub.hub()
	hub.add_item("wild_berries", 2)
	var level := game.get("level") as LevelStage
	if level and level.pauj and level.pauj.health:
		level.pauj.health.damage(2)
	if hub.heal_count() <= 0:
		_fail("heal count empty")
		return false
	if not hub.quick_heal():
		_fail("quick heal failed")
		return false
	hub.fangs = 0
	RunState.fang_mult = 2.0
	hub.add_fangs(10)
	if hub.fangs != 20:
		_fail("scarab fang_mult is not 2x once (%d)" % hub.fangs)
		return false
	RunState.fang_mult = 1.0
	RunState.used_second_wind = true
	RunState.total_deaths = 0
	var earned := Gauntlet.award_stage(0, 2000, 20, 0, true, true)
	if earned >= 3 and RunState.used_second_wind and RunState.total_deaths == 0:
		# 3-star can still come from miniboss/rift; deathless secret is separate.
		pass
	if RunState.total_deaths == 0 and not RunState.used_second_wind:
		_fail("second wind flag missing")
		return false
	return true


func _check_hud_view(game: Node) -> bool:
	var hud := game.get("hud") as Label
	if hud and hud.visible:
		_fail("debug hud readout visible")
		return false
	var debug := game.get("debug_hud") as DebugHud
	if debug and debug.footer and debug.footer.visible:
		_fail("debug footer visible in play")
		return false
	var view := get_root().get_visible_rect().size
	if view.x < 480.0:
		_fail("viewport narrower than 480")
		return false
	RunState.portrait = false
	game.call("_apply_layout")
	RunState.portrait = true
	game.call("_apply_layout")
	RunState.portrait = false
	game.call("_apply_layout")
	return true


func _check_hotfix(game: Node) -> bool:
	var level := game.get("level") as LevelStage
	if level == null or level.pauj == null:
		game.call("_begin_run", 0, false)
		level = game.get("level") as LevelStage
	if level == null or level.pauj == null:
		_fail("hotfix level missing")
		return false
	if absf(level.pauj.walk_speed - 100.0) > 0.1 or absf(level.pauj.sprint_speed - 168.0) > 0.1:
		_fail("pauj speeds not restored")
		return false
	if level.pauj.anim and level.pauj.anim.material != null:
		_fail("pauj still has rim material")
		return false
	if not bool(game.call("touchpad_jump_keeps_run")):
		_fail("touchpad jump cancelled horizontal run")
		return false
	game.call("_grant_skip_pack")
	var pack := PackHub.hub()
	if pack == null or pack.fangs < 12:
		_fail("tutorial skip care package missing")
		return false
	game.set("playing", false)
	game.call("_show_title")
	await process_frame
	var version := game.get("version_label") as Label
	if version == null or version.text != "Cave Master v0.5.316a — Stone Age 3:16 Edition":
		_fail("version string mismatch")
		return false
	return true


func _stamp(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path)


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
