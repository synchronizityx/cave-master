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
var hp_pips: Array[TextureRect] = []
var debug_hud: DebugHud
var hero_face: TextureRect
var weapon_readout: Label
var boss_name: Label
var stage_banner: Label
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
var score_label: Label
var version_label: Label
var vignette: ColorRect
var save_layer: CanvasLayer
var save_choice: int = 0
var score_layer: CanvasLayer
var initials: String = "AAA"
var initial_slot: int = 0
var entering_score: bool = false
var hotbar_icons: Array[TextureRect] = []
var hotbar_slots: Array[TextureRect] = []
var hot_index: int = 0
var hud_layer: CanvasLayer
var hud_bar: ColorRect
var layout_button: Button
var portrait_shell: PortraitShell
var pause_label: Label
var hint_label: Label
var boot: BootTerminal
var victory_nodes: Array[Node] = []
var hint_moved: bool = false
var hint_jumped: bool = false
var hint_swung: bool = false
var pan_accum: Vector2 = Vector2.ZERO
var pan_driving: bool = false
var pan_release: float = 0.0
var pad_run_dir: int = 0
var mouse_held: bool = false
var mouse_dragged: bool = false
var mouse_origin: Vector2 = Vector2.ZERO
var last_tap_msec: int = 0
var pinch_lock: float = 0.0
var pad_jump: bool = false
var pad_duck: bool = false
var score_glyphs: Array[Button] = []
var sharpen_rect: ColorRect
var start_prompt: Label
var last_warhead: Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameFont.apply_window(get_window())
	_build_hud()
	debug_hud = DebugHud.new()
	debug_hud.setup(self)
	add_child(debug_hud)
	RenderingServer.set_default_clear_color(Color(0.12, 0.1, 0.09, 1))
	if DisplayServer.get_name() != "headless":
		_add_sharpen()
	touch_pad = TouchPad.new()
	touch_pad.context_tapped.connect(_on_context_tap)
	add_child(touch_pad)
	if _html_play():
		portrait_shell = PortraitShell.new()
		add_child(portrait_shell)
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
		_run_boot()


func _run_boot() -> void:
	_run_startup_splash()


func _run_startup_splash() -> void:
	var splash := StartupSplash.new()
	add_child(splash)
	splash.finished.connect(_run_boot_terminal)


func _run_boot_terminal() -> void:
	boot = BootTerminal.new()
	add_child(boot)
	boot.finished.connect(_after_boot)


func _after_boot() -> void:
	boot = null
	_show_title()


func _fit_display() -> void:
	if _html_play():
		RunState.portrait = true
		if OS.has_feature("mobile_tester"):
			_shape_mobile_tester_window(true)
		if not OS.has_feature("mobile_tester"):
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR)
		_sync_web_layout()
	else:
		RunState.portrait = false


func _html_play() -> bool:
	return OS.has_feature("web") or OS.has_feature("mobile_tester")


func _shape_mobile_tester_window(portrait: bool) -> void:
	if not OS.has_feature("mobile_tester") or DisplayServer.get_name() == "headless":
		return
	var window := get_window()
	# Match the HTML5 portrait/landscape viewports so the phone window stays filled.
	var size := Vector2i(430, 765) if portrait else Vector2i(765, 430)
	window.size = size
	var screen := DisplayServer.screen_get_size()
	window.position = Vector2i((screen.x - size.x) / 2, (screen.y - size.y) / 2)
	window.title = "Cave Master Mobile Tester"


func _sync_web_layout() -> void:
	if not _html_play() or DisplayServer.get_name() == "headless":
		if RunState.portrait:
			RunState.portrait = false
			_apply_layout()
		return
	var screen := DisplayServer.window_get_size()
	if screen.x <= 1 or screen.y <= 1:
		screen = DisplayServer.screen_get_size()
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
	if not _html_play():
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
	if portrait_shell:
		portrait_shell.refresh()
	if level and level.pauj:
		level.pauj.set_camera_limits(level.level_width, level.level_height)


