extends Node
# Private recording harness for a 60 fps Web export. Excluded from releases.
var world: Node
var tick := 0
var frame := 0
var last := -1
var step := 0
var jumps := [405,950,1620,1945,2800]

func _ready() -> void:
	world = preload("res://scenes/level/Level.tscn").instantiate()
	add_child(world)
	RenderingServer.frame_post_draw.connect(capture)

func _physics_process(_dt: float) -> void:
	if frame==last: return
	last = frame
	if frame==86: world.hud.on_primary()
	if frame==94: Input.action_press("move_right")
	if frame==115:
		Input.action_release("move_right")
		Input.action_press("move_left")
	if frame==131:
		Input.action_release("move_left")
		Input.action_press("move_right")
	var hero: Squirrel = world.player
	if frame>132 and frame<340 and hero.is_on_floor():
		if Input.is_action_pressed("jump"): Input.action_release("jump")
		elif step<jumps.size() and hero.position.x>=jumps[step]:
			Input.action_press("jump")
			step += 1
	if frame==340:
		Input.action_release("jump")
		Input.action_release("move_right")
		hero.position = Vector2(10035,580)
		hero.velocity = Vector2.ZERO
		world.camera.position.x = 10300.
		world.camera.reset_smoothing()
		world.hud.flash("Родной лес")
	if frame==378: Input.action_press("move_right")
	if frame==384: Input.action_press("jump")

func capture() -> void:
	if frame>=456: return
	if OS.has_feature("web"):
		var data := get_viewport().get_texture().get_image().save_jpg_to_buffer(.95)
		JavaScriptBridge.get_interface("window").filmFrame(frame,Marshalls.raw_to_base64(data))
	frame += 1
