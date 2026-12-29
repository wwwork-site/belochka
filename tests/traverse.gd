extends Node
var level: Node2D
var player: Squirrel
var time: float = 0.0
var air: float = 0.0
var wall_cool: float = 0.0
var ledge_target: float = -1
var last_report: int = -1
var max_x: float = 0
var stalled: float = 0
var ground_frames: int = 0
var done: bool = false

func _ready() -> void:
	level = load("res://scenes/level/Level.tscn").instantiate()
	add_child(level)
	player = level.get_node("Player") as Squirrel
	level.hud.on_primary()
	# Measure traversal independently from enemy-combat tests.
	for e in level.get_node("Enemies").get_children():
		e.queue_free()
	for h in level.get_node("Hazards").get_children():
		h.queue_free()

func _physics_process(dt: float) -> void:
	if player == null or done:
		return
	time += dt
	wall_cool = maxf(0,wall_cool-dt)
	if player.position.x > max_x+3:
		max_x = player.position.x
		stalled = 0
	else:
		stalled += dt
	if int(player.position.x/1000) != last_report:
		last_report = int(player.position.x/1000)
		print("ROUTE ",snappedf(time,.1)," s: ",player.position)
	if player.dead or stalled > 8 or time > 180:
		print("STOP ",player.position," state ",player.state," t ",time)
		end_test(1)
		return
	if level.finishing:
		print("TRAVERSED in ",time," seconds; collected ",level.nuts)
		end_test(0)
		return
	Input.action_release("move_left")
	Input.action_press("move_right")
	if ledge_target > 0:
		if player.position.x > ledge_target+5:
			Input.action_release("move_right")
			Input.action_press("move_left")
		else:
			Input.action_release("move_right")
		if player.is_on_floor():
			ledge_target = -1
	if player.is_on_floor():
		air = 0
		ground_frames += 1
		if ground_frames == 1:
			Input.action_release("jump")
			return
		var ahead := PhysicsRayQueryParameters2D.create(player.position+Vector2(130,-10),player.position+Vector2(130,50),1)
		var wall := PhysicsRayQueryParameters2D.create(player.position+Vector2(0,-35),player.position+Vector2(110,-35),1)
		if player.get_world_2d().direct_space_state.intersect_ray(ahead).is_empty() or not player.get_world_2d().direct_space_state.intersect_ray(wall).is_empty():
			press_jump()
		else:
			Input.action_release("jump")
	else:
		ground_frames = 0
		air += dt
		press_jump()
		if player.is_on_wall_only() and wall_cool <= 0:
			Input.action_release("jump")
			wall_cool = .35
			if absf(player.position.x - 12063) < 20:
				ledge_target = 11955
			elif absf(player.position.x - 7333) < 20:
				ledge_target = 7195
			elif absf(player.position.x - 5273) < 20:
				ledge_target = 5130
			else:
				ledge_target = -1

func press_jump() -> void:
	if not Input.is_action_pressed("jump"):
		Input.action_press("jump")

func end_test(code: int) -> void:
	done = true
	for voice in Audio.voices:
		voice.stop()
	Audio.music.stop()
	Audio.ambient.stop(); Audio.pulse.stop()
	OS.delay_msec(120)
	for i in range(4):
		await get_tree().process_frame
	get_tree().quit(code)