func _toggle_layout() -> void:
	if not _html_play():
		return
	RunState.portrait = not RunState.portrait
	if OS.has_feature("mobile_tester"):
		_shape_mobile_tester_window(RunState.portrait)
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
	hero_face = TextureRect.new()
	hero_face.texture = load("res://assets/sprites/characters/pauj_hero_portrait.png")
	hero_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hero_face.position = Vector2(4, 2)
	hero_face.size = Vector2(22, 22)
	hero_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hero_face)
	for i in 7:
		var pip := TextureRect.new()
		pip.texture = load("res://assets/sprites/fx/hud_heart_full.png")
		pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pip.position = Vector2(28 + i * 10, 7)
		pip.size = Vector2(10, 10)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(pip)
		hp_pips.append(pip)
	weapon_readout = Label.new()
	weapon_readout.position = Vector2(92, 16)
	GameFont.paint_ui(weapon_readout, 8)
	weapon_readout.add_theme_color_override("font_color", Color("ffe08a"))
	layer.add_child(weapon_readout)
	stage_banner = Label.new()
	stage_banner.position = Vector2(210, 16)
	GameFont.paint_ui(stage_banner, 8)
	stage_banner.add_theme_color_override("font_color", Color("f4efe4"))
	layer.add_child(stage_banner)
	boss_name = Label.new()
	boss_name.position = Vector2(140, 30)
	boss_name.size = Vector2(200, 10)
	boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(boss_name, 8, true)
	boss_name.add_theme_color_override("font_color", Color("ffd0dc"))
	boss_name.visible = false
	layer.add_child(boss_name)
	fang_icon = TextureRect.new()
	fang_icon.texture = load("res://assets/ui/inventory/currency_icon.png")
	fang_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fang_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fang_icon.position = Vector2(102, 3)
	fang_icon.size = Vector2(16, 16)
	fang_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fang_icon)
	fang_label = Label.new()
	fang_label.position = Vector2(120, 4)
	GameFont.paint_ui(fang_label, 10)
	fang_label.add_theme_color_override("font_color", Color("ffe08a"))
	fang_label.add_theme_color_override("font_outline_color", Color("1a100c"))
	fang_label.add_theme_constant_override("outline_size", 2)
	layer.add_child(fang_label)
	score_label = Label.new()
	score_label.position = Vector2(158, 4)
	GameFont.paint_ui(score_label, 10)
	score_label.add_theme_color_override("font_color", Color("fff1a8"))
	score_label.add_theme_color_override("font_outline_color", Color("1a100c"))
	score_label.add_theme_constant_override("outline_size", 2)
	layer.add_child(score_label)
	fang_pop = Label.new()
	fang_pop.position = Vector2(96, 18)
	GameFont.paint_ui(fang_pop, 10)
	fang_pop.add_theme_color_override("font_color", Color("fff1a8"))
	fang_pop.visible = false
	layer.add_child(fang_pop)
	toast_label = Label.new()
	toast_label.position = Vector2(140, 48)
	toast_label.size = Vector2(200, 16)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(toast_label, 10)
	toast_label.add_theme_color_override("font_color", Color("fff6e4"))
	toast_label.visible = false
	layer.add_child(toast_label)
	for i in 6:
		var slot := TextureRect.new()
		slot.texture = load("res://assets/ui/inventory/slot_quickslot.png")
		slot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slot.stretch_mode = TextureRect.STRETCH_SCALE
		slot.position = Vector2(168 + i * 24, 244)
		slot.size = Vector2(22, 22)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(slot)
		hotbar_slots.append(slot)
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.position = slot.position + Vector2(2, 2)
		icon.size = Vector2(18, 18)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(icon)
		hotbar_icons.append(icon)
	hud = Label.new()
	hud.position = Vector2(210, 4)
	GameFont.paint_ui(hud, 10)
	hud.add_theme_color_override("font_color", Color("f4efe4"))
	hud.add_theme_color_override("font_outline_color", Color("1a100c"))
	hud.add_theme_constant_override("outline_size", 2)
	layer.add_child(hud)
	mute_label = Label.new()
	mute_label.position = Vector2(430, 4)
	GameFont.paint_ui(mute_label, 10)
	mute_label.add_theme_color_override("font_color", Color("f4efe4"))
	layer.add_child(mute_label)
	demo_label = Label.new()
	demo_label.position = Vector2(150, 32)
	demo_label.size = Vector2(180, 16)
	demo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(demo_label, 10, true)
	demo_label.add_theme_color_override("font_color", Color("fff6e4"))
	demo_label.add_theme_color_override("font_outline_color", Color("1a100c"))
	demo_label.add_theme_constant_override("outline_size", 2)
	demo_label.text = "DEMO  TAP TO PLAY"
	demo_label.visible = false
	layer.add_child(demo_label)
	boss_bar = ColorRect.new()
	boss_bar.position = Vector2(140, 41)
	boss_bar.size = Vector2(200, 8)
	boss_bar.color = Color(0.12, 0.08, 0.08, 0.85)
	boss_bar.visible = false
	boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(boss_bar)
	boss_fill = ColorRect.new()
	boss_fill.position = Vector2(140, 41)
	boss_fill.size = Vector2(200, 8)
	boss_fill.color = Color("c43a6a")
	boss_fill.visible = false
	boss_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(boss_fill)
	banner = Label.new()
	banner.position = Vector2(40, 110)
	banner.size = Vector2(400, 50)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint(banner, 14, true)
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
	GameFont.paint(story, 12)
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
	GameFont.paint_ui(layout_button, 9, true)
	layout_button.pressed.connect(_toggle_layout)
	layout_button.visible = false
	layer.add_child(layout_button)
	pause_label = Label.new()
	pause_label.text = "PAUSED"
	pause_label.position = Vector2(160, 118)
	pause_label.size = Vector2(160, 28)
	pause_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint(pause_label, 22, true)
	pause_label.add_theme_color_override("font_color", Color("fff6e4"))
	pause_label.add_theme_color_override("font_outline_color", Color("1a100c"))
	pause_label.add_theme_constant_override("outline_size", 4)
	pause_label.visible = false
	layer.add_child(pause_label)
	hint_label = Label.new()
	hint_label.position = Vector2(40, 232)
	hint_label.size = Vector2(400, 28)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(hint_label, 9)
	hint_label.add_theme_color_override("font_color", Color("fff6e4"))
	hint_label.add_theme_color_override("font_outline_color", Color("1a100c"))
	hint_label.add_theme_constant_override("outline_size", 2)
	hint_label.visible = false
	layer.add_child(hint_label)
	vignette = ColorRect.new()
	vignette.color = Color(0.04, 0.02, 0.02, 0.18)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.visible = false
	layer.add_child(vignette)
	_layout_hud()


