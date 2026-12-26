extends SceneTree

## Fang Shop buys, upgrades, save round-trip, stage-clear continue, and bounds.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for _boot in 8:
		await process_frame
	var packed := load("res://scenes/game.tscn") as PackedScene
	if packed == null:
		_fail("game scene failed")
		return
	var game := packed.instantiate()
	get_root().add_child(game)
	for _i in 12:
		await process_frame
	var pack := PackHub.hub()
	if pack == null:
		_fail("pack missing")
		return
	RunState.begin_run()
	pack.fangs = 40
	var before := pack.fangs
	if not pack.buy("wild_berries", 6, 1) or pack.fangs != before - 6:
		_fail("berry buy did not deduct")
		return
	pack.fangs = 3
	before = pack.fangs
	if pack.buy("primitive_axe", 40, 1) or pack.fangs != before:
		_fail("poor buy charged fangs")
		return
	for i in pack.SLOTS:
		pack.slots[i] = {"id": "gemstone", "count": 99}
	pack.fangs = 80
	before = pack.fangs
	if pack.buy("wild_berries", 8, 1) or pack.fangs != before:
		_fail("full pack charged fangs")
		return
	pack.reset_run()
	var kept := {
		"wild_berries": 6,
		"cooked_haunch": 12,
		"healing_salve": 14,
		"bone_tipped_spear": 5,
		"lava_shrunken_head": 12,
		"ice_shrunken_head": 12,
		"poison_shrunken_head": 12,
		"water_shrunken_head": 12,
		"primitive_axe": 18,
		"stone_battle_axe": 28,
		"spiked_bone_club": 32,
		"volcanic_amber_shard": 16,
		"shamans_feather_charm": 16,
	}
	for item_id in kept.keys():
		var found := false
		for offer in pack.SHOP:
			if str(offer.id) == str(item_id) and int(offer.cost) == int(kept[item_id]):
				found = true
				break
		if not found:
			_fail("missing offer %s" % item_id)
			return
	pack.fangs = 400
	RunState.arrows = 0
	if not pack.buy("flint_arrowhead_set", 8, 1) or RunState.arrows < 4:
		_fail("flint set did not add arrows")
		return
	game.call("_begin_run", 0, false)
	for _s in 16:
		await process_frame
	var level := game.get("level") as LevelStage
	if level == null or level.pauj == null:
		_fail("pauj missing")
		return
	pack.fangs = 500
	var heart := {"id": "extra_heart", "cost": 28, "tab": "charms", "upgrade": "heart"}
	if not pack.buy_offer(heart) or RunState.bonus_hearts != 1 or level.pauj.health.maximum != 6:
		_fail("first extra heart failed")
		return
	if pack.offer_cost(heart) != 56:
		_fail("second heart price is not 56")
		return
	if not pack.buy_offer(heart) or RunState.bonus_hearts != 2 or level.pauj.health.maximum != 7:
		_fail("second extra heart failed")
		return
	before = pack.fangs
	if pack.buy_offer(heart) or pack.fangs != before or RunState.bonus_hearts != 2:
		_fail("third extra heart was not refused")
		return
	var magnet := {"id": "fang_magnet", "cost": 18, "tab": "charms", "upgrade": "magnet"}
	if not pack.buy_offer(magnet) or not RunState.fang_magnet or pack.fang_pull_radius() != 128.0:
		_fail("fang magnet failed")
		return
	var wind := {"id": "second_wind", "cost": 36, "tab": "charms", "upgrade": "wind"}
	if not pack.buy_offer(wind) or not RunState.second_wind:
		_fail("second wind buy failed")
		return
	var hero := level.pauj
	var at := hero.global_position
	hero.kill(true)
	for _d in 8:
		await process_frame
	level = game.get("level") as LevelStage
	if level == null or level.pauj == null or level.pauj.health.current != 2 or RunState.second_wind:
		_fail("second wind did not revive")
		return
	if level.pauj.global_position.distance_to(at) > 8.0:
		_fail("second wind moved pauj")
		return
	RunState.fang_mult = 2.0
	RunState.fang_magnet = false
	pack.fangs = 0
	var seen := {}
	for child in level.get_children():
		if child is FangPickup:
			seen[child.get_instance_id()] = true
	level.drop_fangs(level.pauj.global_position + Vector2(180, -40), 5)
	await process_frame
	await process_frame
	var dropped := 0
	var coins: Array[FangPickup] = []
	for child in level.get_children():
		if child is FangPickup and not seen.has(child.get_instance_id()):
			var coin := child as FangPickup
			dropped += coin.amount
			coins.append(coin)
	if coins.is_empty() or dropped != 5:
		_fail("drop_fangs still multiplies")
		return
	pack.add_fangs(dropped)
	if pack.fangs != 10:
		_fail("scarab is not 2x")
		return
	for coin in coins:
		coin.queue_free()
	RunState.fang_mult = 1.0
	RunState.fang_magnet = true
	var save := SaveHub.hub()
	var had_save := save != null and save.has_save()
	var prior_save := save.read_save() if had_save else {}
	RunState.bonus_hearts = 2
	RunState.fang_magnet = true
	RunState.second_wind = true
	pack.fangs = 33
	if save == null or not save.write_save():
		_fail("save write failed")
		return
	RunState.begin_run()
	if RunState.bonus_hearts != 0 or RunState.fang_magnet or RunState.second_wind or pack.fangs != 0:
		_fail("begin_run did not clear shop upgrades")
		return
	save.apply_save(save.read_save())
	if RunState.bonus_hearts != 2 or not RunState.fang_magnet or not RunState.second_wind or pack.fangs != 33:
		_fail("save round-trip lost shop upgrades")
		return
	var old := {"stage": 1, "fangs": 4}
	save.apply_save(old)
	if RunState.bonus_hearts != 0 or RunState.fang_magnet or RunState.second_wind:
		_fail("old save did not default upgrades")
		return
	if had_save:
		save.apply_save(prior_save)
	elif save.has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveHub.SAVE_PATH))
	var ui := game.get("pack_ui") as InventoryUI
	ui.layout_for(Vector2(480, 270))
	ui.set_open(true, true)
	ui.layout_for(Vector2(480, 270))
	await process_frame
	if not _inside(ui.shop_rect(), Vector2(480, 270)):
		_fail("shop leaves 480x270")
		return
	ui.set_open(false)
	RunState.portrait = true
	ui.set_open(true, true)
	ui.layout_for(Vector2(480, 854))
	await process_frame
	if not _inside(ui.shop_rect(), Vector2(480, 854)):
		_fail("shop leaves 480x854")
		return
	ui.set_open(false)
	RunState.portrait = false
	game.set("playing", true)
	game.set("busy", false)
	RunState.attract = false
	RunState.level_index = 0
	game.call("_on_cleared")
	await create_timer(2.15).timeout
	if ui == null or not ui.open or not ui.stage_clear or not ui.continue_focus:
		_fail("stage-clear shop did not open on CONTINUE")
		return
	ui.call("_finish_stage_shop")
	for _n in 12:
		await process_frame
	if RunState.level_index != 1:
		_fail("CONTINUE did not start the next stage")
		return
	game.set("busy", false)
	RunState.attract = true
	RunState.level_index = 1
	game.call("_on_cleared")
	await create_timer(2.15).timeout
	if ui.open:
		_fail("attract opened the stage shop")
		return
	if RunState.level_index != 2:
		_fail("attract did not auto-advance")
		return
	print("FANG_SHOP_OK")
	AudioHub.shutdown()
	game.queue_free()
	for _free in 8:
		await process_frame
	await create_timer(0.25).timeout
	quit(0)


func _inside(rect: Rect2, view: Vector2) -> bool:
	return rect.position.x >= 0.0 and rect.position.y >= 0.0 and rect.end.x <= view.x + 0.5 and rect.end.y <= view.y + 0.5 and rect.size.x > 40.0 and rect.size.y > 40.0


func _fail(message: String) -> void:
	push_error(message)
	AudioHub.shutdown()
	quit(1)
