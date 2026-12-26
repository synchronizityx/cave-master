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
var menu_hold: bool = false
var snow_bits: Array[Control] = []
var card_skip: bool = false
var hint_done: Dictionary = {}
var heart_full: Texture2D
var heart_empty: Texture2D
var preload_paths: Array[String] = []
var preload_held: Array[Resource] = []
var cheat_corner: Button
var tutorial_layer: CanvasLayer
var mode_layer: CanvasLayer
var mode_pick_yeah: bool = true
var pending_stage: int = 0
var pending_tutorial_ask: bool = false
var ask_guard: int = 0
var tutorial_guard: int = 0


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
		_boot_pc_fullscreen()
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
	Gauntlet.boot()
	Mode316.boot()
	add_to_group("game")
	var cursor := MenuCursor.new()
	add_child(cursor)
	heart_full = load("res://assets/sprites/fx/hud_heart_full.png")
	heart_empty = load("res://assets/sprites/fx/hud_heart_empty.png")
	_fit_display()
	_add_cheat_corner()
	if DisplayServer.get_name() == "headless":
		if OS.has_feature("last_warhead_standalone"):
			_start_last_warhead()
		else:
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
	if OS.has_feature("last_warhead_standalone"):
		_start_last_warhead()
		return
	_show_title()


func _fit_display() -> void:
	if Mode316.layout_mode == "mobile_portrait":
		RunState.portrait = true
		_apply_layout()
		_sync_touch_deck()
		return
	if Mode316.layout_mode == "mobile_landscape":
		RunState.portrait = false
		_apply_layout()
		_sync_touch_deck()
		return
	if _html_play():
		RunState.portrait = true
		if OS.has_feature("mobile_tester"):
			_shape_mobile_tester_window(true)
		if not OS.has_feature("mobile_tester"):
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR)
		_sync_web_layout()
	else:
		RunState.portrait = false
		_apply_layout()
		_sync_touch_deck()


func _html_play() -> bool:
	if OS.has_feature("last_warhead_standalone"):
		return false
	return OS.has_feature("web") or OS.has_feature("mobile_tester")


func _want_touch_deck() -> bool:
	if Mode316.layout_mode == "mobile_portrait" or Mode316.layout_mode == "mobile_landscape":
		return true
	return touch_pad != null and touch_pad.wants_pad()


func _sync_touch_deck(demo: bool = false) -> void:
	if touch_pad == null:
		return
	var on := _want_touch_deck() and playing and not demo and not RunState.attract
	touch_pad.set_pad_visible(on)
	if on and not touch_pad.wants_pad():
		touch_pad.visible_pad = true
		if touch_pad.root:
			touch_pad.root.visible = true
		touch_pad.refresh_layout()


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
	if Mode316.layout_mode == "mobile_portrait" or Mode316.layout_mode == "mobile_landscape":
		var window := get_window()
		window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
		if Mode316.layout_mode == "mobile_portrait":
			RunState.portrait = true
			window.content_scale_size = Vector2i(480, 854)
		else:
			RunState.portrait = false
			window.content_scale_size = Vector2i(480, 270)
		_layout_hud()
		_sync_touch_deck()
		return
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
	weapon_readout.size = Vector2(110, 12)
	weapon_readout.mouse_filter = Control.MOUSE_FILTER_STOP
	weapon_readout.gui_input.connect(_on_heal_tap)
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
	story.mouse_filter = Control.MOUSE_FILTER_STOP
	story.gui_input.connect(_on_card_tap)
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
	menu_hold = false
	snow_bits.clear()
	if title_layer:
		title_layer.queue_free()
		title_layer = null
	if mode_layer:
		mode_layer.queue_free()
		mode_layer = null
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
	name_label.position = Vector2(200, 28)
	name_label.size = Vector2(260, 16)
	GameFont.paint_ui(name_label, 12, true)
	name_label.add_theme_color_override("font_color", Color(0.78, 0.72, 0.62, 0.72))
	name_label.add_theme_color_override("font_outline_color", Color("2a1810"))
	name_label.add_theme_constant_override("outline_size", 2)
	title_layer.add_child(name_label)
	var edition := Label.new()
	edition.text = "STONE AGE 3:16 EDITION"
	edition.position = Vector2(168, 44)
	edition.size = Vector2(300, 28)
	GameFont.paint_ui(edition, 20, true)
	edition.add_theme_color_override("font_color", Color("f0d48a"))
	edition.add_theme_color_override("font_outline_color", Color("3a2a18"))
	edition.add_theme_constant_override("outline_size", 4)
	var metal := ShaderMaterial.new()
	var metal_shader := Shader.new()
	metal_shader.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec4 tex = texture(TEXTURE, UV);\n\tvec3 metal = mix(vec3(0.78, 0.86, 0.94), vec3(1.0, 0.84, 0.38), UV.y);\n\tCOLOR = vec4(metal, tex.a);\n}\n"
	metal.shader = metal_shader
	edition.material = metal
	title_layer.add_child(edition)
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
	prompt.text = continue_line + "Space / Enter  Start Game\nS  Stage Select\nWait  Demo plays itself\n7  Last Warhead credits\nA D / Stick move   Space / A jump   S / Down duck\nJ / X attack   K / B throw   L throw arrow\nU / RT or E / Y breath   E / Y interact at rift\nTab / View inventory   Q / tap card skip\nH / RB quick heal\nR / LT auto-run   0 retry   P pause   Esc / Menu save\nM mute"
	prompt.position = Vector2(240, 84 if not RunState.portrait else 300)
	prompt.size = Vector2(230, 168 if not RunState.portrait else 220)
	prompt.clip_text = false
	prompt.autowrap_mode = TextServer.AUTOWRAP_OFF
	GameFont.paint_ui(prompt, 7)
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
	version_label.text = "Cave Master v0.5.316a — Stone Age 3:16 Edition"
	version_label.position = Vector2(8, 254 if not RunState.portrait else 830)
	GameFont.paint_ui(version_label, 8)
	version_label.add_theme_color_override("font_color", Color(0.85, 0.8, 0.7, 0.7))
	title_layer.add_child(version_label)
	_add_scoreboard(title_layer, Vector2(8, 168 if not RunState.portrait else 520))
	_maybe_christmas()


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
	get_tree().paused = false
	playing = true
	won = false
	menu_hold = false
	snow_bits.clear()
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
		_sync_touch_deck(demo)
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
	if index < 5:
		_request_stage_art(index + 1)
	AudioHub.play_stage(index)
	if Mode316.enabled:
		Mode316.play_announcer("intro")
		AudioHub.play_theme_316()
	if level.pauj:
		level.pauj.loadout_changed.connect(_refresh)
		Mode316.apply_hero(level.pauj)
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


