extends Node

## Title, six stages, theme song, silent story, and victory.

const TITLES := [
	"LEVEL 0   SUNNY SURFACE",
	"LEVEL 1   SUNKEN JUNGLE",
	"LEVEL 2   MAGMA CAVERNS",
	"LEVEL 3   PURE ICE CAVERN",
	"LEVEL 4   TOXIC HIVE",
	"LEVEL 5   ABYSSAL SANCTUM",
]
const CARDS := {
	1: "Down there, even the flowers were hungry.",
	2: "The mountain bled. It did not die of it.",
	3: "Water that stood still. I did not trust it.",
	4: "Ten thousand children. One mother. All of them home.",
	5: "He stood like a man. He waited like one. That was the worst of it.",
}
const INTRO := [
	"The sun was warm.",
	"I remember, because I was doing nothing in it.",
	"I have not done nothing so well since.",
]
const INTRO_VOICE: Array[String] = ["pro_1.ogg", "pro_2.ogg", "pro_3.ogg"]
const CARD_VOICE := {
	1: "lv1.ogg",
	2: "lv2.ogg",
	3: "lv3.ogg",
	4: "lv4.ogg",
	5: "lv5.ogg",
}
const DEATH_VOICE: Array[String] = ["dth_1.ogg", "dth_2.ogg", "dth_3.ogg"]

var level: LevelStage
var hud: Label
var banner: Label
var story: Label
var title_layer: CanvasLayer
var boss_bar: ColorRect
var boss_fill: ColorRect
var busy: bool = false
var death_token: int = 0
var playing: bool = false
var won: bool = false
var story_lock: bool = false
var hp_pips: Array[ColorRect] = []
var mute_label: Label


func _ready() -> void:
	_build_hud()
	if DisplayServer.get_name() == "headless":
		_begin_run(0)
	else:
		_show_title()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var bar := ColorRect.new()
	bar.color = Color(0.08, 0.06, 0.05, 0.72)
	bar.size = Vector2(480, 28)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(bar)
	for i in 5:
		var pip := ColorRect.new()
		pip.position = Vector2(8 + i * 10, 8)
		pip.size = Vector2(8, 8)
		pip.color = Color("d45a3a")
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(pip)
		hp_pips.append(pip)
	hud = Label.new()
	hud.position = Vector2(64, 4)
	hud.add_theme_font_size_override("font_size", 10)
	hud.add_theme_color_override("font_color", Color("f4efe4"))
	hud.add_theme_color_override("font_outline_color", Color("1a100c"))
	hud.add_theme_constant_override("outline_size", 2)
	layer.add_child(hud)
	mute_label = Label.new()
	mute_label.position = Vector2(430, 4)
	mute_label.add_theme_font_size_override("font_size", 10)
	mute_label.add_theme_color_override("font_color", Color("f4efe4"))
	layer.add_child(mute_label)
	boss_bar = ColorRect.new()
	boss_bar.position = Vector2(140, 30)
	boss_bar.size = Vector2(200, 8)
	boss_bar.color = Color(0.12, 0.08, 0.08, 0.85)
	boss_bar.visible = false
	boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(boss_bar)
	boss_fill = ColorRect.new()
	boss_fill.position = Vector2(140, 30)
	boss_fill.size = Vector2(200, 8)
	boss_fill.color = Color("c43a6a")
	boss_fill.visible = false
	boss_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(boss_fill)
	banner = Label.new()
	banner.position = Vector2(40, 110)
	banner.size = Vector2(400, 50)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_font_size_override("font_size", 14)
	banner.add_theme_color_override("font_color", Color("fff6e4"))
	banner.add_theme_color_override("font_outline_color", Color("1a100c"))
	banner.add_theme_constant_override("outline_size", 3)
	banner.visible = false
	layer.add_child(banner)
	story = Label.new()
	story.position = Vector2(36, 188)
	story.size = Vector2(408, 64)
	story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.add_theme_font_size_override("font_size", 12)
	story.add_theme_color_override("font_color", Color("fff6e4"))
	story.add_theme_color_override("font_outline_color", Color("1a100c"))
	story.add_theme_constant_override("outline_size", 3)
	story.visible = false
	layer.add_child(story)


