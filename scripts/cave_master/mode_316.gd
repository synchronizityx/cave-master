class_name Mode316
extends RefCounted

## Holiday 316 Mode. Default ON. Real Signs default OFF.

const DIR := "res://assets/sprites/mode_316/"
const CLEAN_SIGNS: Array[String] = [
	"crowd_sign_316.png",
	"crowd_sign_smash.png",
	"crowd_sign_what.png",
	"crowd_sign_ugh.png",
	"crowd_sign_bonk.png",
	"crowd_sign_mammoth.png",
	"crowd_sign_dgx.png",
]
const SPICY_SIGNS: Array[String] = [
	"crowd_sign_316.png",
	"crowd_sign_smash.png",
	"crowd_sign_what.png",
	"crowd_sign_69.png",
	"crowd_sign_420.png",
	"crowd_sign_187.png",
	"crowd_sign_dgx.png",
]
const MOVES: Array[String] = [
	"clothesline",
	"chair",
	"table",
	"stunner",
	"elbow",
	"beer",
]
const ANN := {
	"intro": "ann_intro.ogg",
	"chair": "ann_chair.ogg",
	"table": "ann_table.ogg",
	"stunner": "ann_stunner.ogg",
	"elbow": "ann_elbow.ogg",
	"beer": "ann_beer.ogg",
	"crowd": "ann_crowd.ogg",
	"mammoth": "ann_mammoth.ogg",
}

static var enabled: bool = true
static var real_signs: bool = false
static var layout_mode: String = "pc"
static var combo_step: int = 0
static var sign_order: Array[String] = []
static var boot_done: bool = false
static var ann_cool: float = 0.0
static var vine_voiced: bool = false
static var ice_hinted: bool = false
static var yellow_line: int = 0
static var psychic_push: bool = false
static var psychic_glide: bool = false
static var psychic_pull: bool = false
static var psychic_live: float = 0.0


static func boot() -> void:
	if boot_done:
		return
	boot_done = true
	_shuffle_signs()


static func _shuffle_signs() -> void:
	sign_order = CLEAN_SIGNS.duplicate() if not real_signs else SPICY_SIGNS.duplicate()
	sign_order.shuffle()


static func set_enabled(on: bool) -> void:
	enabled = on
	Gauntlet.save()


static func set_real_signs(on: bool) -> void:
	real_signs = on
	_shuffle_signs()
	Gauntlet.save()


static func set_layout(mode: String) -> void:
	layout_mode = mode
	Gauntlet.save()


static func active_signs() -> Array[String]:
	if sign_order.is_empty():
		_shuffle_signs()
	return sign_order


static func next_move() -> String:
	var move := MOVES[combo_step % MOVES.size()]
	combo_step = (combo_step + 1) % MOVES.size()
	return move


static func play_announcer(key: String) -> void:
	if not enabled:
		return
	if ann_cool > 0.0:
		return
	var file := str(ANN.get(key, ""))
	if file == "":
		return
	ann_cool = 1.6
	AudioHub.play_announcer(file)


static func tick(delta: float) -> void:
	if ann_cool > 0.0:
		ann_cool = maxf(ann_cool - delta, 0.0)
	if psychic_live > 0.0:
		psychic_live = maxf(psychic_live - delta, 0.0)


static func snowy(stage: int) -> bool:
	return stage == 3 or Gauntlet.christmas_today()


static func pop_crowd(host: Node, at: Vector2) -> void:
	if not enabled or host == null:
		return
	play_announcer("crowd")
	var signs := active_signs()
	for i in 4:
		var body := Polygon2D.new()
		body.color = Color(0.08, 0.06, 0.05, 0.82)
		body.polygon = PackedVector2Array([Vector2(-5, -18), Vector2(5, -18), Vector2(6, 0), Vector2(-6, 0)])
		body.position = at + Vector2(-65.0 + float(i) * 36.0, 22.0)
		body.z_index = 7
		host.add_child(body)
		var fan := Sprite2D.new()
		var sign_name := signs[i % signs.size()]
		fan.texture = load(DIR + sign_name)
		if fan.texture:
			var tex := fan.texture.get_size()
			if tex.y > 0.0:
				fan.scale = Vector2(28.0 / tex.y, 28.0 / tex.y)
		fan.position = at + Vector2(-70.0 + float(i) * 36.0, 18.0)
		fan.z_index = 8
		fan.modulate = Color(1, 1, 1, 0.95)
		host.add_child(fan)
		var tween := host.create_tween()
		tween.tween_property(fan, "position:y", fan.position.y - 16.0, 0.18)
		tween.tween_interval(0.7)
		tween.tween_property(fan, "modulate:a", 0.0, 0.25)
		tween.parallel().tween_property(body, "modulate:a", 0.0, 0.95)
		tween.tween_callback(func() -> void:
			if is_instance_valid(fan):
				fan.queue_free()
			if is_instance_valid(body):
				body.queue_free()
		)