func _request_stage_art(index: int) -> void:
	_take_preloads(false)
	for suffix in ["bg", "fg"]:
		var path := "res://assets/environments/level%d_%s.png" % [index, suffix]
		if path in preload_paths:
			continue
		ResourceLoader.load_threaded_request(path)
		preload_paths.append(path)


func _take_preloads(block: bool) -> void:
	var left: Array[String] = []
	for path in preload_paths:
		var status := ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_LOADED or status == ResourceLoader.THREAD_LOAD_FAILED or (block and status == ResourceLoader.THREAD_LOAD_IN_PROGRESS):
			var got := ResourceLoader.load_threaded_get(path)
			if got:
				preload_held.append(got)
		elif status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			left.append(path)
	preload_paths = left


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
		AudioHub.play_voice("winter_quote_short.ogg")
		await _winters_card()
	if index == 0:
		AudioHub.play_voice("act_hint_gauntlet.ogg")
	if CARDS.has(index) and not RunState.cards_seen.has(index):
		RunState.cards_seen[index] = true
		await _say(str(CARDS[index]), str(CARD_VOICE[index]))


func _say(text: String, voice_file: String = "") -> void:
	story.text = text
	story.visible = true
	story.position = Vector2(36, 30 if not RunState.portrait else 36)
	story.size = Vector2(408, 48)
	card_skip = false
	if voice_file != "":
		AudioHub.play_voice(voice_file)
	var held := 0.0
	await get_tree().process_frame
	while held < 2.2:
		if _any_skip() or Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
			break
		await get_tree().process_frame
		held += get_process_delta_time()
	story.visible = false


func _pause_story(seconds: float) -> void:
	var held := 0.0
	while held < seconds:
		if _any_skip():
			return
		await get_tree().process_frame
		held += get_process_delta_time()


func _winters_card() -> void:
	var card := ColorRect.new()
	card.color = Color(0.08, 0.05, 0.04, 0.72)
	card.position = Vector2(252, 30 if not RunState.portrait else 40)
	card.size = Vector2(220, 88)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.gui_input.connect(_on_card_tap)
	hud_layer.add_child(card)
	var quote := Label.new()
	quote.text = "As winters come and go, a gap opens in time."
	quote.position = card.position + Vector2(8, 24)
	quote.size = Vector2(204, 44)
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	GameFont.paint_ui(quote, 9)
	quote.add_theme_color_override("font_color", Color("fff6e4"))
	hud_layer.add_child(quote)
	AudioHub.play_voice("quote_winters.ogg")
	var held := 0.0
	await get_tree().process_frame
	while held < 2.2:
		if _any_skip() or Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
			break
		await get_tree().process_frame
		held += get_process_delta_time()
	card.queue_free()
	quote.queue_free()


func _on_card_tap(event: InputEvent) -> void:
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		card_skip = true
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		card_skip = true


func _any_skip() -> bool:
	if RunState.attract:
		return false
	if card_skip:
		card_skip = false
		return true
	return Input.is_action_just_pressed("skip")


func _input(event: InputEvent) -> void:
	_take_precision_touchpad(event)
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var key := event as InputEventKey
		if key.physical_keycode == KEY_F11 or (key.physical_keycode == KEY_ENTER and key.alt_pressed):
			_toggle_pc_fullscreen()
			return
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
		_sync_touch_deck()
	if level and level.pauj and level.pauj.health.current > 0:
		level.pauj.active = true


func _physics_process(delta: float) -> void:
	if RunState.attract and playing and not busy and level and level.pauj:
		attract_bot.tick(level.pauj, delta)


