class_name BootTerminal
extends CanvasLayer

## Deadpan skippable boot crawl. Any key, button, or tap jumps to the title.

signal finished

const LINES: Array[String] = [
	"INITIALIZING LOCAL NODE...",
	"ALLOCATING GPU THREADS... FOUND ONE. IT IS SMALL.",
	"ESTABLISHING AUTONOMOUS AGENT SESSION...",
	"AGENT REQUESTS A CLUB.",
	"AGENT HAS EATEN THE MANUAL.",
	"ROCK.",
]

var body: Label
var shown: int = 0
var clock: float = 0.0
var cracking: bool = false
var done: bool = false
var shards: Array[TextureRect] = []


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fill := ColorRect.new()
	fill.color = Color("07080a")
	fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	fill.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(fill)
	body = Label.new()
	body.position = Vector2(28, 36)
	body.size = Vector2(424, 200)
	body.add_theme_font_size_override("font_size", 11)
	body.add_theme_color_override("font_color", Color("9dffb0"))
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Consolas", "Courier New", "monospace"])
	body.add_theme_font_override("font", font)
	add_child(body)
	_advance()


func _process(delta: float) -> void:
	if done:
		return
	if cracking:
		clock += delta
		if clock >= 0.55:
			_finish()
		return
	clock += delta
	if clock >= 0.38:
		clock = 0.0
		_advance()


func _input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		_skip()
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		_skip()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_skip()
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		_skip()


func _advance() -> void:
	if shown >= LINES.size():
		_crack()
		return
	if body.text != "":
		body.text += "\n"
	body.text += LINES[shown]
	shown += 1
	if shown >= LINES.size():
		clock = -0.18


func _skip() -> void:
	if cracking:
		_finish()
		return
	while shown < LINES.size():
		_advance()
	_crack()


func _crack() -> void:
	if cracking:
		return
	cracking = true
	clock = 0.0
	body.add_theme_color_override("font_color", Color("d8c49a"))
	for i in 8:
		var shard := TextureRect.new()
		shard.texture = load("res://assets/sprites/fx/fx_stone_shard.png")
		shard.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shard.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		shard.position = Vector2(float(i % 4) * 120.0, float(i / 4) * 140.0)
		shard.size = Vector2(72, 72)
		shard.rotation = 0.04 * float(i - 3)
		add_child(shard)
		shards.append(shard)
		var tween := create_tween()
		tween.tween_property(shard, "position", shard.position + Vector2(randf_range(-18, 18), randf_range(8, 28)), 0.4)
		tween.parallel().tween_property(shard, "modulate:a", 0.0, 0.45)


func _finish() -> void:
	if done:
		return
	done = true
	finished.emit()
	queue_free()