static func yellow_snow(host: Node, at: Vector2) -> void:
	if not enabled or host == null:
		return
	if not snowy(RunState.level_index) and not (host is MammothMatch):
		return
	var splash := Sprite2D.new()
	splash.texture = load(DIR + "yellow_snow_splash.png")
	if splash.texture:
		var tex := splash.texture.get_size()
		if tex.x > 0.0:
			splash.scale = Vector2(36.0 / tex.x, 22.0 / tex.y)
	splash.position = at
	splash.z_index = 6
	host.add_child(splash)
	var patch := Sprite2D.new()
	patch.texture = load(DIR + "yellow_snow_patch.png")
	if patch.texture:
		var ptex := patch.texture.get_size()
		if ptex.x > 0.0:
			patch.scale = Vector2(42.0 / ptex.x, 14.0 / ptex.y)
	patch.position = at + Vector2(0, 8)
	patch.z_index = 2
	host.add_child(patch)
	var gag := Label.new()
	gag.text = "Relax—it's spilled brew." if yellow_line % 2 == 0 else "Don't eat the 3:16 snow."
	yellow_line += 1
	gag.position = at + Vector2(-70, -36)
	gag.size = Vector2(160, 16)
	gag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(gag, 8, true)
	gag.add_theme_color_override("font_color", Color("fff4d8"))
	host.add_child(gag)
	var tween := host.create_tween()
	tween.tween_interval(1.4)
	tween.tween_property(splash, "modulate:a", 0.0, 0.3)
	tween.parallel().tween_property(gag, "modulate:a", 0.0, 0.3)
	tween.tween_callback(func() -> void:
		if is_instance_valid(splash):
			splash.queue_free()
		if is_instance_valid(gag):
			gag.queue_free()
	)


static var _wrestler_cache: SpriteFrames


static func apply_hero(hero: Pauj) -> void:
	if hero == null or hero.anim == null:
		return
	if enabled:
		var wrestler := _cached_wrestler()
		if hero.anim.sprite_frames != wrestler:
			hero.anim.sprite_frames = wrestler
		hero.anim.scale = Vector2(0.22, 0.22)
		hero.anim.position = Vector2(0, -28)
	else:
		var classic := hero.classic_frames()
		if hero.anim.sprite_frames != classic:
			hero.anim.sprite_frames = classic
		hero.anim.scale = Vector2(hero.art_scale, hero.art_scale)
		hero.anim.position = Vector2(0, -((hero.CELL.y * 0.5) - 4.0) * hero.art_scale)
	if hero.anim.sprite_frames and hero.anim.sprite_frames.has_animation("idle"):
		hero.anim.play("idle")
	hero.anim.material = null


static func _cached_wrestler() -> SpriteFrames:
	if _wrestler_cache == null:
		_wrestler_cache = _wrestler_frames()
	return _wrestler_cache


static func _wrestler_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	_still(frames, "idle", "wrestler_316_stance.png", 1.0, true)
	_still(frames, "run", "wrestler_316_run.png", 8.0, true)
	_still(frames, "crouch", "wrestler_316_crouch.png", 1.0, false)
	_still(frames, "jump", "wrestler_316_stance.png", 1.0, false)
	_still(frames, "fall", "wrestler_316_run.png", 1.0, false)
	_still(frames, "land", "wrestler_316_crouch.png", 1.0, false)
	_still(frames, "attack", "wrestler_316_chair_swing.png", 10.0, false)
	_still(frames, "throw", "wrestler_316_chair_swing.png", 8.0, false)
	_still(frames, "hurt", "wrestler_316_crouch.png", 1.0, false)
	_still(frames, "death", "wrestler_316_crouch.png", 1.0, false)
	_still(frames, "knockback", "wrestler_316_crouch.png", 1.0, false)
	_still(frames, "climb", "wrestler_316_stance.png", 6.0, true)
	_still(frames, "slide", "wrestler_316_run.png", 8.0, true)
	_still(frames, "plunge", "wrestler_316_dive.png", 10.0, false)
	_still(frames, "somersault", "wrestler_316_dive.png", 10.0, true)
	_still(frames, "fire_breath", "wrestler_316_stance.png", 6.0, true)
	_still(frames, "beer", "wrestler_316_beer_toast.png", 6.0, false)
	_still(frames, "dive", "wrestler_316_dive.png", 10.0, false)
	_still(frames, "chair", "wrestler_316_chair_swing.png", 10.0, false)
	return frames


static func _still(frames: SpriteFrames, anim_name: String, file_name: String, fps: float, loop: bool) -> void:
	var path := DIR + file_name
	if not ResourceLoader.exists(path):
		return
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)
	frames.add_frame(anim_name, load(path))


static func spawn_prop(host: Node, file_name: String, at: Vector2, draw: Vector2) -> Sprite2D:
	var art := Sprite2D.new()
	art.texture = load(DIR + file_name)
	if art.texture:
		var tex := art.texture.get_size()
		if tex.x > 0.0 and tex.y > 0.0:
			art.scale = Vector2(draw.x / tex.x, draw.y / tex.y)
	art.position = at
	art.z_index = 4
	host.add_child(art)
	return art


static func psychic_ready() -> bool:
	Gauntlet.boot()
	return psychic_kind() != ""


static func psychic_kind() -> String:
	Gauntlet.boot()
	if psychic_push:
		return "push"
	if psychic_glide:
		return "glide"
	if psychic_pull:
		return "pull"
	if Gauntlet.prestige_level >= 15 or Gauntlet.unlocked_stage >= 2:
		return "push"
	if Gauntlet.unlocked_stage >= 3:
		return "glide"
	if Gauntlet.unlocked_stage >= 4:
		return "pull"
	return ""
