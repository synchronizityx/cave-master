extends Node

## Playable monochrome credits. Aim only. Never touches Cave Master saves or scores.

signal closed

const ART := "res://assets/last_warhead/"
const VIEW := Vector2(480, 270)

const CORE_NATIONS := [
	{"tag": "USA", "uv": Vector2(0.20, 0.38), "n": 3},
	{"tag": "RUS", "uv": Vector2(0.68, 0.28), "n": 3},
	{"tag": "CHN", "uv": Vector2(0.74, 0.42), "n": 3},
	{"tag": "FRA", "uv": Vector2(0.48, 0.36), "n": 2},
	{"tag": "UK", "uv": Vector2(0.46, 0.32), "n": 2},
	{"tag": "IND", "uv": Vector2(0.68, 0.48), "n": 2},
	{"tag": "PAK", "uv": Vector2(0.65, 0.46), "n": 2},
	{"tag": "PRK", "uv": Vector2(0.80, 0.38), "n": 2},
	{"tag": "ISR", "uv": Vector2(0.56, 0.44), "n": 1},
]
const WILDCARDS := [
	{"tag": "SWI", "uv": Vector2(0.49, 0.37), "n": 1},
	{"tag": "CAN", "uv": Vector2(0.22, 0.28), "n": 2},
]

const CREDIT_ROLL := [
	"LAST WARHEAD",
	"a RGN STUDIOZ presentation",
	"",
	"DIRECTED BY",
	"SOLID SNAKE",
	"who asked for a cardboard box, not a silo",
	"",
	"PRODUCED BY",
	"WARIO",
	"paid in garlic and plausible deniability",
	"",
	"LEAD PADDLE",
	"PONG",
	"the original disarmament platform",
	"",
	"NUCLEAR ETHICS",
	"BOWSER",
	"kidnapped the peace treaty. again.",
	"",
	"MAP PAINTING",
	"MARIO",
	"jumped on every continent. coins not found.",
	"",
	"SILO ENGINEERING",
	"MEGA MAN",
	"copied the wrong weapon. kept it anyway.",
	"",
	"PEACE NEGOTIATOR",
	"GANONDORF",
	"offered a triforce of mutually assured hugs",
	"",
	"SWISS OBSERVER",
	"KIRBY",
	"inhaled the last warhead. spat out a star.",
	"",
	"CANADIAN APOLOGIES",
	"LINK",
	"said sorry to the bomb. the bomb did not.",
	"",
	"COUNTDOWN VOCALS",
	"SAMUS ARAN",
	"the helmet stays on during diplomacy",
	"",
	"CROWD CONTROL",
	"PAC-MAN",
	"ate the dotted line on the treaty",
	"",
	"STEALTH CONSULTANT",
	"SOLIDUS  SNAKE'S COUSIN",
	"was not invited. came anyway.",
	"",
	"FINAL GIRL",
	"LARA CROFT",
	"found the artifact. it was a launch code.",
	"",
	"MORAL SUPPORT",
	"SONIC",
	"arrived too fast to read the credits",
	"",
	"LEGAL",
	"PHOENIX WRIGHT",
	"OBJECTION. the objection was a missile.",
	"",
	"CATERING",
	"DONKEY KONG",
	"barrels, not warheads. allegedly.",
	"",
	"SPECIAL THANKS",
	"THE LAST COUNTRY",
	"you know the one. they always do.",
	"",
	"NO ANIMALS WERE DISARMED",
	"SEPHIROTH",
	"one wing. one warhead. no notes.",
	"",
	"THANK YOU FOR PLAYING",
	"RGN STUDIOZ",
]

var host_mode: bool = false
var retries: int = 0
var nations: Array[Dictionary] = []
var start_total: int = 0
var aim: Vector2 = Vector2(240, 220)
var paddle_x: float = 240.0
var pulse: Vector2 = Vector2(240, 180)
var pulse_vel: Vector2 = Vector2(90, -70)
var phase: String = "play"
var phase_t: float = 0.0
var credits_y: float = 280.0
var typed: String = ""
var type_i: int = 0
var shake: float = 0.0
var flash: float = 0.0
var evolve: float = 0.0
var last_tag: String = ""
var wave: int = 1
var rally: int = 0
var combo: int = 1
var extras: Array[Dictionary] = []
var emp: float = 0.0
const LW_SCORE := "user://last_warhead_scores.json"