func _show_title() -> void:
	playing = false
	won = false
	_duck_music(true)
	title_layer = CanvasLayer.new()
	title_layer.layer = 20
	add_child(title_layer)
	var bg := Sprite2D.new()
	bg.centered = false
	bg.texture = load("res://assets/environments/main_menu_bg.png")
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.scale = Vector2(0.25, 0.25)
	title_layer.add_child(bg)
	var hero := AnimatedSprite2D.new()
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.sprite_frames = _title_frames()
	hero.scale = Vector2(0.36, 0.36)
	hero.position = Vector2(145, 190)
	hero.play("idle")
	title_layer.add_child(hero)
	var fg := Sprite2D.new()
	fg.texture = load("res://assets/environments/main_menu_fg.png")
	fg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fg.centered = false
	fg.scale = Vector2(0.25, 0.25)
	title_layer.add_child(fg)
	var name_label := Label.new()
	name_label.text = "CAVE MASTER"
	name_label.position = Vector2(200, 58)
	name_label.add_theme_font_size_override("font_size", 28)
	name_label.add_theme_color_override("font_color", Color("fff4d8"))
	name_label.add_theme_color_override("font_outline_color", Color("2a1810"))
	name_label.add_theme_constant_override("outline_size", 4)
	title_layer.add_child(name_label)
	var prompt := Label.new()
	prompt.text = "Space  Start Game\n1-6  Stage Select\nA D move   Shift sprint   S duck\nJ attack   K throw   L spear   U breath\nM mute"
	prompt.position = Vector2(214, 104)
	prompt.add_theme_font_size_override("font_size", 11)
	prompt.add_theme_color_override("font_color", Color("f4efe4"))
	prompt.add_theme_color_override("font_outline_color", Color("1a100c"))
	prompt.add_theme_constant_override("outline_size", 2)
	title_layer.add_child(prompt)


func _title_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.set_animation_speed("idle", 6.0)
	frames.set_animation_loop("idle", true)
	var path := "res://assets/sprites/player/player_idle.png"
	if not ResourceLoader.exists(path):
		return frames
	var sheet := load(path) as Texture2D
	var count := maxi(int(sheet.get_width() / 660.0), 1)
	for i in count:
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(i * 660, 0, 660, 156)
		atlas.filter_clip = true
		frames.add_frame("idle", atlas)
	return frames


func _begin_run(index: int) -> void:
	playing = true
	won = false
	if index == 0:
		RunState.begin_run()
	if title_layer:
		title_layer.queue_free()
		title_layer = null
	_duck_music(false)
	start_level(index)


func start_level(index: int) -> void:
	busy = false
	banner.visible = false
	story.visible = false
	boss_bar.visible = false
	boss_fill.visible = false
	if level:
		level.queue_free()
		level = null
	RunState.begin_level(index)
	match index:
		0:
			level = Level0.new()
		1:
			level = Level1.new()
		2:
			level = Level2.new()
		3:
			level = Level3.new()
		4:
			level = Level4.new()
		_:
			level = Level5.new()
	level.cleared.connect(_on_cleared)
	level.failed.connect(_on_failed)
	if level is Level5:
		(level as Level5).boss_changed.connect(_on_boss_changed)
		(level as Level5).handprints_ready.connect(_on_handprints)
	add_child(level)
	if level.pauj:
		level.pauj.loadout_changed.connect(_refresh)
	_refresh()
	if DisplayServer.get_name() != "headless":
		await _play_stage_story(index)
	banner.text = TITLES[clampi(index, 0, TITLES.size() - 1)]
	banner.visible = true
	await get_tree().create_timer(0.8).timeout
	if not busy:
		banner.visible = false


func _play_stage_story(index: int) -> void:
	if index == 0 and not RunState.intro_seen:
		RunState.intro_seen = true
		if level and level.pauj:
			level.pauj.active = false
			if level.pauj.anim:
				level.pauj.anim.play("crouch")
		for i in INTRO.size():
			await _say(INTRO[i], INTRO_VOICE[i])
			if i < INTRO.size() - 1:
				await _pause_story(0.35)
		if level is Level0:
			(level as Level0).begin_chase_intro()
		if level and level.pauj:
			level.pauj.active = true
		return
	if CARDS.has(index) and not RunState.cards_seen.has(index):
		RunState.cards_seen[index] = true
		await _say(str(CARDS[index]), str(CARD_VOICE[index]))