func _process(delta: float) -> void:
	_take_preloads(false)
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
	if sharpen_rect:
		sharpen_rect.visible = playing and title_layer == null and last_warhead == null
	if menu_hold:
		_tick_christmas(delta)
		_tick_mode_ask()
		_tick_tutorial()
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
			_ask_316_mode(0, true)
			return
		if Input.is_action_just_pressed("stage_select"):
			_show_stage_select()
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
	if Input.is_action_just_pressed("cheats"):
		_toggle_cheats()
		return
	if Input.is_action_just_pressed("quick_heal") and not busy and not RunState.attract:
		PackHub.hub().quick_heal()
		return
	if Input.is_action_just_pressed("inventory") and not busy and not RunState.attract:
		if PackHub.hub().near_campfire:
			pack_ui.set_open(true, true)
		else:
			pack_ui.toggle()
		return
	if Input.is_action_just_pressed("interact") and not busy and not RunState.attract:
		if PackHub.hub().near_campfire:
			pack_ui.set_open(true, true)
			return
		if level and level.try_enter_nearby_rift():
			return
		if level and level.pauj and level.pauj.near_interactable():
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
		hp_pips[i].texture = heart_full if i < hp else heart_empty
		hp_pips[i].visible = playing and not won and i < heart_cap
	if hero_face:
		hero_face.visible = playing and not won
	if weapon_readout:
		weapon_readout.text = "%s  HEAL %d" % [RunState.weapon.to_upper(), PackHub.hub().heal_count()]
		weapon_readout.visible = playing and not won
	if stage_banner:
		stage_banner.text = TITLES[clampi(RunState.level_index, 0, TITLES.size() - 1)]
		stage_banner.visible = playing and not won
	hud.visible = false
	if score_label:
		score_label.visible = false
	if stage_banner:
		stage_banner.visible = false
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
	RunState.used_second_wind = true
	AudioHub.play_voice("second_wind.ogg")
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
		if RunState.total_deaths == 0 and not RunState.used_second_wind:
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
	var fangs_now := PackHub.hub().fangs if PackHub.hub() else 0
	var mini_down := level != null and bool(level.get_meta("miniboss_down", false))
	Gauntlet.award_stage(RunState.level_index, RunState.score, fangs_now, RunState.total_deaths, mini_down, not RunState.rifts_found.is_empty())
	var clear_bonus := 1000
	var fang_bonus := fangs_now * 5
	var combo_bonus := RunState.combo_mult() * 100
	RunState.add_score(clear_bonus + fang_bonus + combo_bonus)
	_show_intermission(fangs_now, fang_bonus, combo_bonus, clear_bonus)
	await get_tree().create_timer(1.8).timeout
	if RunState.attract:
		start_level(RunState.level_index + 1)
		return
	if Input.is_action_just_pressed("stage_select"):
		banner.visible = false
		_show_stage_select()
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
	story.position = Vector2(36, 30 if not RunState.portrait else 36)
	story.size = Vector2(408, 16)
	AudioHub.play_voice(voice_file)
	var held := 0.0
	await get_tree().process_frame
	while token == death_token and held < 2.2:
		if _any_skip() or Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
			break
		await get_tree().process_frame
		held += get_process_delta_time()
	if token != death_token:
		return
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
	if level and level.try_enter_nearby_rift():
		return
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
	if banner and not str(banner.text).begins_with("STAGE CLEAR"):
		banner.position = Vector2(40, 110 if not RunState.portrait else 168)
		banner.size = Vector2(400, 50)
	if story:
		story.position = Vector2(36, 30 if not RunState.portrait else 36)
		story.size = Vector2(408, 16)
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
	if sharpen_rect:
		sharpen_rect.size = Vector2(480, tall)
		if sharpen_rect.material:
			(sharpen_rect.material as ShaderMaterial).set_shader_parameter("view_size", Vector2(480, tall))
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
		_sync_touch_deck()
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


