extends Node
# Optional recording scene. Run in a disposable export with --fixed-fps 20.
const Trails = preload("res://scripts/level/trails.gd")
const INPUTS = preload("res://tests/trails_test.gd")
var level: Node
var id := 0
var frame := 0
var tick := 0
var jumping := false

func _ready() -> void:
	RenderingServer.frame_post_draw.connect(capture)
	begin()

func begin() -> void:
	if level:
		Input.action_release("move_right")
		Input.action_release("jump")
		remove_child(level)
		level.queue_free()
	level = load(Trails.path(id)).instantiate()
	add_child(level)
	level.hud.on_primary()
	if id>=4:
		var tile = level.get_node("Terrain").get_child(2)
		level.player.position = tile.position+Vector2(195,-2)
		level.camera.position.x = level.player.position.x+165
		level.camera.reset_smoothing()
		level.hud.flash(Trails.NAMES[id])
	tick = 0
	jumping = false

func _physics_process(_dt: float) -> void:
	if id>=8: return
	tick += 1
	if tick<33: return
	Input.action_press("move_right")
	var x: float = level.player.position.x
	var target := float(INPUTS.JUMPS[id][2 if id>=4 else 0])
	if x>=target and not jumping and level.player.is_on_floor():
		Input.action_press("jump")
		jumping = true

func capture() -> void:
	if id>=8: return
	if OS.has_feature("web"):
		var data := get_viewport().get_texture().get_image().save_jpg_to_buffer(.95)
		JavaScriptBridge.get_interface("window").filmFrame(frame,Marshalls.raw_to_base64(data))
	frame += 1
	if frame%48==0:
		id += 1
		if id<8: begin.call_deferred()
