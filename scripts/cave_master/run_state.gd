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
static var rifts_found: Dictionary = {}
static var rift_find_played: bool = false
static var rift_all_played: bool = false
static var in_rift: bool = false
static var rift_peace: bool = false
static var using_gamepad: bool = false
static var fang_mult: float = 1.0
static var bonus_hearts: int = 0
static var fang_magnet: bool = false
static var second_wind: bool = false
static var used_second_wind: bool = false
static var god_mode: bool = false
## Blood and gore stays on until a later version adds a player toggle.
static var gore: bool = true
static var score_mult: float = 1.0
static var ronin: float = 0.0
static var overclock: float = 0.0
static var silicon: int = 0
static var reveal_secrets: bool = false
const RIFT_ALL_THRESHOLD := 5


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
	rifts_found.clear()
	rift_find_played = false
	rift_all_played = false
	in_rift = false
	rift_peace = false
	fang_mult = 1.0
	bonus_hearts = 0
	fang_magnet = false
	second_wind = false
	used_second_wind = false
	score_mult = 1.0
	ronin = 0.0
	overclock = 0.0
	silicon = 0
	reveal_secrets = false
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


static func combo_mult() -> int:
	if combo >= 5:
		return 5
	if combo >= 3:
		return 3
	if combo >= 2:
		return 2
	return 1


static func add_score(amount: int) -> void:
	if amount == 0:
		return
	score = maxi(score + int(round(float(amount) * score_mult)), 0)


static func add_combo_score(amount: int) -> void:
	add_score(amount * combo_mult())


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
