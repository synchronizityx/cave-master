extends Node

## Playable monochrome credits. Aim only. Never touches Cave Master saves or scores.

signal closed

const ART := "res://assets/last_warhead/"
const VIEW := Vector2(480, 270)

const CORE_NATIONS := [
	{"tag": "USA", "uv": Vector2(0.185, 0.335), "n": 3, "tag_off": Vector2(-16, 12)},
	{"tag": "RUS", "uv": Vector2(0.705, 0.250), "n": 3, "tag_off": Vector2(-36, 12)},
	{"tag": "CHN", "uv": Vector2(0.758, 0.400), "n": 3, "tag_off": Vector2(-34, 8)},
	{"tag": "FRA", "uv": Vector2(0.455, 0.348), "n": 2, "tag_off": Vector2(-28, 10)},
	{"tag": "UK", "uv": Vector2(0.430, 0.262), "n": 2, "tag_off": Vector2(-30, -4)},
	{"tag": "IND", "uv": Vector2(0.700, 0.530), "n": 2, "tag_off": Vector2(-8, 12)},
	{"tag": "PAK", "uv": Vector2(0.612, 0.430), "n": 2, "tag_off": Vector2(-34, 8)},
	{"tag": "PRK", "uv": Vector2(0.830, 0.318), "n": 2, "tag_off": Vector2(-28, -10)},
	{"tag": "ISR", "uv": Vector2(0.545, 0.400), "n": 1, "tag_off": Vector2(10, 12)},
]
const WILDCARDS := [
	{"tag": "SWI", "uv": Vector2(0.478, 0.368), "n": 1, "tag_off": Vector2(-12, 12)},
	{"tag": "CAN", "uv": Vector2(0.205, 0.255), "n": 2, "tag_off": Vector2(-14, 12)},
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
var credits_y: float = 36.0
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
var hitstop: float = 0.0
var trail: Array[Vector2] = []
var paddle_kick: float = 0.0
const LW_SCORE := "user://last_warhead_scores.json"

var world: Node2D
var bg: Sprite2D
var overlay: Sprite2D
var paddle: Sprite2D
var pulse_art: Sprite2D
var trail_line: Line2D
var halo_art: Sprite2D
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
var crew: Sprite2D
var crew_sheet: Texture2D
var crew_atlas: AtlasTexture
var crew_pose: String = "idle"
var crew_frame: int = 0
var crew_hold: float = 0.0
var disarm_banner: Label
var disarm_panel: Label
var disarm_plate: ColorRect
var disarm_steps: int = 0
var fuse_heat: float = 0.0
const CREW_ROWS := {"idle": 0, "snip": 1, "pull": 2, "flip": 3, "cheer": 4, "panic": 5}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_reset_run()
	if Mode316.enabled:
		AudioHub.play_theme_316()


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
	paddle.texture = _paddle_texture()
	paddle.position = Vector2(240, 248)
	paddle.z_index = 6
	world.add_child(paddle)
	trail_line = Line2D.new()
	trail_line.width = 3.0
	trail_line.default_color = Color(0.92, 0.90, 0.84, 0.38)
	trail_line.z_index = 6
	world.add_child(trail_line)
	halo_art = Sprite2D.new()
	halo_art.texture = _orb_texture(true)
	halo_art.z_index = 7
	world.add_child(halo_art)
	pulse_art = Sprite2D.new()
	pulse_art.texture = _orb_texture(false)
	pulse_art.z_index = 8
	world.add_child(pulse_art)
	finale = Sprite2D.new()
	finale.visible = false
	finale.z_index = 20
	finale.material = _finale_key()
	world.add_child(finale)
	if Mode316.enabled:
		_add_usa_nod()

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
	help.size = Vector2(286, 12)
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
	credits_box.position = Vector2(352, 18)
	credits_box.size = Vector2(122, 196)
	credits_box.clip_contents = true
	credits_box.modulate = Color(1, 1, 1, 0.42)
	credits_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	credits_box.visible = false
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
	complete.position = Vector2(70, 108)
	complete.size = Vector2(340, 20)
	complete.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	complete.clip_text = false
	_mono(complete, 10)
	complete.visible = false
	hud.add_child(complete)
	logo = TextureRect.new()
	logo.texture = load(ART + "rgn_studioz_logo.png")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.position = Vector2(90, 88)
	logo.size = Vector2(300, 64)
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
	_build_disarm_stage()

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
	credits_y = 36.0
	complete.visible = false
	status.visible = false
	logo.visible = false
	finale.visible = false
	help.modulate.a = 0.88
	help.visible = true
	if ticker:
		ticker.visible = true
	if disarm_banner:
		disarm_banner.text = "DISARM THE WARHEAD"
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
			"n": int(spec.n),
			"pos": Vector2(spec.uv.x * VIEW.x, spec.uv.y * VIEW.y),
			"tag_off": spec.get("tag_off", Vector2(-14, 12)),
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
	hitstop = 0.0
	trail.clear()
	paddle_kick = 0.0
	run_score = 0
	_load_best()
	_clear_extra_arts()
	disarm_steps = 0
	fuse_heat = 0.0
	_crew_react("idle")
	_refresh_look()
	_refresh_hud()


func _spawn_nation(nation: Dictionary) -> void:
	var node := Node2D.new()
	node.position = nation.pos
	node.z_index = 4
	world.add_child(node)
	var usa := Mode316.enabled and str(nation.tag) == "USA"
	node.add_child(_ring_line("Outer", 9.0, Color(0.72, 0.22, 0.20, 0.72) if usa else Color(0.78, 0.78, 0.74, 0.62), 1.2))
	node.add_child(_ring_line("Inner", 5.4, Color(0.86, 0.86, 0.84, 0.55) if usa else Color(0.70, 0.70, 0.68, 0.48), 1.0))
	var core := Sprite2D.new()
	core.name = "Core"
	core.texture = _orb_texture(false)
	core.scale = Vector2(0.28, 0.28)
	if usa:
		core.modulate = Color(0.95, 0.55, 0.48)
	node.add_child(core)
	var tag := Label.new()
	tag.name = "Tag"
	tag.text = "%s %d" % [nation.tag, nation.left]
	tag.position = nation.get("tag_off", Vector2(-14, 12))
	tag.size = Vector2(36, 10)
	_mono(tag, 7)
	node.add_child(tag)
	var hp := Node2D.new()
	hp.name = "Hp"
	var tag_off: Vector2 = nation.get("tag_off", Vector2(-14, 12))
	hp.position = tag_off + Vector2(2, 10)
	node.add_child(hp)
	var cap := maxi(int(nation.get("n", 1)), 1)
	for s in cap:
		var seg := ColorRect.new()
		seg.name = "Seg%d" % s
		seg.position = Vector2(float(s) * 6.0, 0)
		seg.size = Vector2(5, 2)
		seg.color = Color(0.84, 0.84, 0.80, 0.62)
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hp.add_child(seg)
	nation_nodes.append(node)


func _process(delta: float) -> void:
	_fill_audio()
	_read_aim()
	credits_y -= 14.0 * delta
	if credits_y < -float(CREDIT_ROLL.size()) * 12.0:
		credits_y = 36.0
	if credits_box:
		credits_box.position.y = credits_y
		credits_box.visible = phase == "fake" or phase == "boom" or phase == "logo"
	bg.position.x = fmod(bg.position.x - 6.0 * delta, 24.0) - 12.0
	overlay.position = bg.position + Vector2(0, sin(Time.get_ticks_msec() * 0.0004) * 2.0)
	if shake > 0.0:
		shake = maxf(shake - delta * 1.6, 0.0)
		var amp := shake * 1.4
		world.position = Vector2(sin(Time.get_ticks_msec() * 0.018) * amp, cos(Time.get_ticks_msec() * 0.015) * amp * 0.55)
	else:
		world.position = Vector2.ZERO
	_pulse_silos()
	_tick_trail()
	if paddle_kick > 0.0:
		paddle_kick = maxf(paddle_kick - delta * 8.0, 0.0)
	paddle.position.y = 248.0 + paddle_kick * 2.4
	if flash > 0.0:
		flash = maxf(flash - delta * 1.8, 0.0)
		glitch.color = Color(1, 1, 1, flash * 0.28)
	aim_mark.position = aim + Vector2(-4, -6)
	if help:
		help.modulate.a = maxf(help.modulate.a - delta * 0.04, 0.72)
	if hitstop > 0.0:
		hitstop = maxf(hitstop - delta, 0.0)
	match phase:
		"play":
			if hitstop <= 0.0:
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
	if host_mode:
		AudioHub.play_theme()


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
	paddle_x = lerpf(paddle_x, clampf(aim.x, 36.0, 444.0), 0.28)
	paddle.position.x = paddle_x


func _tick_play(delta: float) -> void:
	pulse += pulse_vel * delta
	_magnet_pull()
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
		_paddle_bounce()
		_crew_react("flip")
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
		fuse_heat = minf(fuse_heat + 0.18, 1.0)
		_crew_react("panic")
	pulse_art.position = pulse
	halo_art.position = pulse
	_tick_extras(delta)
	if emp > 0.0:
		emp = maxf(emp - delta, 0.0)
		if overlay:
			overlay.modulate.a = 0.35 if int(emp * 20.0) % 2 == 0 else 1.0
	for i in nations.size():
		var nation := nations[i]
		if int(nation.left) <= 0:
			continue
		if pulse.distance_to(nation.pos) < 18.0:
			nation.left = int(nation.left) - 1
			nations[i] = nation
			_burst(nation.pos)
			_radar_shock(nation.pos)
			_damage_number(nation.pos, combo)
			_beep(740.0, 0.06)
			pulse_vel = (pulse - nation.pos).normalized() * (130.0 + float(wave) * 8.0)
			_ricochet_split()
			hitstop = 0.03
			shake = maxf(shake, 0.18)
			_refresh_nation(i)
			_refresh_look()
			_refresh_hud()
			disarm_steps += 1
			fuse_heat = maxf(fuse_heat - 0.08, 0.0)
			last_tag = str(nation.tag)
			_crew_react("cheer" if int(nation.left) <= 0 else "snip")
			if int(nation.left) <= 0:
				_crew_react("pull")
			if _armed_count() <= 3:
				wave = maxi(wave, 3)
			if wave >= 3 and randf() < 0.25:
				extras.append({"pos": nation.pos, "vel": Vector2(70, 40), "decoy": randf() < 0.45})
			run_score += 10 * combo
			if _armed_count() <= 0:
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
			if pos.distance_to(nation.pos) < 14.0:
				nation.left = int(nation.left) - 1
				nations[n] = nation
				_radar_shock(nation.pos)
				_damage_number(nation.pos, combo)
				hitstop = 0.03
				shake = maxf(shake, 0.14)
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
	_crew_react("cheer")
	if disarm_banner:
		disarm_banner.text = "WARHEAD DISARMED"
		disarm_banner.visible = true
	if help:
		help.text = "GLOBAL DISARMAMENT COMPLETE..."
		help.modulate.a = 0.92
	_beep(523.0, 0.18)
	if last_tag == "":
		last_tag = "USA"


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
	if disarm_banner:
		disarm_banner.text = "DETONATION"
		disarm_banner.visible = true
	_crew_react("panic")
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
		if help:
			help.visible = false
		if ticker:
			ticker.visible = false
		if disarm_banner:
			disarm_banner.visible = false
		if disarm_panel:
			disarm_panel.visible = false
		if disarm_plate:
			disarm_plate.visible = false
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
	var tag := node.get_node("Tag") as Label
	var left := int(nation.left)
	var hp := node.get_node_or_null("Hp") as Node2D
	if hp:
		var cap := maxi(int(nation.get("n", 1)), 1)
		for s in cap:
			var seg := hp.get_node_or_null("Seg%d" % s) as ColorRect
			if seg:
				seg.visible = left > 0
				seg.modulate.a = 0.85 if s < left else 0.18
	var core := node.get_node_or_null("Core") as Sprite2D
	if core:
		core.visible = left > 0 or bool(nation.open)
		core.modulate.a = 0.35 if left <= 0 else 1.0
	if left <= 0:
		tag.text = "%s  CLEAR" % nation.tag
		tag.modulate = Color(0.62, 0.62, 0.62)
	elif _armed_count() == 1:
		tag.text = "%s  LAST %d" % [nation.tag, left]
		tag.modulate = Color(1.0, 0.92, 0.72)
	else:
		tag.text = "%s  %d" % [nation.tag, left]
		tag.modulate = Color(0.92, 0.92, 0.90)


func _refresh_look() -> void:
	var left := _warheads_left()
	evolve = 0.0 if start_total <= 0 else 1.0 - float(left) / float(start_total)
	paddle.texture = _paddle_texture()
	pulse_art.texture = _orb_texture(false)
	halo_art.texture = _orb_texture(true)
	for i in nations.size():
		_refresh_nation(i)


func _refresh_hud() -> void:
	var armed := _armed_count()
	ticker.text = "LAST WARHEAD    WAVE %d    x%d    %d    BEST %d    SILOS %d" % [wave, combo, run_score, best_score, armed]
	if help:
		if armed <= 1:
			help.text = "DISARM THE WARHEAD. One silo is still armed."
		else:
			help.text = "DISARM THE WARHEAD. Bounce it into a silo to cut a wire."
	_refresh_disarm_panel()


func _sync_extra_arts() -> void:
	while extra_arts.size() < extras.size():
		var art := Sprite2D.new()
		art.texture = _orb_texture(false)
		art.z_index = 7
		art.scale = Vector2(0.82, 0.82)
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


func _add_usa_nod() -> void:
	var wash := [
		Color(0.55, 0.16, 0.16, 0.16),
		Color(0.82, 0.82, 0.80, 0.10),
		Color(0.18, 0.24, 0.46, 0.16),
	]
	for i in 3:
		var stripe := ColorRect.new()
		stripe.color = wash[i]
		stripe.position = Vector2(0, 42.0 + float(i) * 22.0)
		stripe.size = Vector2(7, 22)
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		world.add_child(stripe)
	var trim := ColorRect.new()
	trim.name = "PaddleTrim"
	trim.color = Color(0.78, 0.28, 0.24, 0.55)
	trim.size = Vector2(8, 2)
	trim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paddle.add_child(trim)
	trim.position = Vector2(-27, -5)
	var trim_b := ColorRect.new()
	trim_b.color = Color(0.28, 0.36, 0.62, 0.55)
	trim_b.size = Vector2(8, 2)
	trim_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paddle.add_child(trim_b)
	trim_b.position = Vector2(19, -5)


func _ring_line(node_name: String, radius: float, color: Color, width: float) -> Line2D:
	var line := Line2D.new()
	line.name = node_name
	line.width = width
	line.default_color = color
	line.closed = true
	for i in 20:
		var a := TAU * float(i) / 20.0
		line.add_point(Vector2(cos(a), sin(a)) * radius)
	return line


func _orb_texture(halo: bool) -> Texture2D:
	var size := 32
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var mid := float(size) * 0.5 - 0.5
	for y in size:
		for x in size:
			var d := Vector2(float(x) - mid, float(y) - mid).length()
			var core := clampf(1.0 - d / (6.2 if not halo else 4.0), 0.0, 1.0)
			var glow := clampf(1.0 - d / (14.5 if halo else 8.4), 0.0, 1.0)
			var a := glow * (0.34 if halo else 0.0) + core * (0.0 if halo else 1.0)
			var amber := Color(1.0, 0.90, 0.72, a) if not halo else Color(1.0, 0.86, 0.62, a)
			img.set_pixel(x, y, amber)
	return ImageTexture.create_from_image(img)


func _paddle_texture() -> Texture2D:
	var img := Image.create(58, 10, false, Image.FORMAT_RGBA8)
	for y in 10:
		for x in 58:
			var gun := Color(0.16, 0.17, 0.19, 1)
			if y <= 1:
				gun = Color(0.98, 0.90, 0.68, 1)
			elif y >= 8:
				gun = Color(0.10, 0.10, 0.12, 1)
			if x <= 2 or x >= 55:
				gun = Color(0.92, 0.72, 0.36, 1)
			if Mode316.enabled and y <= 1:
				if x < 18:
					gun = Color(0.70, 0.22, 0.20, 1)
				elif x > 40:
					gun = Color(0.26, 0.34, 0.60, 1)
			img.set_pixel(x, y, gun)
	return ImageTexture.create_from_image(img)


func _pulse_silos() -> void:
	var t := Time.get_ticks_msec() * 0.006
	for i in nation_nodes.size():
		var node := nation_nodes[i]
		if not is_instance_valid(node):
			continue
		var core := node.get_node_or_null("Core") as Sprite2D
		if core and core.visible:
			var pulse_a := 0.72 + 0.28 * sin(t + float(i))
			core.modulate.a = pulse_a
			core.scale = Vector2.ONE * (0.26 + 0.04 * sin(t + float(i)))
		var outer := node.get_node_or_null("Outer") as Line2D
		if outer:
			outer.rotation = t * 0.15


func _tick_trail() -> void:
	trail.append(pulse)
	if trail.size() > 12:
		trail.pop_front()
	trail_line.clear_points()
	for point in trail:
		trail_line.add_point(point)
	if halo_art:
		halo_art.position = pulse
		halo_art.scale = Vector2.ONE * (1.05 + 0.08 * sin(Time.get_ticks_msec() * 0.01))
	_tick_crew(get_process_delta_time())
	fuse_heat = minf(fuse_heat + get_process_delta_time() * 0.012, 1.0)
	_refresh_disarm_panel()


func _paddle_bounce() -> void:
	paddle_kick = 1.0
	_burst(Vector2(paddle_x, 244.0))


func _radar_shock(at: Vector2) -> void:
	var ring := _ring_line("Shock", 6.0, Color(0.92, 0.90, 0.82, 0.7), 1.4)
	ring.position = at
	world.add_child(ring)
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector2(3.2, 3.2), 0.28)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.28)
	tween.tween_callback(ring.queue_free)


