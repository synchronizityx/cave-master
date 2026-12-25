class_name StartupSplash
extends CanvasLayer

## Skippable SEGA-style boot card. Plays before the AI terminal. Never touches saves.

signal finished

const HOLD := 4.5
const LOGO_PATH := "res://assets/ui/gamer_rgnz_logo.png"
const PLANET_PATH := "res://assets/ui/rgn_official_logo.png"
const CHIME := "gamer_chime.ogg"
const CHIME_AT := 2.35
const PLANET_AT := 2.45
const PLANET_HOLD := 1.0
const FADE_AT := 3.55

var clock: float = 0.0
var done: bool = false
var chimed: bool = false
var logo: TextureRect
var planet: TextureRect
var fallback: Label
var site: Label
var fade: ColorRect
var sheen_mat: ShaderMaterial


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fill := ColorRect.new()
	fill.color = Color("080406")
	fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fill)

	sheen_mat = ShaderMaterial.new()
	sheen_mat.shader = _sheen_shader()

	logo = TextureRect.new()
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	logo.modulate.a = 0.0
	add_child(logo)
	if ResourceLoader.exists(LOGO_PATH):
		logo.texture = load(LOGO_PATH)
		logo.material = sheen_mat
	else:
		fallback = Label.new()
		fallback.text = "RGNz.ca"
		fallback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		GameFont.paint_title(fallback, 28)
		fallback.add_theme_color_override("font_color", Color("e07d1a"))
		fallback.modulate.a = 0.0
		add_child(fallback)
		site = Label.new()
		site.text = "RGNz.ca"
		site.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		GameFont.paint_ui(site, 12)
		site.add_theme_color_override("font_color", Color("d8c4a0"))
		site.modulate.a = 0.0
		add_child(site)

	planet = TextureRect.new()
	planet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	planet.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	planet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	planet.modulate.a = 0.0
	if ResourceLoader.exists(PLANET_PATH):
		planet.texture = load(PLANET_PATH)
	add_child(planet)

	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade)
	_layout()


func _process(delta: float) -> void:
	if done:
		return
	clock += delta
	_layout()
	var appear := clampf(clock / 0.45, 0.0, 1.0)
	logo.modulate.a = appear
	if fallback:
		fallback.modulate.a = appear
	if site:
		site.modulate.a = clampf((clock - 0.35) / 0.4, 0.0, 1.0)
	var wipe_a := clampf((clock - 0.35) / 1.7, 0.0, 1.0)
	var wipe_b := clampf((clock - 1.55) / 1.5, 0.0, 1.0)
	sheen_mat.set_shader_parameter("wipe_a", wipe_a)
	sheen_mat.set_shader_parameter("wipe_b", wipe_b)
	sheen_mat.set_shader_parameter("glow", 0.55 + 0.45 * sin(clock * 5.0))
	if clock >= PLANET_AT:
		var planet_in := clampf((clock - PLANET_AT) / 0.18, 0.0, 1.0)
		var planet_out := 1.0 - clampf((clock - (PLANET_AT + PLANET_HOLD - 0.18)) / 0.18, 0.0, 1.0)
		planet.modulate.a = minf(planet_in, planet_out)
		var pulse := 1.0 + 0.04 * sin((clock - PLANET_AT) * 8.0)
		planet.pivot_offset = planet.size * 0.5
		planet.scale = Vector2(pulse, pulse)
	if not chimed and clock >= CHIME_AT:
		chimed = true
		if ResourceLoader.exists("res://assets/audio/sfx/" + CHIME):
			AudioHub.play_sfx(CHIME, -1.0, 1.0, 1.0)
	if clock >= FADE_AT:
		fade.color.a = clampf((clock - FADE_AT) / (HOLD - FADE_AT), 0.0, 1.0)
	if clock >= HOLD:
		_finish()


func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		_finish()
	elif event is InputEventMouseButton and event.pressed:
		_finish()
	elif event is InputEventScreenTouch and event.pressed:
		_finish()
	elif event is InputEventJoypadButton and event.pressed:
		_finish()


func skip() -> void:
	_finish()


func _layout() -> void:
	var view := get_viewport().get_visible_rect().size
	var tall := view.y > 400.0
	var logo_size := Vector2(300, 108) if not tall else Vector2(320, 116)
	logo.size = logo_size
	logo.pivot_offset = logo_size * 0.5
	logo.position = Vector2((view.x - logo_size.x) * 0.5, (view.y - logo_size.y) * 0.5 - (18.0 if not tall else 36.0))
	var planet_size := Vector2(72, 72) if not tall else Vector2(96, 96)
	planet.size = planet_size
	planet.pivot_offset = planet_size * 0.5
	planet.position = Vector2((view.x - planet_size.x) * 0.5, logo.position.y + logo_size.y + (8.0 if not tall else 16.0))
	if fallback:
		fallback.position = Vector2(0, view.y * 0.5 - 28.0)
		fallback.size = Vector2(view.x, 32)
	if site:
		site.position = Vector2(0, view.y * 0.5 + 10.0)
		site.size = Vector2(view.x, 18)


func _finish() -> void:
	if done:
		return
	done = true
	finished.emit()
	queue_free()


func _sheen_shader() -> Shader:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform float wipe_a = 0.0;
uniform float wipe_b = 0.0;
uniform float glow = 1.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float luma = max(tex.r, max(tex.g, tex.b));
	if (luma < 0.06) {
		COLOR = vec4(0.0);
	} else {
		float diag = UV.x * 0.72 + UV.y * 0.28;
		float band_a = smoothstep(wipe_a - 0.16, wipe_a - 0.02, diag) * (1.0 - smoothstep(wipe_a + 0.02, wipe_a + 0.18, diag));
		float band_b = smoothstep(wipe_b - 0.12, wipe_b, diag) * (1.0 - smoothstep(wipe_b, wipe_b + 0.14, diag));
		vec3 orange = vec3(0.878, 0.490, 0.102) * glow;
		vec3 dark = vec3(0.06, 0.03, 0.02);
		vec3 wiped = mix(tex.rgb, mix(dark, orange, 0.85), band_a);
		wiped = mix(wiped, orange, band_b * 0.75);
		COLOR = vec4(wiped, tex.a * smoothstep(0.06, 0.14, luma));
	}
}
"""
	return shader