var world: Node2D
var bg: Sprite2D
var overlay: Sprite2D
var paddle: Sprite2D
var pulse_art: Sprite2D
var hud: CanvasLayer
var ticker: Label
var help: Label
var status: Label
var aim_mark: Label
var credits_box: Control
var credit_labels: Array[Label] = []
var nation_nodes: Array[Node2D] = []
var finale: Sprite2D
var logo: TextureRect
var glitch: ColorRect
var bars: ColorRect
var snow: ColorRect
var complete: Label
var fade: ColorRect
var audio: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var tone_hz: float = 0.0
var tone_left: float = 0.0
var noise_left: float = 0.0
var flatline: bool = false
var extra_arts: Array[Sprite2D] = []
var best_score: int = 0
var run_score: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_reset_run()


func _build() -> void:
	var veil := CanvasLayer.new()
	veil.layer = 60
	add_child(veil)
	var black := ColorRect.new()
	black.color = Color(0, 0, 0, 1)
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veil.add_child(black)
	var stage := CanvasLayer.new()
	stage.layer = 61
	add_child(stage)
	world = Node2D.new()
	stage.add_child(world)
	bg = Sprite2D.new()
	bg.texture = load(ART + "bg_foggy_space.png")
	bg.centered = false
	_fit(bg, VIEW)
	bg.modulate = Color(0.82, 0.82, 0.82)
	world.add_child(bg)
	overlay = Sprite2D.new()
	overlay.texture = load(ART + "world_map_overlay.png")
	overlay.centered = false
	_fit(overlay, VIEW)
	overlay.modulate = Color(1, 1, 1, 0.55)
	world.add_child(overlay)
	paddle = Sprite2D.new()
	paddle.texture = load(ART + "paddle_pong.png")
	paddle.position = Vector2(240, 248)
	_scale_to(paddle, Vector2(54, 6))
	world.add_child(paddle)
	pulse_art = Sprite2D.new()
	pulse_art.texture = _atlas(ART + "warhead_sprites.png", 0, 4)
	_scale_to(pulse_art, Vector2(8, 8))
	world.add_child(pulse_art)
	finale = Sprite2D.new()
	finale.visible = false
	finale.z_index = 20
	finale.material = _finale_key()
	world.add_child(finale)

	hud = CanvasLayer.new()
	hud.layer = 62
	add_child(hud)
	ticker = Label.new()
	ticker.position = Vector2(8, 4)
	ticker.size = Vector2(280, 12)
	_mono(ticker, 8)
	hud.add_child(ticker)
	help = Label.new()
	help.position = Vector2(8, 16)
	help.size = Vector2(286, 22)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mono(help, 7)
	help.modulate = Color(0.86, 0.86, 0.86, 0.88)
	hud.add_child(help)
	status = Label.new()
	status.position = Vector2(70, 136)
	status.size = Vector2(340, 14)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mono(status, 8)
	status.visible = false
	hud.add_child(status)
	aim_mark = Label.new()
	aim_mark.text = "+"
	aim_mark.size = Vector2(10, 10)
	_mono(aim_mark, 8)
	aim_mark.modulate = Color(1, 1, 1, 0.55)
	hud.add_child(aim_mark)
	credits_box = Control.new()
	credits_box.position = Vector2(300, 0)
	credits_box.size = Vector2(172, 270)
	credits_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(credits_box)
	for i in CREDIT_ROLL.size():
		var line := Label.new()
		line.text = CREDIT_ROLL[i]
		line.position = Vector2(0, float(i) * 12.0)
		line.size = Vector2(168, 12)
		_mono(line, 7)
		line.modulate = Color(0.86, 0.86, 0.86, 0.78)
		credits_box.add_child(line)
		credit_labels.append(line)
	complete = Label.new()
	complete.position = Vector2(70, 118)
	complete.size = Vector2(340, 16)
	complete.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mono(complete, 10)
	complete.visible = false
	hud.add_child(complete)
	logo = TextureRect.new()
	logo.texture = load(ART + "rgn_studioz_logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.position = Vector2(90, 100)
	logo.size = Vector2(300, 70)
	logo.visible = false
	hud.add_child(logo)
	glitch = ColorRect.new()
	glitch.size = VIEW
	glitch.color = Color(1, 1, 1, 0)
	glitch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(glitch)
	bars = ColorRect.new()
	bars.size = VIEW
	bars.visible = false
	bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(bars)
	snow = ColorRect.new()
	snow.size = VIEW
	snow.visible = false
	snow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(snow)
	fade = ColorRect.new()
	fade.size = VIEW
	fade.color = Color(0, 0, 0, 0)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(fade)

	audio = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.12
	audio.stream = gen
	add_child(audio)
	audio.play()
	call_deferred("_arm_audio")


func _arm_audio() -> void:
	playback = audio.get_stream_playback() as AudioStreamGeneratorPlayback


func _reset_run() -> void:
	phase = "play"
	phase_t = 0.0
	typed = ""
	type_i = 0
	shake = 0.0
	flash = 0.0
	credits_y = 280.0
	complete.visible = false
	status.visible = false
	logo.visible = false
	finale.visible = false
	help.modulate.a = 0.88
	bars.visible = false
	snow.visible = false
	fade.color.a = 0.0
	glitch.color.a = 0.0
	flatline = false
	tone_hz = 0.0
	nations.clear()
	for node in nation_nodes:
		node.queue_free()
	nation_nodes.clear()
	var roster: Array = CORE_NATIONS.duplicate(true)
	if retries > 0:
		roster.append(WILDCARDS[retries % WILDCARDS.size()].duplicate(true))
		if retries > 1:
			roster.append(WILDCARDS[(retries + 1) % WILDCARDS.size()].duplicate(true))
	start_total = 0
	for spec in roster:
		var nation := {
			"tag": spec.tag,
			"left": int(spec.n),
			"pos": Vector2(spec.uv.x * VIEW.x, spec.uv.y * VIEW.y),
			"open": false,
		}
		nations.append(nation)
		start_total += int(spec.n)
		_spawn_nation(nation)
	paddle_x = 240.0
	aim = Vector2(240, 220)
	pulse = Vector2(240, 200)
	pulse_vel = Vector2(80, -90)
	wave = 1 + retries
	rally = 0
	combo = 1
	extras.clear()
	emp = 0.0
	run_score = 0
	_load_best()
	_clear_extra_arts()
	_refresh_look()
	_refresh_hud()


func _spawn_nation(nation: Dictionary) -> void:
	var node := Node2D.new()
	node.position = nation.pos
	world.add_child(node)
	var silo := Sprite2D.new()
	silo.name = "Silo"
	silo.texture = _atlas(ART + "silo_states.png", 0, 4)
	_scale_to(silo, Vector2(16, 16))
	node.add_child(silo)
	var tag := Label.new()
	tag.name = "Tag"
	tag.text = "%s %d" % [nation.tag, nation.left]
	tag.position = Vector2(-14, 8)
	_mono(tag, 7)
	node.add_child(tag)
	nation_nodes.append(node)


func _process(delta: float) -> void:
	_fill_audio()
	_read_aim()
	credits_y -= 14.0 * delta
	if credits_y < -float(CREDIT_ROLL.size()) * 12.0:
		credits_y = 280.0
	credits_box.position.y = credits_y
	bg.position.x = fmod(bg.position.x - 6.0 * delta, 24.0) - 12.0
	overlay.position = bg.position + Vector2(0, sin(Time.get_ticks_msec() * 0.0004) * 2.0)
	if shake > 0.0:
		shake = maxf(shake - delta * 1.6, 0.0)
		var amp := shake * 1.4
		world.position = Vector2(sin(Time.get_ticks_msec() * 0.018) * amp, cos(Time.get_ticks_msec() * 0.015) * amp * 0.55)
	else:
		world.position = Vector2.ZERO
	if flash > 0.0:
		flash = maxf(flash - delta * 1.8, 0.0)
		glitch.color = Color(1, 1, 1, flash * 0.28)
	aim_mark.position = aim + Vector2(-4, -6)
	if help:
		help.modulate.a = maxf(help.modulate.a - delta * 0.08, 0.28)
	match phase:
		"play":
			_tick_play(delta)
		"fake":
			_tick_fake(delta)
		"boom":
			_tick_boom(delta)
		"logo":
			_tick_logo(delta)
		"fade":
			_tick_fade(delta)
	if host_mode and Input.is_physical_key_pressed(KEY_ESCAPE):
		closed.emit()
		queue_free()


func _exit_tree() -> void:
	if audio:
		audio.stop()
		audio.stream = null
	playback = null


func _read_aim() -> void:
	var mouse := get_viewport().get_mouse_position()
	var view := get_viewport().get_visible_rect().size
	if view.x > 0.0 and view.y > 0.0:
		aim = Vector2(mouse.x / view.x * VIEW.x, mouse.y / view.y * VIEW.y)
	var axis := Input.get_axis("ui_left", "ui_right")
	if axis == 0.0:
		axis = Input.get_axis("move_left", "move_right")
	if axis != 0.0:
		aim.x = clampf(aim.x + axis * 180.0 * get_process_delta_time(), 20.0, 460.0)
	paddle_x = lerpf(paddle_x, clampf(aim.x, 28.0, 452.0), 0.28)
	paddle.position.x = paddle_x


func _tick_play(delta: float) -> void:
	pulse += pulse_vel * delta
	if pulse.x < 8.0 or pulse.x > 472.0:
		pulse_vel.x *= -1.0
		pulse.x = clampf(pulse.x, 8.0, 472.0)
		_beep(420.0, 0.04)
	if pulse.y < 18.0:
		pulse_vel.y = absf(pulse_vel.y)
		_beep(380.0, 0.04)
	if pulse.y > 242.0 and absf(pulse.x - paddle_x) < 30.0 and pulse_vel.y > 0.0:
		var offset := (pulse.x - paddle_x) / 30.0
		pulse_vel = Vector2(offset * 140.0 + (aim.x - pulse.x) * 0.8, -absf(pulse_vel.y) - 8.0).limit_length(170.0)
		pulse.y = 240.0
		rally += 1
		combo = 1 + int(rally / 4)
		pulse_vel *= 1.0 + float(wave) * 0.04
		if wave >= 2:
			pulse_vel.x += offset * 18.0
		_beep(620.0, 0.05)
		if wave >= 4 and extras.is_empty():
			extras.append({"pos": pulse, "vel": Vector2(-pulse_vel.x, pulse_vel.y), "decoy": false})
		if wave >= 5:
			emp = 0.35
			# MIRV split-warhead boss wave
			extras.append({"pos": pulse, "vel": Vector2(pulse_vel.x * 0.7, pulse_vel.y), "decoy": false})
			extras.append({"pos": pulse, "vel": Vector2(-40.0, -80.0), "decoy": true})
	elif pulse.y > 268.0:
		pulse = Vector2(paddle_x, 230.0)
		pulse_vel = Vector2((aim.x - paddle_x) * 0.6, -110.0)
	pulse_art.position = pulse
	_tick_extras(delta)
	if emp > 0.0:
		emp = maxf(emp - delta, 0.0)
		if overlay:
			overlay.modulate.a = 0.35 if int(emp * 20.0) % 2 == 0 else 1.0
	for i in nations.size():
		var nation := nations[i]
		if int(nation.left) <= 0:
			continue
		if pulse.distance_to(nation.pos) < 12.0:
			nation.left = int(nation.left) - 1
			nations[i] = nation
			_burst(nation.pos)
			_beep(740.0, 0.06)
			pulse_vel = (pulse - nation.pos).normalized() * (130.0 + float(wave) * 8.0)
			_refresh_nation(i)
			_refresh_look()
			_refresh_hud()
			if _armed_count() <= 3:
				wave = maxi(wave, 3)
			if wave >= 3 and randf() < 0.25:
				extras.append({"pos": nation.pos, "vel": Vector2(70, 40), "decoy": randf() < 0.45})
			run_score += 10 * combo
			if int(nation.left) <= 0 and _armed_count() == 1:
				_begin_fake()
			break


func _tick_extras(delta: float) -> void:
	for i in range(extras.size() - 1, -1, -1):
		var shot: Dictionary = extras[i]
		var pos: Vector2 = shot.pos
		var vel: Vector2 = shot.vel
		pos += vel * delta
		if pos.x < 8.0 or pos.x > 472.0:
			vel.x *= -1.0
		if pos.y < 18.0:
			vel.y = absf(vel.y)
		if pos.y > 242.0 and absf(pos.x - paddle_x) < 30.0 and vel.y > 0.0:
			vel.y = -absf(vel.y)
			rally += 1
		elif pos.y > 276.0:
			extras.remove_at(i)
			continue
		shot.pos = pos
		shot.vel = vel
		extras[i] = shot
		if bool(shot.get("decoy", false)):
			continue
		for n in nations.size():
			var nation := nations[n]
			if int(nation.left) <= 0:
				continue
			if pos.distance_to(nation.pos) < 12.0:
				nation.left = int(nation.left) - 1
				nations[n] = nation
				_refresh_nation(n)
				run_score += 10 * combo
				extras.remove_at(i)
				break
	_sync_extra_arts()


func _armed_count() -> int:
	var left := 0
	for nation in nations:
		if int(nation.left) > 0:
			left += 1
	return left


func _begin_fake() -> void:
	phase = "fake"
	phase_t = 0.0
	typed = ""
	type_i = 0
	complete.visible = true
	complete.text = ""
	_beep(523.0, 0.18)
	for nation in nations:
		if int(nation.left) > 0:
			last_tag = str(nation.tag)


func _tick_fake(delta: float) -> void:
	phase_t += delta
	var line := "GLOBAL DISARMAMENT COMPLETE..."
	if type_i < line.length() and phase_t > 0.03 * float(type_i + 1):
		type_i += 1
		complete.text = line.substr(0, type_i)
	if phase_t > 1.15:
		_fire_last()


func _fire_last() -> void:
	phase = "boom"
	phase_t = 0.0
	for i in nations.size():
		if str(nations[i].tag) == last_tag:
			nations[i].open = true
			_refresh_nation(i)
	finale.visible = true
	finale.texture = _atlas(ART + "mushroom_finale.png", 0, 4)
	finale.material = _finale_key()
	finale.position = VIEW * 0.5
	_scale_to(finale, Vector2(40, 40))
	flash = 0.55
	shake = 0.32
	noise_left = 1.2
	flatline = true
	complete.visible = true
	complete.text = "THE LAST COUNTRY  ·  %s" % last_tag
	status.visible = true
	status.text = "DISARMAMENT FAILED"
	_store_best()
	_beep(90.0, 0.4)


func _tick_boom(delta: float) -> void:
	phase_t += delta
	var frame := 0
	if phase_t > 0.18:
		frame = 1
	if phase_t > 0.42:
		frame = 2
	if phase_t > 0.85:
		frame = 3
	finale.texture = _atlas(ART + "mushroom_finale.png", frame, 4)
	finale.material = _finale_key()
	var zoom := 40.0 + phase_t * 220.0
	_scale_to(finale, Vector2(zoom, zoom))
	if phase_t > 0.35:
		bars.visible = true
		snow.visible = true
		_paint_bars()
		_paint_snow()
	if phase_t > 1.7:
		phase = "logo"
		phase_t = 0.0
		bars.visible = false
		snow.visible = false
		finale.visible = false
		complete.visible = false
		status.visible = false
		logo.visible = true
		logo.modulate.a = 1.0
		flatline = false
		noise_left = 0.0
		tone_hz = 0.0


func _tick_logo(delta: float) -> void:
	phase_t += delta
	if phase_t > 1.8:
		phase = "fade"
		phase_t = 0.0


func _tick_fade(delta: float) -> void:
	phase_t += delta
	fade.color.a = clampf(phase_t / 0.8, 0.0, 1.0)
	logo.modulate.a = 1.0 - fade.color.a
	if phase_t > 0.9:
		retries += 1
		_reset_run()


func _warheads_left() -> int:
	var n := 0
	for nation in nations:
		n += int(nation.left)
	return n


func _refresh_nation(index: int) -> void:
	var nation := nations[index]
	var node := nation_nodes[index]
	var silo := node.get_node("Silo") as Sprite2D
	var tag := node.get_node("Tag") as Label
	var frame := 1
	if evolve < 0.35:
		frame = 0
	if bool(nation.open):
		frame = 2
	elif int(nation.left) <= 0:
		frame = 3
	silo.texture = _atlas(ART + "silo_states.png", frame, 4)
	var left := int(nation.left)
	if left <= 0:
		tag.text = "%s  CLEAR" % nation.tag
		tag.modulate = Color(0.62, 0.62, 0.62)
	elif _armed_count() == 1:
		tag.text = "%s  LAST %d" % [nation.tag, left]
		tag.modulate = Color(1.0, 0.92, 0.72)
	else:
		tag.text = "%s  %d" % [nation.tag, left]
		tag.modulate = Color.WHITE


func _refresh_look() -> void:
	var left := _warheads_left()
	evolve = 0.0 if start_total <= 0 else 1.0 - float(left) / float(start_total)
	paddle.texture = load(ART + ("paddle_16bit.png" if evolve > 0.45 else "paddle_pong.png"))
	_scale_to(paddle, Vector2(58, 8) if evolve > 0.45 else Vector2(54, 6))
	var pulse_frame := 1 if evolve > 0.4 else 0
	pulse_art.texture = _atlas(ART + "warhead_sprites.png", pulse_frame, 4)
	_scale_to(pulse_art, Vector2(10, 10) if pulse_frame == 1 else Vector2(6, 6))
	for i in nations.size():
		_refresh_nation(i)


func _refresh_hud() -> void:
	var armed := _armed_count()
	ticker.text = "LAST WARHEAD    WAVE %d    x%d    %d    BEST %d    SILOS %d" % [wave, combo, run_score, best_score, armed]
	if help:
		if armed <= 1:
			help.text = "One silo is still armed. Bounce the warhead into it."
		else:
			help.text = "Move the paddle. Bounce the warhead into a silo to disarm it."


func _sync_extra_arts() -> void:
	while extra_arts.size() < extras.size():
		var art := Sprite2D.new()
		art.texture = _atlas(ART + "warhead_sprites.png", 0, 4)
		_scale_to(art, Vector2(6, 6))
		world.add_child(art)
		extra_arts.append(art)
	while extra_arts.size() > extras.size():
		var gone: Sprite2D = extra_arts.pop_back()
		gone.queue_free()
	for i in extras.size():
		extra_arts[i].position = extras[i].pos
		extra_arts[i].modulate = Color(0.7, 0.7, 0.7, 0.7) if bool(extras[i].get("decoy", false)) else Color.WHITE


func _clear_extra_arts() -> void:
	for art in extra_arts:
		if is_instance_valid(art):
			art.queue_free()
	extra_arts.clear()


func _load_best() -> void:
	best_score = 0
	if not FileAccess.file_exists(LW_SCORE):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LW_SCORE))
	if typeof(parsed) == TYPE_DICTIONARY:
		best_score = int((parsed as Dictionary).get("best", 0))


