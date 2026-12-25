extends Node

## Title, stage select, Levels 0-4, boss bar, and victory.

const TITLES := [
	"LEVEL 0   SUNNY SURFACE",
	"LEVEL 1   SUNKEN JUNGLE",
	"LEVEL 2   MAGMA CAVERNS",
	"LEVEL 3   PURE ICE CAVERN",
	"LEVEL 4   ABYSSAL SANCTUM",
]

var level: LevelStage
var hud: Label
var banner: Label
var title_layer: CanvasLayer
var boss_bar: ColorRect
var boss_fill: ColorRect
var busy: bool = false
var playing: bool = false
var won: bool = false
var hp_pips: Array[ColorRect] = []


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


func _show_title() -> void:
	playing = false
	won = false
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
	prompt.text = "Space  Start Game\n1-5  Stage Select\nA D move   Shift sprint   S duck\nJ club   K throw   L arrow   U lava"
	prompt.position = Vector2(214, 108)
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
	if title_layer:
		title_layer.queue_free()
		title_layer = null
	start_level(index)


func start_level(index: int) -> void:
	busy = false
	banner.visible = false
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
		_:
			level = Level4.new()
	level.cleared.connect(_on_cleared)
	level.failed.connect(_on_failed)
	if level is Level4:
		(level as Level4).boss_changed.connect(_on_boss_changed)
	add_child(level)
	if level.pauj:
		level.pauj.loadout_changed.connect(_refresh)
	_refresh()
	banner.text = TITLES[clampi(index, 0, TITLES.size() - 1)]
	banner.visible = true
	await get_tree().create_timer(1.1).timeout
	if not busy:
		banner.visible = false


func _process(_delta: float) -> void:
	if won:
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("restart"):
			_begin_run(0)
		return
	if not playing:
		if Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("attack"):
			_begin_run(0)
			return
		for i in 5:
			if Input.is_physical_key_pressed(KEY_1 + i):
				_begin_run(i)
				return
		return
	if Input.is_action_just_pressed("restart") and not busy:
		start_level(RunState.level_index)
	_refresh()


func _refresh() -> void:
	var club := "CLUB" if RunState.club_in_hand else "CLUB OUT"
	var lava := ""
	if RunState.lava > 0.0:
		lava = "   LAVA %.0f" % ceil(RunState.lava)
	var hp := 0
	if level and level.pauj and level.pauj.health:
		hp = level.pauj.health.current
	for i in hp_pips.size():
		hp_pips[i].color = Color("d45a3a") if i < hp else Color("3a2a24")
		hp_pips[i].visible = playing and not won
	hud.visible = playing and not won
	if not playing:
		return
	hud.text = "STAGE %d    %s    ARROWS %d%s" % [RunState.level_index, club, RunState.arrows, lava]


func _on_boss_changed(current: int, maximum: int) -> void:
	boss_bar.visible = true
	boss_fill.visible = true
	var ratio := 0.0 if maximum <= 0 else float(current) / float(maximum)
	boss_fill.size.x = 200.0 * ratio


func _on_failed() -> void:
	if busy:
		return
	busy = true
	banner.text = "The wild takes you.\nR to try again"
	banner.visible = true
	if level and level.pauj:
		level.pauj.active = false


func _on_cleared() -> void:
	if busy:
		return
	busy = true
	if level and level.pauj:
		level.pauj.active = false
	if RunState.level_index >= 4:
		won = true
		playing = false
		boss_bar.visible = false
		boss_fill.visible = false
		banner.text = "The sanctum is quiet.\nSpace to play again"
		banner.visible = true
		return
	banner.text = "The cave mouth opens.\nNext stage"
	banner.visible = true
	await get_tree().create_timer(1.2).timeout
	start_level(RunState.level_index + 1)
