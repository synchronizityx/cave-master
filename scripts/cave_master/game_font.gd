class_name GameFont
extends RefCounted

## Bundled Cinzel UI face. Falls back to the engine default if the file is missing.

const PATH := "res://assets/ui/fonts/Cinzel.ttf"

static var _regular: Font
static var _bold: Font


static func regular() -> Font:
	if _regular:
		return _regular
	_regular = _load(500.0)
	return _regular


static func bold() -> Font:
	if _bold:
		return _bold
	_bold = _load(700.0)
	return _bold


static func apply_window(window: Window) -> void:
	var font := regular()
	if window == null or font == null:
		return
	var theme := Theme.new()
	theme.default_font = font
	theme.default_font_size = 10
	window.theme = theme


static func paint(control: Control, size: int, heavy: bool = false) -> void:
	if control == null:
		return
	var font := bold() if heavy else regular()
	if font:
		control.add_theme_font_override("font", font)
	control.add_theme_font_size_override("font_size", size)


static func _load(weight: float) -> Font:
	if not ResourceLoader.exists(PATH):
		return null
	var base := load(PATH) as Font
	if base == null:
		return null
	var varied := FontVariation.new()
	varied.base_font = base
	varied.variation_opentype = {"wght": weight}
	return varied
