extends Node
var sounds: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var music: AudioStreamPlayer
var voice_index: int = 0
var muted: bool = false
var quitting: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	get_tree().root.close_requested.connect(quit_game)
	for key in ["jump","wall_jump","land","glide","nut","stomp","stun","hurt","death","finish","click"]:
		sounds[key] = load("res://assets/audio/" + key + ".wav")
	sounds["spring"] = sounds["jump"]
	for i in range(10):
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -12.0
		add_child(voice)
		voices.append(voice)
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/audio/forest.wav")
	music.volume_db = -17.0
	add_child(music)
	music.finished.connect(func() -> void: music.play())
	if not OS.has_feature("web"):
		music.play()

func start_music() -> void:
	if not music.playing:
		music.play()

func play_sfx(key: String, gain_db: float = 0.0) -> void:
	if not sounds.has(key):
		return
	var voice: AudioStreamPlayer = voices[voice_index]
	voice_index = (voice_index+1) % voices.size()
	voice.stream = sounds[key] as AudioStream
	voice.pitch_scale = randf_range(0.96,1.04) if key in ["land","stomp","nut"] else 1.0
	# Adapted from Godot 2D Platformer try_jump(), see docs/GODOT_DEMOS_LICENSE.md.
	if key == "spring":
		voice.pitch_scale = 1.5
	voice.volume_db = gain_db + (-18.0 if key in ["land","glide"] else -10.0)
	voice.play()

func toggle_mute() -> void:
	muted = not muted
	AudioServer.set_bus_mute(0,muted)

func _exit_tree() -> void:
	for voice in voices:
		voice.stop()
		voice.stream = null
	if music != null:
		music.stop()
		music.stream = null
	sounds.clear()

func quit_game() -> void:
	if quitting:
		return
	quitting = true
	get_tree().paused = true
	for voice in voices:
		voice.stop()
	music.stop()
	# Allow the audio mixer to release playback handles before tree shutdown.
	await get_tree().create_timer(0.12, true).timeout
	get_tree().quit()
