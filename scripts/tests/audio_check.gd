extends SceneTree

## Confirms buses, voice stop, and SFX pool wiring.


func _initialize() -> void:
	call_deferred("_go")


func _go() -> void:
	for _boot in 8:
		await process_frame
	if AudioServer.get_bus_index("Music") < 0 or AudioServer.get_bus_index("Voice") < 0 or AudioServer.get_bus_index("SFX") < 0:
		push_error("missing audio buses")
		quit(1)
		return
	var hub := AudioHub.hub()
	if hub == null or hub.voice == null or hub.sfx_pool.size() < 6:
		push_error("audio hub missing")
		quit(1)
		return
	AudioHub.play_voice("pro_1.ogg")
	await process_frame
	if not AudioHub.voice_playing():
		push_error("voice did not start")
		quit(1)
		return
	var music_bus := AudioServer.get_bus_index("Music")
	if AudioServer.get_bus_volume_db(music_bus) > -14.0:
		push_error("music did not duck for voice")
		quit(1)
		return
	AudioHub.stop_voice()
	if AudioHub.voice_playing():
		push_error("voice did not stop")
		quit(1)
		return
	AudioHub.play_jump()
	AudioHub.play_attack()
	AudioHub.play_hit()
	await process_frame
	var playing := 0
	for player in hub.sfx_pool:
		if player.playing:
			playing += 1
	if playing < 2:
		push_error("sfx pool did not overlap")
		quit(1)
		return
	print("AUDIO_OK")
	AudioHub.shutdown()
	await create_timer(0.25).timeout
	quit(0)
