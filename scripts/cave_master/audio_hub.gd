class_name AudioHub
extends Node

## Music, Old Pauj voice, and pooled gameplay SFX.

const MUSIC_DB := -8.0
const MUSIC_DUCK_DB := -15.0
const DUCK_RESTORE := 0.35
const SFX_POOL := 8
const VOICE_DIR := "res://assets/audio/voice/"
const SFX_DIR := "res://assets/audio/sfx/"

var music: AudioStreamPlayer
var voice: AudioStreamPlayer
var sfx_pool: Array[AudioStreamPlayer] = []
var streams: Dictionary = {}
var music_tween: Tween
var story_ducked: bool = false
var charm_streak: int = 0
var charm_until_msec: int = 0
var sfx_cursor: int = 0
var unlocked: bool = false


func _ready() -> void:
	_ensure_buses()
	music = _make_player("Theme", "Music")
	var theme := _stream("res://assets/audio/theme_song.ogg")
	if theme:
		theme.set("loop", true)
		music.stream = theme
		music.play()
	voice = _make_player("Voice", "Voice")
	voice.pitch_scale = 1.0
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


func _unlock() -> void:
	if unlocked:
		return
	unlocked = true
	if music and music.stream and not music.playing:
		music.play()
	elif music and music.stream:
		music.play()


static func play_sfx(file_name: String, volume_db: float, pitch_min: float, pitch_max: float) -> void:
	var node := hub()
	if node:
		node._play_sfx(file_name, volume_db, pitch_min, pitch_max)


static func play_jump() -> void:
	play_sfx("pauj_jump_1.ogg" if randi() % 2 == 0 else "pauj_jump_2.ogg", -2.0, 0.92, 1.08)


static func play_attack() -> void:
	play_sfx("pauj_attack_1.ogg" if randi() % 2 == 0 else "pauj_attack_2.ogg", -1.0, 0.92, 1.08)
	play_sfx("club_whoosh.ogg", -3.0, 0.90, 1.10)


static func play_throw() -> void:
	play_sfx("pauj_throw.ogg", -1.5, 0.93, 1.07)
	play_sfx("club_whoosh.ogg", -3.0, 0.90, 1.10)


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


static func play_roar() -> void:
	play_sfx("trex_roar.ogg", 1.5, 0.97, 1.03)


static func play_pickup(kind: String) -> void:
	var node := hub()
	if node:
		node._play_pickup(kind)


static func play_smash() -> void:
	play_sfx("crate_smash.ogg", -0.5, 0.92, 1.08)


static func play_spore() -> void:
	play_sfx("explosion_spore.ogg", 1.0, 0.92, 1.08)


static func play_bounce() -> void:
	play_sfx("bounce_mushroom.ogg", -1.0, 0.94, 1.08)


static func play_campfire() -> void:
	play_sfx("campfire_checkpoint.ogg", 0.0, 1.0, 1.0)


func _play_voice(file_name: String) -> void:
	_stop_voice()
	var stream := _stream(VOICE_DIR + file_name)
	if stream == null:
		return
	voice.stream = stream
	voice.pitch_scale = 1.0
	voice.volume_db = 0.0
	voice.play()
	_apply_music_volume(false)


func _stop_voice() -> void:
	if voice and voice.playing:
		voice.stop()
	_apply_music_volume(false)


func _voice_playing() -> bool:
	return voice != null and voice.playing


func _duck_story(down: bool) -> void:
	story_ducked = down
	_apply_music_volume(not down)


func _play_sfx(file_name: String, volume_db: float, pitch_min: float, pitch_max: float) -> void:
	var stream := _stream(SFX_DIR + file_name)
	if stream == null or sfx_pool.is_empty():
		return
	var player := _next_sfx()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch_min if is_equal_approx(pitch_min, pitch_max) else randf_range(pitch_min, pitch_max)
	player.play()


func _play_pickup(kind: String) -> void:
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


func _process(_delta: float) -> void:
	if voice and not _voice_playing() and not story_ducked:
		var music_bus := AudioServer.get_bus_index("Music")
		if music_bus >= 0 and AudioServer.get_bus_volume_db(music_bus) < MUSIC_DB - 0.05:
			if music_tween == null or not music_tween.is_running():
				_apply_music_volume(false)


func _ensure_buses() -> void:
	_ensure_bus("Music", MUSIC_DB)
	_ensure_bus("Voice", 2.0)
	_ensure_bus("SFX", 0.0)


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
	var target := MUSIC_DUCK_DB if ducked else MUSIC_DB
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