func _store_best() -> void:
	if run_score <= best_score:
		return
	best_score = run_score
	var file := FileAccess.open(LW_SCORE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"best": best_score}))


func _burst(at: Vector2) -> void:
	var spark := Sprite2D.new()
	spark.texture = _atlas(ART + "warhead_sprites.png", 2, 4)
	spark.position = at
	_scale_to(spark, Vector2(14, 14))
	world.add_child(spark)
	var tween := create_tween()
	tween.tween_property(spark, "modulate:a", 0.0, 0.22)
	tween.tween_callback(spark.queue_free)


func _paint_bars() -> void:
	var img := Image.create(480, 270, false, Image.FORMAT_RGBA8)
	var colors := [
		Color(0.75, 0.75, 0.75), Color(0.75, 0.75, 0), Color(0, 0.75, 0.75),
		Color(0, 0.75, 0), Color(0.75, 0, 0.75), Color(0.75, 0, 0), Color(0, 0, 0.75),
	]
	for x in 480:
		var c: Color = colors[int(x / 68.6) % colors.size()]
		if randf() < 0.08:
			c = Color(randf(), randf(), randf())
		for y in 270:
			img.set_pixel(x, y, c if y < 210 else Color(0.05, 0.05, 0.05))
	bars.material = null
	var tex := ImageTexture.create_from_image(img)
	var sprite_tex := TextureRect.new()
	# ColorRect cannot show a texture; stamp via modulate blocks instead.
	bars.color = Color(0, 0, 0, 0)
	if bars.get_child_count() == 0:
		var view := TextureRect.new()
		view.name = "Bars"
		view.size = VIEW
		view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bars.add_child(view)
	(bars.get_node("Bars") as TextureRect).texture = tex


