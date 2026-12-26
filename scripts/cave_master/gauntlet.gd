class_name Gauntlet
extends RefCounted

## Persistent stars, prestige, and cosmetic skins. Never changes weapon stats.

const PATH := "user://gauntlet.json"
const ACTS := [
	[2130.0, 4270.0],
	[2270.0, 4530.0],
	[2400.0, 4800.0],
	[2400.0, 4800.0],
	[2530.0, 5070.0],
	[1870.0, 3730.0],
]
const SKINS := [
	{"id": "plain", "name": "Cave Stone", "level": 1, "tint": Color(1, 1, 1), "gleam": 0.0},
	{"id": "bone_gold", "name": "Bone-Gold", "level": 4, "tint": Color(1.15, 0.98, 0.62), "gleam": 0.25},
	{"id": "magma", "name": "Magma-Forged", "level": 8, "tint": Color(1.2, 0.55, 0.28), "gleam": 0.35},
	{"id": "frost", "name": "Frost-Crystal", "level": 12, "tint": Color(0.7, 0.9, 1.2), "gleam": 0.3},
	{"id": "jade", "name": "Jade-Venom", "level": 16, "tint": Color(0.55, 1.1, 0.55), "gleam": 0.28},
	{"id": "solar", "name": "Solar-Bronze", "level": 22, "tint": Color(1.2, 0.82, 0.4), "gleam": 0.4},
	{"id": "abyss", "name": "Abyssal-Void", "level": 28, "tint": Color(0.55, 0.45, 0.85), "gleam": 0.45},
	{"id": "ivory", "name": "Ivory Relic", "level": 34, "tint": Color(1.15, 1.1, 0.95), "gleam": 0.32},
	{"id": "storm", "name": "Storm Glass", "level": 40, "tint": Color(0.65, 0.8, 1.25), "gleam": 0.5},
	{"id": "sovereign", "name": "Sovereign Bronze", "level": 50, "tint": Color(1.25, 0.9, 0.45), "gleam": 0.6},
]

static var stars: Array[int] = [0, 0, 0, 0, 0, 0]
static var best: Array[int] = [0, 0, 0, 0, 0, 0]
static var unlocked_stage: int = 0
static var prestige_xp: int = 0
static var prestige_level: int = 1
static var skin: String = "plain"
static var unlock_all_skins: bool = false
static var god_mode: bool = false
static var ez_mode: bool = false
static var loaded: bool = false
static var rim_mat: ShaderMaterial


static func boot() -> void:
	if loaded:
		return
	loaded = true
	if not FileAccess.file_exists(PATH):
		prestige_level = 15
		Mode316.enabled = true
		Mode316.real_signs = false
		Mode316.layout_mode = "pc"
		ez_mode = false
		Mode316.boot()
		save()
		return
	var file := FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed
	_read_ints(data.get("stars", []), stars)
	_read_ints(data.get("best", []), best)
	unlocked_stage = clampi(int(data.get("unlocked_stage", 0)), 0, 5)
	prestige_xp = maxi(int(data.get("prestige_xp", 0)), 0)
	prestige_level = clampi(int(data.get("prestige_level", 1)), 1, 50)
	skin = str(data.get("skin", "plain"))
	unlock_all_skins = bool(data.get("unlock_all_skins", false))
	Mode316.enabled = bool(data.get("mode_316", true))
	Mode316.real_signs = bool(data.get("real_signs", false))
	Mode316.layout_mode = str(data.get("layout_mode", "pc"))
	Mode316.psychic_push = bool(data.get("psychic_push", false))
	Mode316.psychic_glide = bool(data.get("psychic_glide", false))
	Mode316.psychic_pull = bool(data.get("psychic_pull", false))
	ez_mode = bool(data.get("ez_mode", false))
	Mode316.boot()