func _show_intermission(fangs_now: int = 0, fang_bonus: int = 0, combo_bonus: int = 0, clear_bonus: int = 1000) -> void:
	var stars := Gauntlet.stars[clampi(RunState.level_index, 0, 5)]
	banner.position = Vector2(40, 52)
	banner.size = Vector2(400, 88)
	banner.text = "STAGE CLEAR  %s\nFANGS %d   +%d\nCOMBO x%d   +%d\nCLEAR +%d" % [
		"★".repeat(stars) + "☆".repeat(3 - stars),
		fangs_now, fang_bonus, RunState.combo_mult(), combo_bonus, clear_bonus
	]
	banner.visible = true
	AudioHub.play_fang()
	var art := TextureRect.new()
	art.texture = load("res://assets/environments/extras/lava_chasm_cutscene.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.position = Vector2(80, 168)
	art.size = Vector2(320, 62)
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
		debug_hud.footer.visible = false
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
	if OS.has_feature("last_warhead_standalone"):
		get_tree().quit()
		return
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
	hint_done.clear()
	if hint_label:
		hint_label.visible = false
		hint_label.modulate.a = 1.0


func _tick_hints(_delta: float) -> void:
	if hint_label:
		hint_label.visible = false
	if not playing or RunState.attract or level == null or level.pauj == null:
		return
	var pauj := level.pauj
	for node in get_tree().get_nodes_in_group("hint_spot"):
		if not (node is Node2D):
			continue
		var mark := node as Node2D
		var kind := str(mark.get_meta("kind", ""))
		var label := mark.get_meta("label", null) as Label
		var inside := absf(pauj.global_position.x - mark.global_position.x) < 56.0 and absf(pauj.global_position.y - mark.global_position.y) < 64.0
		if inside and not bool(mark.get_meta("done", false)):
			if kind == "move" and absf(pauj.velocity.x) > 12.0:
				mark.set_meta("done", true)
			elif kind == "run" and absf(pauj.velocity.x) > pauj.walk_speed + 8.0:
				mark.set_meta("done", true)
			elif kind == "jump" and not pauj.is_on_floor():
				mark.set_meta("done", true)
			elif kind == "duck" and (pauj.ducking or Input.is_action_pressed("duck")):
				mark.set_meta("done", true)
			elif kind == "attack" and Input.is_action_just_pressed("attack"):
				mark.set_meta("done", true)
			elif kind == "throw" and (Input.is_action_just_pressed("throw_club") or Input.is_action_just_pressed("throw_arrow")):
				mark.set_meta("done", true)
			elif kind == "trade" and pack_ui and pack_ui.open:
				mark.set_meta("done", true)
		if label:
			label.visible = inside and not bool(mark.get_meta("done", false))
			if absf(pauj.global_position.x - mark.global_position.x) < 18.0:
				label.position.y = -46.0
			else:
				label.position.y = -30.0


func _add_sharpen() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	sharpen_rect = ColorRect.new()
	sharpen_rect.position = Vector2.ZERO
	sharpen_rect.size = Vector2(480, 854 if RunState.portrait else 270)
	sharpen_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/ui/world_pass.gdshader")
	mat.set_shader_parameter("view_size", Vector2(480, 854 if RunState.portrait else 270))
	mat.set_shader_parameter("soften", 0.22)
	mat.set_shader_parameter("pixel_mix", 0.38)
	sharpen_rect.material = mat
	layer.add_child(sharpen_rect)


func _on_start_prompt(event: InputEvent) -> void:
	if playing or title_layer == null:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		AudioHub.play_sfx("ui_confirm.ogg", -2.0, 1.0, 1.0)
		_ask_316_mode(0, true)
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		AudioHub.play_sfx("ui_confirm.ogg", -2.0, 1.0, 1.0)
		_ask_316_mode(0, true)


func _pad_blocked() -> bool:
	return OS.has_feature("mobile_tester") or not playing or RunState.attract or get_tree().paused or (pack_ui != null and pack_ui.open)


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
	if pan_accum.x > 4.0:
		_set_pad_run(1)
		pan_release = 0.38
	elif pan_accum.x < -4.0:
		_set_pad_run(-1)
		pan_release = 0.38
	elif pan_release > 0.0:
		pan_release = maxf(pan_release - delta, 0.0)
		if pan_release <= 0.0 and not mouse_held:
			_set_pad_run(0)
	elif pad_run_dir != 0 and level and level.pauj and not level.pauj.is_on_floor():
		_set_pad_run(pad_run_dir)
	if pan_accum.y < -8.0:
		Input.action_press("jump")
		pad_jump = true
		pan_accum.y = 0.0
		if pad_run_dir != 0:
			_set_pad_run(pad_run_dir)
			pan_release = maxf(pan_release, 0.38)
	elif pad_jump:
		Input.action_release("jump")
		pad_jump = false
		if pad_run_dir != 0:
			_set_pad_run(pad_run_dir)
	if pan_accum.y > 8.0:
		Input.action_press("duck")
		pad_duck = true
	elif pad_duck:
		Input.action_release("duck")
		pad_duck = false
	pan_accum.x = move_toward(pan_accum.x, 0.0, 8.0 * delta * 60.0)
	pan_accum.y = move_toward(pan_accum.y, 0.0, 18.0 * delta * 60.0)


func _take_precision_touchpad(event: InputEvent) -> void:
	if _html_play() or _pad_blocked():
		return
	if event is InputEventPanGesture:
		var pan := event as InputEventPanGesture
		pan_accum += pan.delta
		pan_release = 0.28
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMagnifyGesture:
		if pinch_lock <= 0.0:
			RunState.auto_run = not RunState.auto_run
			pinch_lock = 0.35
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if not mouse.pressed:
			return
		match mouse.button_index:
			MOUSE_BUTTON_WHEEL_LEFT:
				pan_accum.x -= 16.0
				pan_release = 0.28
				get_viewport().set_input_as_handled()
			MOUSE_BUTTON_WHEEL_RIGHT:
				pan_accum.x += 16.0
				pan_release = 0.28
				get_viewport().set_input_as_handled()
			MOUSE_BUTTON_WHEEL_UP:
				pan_accum.y -= 16.0
				pan_release = 0.28
				get_viewport().set_input_as_handled()
			MOUSE_BUTTON_WHEEL_DOWN:
				pan_accum.y += 16.0
				pan_release = 0.28
				get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if _html_play() and DisplayServer.get_name() != "headless":
		var canvas := get_viewport()
		if canvas:
			canvas.gui_release_focus()
		get_window().grab_focus()
	if _html_play():
		if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed and entering_score:
			_nudge_initial(1)
			_refresh_initials()
			return
		if event is InputEventPanGesture:
			var web_pan := event as InputEventPanGesture
			pan_accum += web_pan.delta
			pan_release = 0.2
			return
		if event is InputEventMouseButton:
			var web_mouse := event as InputEventMouseButton
			if web_mouse.button_index == MOUSE_BUTTON_WHEEL_LEFT:
				pan_accum.x -= 14.0
				pan_release = 0.2
				return
			if web_mouse.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
				pan_accum.x += 14.0
				pan_release = 0.2
				return
			if web_mouse.button_index == MOUSE_BUTTON_WHEEL_UP:
				pan_accum.y -= 14.0
				return
			if web_mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				pan_accum.y += 14.0
				return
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
			if pan_driving or pan_release > 0.0 or pad_run_dir != 0:
				Input.action_press("jump")
				pad_jump = true
				if pad_run_dir != 0:
					_set_pad_run(pad_run_dir)
			else:
				Input.action_press("throw_club")
			return
		if mouse.button_index == MOUSE_BUTTON_RIGHT and not mouse.pressed:
			Input.action_release("throw_club")
			if pad_jump:
				Input.action_release("jump")
				pad_jump = false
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
	_take_preloads(true)
	preload_held.clear()
	last_warhead = null
	level = null
	title_layer = null
	debug_hud = null
	touch_pad = null
	pack_ui = null
	attract_bot = null
	AudioHub.stop_theme()
	AudioHub.stop_voice()


func _on_heal_tap(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		PackHub.hub().quick_heal()
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		PackHub.hub().quick_heal()


func _maybe_christmas() -> void:
	if title_layer == null or not Gauntlet.christmas_today():
		return
	var garland := TextureRect.new()
	garland.texture = load("res://assets/sprites/mode_316/xmas_garland.png")
	garland.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	garland.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	garland.position = Vector2(8, 2)
	garland.size = Vector2(150, 22)
	garland.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_layer.add_child(garland)
	var strip := load("res://assets/sprites/mode_316/snowflake_strip.png") as Texture2D
	for i in 28:
		var flake := TextureRect.new()
		var atlas := AtlasTexture.new()
		atlas.atlas = strip
		atlas.region = Rect2((i % 4) * 64, 0, 64, 64)
		flake.texture = atlas
		var depth := i % 3
		var side := 8.0 + float(depth) * 5.0
		flake.size = Vector2(side, side)
		flake.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		flake.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		flake.position = Vector2(float((i * 47) % 470), float((i * 29) % 250))
		flake.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flake.modulate = Color(1, 1, 1, 0.45 + float(depth) * 0.16)
		flake.set_meta("fall", 10.0 + float(depth) * 12.0)
		title_layer.add_child(flake)
		snow_bits.append(flake)


func _tick_christmas(delta: float) -> void:
	if snow_bits.is_empty() or title_layer == null:
		return
	var tall := 854.0 if RunState.portrait else 270.0
	for flake in snow_bits:
		if not is_instance_valid(flake):
			continue
		var fall := float(flake.get_meta("fall", 18.0))
		flake.position.y += fall * delta
		flake.position.x += sin(flake.position.y * 0.08) * (6.0 + fall * 0.12) * delta
		if flake.position.y > tall:
			flake.position.y = -8.0


func _add_cheat_corner() -> void:
	if not (OS.has_feature("mobile_tester") or OS.has_feature("web")):
		return
	cheat_corner = Button.new()
	cheat_corner.text = ""
	cheat_corner.focus_mode = Control.FOCUS_NONE
	cheat_corner.modulate = Color(1, 1, 1, 0.18)
	cheat_corner.position = Vector2(2, 248)
	cheat_corner.size = Vector2(14, 14)
	cheat_corner.pressed.connect(_toggle_cheats)
	hud_layer.add_child(cheat_corner)


func _show_stage_select() -> void:
	Gauntlet.boot()
	menu_hold = true
	snow_bits.clear()
	playing = false
	if title_layer:
		title_layer.queue_free()
		title_layer = null
	title_layer = CanvasLayer.new()
	title_layer.layer = 22
	add_child(title_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.05, 0.04, 0.03, 1)
	dim.size = Vector2(480, 854 if RunState.portrait else 270)
	title_layer.add_child(dim)
	var title := Label.new()
	title.text = "STAGE SELECT    PRESTIGE %d" % Gauntlet.prestige_level
	title.position = Vector2(16, 10)
	GameFont.paint_ui(title, 12, true)
	title.add_theme_color_override("font_color", Color("ffe08a"))
	title_layer.add_child(title)
	for i in 6:
		var row := Button.new()
		var mark := ""
		for s in 3:
			mark += "★" if Gauntlet.stars[i] > s else "☆"
		row.text = "L%d  %s  BEST %d" % [i, mark, Gauntlet.best[i]]
		row.position = Vector2(16, 36 + i * 28)
		row.size = Vector2(300, 24)
		GameFont.paint_ui(row, 10)
		var stage := i
		row.disabled = i > Gauntlet.unlocked_stage and i > 0
		row.pressed.connect(func() -> void: _ask_316_mode(stage, false))
		title_layer.add_child(row)
	var skins := Button.new()
	skins.text = "SKINS"
	skins.position = Vector2(330, 36)
	skins.size = Vector2(120, 24)
	GameFont.paint_ui(skins, 10, true)
	skins.pressed.connect(_show_skins)
	title_layer.add_child(skins)
	var mammoth := Button.new()
	mammoth.text = "MAMMOTH"
	mammoth.position = Vector2(330, 96)
	mammoth.size = Vector2(120, 24)
	GameFont.paint_ui(mammoth, 10, true)
	mammoth.pressed.connect(_start_mammoth)
	title_layer.add_child(mammoth)
	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(330, 68)
	back.size = Vector2(120, 24)
	GameFont.paint_ui(back, 10, true)
	back.pressed.connect(_show_title)
	title_layer.add_child(back)


func _show_skins() -> void:
	Gauntlet.boot()
	menu_hold = true
	get_tree().paused = playing
	snow_bits.clear()
	if title_layer:
		title_layer.queue_free()
		title_layer = null
	title_layer = CanvasLayer.new()
	title_layer.layer = 22
	add_child(title_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.03, 0.03, 0.94)
	dim.size = Vector2(480, 854 if RunState.portrait else 270)
	title_layer.add_child(dim)
	var i := 0
	for row in Gauntlet.SKINS:
		var button := Button.new()
		var open := Gauntlet.skin_open(str(row.id))
		button.text = str(row.name)
		if Gauntlet.skin == str(row.id):
			button.text = "%s  ON" % str(row.name)
		var col := 0 if i < 5 else 1
		var row_i := i if i < 5 else i - 5
		button.position = Vector2(16 + col * 230, 16 + row_i * 28)
		button.size = Vector2(214, 24)
		button.disabled = not open
		GameFont.paint_ui(button, 10, true)
		var id := str(row.id)
		button.pressed.connect(func() -> void:
			Gauntlet.set_skin(id)
			_show_skins()
		)
		title_layer.add_child(button)
		i += 1
	var back := Button.new()
	back.text = "BACK"
	back.position = Vector2(186, 168)
	back.size = Vector2(108, 24)
	GameFont.paint_ui(back, 10, true)
	back.pressed.connect(func() -> void:
		if playing:
			get_tree().paused = false
			if title_layer:
				title_layer.queue_free()
				title_layer = null
			menu_hold = false
			return
		get_tree().paused = false
		_show_stage_select()
	)
	title_layer.add_child(back)


func _start_mammoth() -> void:
	get_tree().paused = false
	playing = true
	won = false
	menu_hold = false
	snow_bits.clear()
	RunState.attract = false
	if title_layer:
		title_layer.queue_free()
		title_layer = null
	if level:
		level.queue_free()
		level = null
	level = MammothMatch.new()
	level.cleared.connect(_on_cleared)
	level.failed.connect(_on_failed)
	add_child(level)
	if touch_pad:
		_sync_touch_deck()
	_refresh()


func _toggle_cheats() -> void:
	var existing := get_node_or_null("Cheats")
	if existing:
		existing.queue_free()
		get_tree().paused = false
		return
	var layer := CanvasLayer.new()
	layer.name = "Cheats"
	layer.layer = 70
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	var panel := ColorRect.new()
	panel.color = Color(0.04, 0.03, 0.03, 0.92)
	panel.size = Vector2(480, 270)
	layer.add_child(panel)
	var y := 8.0
	for i in 6:
		_cheat_button(layer, "L%d" % i, Vector2(8, y), func() -> void: _begin_run(i, false))
		y += 22.0
	_cheat_button(layer, "GOD", Vector2(80, 8), func() -> void: Gauntlet.god_mode = not Gauntlet.god_mode)
	_cheat_button(layer, "HEAL", Vector2(140, 8), func() -> void:
		if level and level.pauj:
			level.pauj.health.heal(level.pauj.health.maximum)
	)
	_cheat_button(layer, "+500", Vector2(200, 8), func() -> void: PackHub.hub().add_fangs(500))
	_cheat_button(layer, "WARHEAD", Vector2(260, 8), _start_last_warhead)
	_cheat_button(layer, "STARS 3", Vector2(340, 8), func() -> void:
		for i in 6:
			Gauntlet.set_stars(i, 3)
		Gauntlet.unlock_all_stages()
	)
	_cheat_button(layer, "RESET STARS", Vector2(340, 32), Gauntlet.reset_stars)
	_cheat_button(layer, "LVL 50", Vector2(340, 56), func() -> void: Gauntlet.set_prestige(50))
	_cheat_button(layer, "ALL SKINS", Vector2(340, 80), func() -> void:
		Gauntlet.unlock_all_skins = true
		Gauntlet.save()
	)
	_cheat_button(layer, "ACT1", Vector2(80, 32), func() -> void: _cheat_warp(0, 80.0))
	_cheat_button(layer, "ACT2", Vector2(150, 32), func() -> void: _cheat_warp(RunState.level_index, float(Gauntlet.act_bounds(RunState.level_index)[0]) + 20.0))
	_cheat_button(layer, "ACT3", Vector2(220, 32), func() -> void: _cheat_warp(RunState.level_index, float(Gauntlet.act_bounds(RunState.level_index)[1]) + 20.0))
	_cheat_button(layer, "MINI", Vector2(80, 56), func() -> void: _cheat_warp(RunState.level_index, float(Gauntlet.act_bounds(RunState.level_index)[1]) + 160.0))
	_cheat_button(layer, "BOSS", Vector2(150, 56), func() -> void: _cheat_warp(5, 5200.0))
	_cheat_button(layer, "RIFT1", Vector2(80, 80), func() -> void: _cheat_warp(1, 1888.0))
	_cheat_button(layer, "RIFT2", Vector2(150, 80), func() -> void: _cheat_warp(2, 2100.0))
	_cheat_button(layer, "RIFT3", Vector2(220, 80), func() -> void: _cheat_warp(3, 2400.0))
	_cheat_button(layer, "RIFT4", Vector2(80, 104), func() -> void: _cheat_warp(4, 2600.0))
	_cheat_button(layer, "RIFT5", Vector2(150, 104), func() -> void: _cheat_warp(5, 2800.0))
	_cheat_button(layer, "LVL 1", Vector2(220, 104), func() -> void: Gauntlet.set_prestige(1))
	_cheat_button(layer, "LVL 15", Vector2(290, 104), func() -> void: Gauntlet.set_prestige(15))
	_cheat_button(layer, "LVL 25", Vector2(80, 128), func() -> void: Gauntlet.set_prestige(25))
	_cheat_button(layer, "STAR0", Vector2(150, 128), func() -> void: Gauntlet.set_stars(RunState.level_index, 0))
	_cheat_button(layer, "STAR1", Vector2(220, 128), func() -> void: Gauntlet.set_stars(RunState.level_index, 1))
	_cheat_button(layer, "STAR2", Vector2(80, 152), func() -> void: Gauntlet.set_stars(RunState.level_index, 2))
	_cheat_button(layer, "UNLOCK", Vector2(150, 152), Gauntlet.unlock_all_stages)
	_cheat_button(layer, "RESET SKIN", Vector2(220, 152), func() -> void:
		Gauntlet.unlock_all_skins = false
		Gauntlet.set_skin("plain")
	)
	_cheat_button(layer, "316 ON" if Mode316.enabled else "316 OFF", Vector2(8, 176), func() -> void:
		Mode316.set_enabled(not Mode316.enabled)
		if level and level.pauj:
			Mode316.apply_hero(level.pauj)
		_toggle_cheats()
		_toggle_cheats()
	)
	_cheat_button(layer, "SIGNS ON" if Mode316.real_signs else "SIGNS OFF", Vector2(88, 176), func() -> void:
		Mode316.set_real_signs(not Mode316.real_signs)
		_toggle_cheats()
		_toggle_cheats()
	)
	_cheat_button(layer, "PC" if Mode316.layout_mode == "pc" else ("PORT" if Mode316.layout_mode == "mobile_portrait" else "LAND"), Vector2(168, 176), func() -> void:
		if Mode316.layout_mode == "pc":
			Mode316.set_layout("mobile_portrait")
		elif Mode316.layout_mode == "mobile_portrait":
			Mode316.set_layout("mobile_landscape")
		else:
			Mode316.set_layout("pc")
		_fit_display()
		_toggle_cheats()
		_toggle_cheats()
	)
	_cheat_button(layer, "MAMMOTH", Vector2(248, 176), func() -> void:
		_toggle_cheats()
		_start_mammoth()
	)
	_cheat_button(layer, "SKINS", Vector2(328, 176), func() -> void:
		_toggle_cheats()
		_show_skins()
	)
	_cheat_button(layer, "EZ ON" if Gauntlet.ez_mode else "EZ OFF", Vector2(8, 200), func() -> void:
		Gauntlet.set_ez_mode(not Gauntlet.ez_mode)
		if level and level.pauj:
			level.pauj.refresh_weapon()
		_toggle_cheats()
		_toggle_cheats()
	)
	_cheat_button(layer, "PTERO", Vector2(88, 200), func() -> void:
		_toggle_cheats()
		if level and level.pauj:
			load("res://scripts/cave_master/mount.gd").call_kind(level.pauj, "pterodactyl")
	)
	_cheat_button(layer, "TRIKE", Vector2(168, 200), func() -> void:
		_toggle_cheats()
		if level and level.pauj:
			load("res://scripts/cave_master/mount.gd").call_kind(level.pauj, "triceratops")
	)
	_cheat_button(layer, "OSTRI", Vector2(248, 200), func() -> void:
		_toggle_cheats()
		if level and level.pauj:
			load("res://scripts/cave_master/mount.gd").call_kind(level.pauj, "ostrich")
	)
	_cheat_button(layer, "CLOSE", Vector2(340, 230), _toggle_cheats)
	get_tree().paused = true


func _cheat_warp(stage: int, x: float) -> void:
	_toggle_cheats()
	if not playing or RunState.level_index != stage:
		_begin_run(stage, false)
	if level and level.pauj:
		level.pauj.warp_to(Vector2(x, level.pauj.global_position.y))


func _boot_pc_fullscreen() -> void:
	if OS.has_feature("web") or OS.has_feature("mobile_tester"):
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _toggle_pc_fullscreen() -> void:
	if OS.has_feature("web") or OS.has_feature("mobile_tester"):
		return
	var mode := DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _ask_316_mode(stage: int, then_tutorial: bool) -> void:
	if mode_layer:
		return
	pending_stage = stage
	pending_tutorial_ask = then_tutorial
	mode_pick_yeah = true
	ask_guard = 2
	menu_hold = true
	if title_layer:
		title_layer.visible = false
	var view := Vector2(480, 854 if RunState.portrait else 270)
	var top := 318.0 if RunState.portrait else 52.0
	mode_layer = CanvasLayer.new()
	mode_layer.layer = 31
	add_child(mode_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.02, 0.94)
	dim.size = view
	mode_layer.add_child(dim)
	var panel := Panel.new()
	panel.position = Vector2(54, top)
	panel.size = Vector2(372, 156)
	panel.add_theme_stylebox_override("panel", _gold_panel())
	mode_layer.add_child(panel)
	var ask := Label.new()
	ask.text = "316 MODE?"
	ask.position = Vector2(70, top + 12)
	ask.size = Vector2(340, 28)
	ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(ask, 18, true)
	ask.add_theme_color_override("font_color", Color("fff4d8"))
	mode_layer.add_child(ask)
	var hint := Label.new()
	hint.text = "YEAH  ringside chaos      NO  classic cave run"
	hint.position = Vector2(70, top + 46)
	hint.size = Vector2(340, 16)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(hint, 8)
	hint.add_theme_color_override("font_color", Color("f0d48a"))
	mode_layer.add_child(hint)
	var yeah := Button.new()
	yeah.name = "Yeah"
	yeah.text = "YEAH"
	yeah.position = Vector2(108, top + 78)
	yeah.size = Vector2(112, 32)
	GameFont.paint_ui(yeah, 13, true)
	yeah.pressed.connect(func() -> void: _finish_316_mode(true))
	mode_layer.add_child(yeah)
	var no := Button.new()
	no.name = "No"
	no.text = "NO"
	no.position = Vector2(260, top + 78)
	no.size = Vector2(112, 32)
	GameFont.paint_ui(no, 13, true)
	no.pressed.connect(func() -> void: _finish_316_mode(false))
	mode_layer.add_child(no)
	var keys := Label.new()
	keys.text = "Left / Right chooses     Space / A starts"
	keys.position = Vector2(70, top + 120)
	keys.size = Vector2(340, 16)
	keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(keys, 8)
	keys.add_theme_color_override("font_color", Color("d8c8a0"))
	mode_layer.add_child(keys)
	_paint_316_pick()


func _gold_panel() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.06, 0.04, 0.96)
	style.border_color = Color("d4af37")
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.shadow_color = Color(0.83, 0.68, 0.22, 0.28)
	style.shadow_size = 8
	return style


func _paint_316_pick() -> void:
	if mode_layer == null:
		return
	var yeah := mode_layer.get_node_or_null("Yeah") as Button
	var no := mode_layer.get_node_or_null("No") as Button
	if yeah:
		yeah.modulate = Color(1.15, 1.05, 0.7) if mode_pick_yeah else Color(0.7, 0.7, 0.7)
	if no:
		no.modulate = Color(1.15, 1.05, 0.7) if not mode_pick_yeah else Color(0.7, 0.7, 0.7)


func _tick_mode_ask() -> void:
	if mode_layer == null:
		return
	if ask_guard > 0:
		ask_guard -= 1
		return
	if Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right"):
		mode_pick_yeah = not mode_pick_yeah
		_paint_316_pick()
	elif Input.is_action_just_pressed("confirm") or Input.is_action_just_pressed("jump"):
		_finish_316_mode(mode_pick_yeah)


func _finish_316_mode(yeah: bool) -> void:
	if mode_layer:
		mode_layer.queue_free()
		mode_layer = null
	Mode316.set_enabled(yeah)
	if pending_tutorial_ask:
		_ask_tutorial()
		return
	menu_hold = false
	_begin_run(pending_stage, false)


func _ask_tutorial() -> void:
	if tutorial_layer:
		return
	menu_hold = true
	tutorial_guard = 2
	if title_layer:
		title_layer.visible = false
	var view := Vector2(480, 854 if RunState.portrait else 270)
	var top := 330.0 if RunState.portrait else 62.0
	tutorial_layer = CanvasLayer.new()
	tutorial_layer.layer = 30
	add_child(tutorial_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.02, 0.94)
	dim.size = view
	tutorial_layer.add_child(dim)
	var panel := Panel.new()
	panel.position = Vector2(70, top)
	panel.size = Vector2(340, 132)
	panel.add_theme_stylebox_override("panel", _gold_panel())
	tutorial_layer.add_child(panel)
	var ask := Label.new()
	ask.text = "Do you need a tutorial?"
	ask.position = Vector2(86, top + 16)
	ask.size = Vector2(308, 24)
	ask.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(ask, 14, true)
	ask.add_theme_color_override("font_color", Color("fff4d8"))
	tutorial_layer.add_child(ask)
	var yeah := Button.new()
	yeah.text = "YEAH"
	yeah.position = Vector2(108, top + 58)
	yeah.size = Vector2(112, 32)
	GameFont.paint_ui(yeah, 13, true)
	yeah.pressed.connect(func() -> void: _finish_tutorial(true))
	tutorial_layer.add_child(yeah)
	var no := Button.new()
	no.text = "NO"
	no.position = Vector2(260, top + 58)
	no.size = Vector2(112, 32)
	GameFont.paint_ui(no, 13, true)
	no.pressed.connect(func() -> void: _finish_tutorial(false))
	tutorial_layer.add_child(no)
	var keys := Label.new()
	keys.text = "Space / A  tutorial      P  skip"
	keys.position = Vector2(86, top + 100)
	keys.size = Vector2(308, 16)
	keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	GameFont.paint_ui(keys, 8)
	keys.add_theme_color_override("font_color", Color("d8c8a0"))
	tutorial_layer.add_child(keys)


func _tick_tutorial() -> void:
	if tutorial_layer == null:
		return
	if tutorial_guard > 0:
		tutorial_guard -= 1
		return
	if Input.is_action_just_pressed("confirm") or Input.is_action_just_pressed("jump"):
		_finish_tutorial(true)
	elif Input.is_action_just_pressed("pause"):
		_finish_tutorial(false)


func _finish_tutorial(need_tutorial: bool) -> void:
	if tutorial_layer:
		tutorial_layer.queue_free()
		tutorial_layer = null
	menu_hold = false
	if need_tutorial:
		AudioHub.play_voice("tut_duck.ogg")
		AudioHub.play_voice("tut_throw.ogg")
		_begin_run(0, false)
		return
	_begin_run(1, false)
	_grant_skip_pack()


func _grant_skip_pack() -> void:
	var pack := PackHub.hub()
	if pack == null:
		return
	pack.add_fangs(12)
	pack.add_item("wild_berries", 3)
	pack.add_item("flint_spear", 3)
	pack.add_item("sling_stones", 6)
	var bonus := ["bone_charm", "cooked_haunch", "healing_salve", "hatchet", "throwing_axe", "medicinal_roots"]
	pack.add_item(str(bonus[randi() % bonus.size()]), 1)
	pack.add_item(str(bonus[randi() % bonus.size()]), 1)


func touchpad_jump_keeps_run() -> bool:
	_set_pad_run(1)
	pan_accum = Vector2(12, -16)
	_tick_touchpad(0.016)
	var held := pad_run_dir == 1 and Input.is_action_pressed("move_right")
	if pad_jump:
		Input.action_release("jump")
		pad_jump = false
	_set_pad_run(0)
	return held


func _cheat_button(layer: CanvasLayer, text: String, at: Vector2, cb: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.position = at
	button.size = Vector2(76 if text.length() > 7 else 68, 20)
	GameFont.paint_ui(button, 8)
	button.pressed.connect(cb)
	layer.add_child(button)