func _show_title() -> void:
	_clear_victory_nodes()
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
	AudioHub.play_theme()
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
	bg.scale = Vector2(0.25, 0.25)
	title_layer.add_child(bg)
	var hero := AnimatedSprite2D.new()
	hero.sprite_frames = _title_frames()
	hero.scale = Vector2(0.36, 0.36)
	hero.position = Vector2(145, 190)
	hero.play("idle")
	title_layer.add_child(hero)
	var fg := Sprite2D.new()
	fg.texture = load("res://assets/environments/main_menu_fg.png")
	fg.centered = false
	fg.scale = Vector2(0.25, 0.25)
	title_layer.add_child(fg)
	var name_label := Label.new()
	name_label.text = "CAVE MASTER"
	name_label.position = Vector2(200, 58)
	GameFont.paint(name_label, 28, true)
	name_label.add_theme_color_override("font_color", Color("fff4d8"))
	name_label.add_theme_color_override("font_outline_color", Color("2a1810"))
	name_label.add_theme_constant_override("outline_size", 4)
	title_layer.add_child(name_label)
	var portrait := TextureRect.new()
	portrait.texture = load("res://assets/sprites/characters/pauj_hero_portrait.png")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.position = Vector2(200, 92)
	portrait.size = Vector2(36, 36)
	title_layer.add_child(portrait)
	var prompt := Label.new()
	var save := SaveHub.hub()
	var continue_line := "C / Y  Continue\n" if save and save.has_save() else ""
	prompt.text = continue_line + "Space / Enter  Start Game\nWait  Demo plays itself\n1-6  Stage Select\n7  Last Warhead credits\nA D / Stick move   Space / A jump   S / Down duck\nJ / X attack   K / B throw   L throw arrow   U / RT breath\nE / Y interact   Tab / View inventory\nR / LT auto-run   0 retry   P pause   Esc / Menu save\nM mute"
	prompt.position = Vector2(240, 96 if not RunState.portrait else 300)
	prompt.size = Vector2(230, 150)
	GameFont.paint_ui(prompt, 10)
	prompt.add_theme_color_override("font_color", Color("f4efe4"))
	prompt.mouse_filter = Control.MOUSE_FILTER_STOP
	prompt.gui_input.connect(_on_start_prompt)
	start_prompt = prompt
	var scrim := Panel.new()
	scrim.position = prompt.position - Vector2(16, 12)
	scrim.size = prompt.size + Vector2(32, 24)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var scrim_style := StyleBoxFlat.new()
	scrim_style.bg_color = Color(0.05, 0.04, 0.04, 0.62)
	scrim_style.border_color = Color(0.42, 0.34, 0.24, 0.9)
	scrim_style.set_border_width_all(2)
	scrim_style.set_corner_radius_all(6)
	scrim.add_theme_stylebox_override("panel", scrim_style)
	title_layer.add_child(scrim)
	title_layer.add_child(prompt)
	version_label = Label.new()
	version_label.text = "Cave Master v0.5.314 — Bronze Age Sovereign Edition"
	version_label.position = Vector2(8, 254 if not RunState.portrait else 830)
	GameFont.paint_ui(version_label, 8)
	version_label.add_theme_color_override("font_color", Color(0.85, 0.8, 0.7, 0.7))
	title_layer.add_child(version_label)
	_add_scoreboard(title_layer, Vector2(8, 168 if not RunState.portrait else 520))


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
	RunState.begin_run()
	RunState.attract = demo
	_clear_victory_nodes()
	if title_layer:
		title_layer.queue_free()
		title_layer = null
	_duck_music(false)
	AudioHub.stop_theme()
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
	if boss_name:
		boss_name.visible = false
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
	AudioHub.play_stage(index)
	if level.pauj:
		level.pauj.loadout_changed.connect(_refresh)
	var pack := PackHub.hub()
	if pack:
		pack.apply_bonus_hearts(true)
	_refresh()
	_reset_hints()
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
	if index == 1 and not RunState.winters_seen:
		RunState.winters_seen = true
		await _winters_card()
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