func _say(text: String, voice_file: String = "") -> void:
	story_lock = true
	_duck_music(true)
	story.text = text
	story.visible = true
	if voice_file != "":
		AudioHub.play_voice(voice_file)
	await get_tree().process_frame
	while story_lock:
		if _any_skip():
			story_lock = false
			break
		if voice_file != "" and not AudioHub.voice_playing():
			story_lock = false
			break
		await get_tree().process_frame
	AudioHub.stop_voice()
	story.visible = false
	_duck_music(false)


func _pause_story(seconds: float) -> void:
	var held := 0.0
	while held < seconds:
		if _any_skip():
			return
		await get_tree().process_frame
		held += get_process_delta_time()


func _any_skip() -> bool:
	return Input.is_action_just_pressed("skip") or Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("mute")


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("mute"):
		RunState.muted = not RunState.muted
		AudioHub.set_muted(RunState.muted)
	mute_label.text = "MUTE" if RunState.muted else ""
	mute_label.visible = playing or title_layer != null
	if won:
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("restart"):
			_show_title()
			if level:
				level.queue_free()
				level = null
		return
	if not playing:
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("attack"):
			_begin_run(0)
			return
		for i in 6:
			if Input.is_physical_key_pressed(KEY_1 + i):
				_begin_run(i)
				return
		return
	if Input.is_action_just_pressed("restart") and not busy:
		start_level(RunState.level_index)
	_refresh()


func _refresh() -> void:
	var weapon := RunState.weapon.to_upper()
	var breath := "NONE"
	if RunState.breath != "":
		breath = "%s %.0f" % [RunState.breath.to_upper(), ceil(RunState.breath_charge)]
	var hp := 0
	if level and level.pauj and level.pauj.health:
		hp = level.pauj.health.current
	for i in hp_pips.size():
		hp_pips[i].color = Color("d45a3a") if i < hp else Color("3a2a24")
		hp_pips[i].visible = playing and not won
	hud.visible = playing and not won
	if not playing:
		return
	hud.text = "S%d  %s  %s  CHARMS %d  DEATHS %d" % [RunState.level_index, weapon, breath, RunState.charms, RunState.total_deaths]


func _on_boss_changed(current: int, maximum: int) -> void:
	boss_bar.visible = true
	boss_fill.visible = true
	var ratio := 0.0 if maximum <= 0 else float(current) / float(maximum)
	boss_fill.size.x = 200.0 * ratio


func _on_failed() -> void:
	if busy:
		return
	busy = true
	if level and level.pauj:
		level.pauj.active = false
	call_deferred("_restart_after_death")


func _restart_after_death() -> void:
	var line := RunState.note_death()
	start_level(RunState.level_index)
	if line != "":
		_play_death_line(line)


func _on_handprints() -> void:
	if busy:
		return
	busy = true
	if level and level.pauj:
		level.pauj.active = false
	story_lock = true
	_duck_music(true)
	var held := 0.0
	await get_tree().process_frame
	while story_lock and held < 3.2:
		if _any_skip():
			break
		await get_tree().process_frame
		held += get_process_delta_time()
	story_lock = false
	_duck_music(false)
	if level is Level5:
		(level as Level5).finish_reveal()


func _on_cleared() -> void:
	if level is Level5 and not (level as Level5).reveal_done:
		return
	if busy and not (level is Level5):
		return
	busy = true
	if level and level.pauj:
		level.pauj.active = false
	if RunState.level_index >= 5:
		won = true
		playing = false
		boss_bar.visible = false
		boss_fill.visible = false
		if RunState.total_deaths == 0:
			await _say("Master? I was lost most of the time.", "sec_1.ogg")
		banner.text = "The sanctum is quiet.\nSpace to play again"
		banner.visible = true
		_duck_music(true)
		return
	banner.text = "The cave mouth opens.\nNext stage"
	banner.visible = true
	await get_tree().create_timer(1.0).timeout
	start_level(RunState.level_index + 1)


func _play_death_line(line: String) -> void:
	death_token += 1
	var token := death_token
	await get_tree().create_timer(0.25).timeout
	if token != death_token:
		return
	var voice_file: String = DEATH_VOICE[clampi(RunState.last_death_line, 0, DEATH_VOICE.size() - 1)]
	story.text = line
	story.visible = true
	AudioHub.play_voice(voice_file)
	await get_tree().process_frame
	while token == death_token and AudioHub.voice_playing():
		if _any_skip():
			break
		await get_tree().process_frame
	if token != death_token:
		return
	AudioHub.stop_voice()
	story.visible = false


func _duck_music(down: bool) -> void:
	AudioHub.duck_story(down)
