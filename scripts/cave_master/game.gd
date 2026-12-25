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
var demo_label: Label
var touch_pad: TouchPad
var attract_bot: AttractBot
var idle_time: float = 0.0
var human_lock: float = 0.0
var pack_ui: InventoryUI
var fang_icon: TextureRect
var fang_label: Label
var fang_pop: Label
var toast_label: Label
var hotbar_icons: Array[TextureRect] = []
var hotbar_slots: Array[TextureRect] = []
var hot_index: int = 0
var hud_layer: CanvasLayer
var hud_bar: ColorRect
var layout_button: Button


func _ready() -> void:
	_build_hud()
	touch_pad = TouchPad.new()
	touch_pad.layout_toggled.connect(_toggle_layout)
	add_child(touch_pad)
	attract_bot = AttractBot.new()
	add_child(attract_bot)
	pack_ui = InventoryUI.new()
	add_child(pack_ui)
	PackHub.hub().fangs_gained.connect(_on_fangs_gained)
	PackHub.hub().toast.connect(_on_toast)
	PackHub.hub().changed.connect(_refresh_hotbar)
	_fit_display()
	if DisplayServer.get_name() == "headless":
		_begin_run(0)
	else:
		_show_title()


func _fit_display() -> void:
	if _web_or_mobile():
		RunState.portrait = true
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR)
		_sync_web_layout()
	else:
		RunState.portrait = false


func _web_or_mobile() -> bool:
	return OS.has_feature("web") or OS.has_feature("mobile")


func _sync_web_layout() -> void:
	if not _web_or_mobile() or DisplayServer.get_name() == "headless":
		if RunState.portrait:
			RunState.portrait = false
			_apply_layout()
		return
	var screen := DisplayServer.screen_get_size()
	if screen.x <= 0 or screen.y <= 0:
		screen = DisplayServer.window_get_size()
	var want_portrait := screen.y >= screen.x
	if want_portrait == RunState.portrait and get_window().content_scale_size == (Vector2i(480, 854) if want_portrait else Vector2i(480, 270)):
		return
	RunState.portrait = want_portrait
	_apply_layout()
	if title_layer:
		title_layer.queue_free()
		title_layer = null
		_show_title()


func _apply_layout() -> void:
	if not _web_or_mobile():
		RunState.portrait = false
		_layout_hud()
		return
	var window := get_window()
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	if RunState.portrait:
		window.content_scale_size = Vector2i(480, 854)
	else:
		window.content_scale_size = Vector2i(480, 270)
	_layout_hud()
	if touch_pad:
		touch_pad.refresh_layout()
	if level and level.pauj:
		level.pauj.set_camera_limits(level.level_width, level.level_height)


func _toggle_layout() -> void:
	if not _web_or_mobile():
		return
	RunState.portrait = not RunState.portrait
	_apply_layout()
	if title_layer:
		title_layer.queue_free()
		title_layer = null
		_show_title()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	hud_layer = layer
	var bar := ColorRect.new()
	bar.color = Color(0.08, 0.06, 0.05, 0.72)
	bar.size = Vector2(480, 28)
	hud_bar = bar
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
	fang_icon = TextureRect.new()
	fang_icon.texture = load("res://assets/ui/inventory/currency_icon.png")
	fang_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fang_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fang_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fang_icon.position = Vector2(58, 4)
	fang_icon.size = Vector2(16, 16)
	fang_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fang_icon)
	fang_label = Label.new()
	fang_label.position = Vector2(76, 4)
	fang_label.add_theme_font_size_override("font_size", 10)
	fang_label.add_theme_color_override("font_color", Color("ffe08a"))
	fang_label.add_theme_color_override("font_outline_color", Color("1a100c"))
	fang_label.add_theme_constant_override("outline_size", 2)
	layer.add_child(fang_label)
	fang_pop = Label.new()
	fang_pop.position = Vector2(96, 18)
	fang_pop.add_theme_font_size_override("font_size", 10)
	fang_pop.add_theme_color_override("font_color", Color("fff1a8"))
	fang_pop.visible = false
	layer.add_child(fang_pop)
	toast_label = Label.new()
	toast_label.position = Vector2(140, 48)
	toast_label.size = Vector2(200, 16)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", 10)
	toast_label.add_theme_color_override("font_color", Color("fff6e4"))
	toast_label.visible = false
	layer.add_child(toast_label)
	for i in 6:
		var slot := TextureRect.new()
		slot.texture = load("res://assets/ui/inventory/slot_quickslot.png")
		slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slot.stretch_mode = TextureRect.STRETCH_SCALE
		slot.position = Vector2(168 + i * 24, 244)
		slot.size = Vector2(22, 22)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(slot)
		hotbar_slots.append(slot)
		var icon := TextureRect.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.position = slot.position + Vector2(2, 2)
		icon.size = Vector2(18, 18)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(icon)
		hotbar_icons.append(icon)
	hud = Label.new()
	hud.position = Vector2(108, 4)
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
	demo_label = Label.new()
	demo_label.position = Vector2(150, 32)
	demo_label.size = Vector2(180, 16)
	demo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	demo_label.add_theme_font_size_override("font_size", 10)
	demo_label.add_theme_color_override("font_color", Color("fff6e4"))
	demo_label.add_theme_color_override("font_outline_color", Color("1a100c"))
	demo_label.add_theme_constant_override("outline_size", 2)
	demo_label.text = "DEMO  TAP TO PLAY"
	demo_label.visible = false
	layer.add_child(demo_label)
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
	layout_button = Button.new()
	layout_button.text = "LANDSCAPE"
	layout_button.position = Vector2(388, 32)
	layout_button.size = Vector2(84, 20)
	layout_button.focus_mode = Control.FOCUS_NONE
	layout_button.add_theme_font_size_override("font_size", 9)
	layout_button.pressed.connect(_toggle_layout)
	layout_button.visible = false
	layer.add_child(layout_button)
	_layout_hud()