func _magnet_pull() -> void:
	var best := Vector2.ZERO
	var best_d := 999.0
	for nation in nations:
		if int(nation.left) <= 0:
			continue
		var d := pulse.distance_to(nation.pos)
		if d < best_d:
			best_d = d
			best = nation.pos
	if best_d < 92.0 and best_d > 6.0:
		pulse_vel += (best - pulse).normalized() * 72.0 * get_process_delta_time()
		pulse_vel = pulse_vel.limit_length(196.0)


func _ricochet_split() -> void:
	if extras.size() >= 3:
		return
	extras.append({
		"pos": pulse,
		"vel": Vector2(-pulse_vel.y, pulse_vel.x).limit_length(150.0),
		"decoy": false,
	})
	if extras.size() < 3:
		extras.append({
			"pos": pulse,
			"vel": Vector2(pulse_vel.y, -pulse_vel.x).limit_length(140.0),
			"decoy": false,
		})


func _damage_number(at: Vector2, combo_n: int) -> void:
	var crit := combo_n >= 3
	var amount := (4200 if crit else 1850) + combo_n * 40
	var num := Label.new()
	num.text = ("CRIT -%d" % amount) if crit else ("-%d" % amount)
	num.position = at + Vector2(-22, -24)
	num.size = Vector2(64, 16)
	_mono(num, 12)
	num.modulate = Color(0.96, 0.93, 0.82, 0.86)
	world.add_child(num)
	var tween := create_tween()
	tween.tween_property(num, "position", num.position + Vector2(randf_range(-8.0, 8.0), -22.0), 0.72)
	tween.parallel().tween_property(num, "modulate:a", 0.0, 0.72)
	tween.tween_callback(num.queue_free)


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


