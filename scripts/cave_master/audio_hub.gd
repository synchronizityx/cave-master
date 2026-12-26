class_name AudioHub
extends Node

## Music, Old Pauj voice, and pooled gameplay SFX.

const MUSIC_DB := -8.0
const STAGE_DB := -10.0
const MUSIC_DUCK_DB := -15.0
const STAGE_DUCK_DB := -14.0
const DUCK_RESTORE := 0.35
const SFX_POOL := 8
const VOICE_DIR := "res://assets/audio/voice/"
const SFX_DIR := "res://assets/audio/sfx/"
const THEME_PATH := "res://assets/audio/theme_song.ogg"

var music: AudioStreamPlayer
var music_b: AudioStreamPlayer
var voice: AudioStreamPlayer
var ambient: AudioStreamPlayer
var announcer: AudioStreamPlayer
var sfx_pool: Array[AudioStreamPlayer] = []
var streams: Dictionary = {}
var music_tween: Tween
var fade_tween: Tween
var story_ducked: bool = false
var charm_streak: int = 0
var charm_until_msec: int = 0
var fang_streak: int = 0
var fang_until_msec: int = 0
var sfx_cursor: int = 0
var unlocked: bool = false
var on_theme: bool = true
var stage_index: int = -1
var voice_queue: Array[String] = []


func _ready() -> void:
	_ensure_buses()
	_polish_voice()
	music = _make_player("Theme", "Music")
	music_b = _make_player("StageBed", "Music")
	var boot_theme := THEME_PATH
	if ResourceLoader.exists("res://assets/audio/music/theme_316.wav"):
		boot_theme = "res://assets/audio/music/theme_316.wav"
	var theme := _looped(boot_theme)
	if theme:
		music.stream = theme
		if not OS.has_feature("web"):
			music.play()
		else:
			unlocked = false
	voice = _make_player("Voice", "Voice")
	voice.pitch_scale = 1.0
	ambient = _make_player("Ambient", "Music")
	ambient.volume_db = -18.0
	announcer = _make_player("Announcer", "Voice")
	for i in SFX_POOL:
		sfx_pool.append(_make_player("Sfx%d" % i, "SFX"))
	_apply_music_volume(true)


static func hub() -> AudioHub:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("Audio") as AudioHub


static func play_voice(file_name: String) -> void:
	var node := hub()
	if node:
		node._play_voice(file_name)


static func play_announcer(file_name: String) -> void:
	var node := hub()
	if node:
		node._play_announcer(file_name)


static func play_theme_316() -> void:
	var node := hub()
	if node:
		node._play_theme_316()


static func play_ambient(index: int) -> void:
	var node := hub()
	if node:
		node._play_ambient(index)


static func queued_voices() -> int:
	var node := hub()
	if node == null:
		return 0
	return node.voice_queue.size()


static func stop_voice() -> void:
	var node := hub()
	if node:
		node._stop_voice()


static func voice_playing() -> bool:
	var node := hub()
	return node != null and node._voice_playing()


static func duck_story(down: bool) -> void:
	var node := hub()
	if node:
		node._duck_story(down)


static func set_muted(muted: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), muted)


static func unlock() -> void:
	var node := hub()
	if node:
		node._unlock()


static func play_theme() -> void:
	var node := hub()
	if node:
		node._play_theme()


static func stop_theme() -> void:
	var node := hub()
	if node:
		node._stop_theme()


static func shutdown() -> void:
	var node := hub()
	if node:
		node._shutdown()


static func play_stage(index: int) -> void:
	var node := hub()
	if node:
		node._play_stage(index)


func _unlock() -> void:
	if unlocked:
		return
	unlocked = true
	if on_theme and music and music.stream and not music.playing:
		music.play()
	elif not on_theme and music_b and music_b.stream and not music_b.playing:
		music_b.play()


static func play_sfx(file_name: String, volume_db: float, pitch_min: float, pitch_max: float) -> void:
	var node := hub()
	if node:
		node._play_sfx(file_name, volume_db, pitch_min, pitch_max)


static func play_jump() -> void:
	play_sfx("pauj_jump_1.ogg" if randi() % 2 == 0 else "pauj_jump_2.ogg", -2.0, 0.92, 1.08)


