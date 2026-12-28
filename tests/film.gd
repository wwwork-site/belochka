extends Node
var frame := 0
var trail: Node
var p: Squirrel
var started := false
var step := 0
var jumps := [405,950,1620,1945,2800,3380,4310]
var grounded := 0

func _ready() -> void:
	trail = preload("res://scenes/level/Level.tscn").instantiate()
	add_child(trail)
	p = trail.player
	trail.hud.on_primary()
	RenderingServer.frame_post_draw.connect(capture)
	started = true

func _physics_process(_dt: float) -> void:
	if not started: return
	if frame < 14: return
	Input.action_press("move_right")
	if p.is_on_floor():
		grounded += 1
		if grounded == 1:
			Input.action_release("jump")
		elif step < jumps.size() and p.position.x >= jumps[step]:
			Input.action_press("jump")
			step += 1
	else:
		grounded = 0

func capture() -> void:
	if frame >= 216 or not started: return
	if OS.has_feature("web"):
		var data := get_viewport().get_texture().get_image().save_jpg_to_buffer(.94)
		JavaScriptBridge.get_interface("window").filmFrame(frame,Marshalls.raw_to_base64(data))
	frame += 1
