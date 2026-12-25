class_name GameFont
extends RefCounted

## Cinzel for titles, Alegreya for HUD and menus. Boot terminal stays monospace.

const DISPLAY := "res://assets/ui/fonts/Cinzel.ttf"
const UI := "res://assets/ui/fonts/Alegreya.ttf"

static var _display: Font
static var _display_bold: Font
static var _ui: Font
static var _ui_bold: Font


static func regular() -> Font:
	if _ui:
		return _ui
	_ui = _load(UI, 500.0)
	return _ui


static func bold() -> Font:
	if _ui_bold:
		return _ui_bold
	_ui_bold = _load(UI, 700.0)
	return _ui_bold


static func display() -> Font:
	if _display:
		return _display
	_display = _load(DISPLAY, 600.0)
	return _display


static func display_bold() -> Font:
	if _display_bold:
		return _display_bold
	_display_bold = _load(DISPLAY, 700.0)
	return _display_bold


static func apply_window(window: Window) -> void:
	var font := regular()
	if window == null or font == null:
		return
	var theme := Theme.new()
	theme.default_font = font
	theme.default_font_size = 11
	window.theme = theme


static func paint(control: Control, size: int, heavy: bool = false) -> void:
	_paint_with(control, display_bold() if heavy else regular(), size)


static func paint_ui(control: Control, size: int, heavy: bool = false) -> void:
	_paint_with(control, bold() if heavy else regular(), size)


static func paint_title(control: Control, size: int) -> void:
	_paint_with(control, display_bold(), size)


static func _paint_with(control: Control, font: Font, size: int) -> void:
	if control == null:
		return
	if font:
		control.add_theme_font_override("font", font)
	control.add_theme_font_size_override("font_size", size)
	control.add_theme_color_override("font_outline_color", Color("1a100c"))
	control.add_theme_constant_override("outline_size", 3)
	control.add_theme_color_override("font_shadow_color", Color(0.08, 0.04, 0.02, 0.7))
	control.add_theme_constant_override("shadow_offset_x", 1)
	control.add_theme_constant_override("shadow_offset_y", 1)


static func _load(path: String, weight: float) -> Font:
	if not ResourceLoader.exists(path):
		return null
	var base := load(path) as Font
	if base == null:
		return null
	var varied := FontVariation.new()
	varied.base_font = base
	varied.variation_opentype = {"wght": weight}
	return varied
