extends Node
var sounds: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
const Trails = preload("res://scripts/level/trails.gd")
var pulse := AudioStreamPlayer.new()
var danger := 0.0
var ambient := AudioStreamPlayer.new()
var fx_db := 0.0
var chain := 0
var last_nut := -10.0
var playing_id := -1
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
	add_child(music)
	add_child(ambient)
	add_child(pulse)
	pulse.volume_db = -80
	apply_settings()

func gain(key: String) -> float:
	var step := Trails.option(key,4)
	return -80.0 if step == 0 else linear_to_db(float(step)/4.0)

func apply_settings() -> void:
	music.volume_db = -14 + gain("music")
	ambient.volume_db = -23 + gain("ambient")
	fx_db = gain("effects")

func start_music(id := 0) -> void:
	if playing_id != id:
		playing_id = id
		pulse.stop()
		pulse.volume_db = -80
		danger = 0.
		pulse.stream = load("res://assets/audio/pulse%d.ogg"%id)
		music.stream = load("res://assets/audio/trail%d.ogg" % id)
		ambient.stream = load("res://assets/audio/air%d.ogg" % id)
	if not music.playing:
		music.play()
		pulse.play()
	if not ambient.playing:
		ambient.play()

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
	if key == "nut":
		var now := Time.get_ticks_msec()*.001
		chain = (chain+1)%6 if now-last_nut < 1.8 else 0
		last_nut = now
		voice.pitch_scale = pow(2.0,[0,2,4,7,9,12][chain]/12.0)
	voice.volume_db = fx_db + gain_db + (-18.0 if key in ["land","glide"] else -10.0)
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
	ambient.stop()
	pulse.stop()
	sounds.clear()

func quit_game() -> void:
	if quitting:
		return
	quitting = true
	get_tree().paused = true
	for voice in voices:
		voice.stop()
	music.stop()
	ambient.stop()
	pulse.stop()
	# Allow the audio mixer to release playback handles before tree shutdown.
	await get_tree().create_timer(0.12, true).timeout
	get_tree().quit()

func intensity(dt: float, close: bool) -> void:
	danger = move_toward(danger,1. if close else 0.,dt*(3 if close else .65))
	pulse.volume_db = gain("music") + linear_to_db(maxf(.0001,danger*.27))