static func save() -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({
		"stars": stars,
		"best": best,
		"unlocked_stage": unlocked_stage,
		"prestige_xp": prestige_xp,
		"prestige_level": prestige_level,
		"skin": skin,
		"unlock_all_skins": unlock_all_skins,
		"mode_316": Mode316.enabled,
		"real_signs": Mode316.real_signs,
		"layout_mode": Mode316.layout_mode,
		"psychic_push": Mode316.psychic_push,
		"psychic_glide": Mode316.psychic_glide,
		"psychic_pull": Mode316.psychic_pull,
		"ez_mode": ez_mode,
	}))


static func set_ez_mode(on: bool) -> void:
	ez_mode = on
	save()


static func act_bounds(stage: int) -> Array:
	return ACTS[clampi(stage, 0, 5)]


static func act_of(stage: int, x: float) -> int:
	var bounds: Array = act_bounds(stage)
	if x >= float(bounds[1]):
		return 3
	if x >= float(bounds[0]):
		return 2
	return 1


static func award_stage(stage: int, score: int, fangs: int, deaths: int, miniboss: bool, rift: bool) -> int:
	boot()
	stage = clampi(stage, 0, 5)
	var earned := 1
	if score >= 800 + stage * 400 or fangs >= 12 + stage * 4:
		earned = 2
	var deathless := deaths <= 0 and not RunState.used_second_wind
	if earned >= 2 and (deathless or miniboss or rift) and score >= 1200 + stage * 500:
		earned = 3
	stars[stage] = maxi(stars[stage], earned)
	best[stage] = maxi(best[stage], score)
	unlocked_stage = maxi(unlocked_stage, mini(stage + 1, 5))
	add_xp(40 + earned * 25 + (20 if miniboss else 0))
	save()
	return earned


static func add_xp(amount: int) -> void:
	boot()
	if amount <= 0:
		return
	prestige_xp += amount
	while prestige_level < 50 and prestige_xp >= prestige_level * 80:
		prestige_xp -= prestige_level * 80
		prestige_level += 1
	save()


static func set_prestige(level: int) -> void:
	boot()
	prestige_level = clampi(level, 1, 50)
	prestige_xp = 0
	save()


static func skin_open(id: String) -> bool:
	boot()
	for row in SKINS:
		if str(row.id) == id:
			return true
	return false


static func set_skin(id: String) -> bool:
	if not skin_open(id):
		return false
	skin = id
	save()
	return true


static func skin_tint() -> Color:
	boot()
	for row in SKINS:
		if str(row.id) == skin:
			return row.tint
	return Color.WHITE


static func set_stars(stage: int, value: int) -> void:
	boot()
	stars[clampi(stage, 0, 5)] = clampi(value, 0, 3)
	save()


static func unlock_all_stages() -> void:
	boot()
	unlocked_stage = 5
	save()


static func reset_stars() -> void:
	boot()
	stars = [0, 0, 0, 0, 0, 0]
	best = [0, 0, 0, 0, 0, 0]
	unlocked_stage = 0
	save()


static func christmas_today(date: Dictionary = {}) -> bool:
	if date.is_empty():
		date = Time.get_date_dict_from_system()
	return int(date.get("month", 0)) == 12 and int(date.get("day", 0)) >= 15 and int(date.get("day", 0)) <= 31


static func rim_material() -> ShaderMaterial:
	if rim_mat != null:
		return rim_mat
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * 1.4;
	float a = texture(TEXTURE, UV + vec2(px.x, 0.0)).a;
	a = max(a, texture(TEXTURE, UV - vec2(px.x, 0.0)).a);
	a = max(a, texture(TEXTURE, UV + vec2(0.0, px.y)).a);
	a = max(a, texture(TEXTURE, UV - vec2(0.0, px.y)).a);
	if (tex.a < 0.1 && a > 0.1) {
		tex = vec4(1.0, 0.92, 0.7, 0.85);
	}
	COLOR = tex;
}
"""
	rim_mat = ShaderMaterial.new()
	rim_mat.shader = shader
	return rim_mat


static func _read_ints(raw: Variant, dest: Array[int]) -> void:
	if typeof(raw) != TYPE_ARRAY:
		return
	for i in mini(dest.size(), raw.size()):
		dest[i] = int(raw[i])