func _build_disarm_stage() -> void:
	crew = Sprite2D.new()
	crew.centered = false
	crew.position = Vector2(4, 168)
	crew.z_index = 5
	world.add_child(crew)
	crew_sheet = load(ART + "disposal_crew.png") as Texture2D
	crew_atlas = AtlasTexture.new()
	if crew_sheet:
		crew_atlas.atlas = crew_sheet
	_set_crew_frame()
	disarm_plate = ColorRect.new()
	disarm_plate.position = Vector2(132, 36)
	disarm_plate.size = Vector2(216, 40)
	disarm_plate.color = Color(0.04, 0.04, 0.05, 0.72)
	disarm_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(disarm_plate)
	disarm_banner = Label.new()
	disarm_banner.text = "DISARM THE WARHEAD"
	disarm_banner.position = Vector2(136, 37)
	disarm_banner.size = Vector2(208, 16)
	disarm_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mono(disarm_banner, 11)
	disarm_banner.add_theme_color_override("font_color", Color(1.0, 0.92, 0.62))
	hud.add_child(disarm_banner)
	disarm_panel = Label.new()
	disarm_panel.position = Vector2(136, 53)
	disarm_panel.size = Vector2(208, 24)
	disarm_panel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mono(disarm_panel, 7)
	hud.add_child(disarm_panel)
	_refresh_disarm_panel()