func _winters_card() -> void:
	story_lock = true
	_duck_music(true)
	var card := TextureRect.new()
	card.texture = load("res://assets/ui/quote_winters_card.png")
	card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	card.position = Vector2(40, 36 if not RunState.portrait else 220)
	card.size = Vector2(400, 160)
	hud_layer.add_child(card)
	AudioHub.play_voice("quote_winters.ogg")
	await get_tree().process_frame
	while story_lock:
		if _any_skip() or not AudioHub.voice_playing():
			story_lock = false
			break
		await get_tree().process_frame
	AudioHub.stop_voice()
	card.queue_free()
	_duck_music(false)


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
		RunState.using_gamepad = false
		if entering_score:
			_type_initial(event as InputEventKey)
		return true
	if event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		RunState.using_gamepad = true
		return true
	if event is InputEventKey and (event as InputEventKey).pressed:
		RunState.using_gamepad = false
	if event is InputEventPanGesture or event is InputEventMagnifyGesture:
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
	if boot:
		return
	if human_lock > 0.0:
		human_lock -= delta
	if Input.is_action_just_pressed("mute"):
		RunState.muted = not RunState.muted
		AudioHub.set_muted(RunState.muted)
	if _html_play():
		_sync_web_layout()
	if save_layer:
		_tick_save_modal()
		return
	if entering_score:
		if RunState.attract and attract_bot:
			attract_bot.tick_score(initials, initial_slot, delta)
		_tick_highscore()
		if RunState.attract and attract_bot and attract_bot.score_finished() and not entering_score:
			idle_time = 0.0
		return
	if pack_ui and pack_ui.open:
		if pause_label:
			pause_label.visible = false
		return
	if Input.is_action_just_pressed("save_exit") and playing and not RunState.attract:
		_open_save_modal()
		return
	if Input.is_action_just_pressed("pause") and playing and not RunState.attract:
		_toggle_pause()
	if pause_label:
		pause_label.visible = get_tree().paused and playing and not RunState.attract
	mute_label.text = "MUTE" if RunState.muted else ""
	mute_label.visible = playing or title_layer != null
	if demo_label:
		demo_label.visible = RunState.attract and playing
	if last_warhead:
		return
	if won:
		if not entering_score and (Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("restart") or Input.is_action_just_pressed("confirm")):
			_clear_victory_nodes()
			_start_last_warhead()
			if level:
				level.queue_free()
				level = null
		elif RunState.attract:
			idle_time += delta
			if idle_time > 5.0:
				_clear_victory_nodes()
				_show_title()
				if level:
					level.queue_free()
					level = null
		return
	if not playing:
		idle_time += delta
		var save := SaveHub.hub()
		if save and save.has_save() and Input.is_action_just_pressed("continue_game"):
			_continue_run()
			return
		if Input.is_action_just_pressed("confirm"):
			AudioHub.play_sfx("ui_confirm.ogg", -2.0, 1.0, 1.0)
			_begin_run(0, false)
			return
		for i in 6:
			if Input.is_physical_key_pressed(KEY_1 + i):
				_begin_run(i, false)
				return
		if Input.is_physical_key_pressed(KEY_7):
			_start_last_warhead()
			return
		var wait := 1.2 if _html_play() else 4.5
		if idle_time > wait:
			_begin_run(0, true)
		return
	_tick_hints(delta)
	_tick_touchpad(delta)
	if Input.is_action_just_pressed("inventory") and not busy and not RunState.attract:
		if PackHub.hub().near_campfire:
			pack_ui.set_open(true, true)
		else:
			pack_ui.toggle()
		return
	if Input.is_action_just_pressed("interact") and PackHub.hub().near_campfire and not busy and not RunState.attract:
		pack_ui.set_open(true, true)
		return
	for i in 6:
		if Input.is_action_just_pressed("hotbar_%d" % (i + 1)):
			hot_index = i
			PackHub.hub().use_slot(PackHub.hub().PACK + i)
	if Input.is_action_just_pressed("hotbar_prev"):
		hot_index = (hot_index + 5) % 6
		PackHub.hub().use_slot(PackHub.hub().PACK + hot_index)
	if Input.is_action_just_pressed("hotbar_next"):
		hot_index = (hot_index + 1) % 6
		PackHub.hub().use_slot(PackHub.hub().PACK + hot_index)
	if Input.is_action_just_pressed("auto_run") and not busy and not RunState.attract:
		RunState.auto_run = not RunState.auto_run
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
	var heart_cap := 5 + RunState.bonus_hearts
	for i in hp_pips.size():
		hp_pips[i].texture = load("res://assets/sprites/fx/hud_heart_full.png" if i < hp else "res://assets/sprites/fx/hud_heart_empty.png")
		hp_pips[i].visible = playing and not won and i < heart_cap
	if hero_face:
		hero_face.visible = playing and not won
	if weapon_readout:
		weapon_readout.text = "%s  A%d S%d" % [RunState.weapon.to_upper(), RunState.arrows, RunState.spears]
		weapon_readout.visible = playing and not won
	if stage_banner:
		stage_banner.text = TITLES[clampi(RunState.level_index, 0, TITLES.size() - 1)]
		stage_banner.visible = playing and not won
	hud.visible = playing and not won
	if score_label:
		score_label.text = "%06d" % RunState.score
		score_label.visible = playing and not won
	if vignette:
		vignette.visible = playing and not won
	if not playing:
		return
	hud.text = "S%d  %s  %s  CHARMS %d  DEATHS %d%s" % [RunState.level_index, weapon, breath, RunState.charms, RunState.total_deaths, "  AUTO" if RunState.auto_run else ""]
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
	if boss_name:
		boss_name.visible = current > 0
		boss_name.text = "REPTILE OVERLORD" if RunState.level_index >= 5 else "MINI-BOSS"
	var ratio := 0.0 if maximum <= 0 else float(current) / float(maximum)
	boss_fill.size.x = 200.0 * ratio


func _on_failed() -> void:
	if busy:
		return
	if _try_second_wind():
		return
	busy = true
	if level and level.pauj:
		level.pauj.active = false
	call_deferred("_restart_after_death")