static func play_attack() -> void:
	play_sfx("pauj_attack_1.ogg" if randi() % 2 == 0 else "pauj_attack_2.ogg", -1.0, 0.92, 1.08)
	var swing := "club_whoosh.ogg"
	if RunState.weapon == "axe":
		swing = "blade_swing_axe.ogg"
	elif RunState.weapon == "obsidian":
		swing = "blade_swing_dagger.ogg"
	play_sfx(swing, -3.0, 0.90, 1.10)


static func play_throw() -> void:
	play_sfx("pauj_throw.ogg", -1.5, 0.93, 1.07)
	if RunState.weapon == "axe" or RunState.weapon == "obsidian" or RunState.spears > 0:
		play_sfx("blade_throw_shuriken.ogg", -3.0, 0.90, 1.10)
	else:
		play_sfx("club_whoosh.ogg", -3.0, 0.90, 1.10)


static func play_equip() -> void:
	if RunState.weapon == "axe" or RunState.weapon == "obsidian":
		play_sfx("blade_draw_equip.ogg", -2.0, 0.96, 1.04)
	else:
		play_sfx("weapon_equip.ogg", -2.0, 0.96, 1.04)
	play_sfx("pickup_powerup.ogg", -2.0, 1.0, 1.0)


static func play_crit() -> void:
	play_sfx("blade_crit_slice.ogg", 0.2, 0.94, 1.06)
	play_sfx("enemy_hit.ogg", -2.0, 0.94, 1.06)


static func play_hurt() -> void:
	play_sfx("pauj_hurt_1.ogg" if randi() % 2 == 0 else "pauj_hurt_2.ogg", 0.0, 0.92, 1.08)


static func play_death() -> void:
	play_sfx("pauj_death.ogg", 0.5, 0.96, 1.04)


static func play_breath(kind: String) -> void:
	var pitch := 1.0
	match kind:
		"ice":
			pitch = 1.18
		"poison":
			pitch = 0.86
		"water":
			pitch = 1.08
		_:
			pitch = 1.0
	play_sfx("pauj_breath_fire.ogg", 0.0, pitch, pitch)


static func play_hit() -> void:
	play_sfx("club_hit.ogg", 0.5, 0.90, 1.12)
	play_sfx("enemy_hit.ogg", -2.0, 0.94, 1.06)


static func play_roar() -> void:
	play_sfx("trex_roar.ogg", 1.5, 0.97, 1.03)


static func play_pickup(kind: String) -> void:
	var node := hub()
	if node:
		node._play_pickup(kind)


static func play_fang() -> void:
	var node := hub()
	if node:
		node._play_fang()


static func play_smash() -> void:
	play_sfx("crate_smash.ogg", -0.5, 0.92, 1.08)


static func play_spore() -> void:
	play_sfx("explosion_spore.ogg", 1.0, 0.92, 1.08)


static func play_bounce() -> void:
	play_sfx("bounce_mushroom.ogg", -1.0, 0.94, 1.08)


static func play_campfire() -> void:
	play_sfx("campfire_checkpoint.ogg", 0.0, 1.0, 1.0)


func _audio_live() -> bool:
	return unlocked or not OS.has_feature("web")


func _play_theme() -> void:
	on_theme = true
	stage_index = -1
	if music_b and music_b.playing:
		music_b.stop()
	if ambient and ambient.playing:
		ambient.stop()
	var theme_path := THEME_PATH
	if Mode316.enabled and ResourceLoader.exists("res://assets/audio/music/theme_316.wav"):
		theme_path = "res://assets/audio/music/theme_316.wav"
	var theme := _looped(theme_path)
	if theme == null:
		return
	music.stream = theme
	music.volume_db = 0.0
	if _audio_live() and not music.playing:
		music.play()
	_apply_music_volume(true)


func _stop_theme() -> void:
	on_theme = false
	if fade_tween:
		fade_tween.kill()
		fade_tween = null
	if music:
		music.stop()
		music.volume_db = 0.0