func _show_title() -> void:
	playing = false
	won = false
	RunState.attract = false
	idle_time = 0.0
	if attract_bot:
		attract_bot.stop()
	if demo_label:
		demo_label.visible = false
	if touch_pad:
		touch_pad.set_pad_visible(false)
	_duck_music(true)
	title_layer = CanvasLayer.new()
	title_layer.layer = 20
	add_child(title_layer)
	if RunState.portrait:
		var fill := ColorRect.new()
		fill.color = Color("1a100c")
		fill.size = Vector2(480, 854)
		title_layer.add_child(fill)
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
	prompt.text = "Tap or Space  Start Game\nWait  Demo plays itself\n1-6  Stage Select\nA D move   Shift sprint   S duck\nJ attack   K throw   L spear   U breath\nM mute"
	prompt.position = Vector2(214, 104 if not RunState.portrait else 300)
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


func _begin_run(index: int, demo: bool = false) -> void:
	playing = true
	won = false
	RunState.attract = demo
	idle_time = 0.0
	if index == 0:
		RunState.begin_run()
		RunState.attract = demo
	if title_layer:
		title_layer.queue_free()
		title_layer = null
	_duck_music(false)
	if touch_pad:
		touch_pad.set_pad_visible(touch_pad.wants_pad() and not demo)
	if demo_label:
		demo_label.visible = demo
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
	if RunState.attract:
		return false
	return Input.is_action_just_pressed("skip") or Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("mute")


func _input(event: InputEvent) -> void:
	if not _human_event(event):
		return
	human_lock = 0.2
	idle_time = 0.0
	AudioHub.unlock()
	if RunState.attract and playing:
		_take_over()


func _human_event(event: InputEvent) -> bool:
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		return true
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		return true
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		return true
	return false


func _take_over() -> void:
	RunState.attract = false
	if attract_bot:
		attract_bot.stop()
	if demo_label:
		demo_label.visible = false
	if touch_pad:
		touch_pad.set_pad_visible(touch_pad.wants_pad())
	if level and level.pauj and level.pauj.health.current > 0:
		level.pauj.active = true


func _physics_process(delta: float) -> void:
	if RunState.attract and playing and not busy and level and level.pauj:
		attract_bot.tick(level.pauj, delta)


