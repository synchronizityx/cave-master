extends Node

## Runs Level 0, then Level 1. R restarts the current level.

var level: LevelStage
var hud: Label
var banner: Label
var busy: bool = false


func _ready() -> void:
	_build_hud()
	start_level(0)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(8, 6)
	hud.add_theme_font_size_override("font_size", 10)
	hud.add_theme_color_override("font_color", Color("f4efe4"))
	layer.add_child(hud)
	banner = Label.new()
	banner.position = Vector2(40, 110)
	banner.size = Vector2(400, 50)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.add_theme_font_size_override("font_size", 14)
	banner.add_theme_color_override("font_color", Color("fff6e4"))
	banner.visible = false
	layer.add_child(banner)


func start_level(index: int) -> void:
	busy = false
	banner.visible = false
	if level:
		level.queue_free()
		level = null
	RunState.begin_level(index)
	if index == 0:
		level = Level0.new()
	else:
		level = Level1.new()
	add_child(level)
	level.cleared.connect(_on_cleared)
	level.failed.connect(_on_failed)
	if level.pauj:
		level.pauj.loadout_changed.connect(_refresh)
	_refresh()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("restart") and not busy:
		start_level(RunState.level_index)
	_refresh()


func _refresh() -> void:
	var title := "LEVEL 0   SUNNY SURFACE" if RunState.level_index == 0 else "LEVEL 1   SUNKEN JUNGLE"
	var club := "CLUB" if RunState.club_in_hand else "CLUB OUT"
	var lava := ""
	if RunState.lava > 0.0:
		lava = "   LAVA %.0f" % ceil(RunState.lava)
	var hp := 0
	if level and level.pauj and level.pauj.health:
		hp = level.pauj.health.current
	hud.text = "%s\nHP %d   %s   ARROWS %d%s\nShift sprint   S duck   J club   K throw club   L arrow   U lava" % [title, hp, club, RunState.arrows, lava]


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
	if RunState.level_index == 0:
		banner.text = "The cave mouth.\nLevel 1"
		banner.visible = true
		await get_tree().create_timer(1.2).timeout
		start_level(1)
	else:
		banner.text = "The man-eater falls.\nLevel 2 waits below."
		banner.visible = true