func _play_stage(index: int) -> void:
	var next := clampi(index, 0, 5)
	if not on_theme and stage_index == next and music_b and music_b.playing:
		return
	_stop_theme()
	var path := "res://assets/audio/music/bgm_level%d.ogg" % next
	var bed := _looped(path)
	if bed == null:
		return
	var incoming := music_b
	incoming.stream = bed
	incoming.volume_db = -28.0
	if _audio_live():
		incoming.play()
	stage_index = next
	on_theme = false
	if fade_tween:
		fade_tween.kill()
	fade_tween = create_tween()
	fade_tween.tween_property(incoming, "volume_db", 0.0, 0.8)
	_apply_music_volume(false)
	_play_ambient(next)


func _play_theme_316() -> void:
	if not ResourceLoader.exists("res://assets/audio/music/theme_316.wav"):
		return
	on_theme = true
	var theme := _looped("res://assets/audio/music/theme_316.wav")
	if theme == null:
		return
	music.stream = theme
	music.volume_db = 0.0
	if _audio_live() and not music.playing:
		music.play()
	_apply_music_volume(true)


func _play_ambient(index: int) -> void:
	if ambient == null:
		return
	var path := "res://assets/audio/ambient/bg_ambient_surface.ogg"
	if index >= 5:
		path = "res://assets/audio/ambient/bg_ambient_abyss.ogg"
	elif index >= 1:
		path = "res://assets/audio/ambient/bg_ambient_cavern.ogg"
	var bed := _looped(path)
	if bed == null:
		return
	ambient.stream = bed
	ambient.volume_db = -18.0
	if _audio_live() and not ambient.playing:
		ambient.play()


func _play_announcer(file_name: String) -> void:
	if announcer == null or not _audio_live():
		return
	if announcer.playing:
		return
	var stream := _stream("res://assets/audio/announcer_316/" + file_name)
	if stream == null:
		return
	announcer.stream = stream
	announcer.play()


func _play_voice(file_name: String) -> void:
	if not _audio_live():
		return
	if _voice_playing():
		voice_queue.append(file_name)
		return
	var stream := _stream(VOICE_DIR + file_name)
	if stream == null:
		return
	voice.stream = stream
	voice.pitch_scale = 1.0
	voice.volume_db = 0.0
	voice.play()
	_apply_music_volume(false)


func _stop_voice() -> void:
	voice_queue.clear()
	if voice and voice.playing:
		voice.stop()
	_apply_music_volume(false)


func _voice_playing() -> bool:
	return voice != null and voice.playing


func _duck_story(down: bool) -> void:
	story_ducked = down
	_apply_music_volume(not down)


func _play_sfx(file_name: String, volume_db: float, pitch_min: float, pitch_max: float) -> void:
	if not _audio_live():
		return
	var stream := _stream(SFX_DIR + file_name)
	if stream == null or sfx_pool.is_empty():
		return
	var player := _next_sfx()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch_min if is_equal_approx(pitch_min, pitch_max) else randf_range(pitch_min, pitch_max)
	player.play()


func _play_pickup(kind: String) -> void:
	if kind == "fang":
		_play_fang()
		return
	if kind == "chest":
		_play_sfx("chest_open.ogg", -1.0, 1.0, 1.0)
		return
	if kind in ["steak", "meat", "berries"]:
		_play_sfx("food_eat_heal.ogg", -2.0, 0.96, 1.04)
		_play_sfx("pickup_charm.ogg", -6.0, 1.0, 1.0)
		return
	if kind in ["axe", "obsidian", "club", "spear", "fire", "ice", "poison", "water"]:
		if kind == "axe" or kind == "obsidian":
			_play_sfx("blade_draw_equip.ogg", -2.0, 0.96, 1.04)
		else:
			_play_sfx("weapon_equip.ogg", -2.0, 0.96, 1.04)
		_play_sfx("pickup_powerup.ogg", -2.0, 1.0, 1.0)
		return
	if kind == "charm" or kind == "berries":
		var now := Time.get_ticks_msec()
		if now <= charm_until_msec:
			charm_streak += 1
		else:
			charm_streak = 0
		charm_until_msec = now + 900
		var pitch := minf(1.12, 0.96 + float(charm_streak) * 0.04)
		_play_sfx("pickup_charm.ogg", -2.0, pitch, minf(1.12, pitch + 0.04))
		return
	_play_sfx("pickup_powerup.ogg", 0.0, 1.0, 1.0)


