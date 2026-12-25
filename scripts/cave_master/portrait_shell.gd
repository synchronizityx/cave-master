class_name PortraitShell
extends CanvasLayer

## HTML portrait deck and divider. Never created for the native PC build.

var deck: TextureRect
var divider: TextureRect


func _ready() -> void:
	layer = 20
	deck = _art("res://assets/ui/portrait/portrait_deck_bg.png")
	divider = _art("res://assets/ui/portrait/portrait_viewport_divider.png")
	refresh()


func refresh() -> void:
	var portrait := RunState.portrait and OS.has_feature("web")
	visible = portrait
	if not portrait:
		return
	var view := get_viewport().get_visible_rect().size
	var deck_top := view.y * 0.54
	var deck_h := view.y - deck_top
	deck.position = Vector2(0, deck_top)
	deck.size = Vector2(view.x, deck_h)
	deck.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	divider.position = Vector2(0, deck_top - 18.0)
	divider.size = Vector2(view.x, 36)


func _art(path: String) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = load(path)
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	return rect
