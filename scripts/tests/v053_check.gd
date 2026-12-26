extends SceneTree

## v0.5.3 floor snap, rift art, HUD, inventory, and version checks.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for _boot in 8:
		await process_frame
	var packed := load("res://scenes/game.tscn") as PackedScene
	var game := packed.instantiate()
	get_root().add_child(game)
	for _i in 12:
		await process_frame
	game.set("playing", false)
	game.call("_show_title")
	await process_frame
	var version := game.get("version_label") as Label
	if version == null or version.text != "Cave Master v0.5.316a — Stone Age 3:16 Edition":
		push_error("version string mismatch")
		quit(1)
		return
	var catalog: Dictionary = PackHub.CATALOG
	var icons := DirAccess.open("res://assets/ui/inventory")
	if icons == null:
		push_error("inventory icon folder missing")
		quit(1)
		return
	icons.list_dir_begin()
	var icon_name := icons.get_next()
	var icon_count := 0
	while icon_name != "":
		if icon_name.begins_with("icon_") and icon_name.ends_with(".png"):
			icon_count += 1
			var found := false
			for item_id in catalog.keys():
				if str(catalog[item_id].get("icon", "")) == icon_name:
					found = true
					break
			if not found:
				push_error("uncatalogued icon " + icon_name)
				quit(1)
				return
		icon_name = icons.get_next()
	if icon_count < 88:
		push_error("expected 88 PDF inventory icons, found %d" % icon_count)
		quit(1)
		return
	for stage in 6:
		game.start_level(stage)
		for _j in 24:
			await physics_frame
		var level := game.get("level") as LevelStage
		if level == null or level.pauj == null:
			push_error("level %d missing" % stage)
			quit(1)
			return
		if level.pauj.camera.limit_top > -120:
			push_error("camera limit_top too low on level %d" % stage)
			quit(1)
			return
		if not level.pauj.is_on_floor():
			push_error("Pauj not grounded on level %d" % stage)
			quit(1)
			return
		var solids := 0
		var visible_solids := 0
		for child in level.get_children():
			if child is StaticBody2D:
				solids += 1
				for piece in child.get_children():
					if piece is Sprite2D and (piece as Sprite2D).visible and (piece as Sprite2D).texture:
						visible_solids += 1
						break
		if solids <= 0 or visible_solids < maxi(1, solids - 4):
			push_error("level %d missing visible floors (%d/%d)" % [stage, visible_solids, solids])
			quit(1)
			return
		for node in level.get_children():
			if node is Pickup or node is FangPickup:
				var space := level.get_world_2d().direct_space_state
				var grounded := false
				for dx in [0.0, -14.0, 14.0]:
					var from := (node as Node2D).global_position + Vector2(dx, -24)
					var to := (node as Node2D).global_position + Vector2(dx, 64)
					if not space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1)).is_empty():
						grounded = true
						break
				if not grounded:
					push_error("floating pickup on level %d at %s" % [stage, (node as Node2D).global_position])
					quit(1)
					return
	game.start_level(1)
	for _k in 20:
		await physics_frame
	var jungle := game.get("level") as LevelStage
	jungle.enter_rift("rift_pyramids", jungle.pauj.global_position)
	for _r in 16:
		await physics_frame
	if jungle.rift_room == null:
		push_error("rift room missing")
		quit(1)
		return
	var rift_art := 0
	var cameo := false
	var relic := false
	var floor_art := false
	for child in jungle.rift_room.get_children():
		if child is Sprite2D and (child as Sprite2D).texture:
			rift_art += 1
			if str((child as Sprite2D).texture.resource_path).contains("tiles_pdf") or str((child as Sprite2D).texture.resource_path).contains("wood_platform"):
				floor_art = true
		if child.name == "Cameo":
			cameo = true
		if child.get_script() and str(child.get_script().resource_path).ends_with("rift_relic.gd"):
			relic = true
	if rift_art < 2 or not cameo or not relic or not floor_art:
		push_error("rift missing art, cameo, relic, or floor")
		quit(1)
		return
	print("V053_OK")
	AudioHub.shutdown()
	game.queue_free()
	for _free in 8:
		await process_frame
	await create_timer(0.25).timeout
	quit(0)
