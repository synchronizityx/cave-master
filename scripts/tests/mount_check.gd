extends SceneTree

## Mount strips, shop icons, whistle catalog, and ride hooks.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for path in [
		"res://assets/sprites/mounts/mount_pterodactyl_strip.png",
		"res://assets/sprites/mounts/mount_triceratops_strip.png",
		"res://assets/sprites/mounts/mount_ostrich_strip.png",
		"res://assets/sprites/mounts/mount_whistle_icons.png",
		"res://assets/sprites/mounts/psychic_icons_strip.png",
		"res://assets/sprites/mounts/mounts_manifest.json",
	]:
		if not ResourceLoader.exists(path) and not FileAccess.file_exists(path):
			_fail("missing " + path)
			return
	var pack := PackHub.hub()
	if pack == null:
		_fail("pack missing")
		return
	if pack.SHOP_TABS.size() != 4 or str(pack.SHOP_TABS[3]) != "mounts":
		_fail("mount shop tab missing")
		return
	if pack.icon_path("mount_whistle_ptero").find("whistle_pterodactyl") < 0:
		_fail("ptero whistle icon")
		return
	if pack.offer_icon({"upgrade": "psychic_push"}).find("psychic_push") < 0:
		_fail("psychic push icon")
		return
	var packed := load("res://scenes/game.tscn") as PackedScene
	var game := packed.instantiate()
	get_root().add_child(game)
	for _i in 10:
		await process_frame
	game.call("_begin_run", 0, false)
	for _r in 16:
		await physics_frame
	var level := game.get("level") as LevelStage
	if level == null or level.pauj == null:
		_fail("pauj missing")
		return
	var found := 0
	for child in level.get_children():
		if child.has_method("board") and child.has_method("nearby"):
			found += 1
	if found < 2:
		_fail("stage 0 mounts missing")
		return
	load("res://scripts/cave_master/mount.gd").call_kind(level.pauj, "triceratops")
	await physics_frame
	if level.pauj.mount == null:
		_fail("trike board failed")
		return
	print("MOUNT_OK")
	AudioHub.shutdown()
	game.queue_free()
	for _free in 8:
		await process_frame
	await create_timer(0.25).timeout
	quit(0)


func _fail(text: String) -> void:
	push_error(text)
	quit(1)