func _process(delta: float) -> void:
	if human_lock > 0.0:
		human_lock -= delta
	if Input.is_action_just_pressed("mute"):
		RunState.muted = not RunState.muted
		AudioHub.set_muted(RunState.muted)
	if _web_or_mobile():
		_sync_web_layout()
	mute_label.text = "MUTE" if RunState.muted else ""
	mute_label.visible = playing or title_layer != null
	if demo_label:
		demo_label.visible = RunState.attract and playing
	if won:
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("restart") or human_lock > 0.0:
			_show_title()
			if level:
				level.queue_free()
				level = null
		elif RunState.attract:
			idle_time += delta
			if idle_time > 4.0:
				_show_title()
				if level:
					level.queue_free()
					level = null
		return
	if not playing:
		idle_time += delta
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("attack") or human_lock > 0.0:
			_begin_run(0, false)
			return
		for i in 6:
			if Input.is_physical_key_pressed(KEY_1 + i):
				_begin_run(i, false)
				return
		var wait := 1.2 if OS.has_feature("web") else 4.5
		if idle_time > wait:
			_begin_run(0, true)
		return
	if pack_ui and pack_ui.open:
		return
	if Input.is_action_just_pressed("inventory") and not busy and not RunState.attract:
		pack_ui.toggle()
		return
	if Input.is_action_just_pressed("interact") and PackHub.hub().near_campfire and not busy and not RunState.attract:
		pack_ui.set_open(true, true)
		return
	for i in 6:
		if Input.is_action_just_pressed("hotbar_%d" % (i + 1)):
			hot_index = i
			PackHub.hub().use_slot(PackHub.hub().PACK + i)
	if Input.is_action_just_pressed("restart") and not busy and not RunState.attract:
		start_level(RunState.level_index)
	if RunState.combo_time > 0.0:
		RunState.combo_time -= delta
		if RunState.combo_time <= 0.0:
			RunState.combo = 0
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
	if fang_label:
		fang_label.text = str(PackHub.hub().fangs)
		fang_label.visible = playing and not won
		fang_icon.visible = playing and not won
	_refresh_hotbar()
	for slot in hotbar_slots:
		slot.visible = playing and not won and not RunState.attract
	for icon in hotbar_icons:
		icon.visible = playing and not won and not RunState.attract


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
		banner.text = "The sanctum is quiet.\nTap or Space to play again"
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


func _refresh_hotbar() -> void:
	if hotbar_icons.is_empty():
		return
	for i in 6:
		var item_id: String = PackHub.hub().slots[PackHub.hub().PACK + i].id
		hotbar_icons[i].texture = load(PackHub.hub().icon_path(item_id)) if item_id != "" else null
		hotbar_slots[i].texture = load("res://assets/ui/inventory/slot_selected.png" if i == hot_index else "res://assets/ui/inventory/slot_quickslot.png")


func _on_fangs_gained(amount: int) -> void:
	if fang_icon:
		fang_icon.scale = Vector2(1.45, 1.45)
		var tween := create_tween()
		tween.tween_property(fang_icon, "scale", Vector2.ONE, 0.16)
	if fang_pop:
		fang_pop.text = "+%d" % amount
		fang_pop.visible = true
		fang_pop.modulate.a = 1.0
		var pop := create_tween()
		pop.tween_property(fang_pop, "position:y", 8.0, 0.4)
		pop.parallel().tween_property(fang_pop, "modulate:a", 0.0, 0.4)
		pop.tween_callback(func() -> void:
			fang_pop.visible = false
			fang_pop.position.y = 18.0
		)


func _on_toast(text: String) -> void:
	if toast_label == null:
		return
	toast_label.text = text
	toast_label.visible = true
	toast_label.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(0.7)
	tween.tween_property(toast_label, "modulate:a", 0.0, 0.25)
	tween.tween_callback(func() -> void: toast_label.visible = false)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and playing and not RunState.attract:
		var button := (event as InputEventMouseButton).button_index
		if button == MOUSE_BUTTON_WHEEL_UP:
			hot_index = (hot_index + 5) % 6
			PackHub.hub().use_slot(PackHub.hub().PACK + hot_index)
		elif button == MOUSE_BUTTON_WHEEL_DOWN:
			hot_index = (hot_index + 1) % 6
			PackHub.hub().use_slot(PackHub.hub().PACK + hot_index)


func _layout_hud() -> void:
	var tall := 854.0 if RunState.portrait else 270.0
	if hud_bar:
		hud_bar.size = Vector2(480, 28)
	if mute_label:
		mute_label.position = Vector2(430, 4)
	if demo_label:
		demo_label.position = Vector2(150, 32)
	if banner:
		banner.position = Vector2(40, 110 if not RunState.portrait else 280)
	if story:
		story.position = Vector2(36, 188 if not RunState.portrait else 620)
	var hot_y := 244.0 if not RunState.portrait else tall - 210.0
	for i in hotbar_slots.size():
		hotbar_slots[i].position = Vector2(168 + i * 24, hot_y)
		hotbar_icons[i].position = hotbar_slots[i].position + Vector2(2, 2)
	if layout_button:
		layout_button.text = "LANDSCAPE" if RunState.portrait else "PORTRAIT"
		layout_button.position = Vector2(388, 32)
		layout_button.visible = false


func _duck_music(down: bool) -> void:
	AudioHub.duck_story(down)