func _paint_snow() -> void:
	var img := Image.create(160, 90, false, Image.FORMAT_RGBA8)
	for y in 90:
		for x in 160:
			var v := randf()
			img.set_pixel(x, y, Color(v, v, v, 0.35))
	if snow.get_child_count() == 0:
		var view := TextureRect.new()
		view.name = "Snow"
		view.size = VIEW
		view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		snow.add_child(view)
	(snow.get_node("Snow") as TextureRect).texture = ImageTexture.create_from_image(img)


func _beep(hz: float, dur: float) -> void:
	tone_hz = hz
	tone_left = dur


func _fill_audio() -> void:
	if playback == null:
		return
	var frames := playback.get_frames_available()
	for _i in frames:
		var sample := 0.0
		if tone_left > 0.0:
			tone_left -= 1.0 / 22050.0
			sample += sin(Time.get_ticks_msec() * 0.001 * tone_hz * TAU) * 0.18
			if tone_left <= 0.0:
				tone_hz = 0.0
		if noise_left > 0.0:
			noise_left -= 1.0 / 22050.0
			sample += randf_range(-0.22, 0.22)
		if flatline:
			sample += 0.16 if int(Time.get_ticks_msec() / 8) % 2 == 0 else -0.16
		playback.push_frame(Vector2(sample, sample))


func _finale_key() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float hi = max(tex.r, max(tex.g, tex.b));
	float lo = min(tex.r, min(tex.g, tex.b));
	if ((hi - lo) < 0.08 && hi < 0.42) {
		tex.a = 0.0;
	}
	COLOR = tex;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	return mat


func _atlas(path: String, frame: int, frames: int) -> Texture2D:
	var sheet := load(path) as Texture2D
	if sheet == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	var fw := float(sheet.get_width()) / float(frames)
	atlas.region = Rect2(fw * float(frame), 0, fw, sheet.get_height())
	return atlas


func _fit(sprite: Sprite2D, size: Vector2) -> void:
	if sprite.texture == null:
		return
	var tex := sprite.texture.get_size()
	if tex.x > 0.0 and tex.y > 0.0:
		sprite.scale = Vector2(size.x / tex.x, size.y / tex.y)


func _scale_to(sprite: Sprite2D, size: Vector2) -> void:
	if sprite.texture == null:
		return
	var tex := sprite.texture.get_size()
	if tex.x > 0.0 and tex.y > 0.0:
		sprite.scale = Vector2(size.x / tex.x, size.y / tex.y)


func _mono(label: Label, size: int) -> void:
	GameFont.paint_ui(label, size)
	label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 2)
