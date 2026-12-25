class_name RunState
extends RefCounted

## Loadout and story flags that survive a stage change.

static var arrows: int = 0
static var spears: int = 0
static var lava: float = 0.0
static var club_in_hand: bool = true
static var weapon: String = "club"
static var breath: String = ""
static var breath_charge: float = 0.0
static var charms: int = 0
static var shield: float = 0.0
static var feather: float = 0.0
static var level_index: int = 0
static var total_deaths: int = 0
static var deaths_toward_line: int = 0
static var last_death_line: int = -1
static var checkpoint_level: int = -1
static var checkpoint_pos: Vector2 = Vector2.ZERO
static var intro_seen: bool = false
static var cards_seen: Dictionary = {}
static var muted: bool = false
static var run_active: bool = false
static var attract: bool = false
static var combo: int = 0
static var combo_time: float = 0.0
static var portrait: bool = false
static var auto_run: bool = false
static var web_touch: bool = false
static var score: int = 0
static var winters_seen: bool = false


static func begin_run() -> void:
	arrows = 0
	spears = 0
	lava = 0.0
	club_in_hand = true
	weapon = "club"
	breath = ""
	breath_charge = 0.0
	charms = 0
	shield = 0.0
	feather = 0.0
	total_deaths = 0
	deaths_toward_line = 0
	last_death_line = -1
	checkpoint_level = -1
	checkpoint_pos = Vector2.ZERO
	intro_seen = false
	cards_seen.clear()
	combo = 0
	combo_time = 0.0
	score = 0
	winters_seen = false
	run_active = true
	var pack := pack_node()
	if pack:
		pack.reset_run()


static func pack_node() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return PackHub.hub()


static func begin_level(index: int) -> void:
	level_index = index
	club_in_hand = true
	if index == 0 and not run_active:
		begin_run()
	if index == 0:
		arrows = maxi(arrows, 0)
	else:
		arrows = maxi(arrows, 6)
		if breath_charge <= 0.0 and breath != "":
			breath_charge = 2.0


static func save_checkpoint(at: Vector2) -> void:
	checkpoint_level = level_index
	checkpoint_pos = at


static func spawn_point(fallback: Vector2) -> Vector2:
	if checkpoint_level == level_index:
		return checkpoint_pos
	return fallback


static func add_score(amount: int) -> void:
	if amount == 0 or attract:
		return
	score = maxi(score + amount, 0)


static func note_death() -> String:
	total_deaths += 1
	deaths_toward_line += 1
	if deaths_toward_line < 5:
		return ""
	deaths_toward_line = 0
	var lines := [
		"No. That is not how it went.",
		"No. I was quicker than that.",
		"I would remember dying.",
	]
	var pick := randi() % lines.size()
	if pick == last_death_line:
		pick = (pick + 1) % lines.size()
	last_death_line = pick
	return lines[pick]