func _try_second_wind() -> bool:
	if not RunState.second_wind or level == null or level.pauj == null or level.pauj.health == null:
		return false
	RunState.second_wind = false
	var hero := level.pauj
	hero.active = true
	hero.health.current = mini(2, hero.health.maximum)
	hero.health.changed.emit(hero.health.current, hero.health.maximum)
	if hero.hurtbox:
		hero.hurtbox.monitorable = true
		hero.hurtbox.grant(1.4)
	return true


func _restart_after_death() -> void:
	var line := RunState.note_death()
	var save := SaveHub.hub()
	if save:
		save.note_death_level(RunState.level_index)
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
		RunState.add_score(5000)
		if RunState.total_deaths == 0:
			RunState.add_score(3000)
			await _say("Master? I was lost most of the time.", "sec_1.ogg")
		_show_victory()
		_duck_music(true)
		var save := SaveHub.hub()
		if save and save.qualifies(RunState.score):
			_begin_highscore()
			if RunState.attract and attract_bot:
				attract_bot.begin_score()
				if demo_label:
					demo_label.text = "DEMO  ENTERING SCORE"
					demo_label.visible = true
		elif not RunState.attract:
			_start_last_warhead()
		return
	RunState.add_score(1000)
	_show_intermission()
	await get_tree().create_timer(1.0).timeout
	if RunState.attract:
		start_level(RunState.level_index + 1)
		return
	banner.visible = false
	var next := RunState.level_index + 1
	pack_ui.open_stage_shop(func() -> void: start_level(next))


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


func _on_context_tap() -> void:
	_context_tap(true)


func _context_tap(upper_half: bool) -> void:
	if level and level.pauj and not RunState.attract:
		level.pauj.context_action(upper_half)


func _layout_hud() -> void:
	var tall := 854.0 if RunState.portrait else 270.0
	if hud_bar:
		hud_bar.size = Vector2(480, 28)
	if mute_label:
		mute_label.position = Vector2(430, 4)
	if demo_label:
		demo_label.position = Vector2(150, 32)
	if banner:
		banner.position = Vector2(40, 110 if not RunState.portrait else 168)
	if story:
		story.position = Vector2(36, 188 if not RunState.portrait else 214)
	if pause_label:
		pause_label.position = Vector2(160, 118 if not RunState.portrait else 196)
	var hot_y := 244.0
	if RunState.portrait:
		hot_y = 50.0
	elif _html_play():
		hot_y = 42.0
	for i in hotbar_slots.size():
		hotbar_slots[i].position = Vector2(168 + i * 24, hot_y)
		hotbar_icons[i].position = hotbar_slots[i].position + Vector2(2, 2)
	if hint_label:
		hint_label.position = Vector2(40, 232 if not RunState.portrait else hot_y - 22.0)
	if boss_bar:
		var boss_y := 54.0 if _html_play() and not RunState.portrait else 41.0
		boss_bar.position.y = boss_y
		if boss_fill:
			boss_fill.position.y = boss_y
		if boss_name:
			boss_name.position.y = 30.0 if boss_y == 41.0 else boss_y - 12.0
	if layout_button:
		layout_button.text = "LANDSCAPE" if RunState.portrait else "PORTRAIT"
		layout_button.position = Vector2(8, 30) if RunState.portrait else Vector2(388, 30)
		layout_button.size = Vector2(78, 16) if RunState.portrait else Vector2(84, 20)
		layout_button.visible = _html_play()
	if sharpen_rect:
		sharpen_rect.size = Vector2(480, tall)


func _duck_music(down: bool) -> void:
	AudioHub.duck_story(down)


func _continue_run() -> void:
	var save := SaveHub.hub()
	if save == null or not save.has_save():
		_begin_run(0, false)
		return
	AudioHub.play_sfx("ui_confirm.ogg", -2.0, 1.0, 1.0)
	var stage := save.apply_save(save.read_save())
	playing = true
	won = false
	RunState.attract = false
	if title_layer:
		title_layer.queue_free()
		title_layer = null
	AudioHub.stop_theme()
	if touch_pad:
		touch_pad.set_pad_visible(touch_pad.wants_pad())
	start_level(stage)


