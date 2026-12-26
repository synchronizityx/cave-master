class_name DebugHud
extends CanvasLayer

## Early-build titlebar breadcrumb and F12 / camera-button screenshots.

const VERSION := "v0.5.316a"
const SHOT_DIR_NAME := "Cave Master SCREENS"

var game: Node
var footer: Label
var cam_btn: Button
var toast_left: float = 0.0


func setup(host: Node) -> void:
	game = host
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	footer = Label.new()
	footer.visible = false
	footer.position = Vector2(4, 256)
	footer.size = Vector2(472, 12)
	GameFont.paint_ui(footer, 7)
	footer.add_theme_color_override("font_color", Color(0.95, 0.9, 0.75, 0.85))
	footer.add_theme_color_override("font_outline_color", Color("1a100c"))
	footer.add_theme_constant_override("outline_size", 2)
	add_child(footer)
	if OS.has_feature("mobile_tester") or OS.has_feature("web"):
		cam_btn = Button.new()
		cam_btn.text = ""
		cam_btn.focus_mode = Control.FOCUS_NONE
		cam_btn.position = Vector2(452, 32)
		cam_btn.size = Vector2(22, 16)
		cam_btn.tooltip_text = "Screenshot"
		var glyph := _CamGlyph.new()
		glyph.position = Vector2(3, 2)
		glyph.size = Vector2(16, 12)
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cam_btn.add_child(glyph)
		cam_btn.pressed.connect(capture)
		add_child(cam_btn)


func _process(delta: float) -> void:
	_refresh_title()
	if toast_left > 0.0:
		toast_left -= delta
	if cam_btn:
		var tall := 854.0 if RunState.portrait else 270.0
		cam_btn.position = Vector2(448, 32 if not RunState.portrait else 36)
		footer.position.y = tall - 14.0
	if Input.is_action_just_pressed("screenshot"):
		capture()


func _refresh_title() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var window := get_window()
	if window == null:
		return
	window.title = breadcrumb()


func breadcrumb() -> String:
	var mode := "Mobile" if (OS.has_feature("mobile_tester") or OS.has_feature("web")) else "PC"
	var place := _place()
	var mark := _landmark()
	var x := 0
	var level := _level()
	if level and level.pauj:
		x = int(level.pauj.global_position.x)
	return "Cave Master %s — Stone Age 3:16 Edition [%s] — %s (x=%d | %s)" % [VERSION, mode, place, x, mark]


func capture() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var pictures := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	if pictures == "":
		pictures = OS.get_environment("USERPROFILE").path_join("Pictures")
	var folder := pictures.path_join(SHOT_DIR_NAME)
	DirAccess.make_dir_recursive_absolute(folder)
	footer.text = _footer_line()
	footer.visible = true
	await get_tree().process_frame
	await get_tree().process_frame
	var image := get_viewport().get_texture().get_image()
	footer.visible = false
	if image == null:
		return
	var stamp := Time.get_datetime_string_from_system().replace(":", "").replace("-", "").replace("T", "_")
	var mode := "Mobile" if (OS.has_feature("mobile_tester") or OS.has_feature("web")) else "PC"
	var level := _level()
	var x := int(level.pauj.global_position.x) if level and level.pauj else 0
	var stage := "Rift" if RunState.in_rift else "L%d" % RunState.level_index
	var file := "CM_v05316_%s_%s_x%d_%s.png" % [mode, stage, x, stamp]
	image.save_png(folder.path_join(file))
	if game and game.has_method("_on_toast"):
		game.call("_on_toast", "Screenshot saved to Pictures\\Cave Master SCREENS")


func _footer_line() -> String:
	var mode := "Mobile" if (OS.has_feature("mobile_tester") or OS.has_feature("web")) else "PC"
	var level := _level()
	var px := 0
	var py := 0
	var grounded := false
	var cam := Rect2()
	if level and level.pauj:
		px = int(level.pauj.global_position.x)
		py = int(level.pauj.global_position.y)
		grounded = level.pauj.is_on_floor()
		if level.pauj.camera:
			var center := level.pauj.camera.get_screen_center_position()
			var view := get_viewport().get_visible_rect().size
			cam = Rect2(center - view * 0.5, view)
	return "%s %s %s  Pauj(%d,%d)  %s  cam(%.0f,%.0f,%.0f,%.0f)  %s  %d FPS" % [
		VERSION, mode, _place(), px, py, "ground" if grounded else "air",
		cam.position.x, cam.position.y, cam.size.x, cam.size.y, _landmark(), Engine.get_frames_per_second()
	]


func _level() -> LevelStage:
	if game == null:
		return null
	return game.get("level") as LevelStage


func _place() -> String:
	if RunState.in_rift:
		var level := _level()
		if level and level.rift_room:
			return str(level.rift_room.rift_id).replace("rift_", "").capitalize() + " Rift"
		return "Time-Rift"
	var titles := [
		"L0 Sunny Surface",
		"L1 Sunken Jungle",
		"L2 Magma Caverns",
		"L3 Pure Ice Cavern",
		"L4 Toxic Hive",
		"L5 Abyssal Sanctum",
	]
	var idx := clampi(RunState.level_index, 0, titles.size() - 1)
	return titles[idx]


func _landmark() -> String:
	var level := _level()
	if level == null or level.pauj == null:
		return "Title"
	if RunState.in_rift:
		return "Return Beacon"
	var x := level.pauj.global_position.x
	var marks: Array = []
	match RunState.level_index:
		0:
			marks = [[200, "Camp Path"], [980, "Boulder Run"], [1600, "Campfire"], [1960, "T-Rex Gate"], [4200, "Long Meadow"]]
		1:
			marks = [[360, "Wood Ladder"], [1040, "Mudskipper Pool"], [1680, "Lily-Pad"], [1888, "Pyramid Rift"]]
		2:
			marks = [[820, "Obsidian Field"], [2100, "Boulder Trap"], [2660, "Magma Goliath"], [3510, "1999 Rift"]]
		3:
			marks = [[900, "Icicle Hall"], [1700, "Ice Spikes"], [2470, "Frost Shaman"], [2920, "Yeti Den"]]
		4:
			marks = [[740, "Acid Ants"], [1280, "Thorn Nest"], [1980, "Egg Sac"], [2640, "Brood Mother"]]
		_:
			marks = [[400, "Spike Mouth"], [980, "Float Stone"], [1500, "Reptoid Master"], [2400, "Overlord Gate"]]
	var best := "Trail"
	var best_d := 99999.0
	for mark in marks:
		var dist := absf(x - float(mark[0]))
		if dist < best_d:
			best_d = dist
			best = str(mark[1])
	return best


class _CamGlyph extends Control:
	func _draw() -> void:
		draw_rect(Rect2(1, 3, 14, 8), Color("f4efe4"), false, 1.0)
		draw_rect(Rect2(5, 1, 6, 3), Color("f4efe4"), true)
		draw_circle(Vector2(8, 7), 2.4, Color("f4efe4"))
