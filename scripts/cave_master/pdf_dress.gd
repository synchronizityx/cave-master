class_name PdfDress
extends RefCounted

## Places every staged PDF prop across the six biomes.

const MANIFEST := "res://assets/sprites/pdf_props/pdf_props_manifest.json"
const ROOT := "res://assets/sprites/"


static func dress(stage: LevelStage, index: int) -> void:
	if stage == null:
		return
	var sprites := _load_sprites()
	if sprites.is_empty():
		return
	var floor_y := _floor_y(index)
	var width := stage.level_width
	var placed := 0
	for i in sprites.size():
		var row: Dictionary = sprites[i]
		if _stage_for(row, i) != index:
			continue
		var file := str(row.get("file", ""))
		var path := ROOT + file
		if not ResourceLoader.exists(path):
			continue
		var x := 90.0 + fmod(float(placed) * 73.0 + float(index) * 41.0, maxf(width - 180.0, 200.0))
		var draw := _draw_size(row)
		stage.add_decor(path, Vector2(x, floor_y), draw, -2 if placed % 3 == 0 else -1)
		placed += 1
	EnvMech.install(stage, index, floor_y)


static func count_placed_paths() -> int:
	return _load_sprites().size()


static func _load_sprites() -> Array:
	if not FileAccess.file_exists(MANIFEST):
		return []
	var file := FileAccess.open(MANIFEST, FileAccess.READ)
	if file == null:
		return []
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return []
	var data: Dictionary = parsed
	var sprites: Variant = data.get("sprites", [])
	if typeof(sprites) != TYPE_ARRAY:
		return []
	return sprites


static func _stage_for(row: Dictionary, index: int) -> int:
	var cat := str(row.get("category", "foliage"))
	match cat:
		"foliage":
			return [0, 1, 3][index % 3]
		"fungi":
			return 1 if index % 2 == 0 else 4
		"hazard_l4", "nest":
			return 4
		"hazard_l2":
			return 2
		"tileset_l0", "prop_l0":
			return 0
		"tileset_l1":
			return 1
		"tileset_l2":
			return 2
		"tileset_l3":
			return 3
		"tileset_l4":
			return 4
		"tileset_l5", "prop_l5":
			return 5
		"bridge", "interactable":
			return [0, 1, 5][index % 3]
		"water":
			return 1
		"hazard":
			return 2 if index % 2 == 0 else 5
		_:
			return index % 6


static func _floor_y(stage: int) -> float:
	match stage:
		0, 2:
			return 220.0
		1:
			return 520.0
		_:
			return 340.0


static func _draw_size(row: Dictionary) -> Vector2:
	var w := float(row.get("width", 32))
	var h := float(row.get("height", 32))
	var fit := 28.0 / maxf(h, 1.0)
	if w * fit > 46.0:
		fit = 46.0 / maxf(w, 1.0)
	return Vector2(maxf(w * fit, 10.0), maxf(h * fit, 10.0))