func _play_fang() -> void:
	var now := Time.get_ticks_msec()
	if now > fang_until_msec:
		fang_streak = 0
	fang_streak += 1
	fang_until_msec = now + 780
	var pitch := minf(1.0 + float(fang_streak - 1) * 0.07, 1.62)
	_play_sfx("fang_coin_pickup.ogg", -1.0, pitch, pitch)


func _process(_delta: float) -> void:
	Mode316.tick(_delta)
	if voice and not _voice_playing() and not voice_queue.is_empty():
		var next: String = voice_queue.pop_front()
		_play_voice(next)
	if voice and not _voice_playing() and not story_ducked:
		var music_bus := AudioServer.get_bus_index("Music")
		var floor_db := STAGE_DB if not on_theme else MUSIC_DB
		if music_bus >= 0 and AudioServer.get_bus_volume_db(music_bus) < floor_db - 0.05:
			if music_tween == null or not music_tween.is_running():
				_apply_music_volume(false)


func _ensure_buses() -> void:
	_ensure_bus("Music", MUSIC_DB)
	_ensure_bus("Voice", -5.0)
	_ensure_bus("SFX", 0.0)
	var voice_bus := AudioServer.get_bus_index("Voice")
	if voice_bus >= 0:
		AudioServer.set_bus_volume_db(voice_bus, -5.0)


func _polish_voice() -> void:
	var voice_bus := AudioServer.get_bus_index("Voice")
	if voice_bus < 0:
		return
	if AudioServer.get_bus_effect_count(voice_bus) > 0:
		return
	var low := AudioEffectLowPassFilter.new()
	low.cutoff_hz = 4200.0
	low.resonance = 0.4
	AudioServer.add_bus_effect(voice_bus, low)
	var gate := AudioEffectAmplify.new()
	gate.volume_db = -1.0
	AudioServer.add_bus_effect(voice_bus, gate)


func _ensure_bus(bus_name: String, volume_db: float) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")
	AudioServer.set_bus_volume_db(index, volume_db)


func _make_player(player_name: String, bus_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = player_name
	player.bus = bus_name
	add_child(player)
	return player


func _looped(path: String) -> AudioStream:
	var stream := _stream(path)
	if stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	elif stream:
		stream.set("loop", true)
	return stream


func _stream(path: String) -> AudioStream:
	if streams.has(path):
		return streams[path]
	if not ResourceLoader.exists(path):
		return null
	var stream := load(path) as AudioStream
	if stream:
		streams[path] = stream
	return stream


func _next_sfx() -> AudioStreamPlayer:
	for player in sfx_pool:
		if not player.playing:
			return player
	var player := sfx_pool[sfx_cursor]
	sfx_cursor = (sfx_cursor + 1) % sfx_pool.size()
	return player


func _apply_music_volume(instant: bool) -> void:
	var music_bus := AudioServer.get_bus_index("Music")
	if music_bus < 0:
		return
	var ducked := story_ducked or _voice_playing()
	var open_db := STAGE_DB if not on_theme else MUSIC_DB
	var duck_db := STAGE_DUCK_DB if not on_theme else MUSIC_DUCK_DB
	var target := duck_db if ducked else open_db
	if music_tween:
		music_tween.kill()
		music_tween = null
	if instant or ducked:
		AudioServer.set_bus_volume_db(music_bus, target)
		return
	music_tween = create_tween()
	music_tween.tween_method(
		func(value: float) -> void: AudioServer.set_bus_volume_db(music_bus, value),
		AudioServer.get_bus_volume_db(music_bus),
		target,
		DUCK_RESTORE
	)


func _shutdown() -> void:
	if music_tween:
		music_tween.kill()
		music_tween = null
	if fade_tween:
		fade_tween.kill()
		fade_tween = null
	for player in [music, music_b, voice, ambient, announcer]:
		if player:
			player.stop()
			player.stream = null
	for player in sfx_pool:
		if player:
			player.stop()
			player.stream = null
	streams.clear()


func _exit_tree() -> void:
	_shutdown()
	sfx_pool.clear()