func _crew_react(pose: String) -> void:
	crew_pose = pose
	crew_frame = 0
	crew_hold = 0.0
	_set_crew_frame()


func _tick_crew(delta: float) -> void:
	if crew == null:
		return
	crew_hold += delta
	if crew_hold >= 0.12:
		crew_hold = 0.0
		crew_frame = (crew_frame + 1) % 4
		if crew_pose != "idle" and crew_frame == 0:
			crew_pose = "idle"
		_set_crew_frame()


func _set_crew_frame() -> void:
	if crew == null or crew_sheet == null or crew_atlas == null:
		return
	var fw := float(crew_sheet.get_width()) / 4.0
	var fh := float(crew_sheet.get_height()) / 6.0
	if fw <= 0.0 or fh <= 0.0:
		return
	var row := int(CREW_ROWS.get(crew_pose, 0))
	crew_atlas.region = Rect2(fw * float(crew_frame), fh * float(row), fw, fh)
	crew.texture = crew_atlas
	crew.scale = Vector2(128.0 / fw, 80.0 / fh)


func _refresh_disarm_panel() -> void:
	if disarm_panel == null:
		return
	var wires := ["RED", "BLU", "YEL", "GRN"]
	var cut := mini(disarm_steps, 4)
	var wire_bits: PackedStringArray = []
	for i in 4:
		wire_bits.append(("%s CUT" % wires[i]) if i < cut else wires[i])
	var pins_left := maxi(3 - int(disarm_steps / 3), 0)
	var disarm_pct := 0 if start_total <= 0 else int(round((1.0 - float(_warheads_left()) / float(start_total)) * 100.0))
	var boom_pct := int(round(fuse_heat * 100.0))
	disarm_panel.text = "WIRES  %s\nPINS %d   DISARMED %d%%   DETONATION %d%%" % [" ".join(wire_bits), pins_left, disarm_pct, boom_pct]
	var show_hud := phase == "play" or phase == "serve" or phase == "fake" or phase == "boom"
	if disarm_banner:
		disarm_banner.visible = show_hud
	if disarm_panel:
		disarm_panel.visible = show_hud
	if disarm_plate:
		disarm_plate.visible = show_hud
	if help:
		help.visible = phase != "logo" and phase != "fade"
	if ticker:
		ticker.visible = phase != "logo" and phase != "fade"


func _mono(label: Label, size: int) -> void:
	GameFont.paint_ui(label, size)
	label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.add_theme_constant_override("outline_size", 2)
