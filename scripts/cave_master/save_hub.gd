class_name SaveHub
extends Node

## Persistent run save and arcade high scores. user:// works on PC and Web.

const SAVE_PATH := "user://savegame.json"
const SCORE_PATH := "user://highscores.json"
const DEFAULT_SCORES := [
	{"initials": "PAU", "score": 1500},
	{"initials": "REX", "score": 1000},
	{"initials": "EGG", "score": 500},
]

var last_death_level: int = 0


static func hub() -> SaveHub:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("Save") as SaveHub


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func write_save() -> bool:
	var pack := PackHub.hub()
	var data := {
		"stage": RunState.level_index,
		"last_death_level": last_death_level if last_death_level >= 0 else RunState.level_index,
		"fangs": pack.fangs if pack else 0,
		"bonus_hearts": RunState.bonus_hearts,
		"fang_magnet": RunState.fang_magnet,
		"second_wind": RunState.second_wind,
		"score": RunState.score,
		"slots": pack.slots.duplicate(true) if pack else [],
		"selected": pack.selected if pack else 0,
		"weapon": RunState.weapon,
		"breath": RunState.breath,
		"breath_charge": RunState.breath_charge,
		"charms": RunState.charms,
		"arrows": RunState.arrows,
		"spears": RunState.spears,
		"lava": RunState.lava,
		"shield": RunState.shield,
		"feather": RunState.feather,
		"deaths": RunState.total_deaths,
		"checkpoint_level": RunState.checkpoint_level,
		"checkpoint_x": RunState.checkpoint_pos.x,
		"checkpoint_y": RunState.checkpoint_pos.y,
		"intro_seen": RunState.intro_seen,
		"cards_seen": RunState.cards_seen.duplicate(),
		"club_in_hand": RunState.club_in_hand,
		"winters_seen": RunState.winters_seen,
		"rifts_found": RunState.rifts_found.duplicate(),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	return true


func read_save() -> Dictionary:
	if not has_save():
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


func apply_save(data: Dictionary) -> int:
	if data.is_empty():
		return 0
	RunState.begin_run()
	RunState.weapon = str(data.get("weapon", "club"))
	RunState.breath = str(data.get("breath", ""))
	RunState.breath_charge = float(data.get("breath_charge", 0.0))
	RunState.charms = int(data.get("charms", 0))
	RunState.arrows = int(data.get("arrows", 0))
	RunState.spears = int(data.get("spears", 0))
	RunState.lava = float(data.get("lava", 0.0))
	RunState.shield = float(data.get("shield", 0.0))
	RunState.feather = float(data.get("feather", 0.0))
	RunState.total_deaths = int(data.get("deaths", 0))
	RunState.checkpoint_level = int(data.get("checkpoint_level", -1))
	RunState.checkpoint_pos = Vector2(float(data.get("checkpoint_x", 0.0)), float(data.get("checkpoint_y", 0.0)))
	RunState.intro_seen = bool(data.get("intro_seen", true))
	RunState.score = int(data.get("score", 0))
	RunState.club_in_hand = bool(data.get("club_in_hand", true))
	RunState.winters_seen = bool(data.get("winters_seen", false))
	var rifts: Variant = data.get("rifts_found", {})
	if typeof(rifts) == TYPE_DICTIONARY:
		RunState.rifts_found = rifts
	var cards: Variant = data.get("cards_seen", {})
	if typeof(cards) == TYPE_DICTIONARY:
		RunState.cards_seen = cards
	var pack := PackHub.hub()
	RunState.bonus_hearts = int(data.get("bonus_hearts", 0))
	RunState.fang_magnet = bool(data.get("fang_magnet", false))
	RunState.second_wind = bool(data.get("second_wind", false))
	if pack:
		pack.fangs = int(data.get("fangs", 0))
		pack.selected = int(data.get("selected", 0))
		var slots: Variant = data.get("slots", [])
		if typeof(slots) == TYPE_ARRAY and slots.size() == pack.SLOTS:
			pack.slots.clear()
			for slot in slots:
				if typeof(slot) == TYPE_DICTIONARY:
					pack.slots.append({"id": str(slot.get("id", "")), "count": int(slot.get("count", 0))})
				else:
					pack.slots.append({"id": "", "count": 0})
		pack.changed.emit()
	last_death_level = int(data.get("last_death_level", data.get("stage", 0)))
	var resume := int(data.get("last_death_level", data.get("stage", 0)))
	if resume < 0:
		resume = int(data.get("stage", 0))
	return clampi(resume, 0, 5)


func note_death_level(level: int) -> void:
	last_death_level = level
	if has_save():
		var data := read_save()
		data["last_death_level"] = level
		data["stage"] = level
		data["deaths"] = RunState.total_deaths
		data["score"] = RunState.score
		var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if file:
			file.store_string(JSON.stringify(data))


func load_scores() -> Array:
	if not FileAccess.file_exists(SCORE_PATH):
		_write_scores(DEFAULT_SCORES.duplicate(true))
		return DEFAULT_SCORES.duplicate(true)
	var file := FileAccess.open(SCORE_PATH, FileAccess.READ)
	if file == null:
		return DEFAULT_SCORES.duplicate(true)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_ARRAY or parsed.is_empty():
		return DEFAULT_SCORES.duplicate(true)
	var rows: Array = parsed
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("score", 0)) > int(b.get("score", 0))
	)
	return rows


func qualifies(score: int) -> bool:
	if score <= 0:
		return false
	var rows := load_scores()
	if rows.size() < 10:
		return true
	var last: Dictionary = rows[rows.size() - 1]
	return score > int(last.get("score", 0))


func insert_score(initials: String, score: int) -> Array:
	var rows := load_scores()
	rows.append({"initials": initials.substr(0, 3).to_upper(), "score": score})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("score", 0)) > int(b.get("score", 0))
	)
	if rows.size() > 10:
		rows.resize(10)
	_write_scores(rows)
	return rows


func _write_scores(rows: Array) -> void:
	var file := FileAccess.open(SCORE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(rows))
