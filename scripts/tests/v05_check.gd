extends SceneTree

## Save round-trip, high-score persistence, and new asset presence.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for _boot in 8:
		await process_frame
	if not _assets_ready():
		quit(1)
		return
	var save := SaveHub.hub()
	if save == null:
		push_error("save hub missing")
		quit(1)
		return
	RunState.begin_run()
	RunState.score = 2222
	RunState.level_index = 2
	PackHub.hub().add_fangs(17)
	PackHub.hub().add_item("wild_berries", 3)
	save.last_death_level = 2
	if not save.write_save():
		push_error("save write failed")
		quit(1)
		return
	var data := save.read_save()
	if int(data.get("score", 0)) != 2222 or int(data.get("fangs", 0)) < 17:
		push_error("save payload mismatch")
		quit(1)
		return
	RunState.score = 0
	PackHub.hub().reset_run()
	var stage := save.apply_save(save.read_save())
	if stage != 2 or RunState.score != 2222 or PackHub.hub().fangs < 17:
		push_error("save restore failed stage=%d score=%d fangs=%d" % [stage, RunState.score, PackHub.hub().fangs])
		quit(1)
		return
	var rows := save.load_scores()
	if rows.is_empty() or int(rows[0].get("score", 0)) < 500:
		push_error("default high scores missing")
		quit(1)
		return
	save.insert_score("JON", 9000)
	var again := save.load_scores()
	if str(again[0].get("initials", "")) != "JON" or int(again[0].get("score", 0)) != 9000:
		push_error("high score insert failed")
		quit(1)
		return
	print("V05_OK")
	AudioHub.shutdown()
	await create_timer(0.25).timeout
	quit(0)


func _assets_ready() -> bool:
	var files := [
		"res://assets/sprites/minibosses/giant_lilypad_trap.png",
		"res://assets/sprites/minibosses/magma_goliath.png",
		"res://assets/sprites/minibosses/frost_wight_shaman.png",
		"res://assets/sprites/minibosses/yeti_brute.png",
		"res://assets/sprites/minibosses/brood_mother_scavenger.png",
		"res://assets/sprites/minibosses/shadow_beast.png",
		"res://assets/sprites/minibosses/reptoid_master_lance.png",
		"res://assets/sprites/enemies/raptor.png",
		"res://assets/sprites/enemies/pterodactyl.png",
		"res://assets/sprites/enemies/jungle_spider.png",
		"res://assets/sprites/enemies/spitting_mudskipper.png",
		"res://assets/sprites/enemies/fire_salamander.png",
		"res://assets/sprites/enemies/obsidian_imp.png",
		"res://assets/sprites/enemies/magma_crawler.png",
		"res://assets/sprites/enemies/fire_elemental.png",
		"res://assets/sprites/enemies/frost_spider.png",
		"res://assets/sprites/enemies/frost_leech_slug.png",
		"res://assets/sprites/enemies/ice_worm.png",
		"res://assets/sprites/enemies/acid_ant_soldier.png",
		"res://assets/sprites/enemies/swarming_wasp.png",
		"res://assets/sprites/enemies/toxic_spitter_beetle.png",
		"res://assets/sprites/enemies/insectoid_drone.png",
		"res://assets/sprites/enemies/abyssal_crawler.png",
		"res://assets/sprites/fauna/toxic_larva.png",
		"res://assets/sprites/fauna/cave_caterpillar.png",
		"res://assets/sprites/fauna/giant_snail_shell.png",
		"res://assets/sprites/fauna/small_raptor_compie.png",
		"res://assets/sprites/fauna/spectral_serpent.png",
		"res://assets/sprites/fauna/acid_worker_ant.png",
		"res://assets/sprites/characters/pauj_hero_portrait.png",
		"res://assets/sprites/characters/reptoid_overlord_portrait.png",
		"res://assets/environments/extras/sanctum_prophecy_mural.png",
		"res://assets/environments/extras/hero_magma_keyart.png",
		"res://assets/environments/extras/lava_chasm_cutscene.png",
		"res://assets/ui/quote_winters_card.png",
		"res://assets/audio/voice/quote_winters.ogg",
		"res://assets/audio/music/bgm_level0.ogg",
		"res://assets/audio/music/bgm_level5.ogg",
		"res://assets/audio/sfx/ui_save_game.ogg",
		"res://assets/audio/sfx/highscore_fanfare.ogg",
		"res://assets/audio/sfx/fang_coin_pickup.ogg",
		"res://assets/audio/sfx/skid_slide.ogg",
	]
	for path in files:
		if not ResourceLoader.exists(path):
			push_error("missing %s" % path)
			return false
	return true