func _open_save_modal() -> void:
	if save_layer:
		return
	get_tree().paused = true
	save_choice = 0
	save_layer = CanvasLayer.new()
	save_layer.layer = 50
	save_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(save_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.03, 0.02, 0.72)
	dim.size = Vector2(480, 854 if RunState.portrait else 270)
	save_layer.add_child(dim)
	var art := TextureRect.new()
	art.texture = load("res://assets/environments/extras/hero_magma_keyart.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.position = Vector2(70, 40)
	art.size = Vector2(340, 150)
	art.modulate = Color(1, 1, 1, 0.55)
	save_layer.add_child(art)
	var face := TextureRect.new()
	face.texture = load("res://assets/sprites/characters/pauj_hero_portrait.png")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.position = Vector2(86, 58)
	face.size = Vector2(48, 48)
	save_layer.add_child(face)
	var prompt := Label.new()
	prompt.name = "Prompt"
	prompt.text = "Save Game & Exit?\n[Save and Exit]     [Keep Playing]"
	prompt.position = Vector2(150, 70)
	GameFont.paint_ui(prompt, 14, true)
	prompt.add_theme_color_override("font_color", Color("fff6e4"))
	prompt.add_theme_color_override("font_outline_color", Color("1a100c"))
	prompt.add_theme_constant_override("outline_size", 3)
	save_layer.add_child(prompt)


func _tick_save_modal() -> void:
	if Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
		save_choice = 1 - save_choice
		AudioHub.play_sfx("inv_hover.ogg", -5.0, 1.0, 1.0)
	var prompt := save_layer.get_node_or_null("Prompt") as Label
	if prompt:
		prompt.text = "Save Game & Exit?\n%s [Save and Exit]     %s [Keep Playing]" % [">" if save_choice == 0 else " ", ">" if save_choice == 1 else " "]
	if Input.is_action_just_pressed("save_exit"):
		_close_save_modal()
		return
	if Input.is_action_just_pressed("confirm") or Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("jump"):
		if save_choice == 1:
			_close_save_modal()
			return
		_confirm_save()


func _close_save_modal() -> void:
	if save_layer:
		save_layer.queue_free()
		save_layer = null
	get_tree().paused = false


func _confirm_save() -> void:
	var save := SaveHub.hub()
	var wrote := false
	if save:
		save.last_death_level = RunState.level_index
		wrote = save.write_save()
	if not wrote:
		var fail := save_layer.get_node_or_null("Prompt") as Label if save_layer else null
		if fail:
			fail.text = "Save failed"
		return
	AudioHub.play_sfx("ui_save_game.ogg", -1.0, 1.0, 1.0)
	var prompt := save_layer.get_node_or_null("Prompt") as Label if save_layer else null
	if prompt:
		prompt.text = "Game Saved"
	await get_tree().create_timer(0.8, true, true).timeout
	_close_save_modal()
	if _html_play():
		if level:
			level.queue_free()
			level = null
		_show_title()
	else:
		get_tree().quit()


func _show_intermission() -> void:
	banner.text = "The cave mouth opens.\nNext stage"
	banner.visible = true
	var art := TextureRect.new()
	art.texture = load("res://assets/environments/extras/lava_chasm_cutscene.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.position = Vector2(80, 48)
	art.size = Vector2(320, 90)
	art.modulate = Color(1, 1, 1, 0.8)
	hud_layer.add_child(art)
	get_tree().create_timer(1.0).timeout.connect(art.queue_free)


func _start_last_warhead() -> void:
	if last_warhead:
		return
	if title_layer:
		title_layer.visible = false
	if hud_layer:
		hud_layer.visible = false
	if story:
		story.visible = false
	if banner:
		banner.visible = false
	if debug_hud:
		debug_hud.visible = false
	if touch_pad:
		touch_pad.visible = false
		touch_pad.set_pad_visible(false)
	if pack_ui:
		pack_ui.visible = false
	if level:
		level.visible = false
		level.process_mode = Node.PROCESS_MODE_DISABLED
	_clear_victory_nodes()
	var packed := load("res://scenes/last_warhead.tscn") as PackedScene
	if packed == null:
		_restore_after_last_warhead()
		_show_title()
		return
	last_warhead = packed.instantiate()
	last_warhead.set("host_mode", true)
	last_warhead.connect("closed", _end_last_warhead)
	add_child(last_warhead)
	AudioHub.duck_story(true)


func _restore_after_last_warhead() -> void:
	if hud_layer:
		hud_layer.visible = true
	if debug_hud:
		debug_hud.visible = true
	if touch_pad:
		touch_pad.visible = true
	if pack_ui:
		pack_ui.visible = true
	if level:
		level.visible = true
		level.process_mode = Node.PROCESS_MODE_INHERIT


func _end_last_warhead() -> void:
	last_warhead = null
	won = false
	playing = false
	_restore_after_last_warhead()
	_show_title()


func _show_victory() -> void:
	var art := TextureRect.new()
	art.texture = load("res://assets/environments/extras/sanctum_prophecy_mural.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.position = Vector2(40, 36)
	art.size = Vector2(400, 150)
	hud_layer.add_child(art)
	victory_nodes.append(art)
	var face := TextureRect.new()
	face.texture = load("res://assets/sprites/characters/reptoid_overlord_portrait.png")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.position = Vector2(48, 44)
	face.size = Vector2(40, 40)
	hud_layer.add_child(face)
	victory_nodes.append(face)
	banner.text = "The sanctum is quiet.\nScore %d\nTap or Space to play again" % RunState.score
	banner.visible = true
	_add_scoreboard(hud_layer, Vector2(150, 168), true)


func _begin_highscore() -> void:
	entering_score = true
	initials = "AAA"
	initial_slot = 0
	AudioHub.play_sfx("highscore_fanfare.ogg", -1.0, 1.0, 1.0)
	score_layer = CanvasLayer.new()
	score_layer.layer = 55
	add_child(score_layer)
	var art := TextureRect.new()
	art.texture = load("res://assets/environments/extras/lava_chasm_cutscene.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.size = Vector2(480, 270)
	score_layer.add_child(art)
	var label := Label.new()
	label.name = "Entry"
	label.position = Vector2(120, 90)
	GameFont.paint_ui(label, 16, true)
	label.add_theme_color_override("font_color", Color("fff6e4"))
	label.add_theme_color_override("font_outline_color", Color("1a100c"))
	label.add_theme_constant_override("outline_size", 3)
	score_layer.add_child(label)
	_add_score_taps()
	_refresh_initials()


func _tick_highscore() -> void:
	if Input.is_action_just_pressed("move_left"):
		initial_slot = maxi(initial_slot - 1, 0)
	elif Input.is_action_just_pressed("move_right"):
		initial_slot = mini(initial_slot + 1, 2)
	elif Input.is_action_just_pressed("jump"):
		_nudge_initial(1)
	elif Input.is_action_just_pressed("duck"):
		_nudge_initial(-1)
	elif Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("confirm"):
		_commit_score()
		return
	_refresh_initials()


func _add_score_taps() -> void:
	if score_layer == null:
		return
	var up := Button.new()
	up.text = "▲"
	up.position = Vector2(200, 150)
	up.size = Vector2(36, 28)
	up.focus_mode = Control.FOCUS_NONE
	up.pressed.connect(func() -> void:
		_nudge_initial(1)
		_refresh_initials()
	)
	score_layer.add_child(up)
	var down := Button.new()
	down.text = "▼"
	down.position = Vector2(244, 150)
	down.size = Vector2(36, 28)
	down.focus_mode = Control.FOCUS_NONE
	down.pressed.connect(func() -> void:
		_nudge_initial(-1)
		_refresh_initials()
	)
	score_layer.add_child(down)
	var ok := Button.new()
	ok.text = "OK"
	ok.position = Vector2(288, 150)
	ok.size = Vector2(40, 28)
	ok.focus_mode = Control.FOCUS_NONE
	ok.pressed.connect(_commit_score)
	score_layer.add_child(ok)


func _type_initial(event: InputEventKey) -> void:
	var code := event.unicode
	if code == 0:
		code = event.keycode
	var glyph := char(code).to_upper()
	var glyphs := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 "
	if glyphs.find(glyph) < 0:
		return
	initials = initials.substr(0, initial_slot) + glyph + initials.substr(initial_slot + 1)
	initial_slot = mini(initial_slot + 1, 2)
	_refresh_initials()


func _commit_score() -> void:
	var save := SaveHub.hub()
	if save:
		save.insert_score(initials, RunState.score)
	entering_score = false
	if score_layer:
		score_layer.queue_free()
		score_layer = null
	if won and not RunState.attract:
		_start_last_warhead()


func _nudge_initial(dir: int) -> void:
	var chars := initials
	var glyphs := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 "
	var at := glyphs.find(chars.substr(initial_slot, 1))
	if at < 0:
		at = 0
	at = (at + dir + glyphs.length()) % glyphs.length()
	initials = chars.substr(0, initial_slot) + glyphs.substr(at, 1) + chars.substr(initial_slot + 1)


func _refresh_initials() -> void:
	if score_layer == null:
		return
	var label := score_layer.get_node_or_null("Entry") as Label
	if label:
		label.text = "NEW HIGH SCORE\n%s\nStick / A D pick   Jump change   Attack confirm" % initials
		if RunState.attract:
			label.text = "NEW HIGH SCORE\n%s\nDEMO ENTRY" % initials
		else:
			label.text = "NEW HIGH SCORE\n%s\nType A-Z   Stick pick   Attack confirm" % initials


func _toggle_pause() -> void:
	if pack_ui and pack_ui.open:
		pack_ui.set_open(false)
		return
	get_tree().paused = not get_tree().paused
	if pause_label:
		pause_label.visible = get_tree().paused


func _clear_victory_nodes() -> void:
	for node in victory_nodes:
		if is_instance_valid(node):
			node.queue_free()
	victory_nodes.clear()


func _add_scoreboard(host: Node, at: Vector2, track_victory: bool = false) -> void:
	var save := SaveHub.hub()
	if save == null or host == null:
		return
	var board := Label.new()
	board.position = at
	GameFont.paint_ui(board, 8)
	board.add_theme_color_override("font_color", Color("ffe7b0"))
	board.add_theme_color_override("font_outline_color", Color("1a100c"))
	board.add_theme_constant_override("outline_size", 2)
	var lines := "HIGH SCORES"
	var rows := save.load_scores()
	for i in mini(rows.size(), 5):
		var row: Dictionary = rows[i]
		lines += "\n%s  %d" % [str(row.get("initials", "???")), int(row.get("score", 0))]
	board.text = lines
	host.add_child(board)
	if track_victory:
		victory_nodes.append(board)


func _reset_hints() -> void:
	hint_moved = false
	hint_jumped = false
	hint_swung = false
	if hint_label:
		hint_label.visible = false
		hint_label.modulate.a = 1.0


func _tick_hints(_delta: float) -> void:
	if hint_label == null:
		return
	var show := playing and not RunState.attract and not _html_play() and RunState.level_index == 0 and not (hint_moved and hint_jumped and hint_swung)
	if not show:
		if hint_label.visible:
			hint_label.modulate.a = move_toward(hint_label.modulate.a, 0.0, 0.04)
			if hint_label.modulate.a <= 0.02:
				hint_label.visible = false
		return
	if level and level.pauj:
		if absf(level.pauj.velocity.x) > 12.0:
			hint_moved = true
		if not level.pauj.is_on_floor():
			hint_jumped = true
	if Input.is_action_just_pressed("attack"):
		hint_swung = true
	if RunState.using_gamepad:
		hint_label.text = "Stick move    A jump    X swing"
	else:
		hint_label.text = "A D move    Space jump    J swing"
	hint_label.visible = true
	hint_label.modulate.a = 1.0


func _add_sharpen() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	sharpen_rect = ColorRect.new()
	sharpen_rect.position = Vector2.ZERO
	sharpen_rect.size = Vector2(480, 270)
	sharpen_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/ui/sharpen.gdshader")
	mat.set_shader_parameter("amount", 0.16)
	mat.set_shader_parameter("radius", 1.0)
	sharpen_rect.material = mat
	layer.add_child(sharpen_rect)


func _on_start_prompt(event: InputEvent) -> void:
	if playing or title_layer == null:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		AudioHub.play_sfx("ui_confirm.ogg", -2.0, 1.0, 1.0)
		_begin_run(0, false)
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		AudioHub.play_sfx("ui_confirm.ogg", -2.0, 1.0, 1.0)
		_begin_run(0, false)


func _pad_blocked() -> bool:
	return _html_play() or not playing or RunState.attract or (pack_ui != null and pack_ui.open)


func _set_pad_run(dir: int) -> void:
	pad_run_dir = dir
	pan_driving = dir != 0
	if dir > 0:
		Input.action_press("move_right")
		Input.action_release("move_left")
	elif dir < 0:
		Input.action_press("move_left")
		Input.action_release("move_right")
	else:
		Input.action_release("move_left")
		Input.action_release("move_right")


func _tick_touchpad(delta: float) -> void:
	if pinch_lock > 0.0:
		pinch_lock = maxf(pinch_lock - delta, 0.0)
	if _pad_blocked():
		if pan_driving or pad_run_dir != 0:
			_set_pad_run(0)
		return
	if pan_accum.x > 8.0:
		_set_pad_run(1)
		pan_release = 0.2
	elif pan_accum.x < -8.0:
		_set_pad_run(-1)
		pan_release = 0.2
	elif pan_release > 0.0:
		pan_release = maxf(pan_release - delta, 0.0)
		if pan_release <= 0.0 and not mouse_held:
			_set_pad_run(0)
	if pan_accum.y < -10.0:
		Input.action_press("jump")
		pad_jump = true
		pan_accum.y = 0.0
	elif pad_jump:
		Input.action_release("jump")
		pad_jump = false
	if pan_accum.y > 10.0:
		Input.action_press("duck")
		pad_duck = true
	elif pad_duck:
		Input.action_release("duck")
		pad_duck = false
	pan_accum = pan_accum.move_toward(Vector2.ZERO, 22.0 * delta * 60.0)


func _unhandled_input(event: InputEvent) -> void:
	if _html_play():
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and playing and not RunState.attract:
			var web_button := (event as InputEventMouseButton).button_index
			if web_button == MOUSE_BUTTON_WHEEL_UP:
				hot_index = (hot_index + 5) % 6
				PackHub.hub().use_slot(PackHub.hub().PACK + hot_index)
			elif web_button == MOUSE_BUTTON_WHEEL_DOWN:
				hot_index = (hot_index + 1) % 6
				PackHub.hub().use_slot(PackHub.hub().PACK + hot_index)
		elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed and entering_score:
			_nudge_initial(1)
			_refresh_initials()
		return
	if entering_score and event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_nudge_initial(1)
		_refresh_initials()
		return
	if _pad_blocked():
		return
	if event is InputEventPanGesture:
		var pan := event as InputEventPanGesture
		pan_accum += pan.delta
		pan_release = 0.2
		return
	if event is InputEventMagnifyGesture:
		if pinch_lock <= 0.0:
			RunState.auto_run = not RunState.auto_run
			pinch_lock = 0.35
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_WHEEL_UP:
			pan_accum.y -= 14.0
			return
		if mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			pan_accum.y += 14.0
			return
		if mouse.button_index == MOUSE_BUTTON_RIGHT and mouse.pressed:
			Input.action_press("throw_club")
			return
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			if mouse.pressed:
				mouse_held = true
				mouse_dragged = false
				mouse_origin = mouse.position
				var now := Time.get_ticks_msec()
				if now - last_tap_msec <= 280:
					last_tap_msec = 0
				else:
					last_tap_msec = now
			else:
				if mouse_held and not mouse_dragged:
					var view := get_viewport().get_visible_rect().size
					_context_tap(mouse.position.y < view.y * 0.5)
				mouse_held = false
				mouse_dragged = false
				pan_release = 0.2
			return
	if event is InputEventMouseMotion and mouse_held:
		var motion := event as InputEventMouseMotion
		if motion.position.distance_to(mouse_origin) > 12.0:
			mouse_dragged = true
			_set_pad_run(1 if motion.position.x >= mouse_origin.x else -1)
			pan_release = 0.2


func _exit_tree() -> void:
	last_warhead = null
	level = null
	title_layer = null
	debug_hud = null
	touch_pad = null
	pack_ui = null
	attract_bot = null
	AudioHub.stop_theme()
	AudioHub.stop_voice()
