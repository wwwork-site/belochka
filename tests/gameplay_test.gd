extends Node
@onready var root: Window = get_tree().root
var checks: int = 0
var failures: int = 0
var world: Node2D
var player: Squirrel
var floor_body: StaticBody2D

func _ready() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if condition:
		print("PASS: ",message)
	else:
		failures += 1
		push_error("FAIL: "+message)

func frames(count: int) -> void:
	for i in range(count):
		await get_tree().physics_frame

func release_all() -> void:
	for action in ["move_left","move_right","jump"]:
		Input.action_release(action)

func reset_player(at: Vector2 = Vector2(100,610)) -> void:
	release_all()
	player.global_position = at
	player.velocity = Vector2.ZERO
	player.health = 3
	player.invulnerability = 0
	player.locked = false
	player.dead = false
	player.coyote = 0
	player.jump_buffer = 0
	player.input_lock = 0
	player.wall_grace = 0
	player.wall_detach = 0
	player.cling_left = player.cling_duration
	player.glide_left = player.glide_duration
	await frames(3)

func box(at: Vector2,size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collider.shape = shape
	collider.position = size*.5
	body.add_child(collider)
	body.position = at
	world.add_child(body)
	return body

func run() -> void:
	for action in ["move_left","move_right","jump","pause","mute","fullscreen"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	world = Node2D.new()
	root.add_child(world)
	floor_body = box(Vector2(-1000,610),Vector2(5000,100))
	player = load("res://scenes/player/Player.tscn").instantiate() as Squirrel
	player.position = Vector2(100,610)
	world.add_child(player)
	await frames(5)
	check(player.is_on_floor(),"Player rests on terrain")
	Input.action_press("move_right")
	await frames(15)
	check(player.velocity.x >= 430,"Full running speed within 125 ms")
	Input.action_release("move_right")
	Input.action_press("move_left")
	await frames(25)
	check(player.velocity.x < -430,"Fast full direction reversal")
	Input.action_release("move_left")
	var stop_x := player.position.x
	await frames(12)
	check(is_zero_approx(player.velocity.x) and absf(player.position.x-stop_x) < 20.0,"Stop within 20 pixels at full speed")
	await reset_player()
	Input.action_press("jump")
	await frames(3)
	check(player.velocity.y < -600,"Ground jump launches immediately")
	var glide_frames: int = 0
	var peak: float = player.position.y
	for i in range(190):
		await get_tree().physics_frame
		peak = minf(peak,player.position.y)
		if player.state == "glide":
			glide_frames += 1
	check(610-peak > 125 and 610-peak < 145,"Jump apex within designed 125–145 px band")
	check(glide_frames >= 85 and glide_frames <= 105,"Tail glide lasts 0.7–0.875 s")
	check(player.is_on_floor(),"Glide expires and player lands")
	await reset_player()
	Input.action_press("move_right")
	Input.action_press("jump")
	await frames(14)
	Input.action_release("jump")
	await frames(2)
	Input.action_press("jump")
	await frames(2)
	check(player.dash_time>0 and player.velocity.x>700,"Jump again in air to dash")
	Input.action_release("jump")
	await frames(3)
	Input.action_press("jump")
	await frames(2)
	check(not player.can_dash and player.dash_time<.12,"No chained air dashes")
	await reset_player()
	floor_body.position.y += 1000
	await frames(15)
	Input.action_press("jump")
	await frames(2)
	check(player.velocity.y < -600,"Coyote jump works after leaving a ledge")
	floor_body.position.y -= 1000
	await reset_player(Vector2(100,550))
	player.velocity.y = 600
	Input.action_press("jump")
	await frames(14)
	check(player.velocity.y < -450,"Buffered jump fires on landing")
	await reset_player(Vector2(577,460))
	var wall: StaticBody2D = box(Vector2(600,200),Vector2(80,410))
	player.velocity.y = 200
	Input.action_press("move_right")
	await frames(12)
	check(player.state == "cling","Wall contact enters cling")
	Input.action_press("jump")
	await frames(3)
	check(player.velocity.x < -450 and player.velocity.y < -650,"Wall jump gives a decisive upward/outward impulse")
	await reset_player(Vector2(581,420))
	player.velocity.y = 180
	Input.action_press("move_right")
	await frames(100)
	check(player.cling_left <= 0 and player.state != "cling","Cling expires instead of allowing infinite wall hold")
	wall.queue_free()
	await reset_player()
	player.hurt(130)
	player.hurt(130)
	check(player.health == 2,"Damage removes one of three hearts; i-frames block repeat hits")
	check(player.velocity.x < 0 and player.velocity.y < 0,"Damage applies away/up knockback")
	player.invulnerability = 0
	player.hurt(130)
	player.invulnerability = 0
	player.hurt(130)
	check(player.dead and player.health == 0,"Three valid hits cause death")
	await reset_player()
	for is_fox in [false,true]:
		var path: String = "res://scenes/enemies/Fox.tscn" if is_fox else "res://scenes/enemies/Beetle.tscn"
		var enemy: ForestEnemy = load(path).instantiate() as ForestEnemy
		enemy.position = Vector2(500,610)
		world.add_child(enemy)
		enemy.set_physics_process(false)
		var top: float = 556 if is_fox else 576
		player.position = Vector2(500,top+2)
		player.previous_feet = top-4
		player.velocity.y = 300
		enemy.check_player()
		check(player.velocity.y < -500,"Enemy stomp bounces squirrel")
		check(enemy.stun_left == 2 if is_fox else enemy.defeated,"Fox stuns / beetle dies")
		if is_fox:
			enemy._physics_process(2.01)
			check(enemy.stun_left == 0 and not enemy.defeated,"Fox recovers after two seconds")
		enemy.queue_free()
	await reset_player(Vector2(1500,430))
	var moving: AnimatableBody2D = load("res://scenes/objects/MovingPlatform.tscn").instantiate() as AnimatableBody2D
	moving.position = Vector2(1500,430)
	moving.travel = Vector2(220,0)
	world.add_child(moving)
	await frames(8)
	var relative_x: float = player.position.x-moving.position.x
	await frames(95)
	check(player.is_on_floor() and absf(player.position.x-moving.position.x-relative_x) < 12,"Moving platform carries the player without drift")
	world.queue_free()
	await frames(3)
	var level: Node2D = load("res://scenes/level/Level.tscn").instantiate()
	root.add_child(level)
	await frames(4)
	check(level.get_node("Nuts").get_child_count()==20,"Level contains exactly 20 nuts")
	check(level.get_node("Enemies").get_child_count()==9,"Level contains six beetles and three foxes")
	check(level.get_node("HUD").hearts==3,"HUD starts with exactly three hearts")
	level.get_node("HUD").on_primary()
	var nut: Area2D = level.get_node("Nuts").get_child(0) as Area2D
	nut._on_body_entered(level.player)
	nut._on_body_entered(level.player)
	check(level.nuts==1,"Nut pickup is counted once")
	check(level.player.art.delight > 0.0,"Pickup starts the visual reaction")
	var pad: Node = level.hud.pad
	pad.update_finger(0,pad.centers[1],true)
	pad.update_finger(1,pad.centers[2],true)
	check(Input.is_action_pressed("move_right") and Input.is_action_pressed("jump"),"Run and jump together")
	pad.update_finger(1,pad.centers[2]+Vector2(0,-132),true)
	check(Input.is_action_pressed("jump"),"A drifting thumb keeps gliding")
	pad.update_finger(0,pad.centers[1]-Vector2(91,0),true)
	check(Input.is_action_pressed("move_right"),"Small seam drift does not reverse")
	pad.update_finger(0,pad.centers[0],true)
	check(Input.is_action_pressed("move_left") and not Input.is_action_pressed("move_right"),"Slide between directions")
	pad.update_finger(2,pad.centers[2],true)
	pad.update_finger(1,Vector2.ZERO,false)
	check(Input.is_action_pressed("jump"),"Second finger keeps jump held")
	level.hud.auto_pause()
	check(not Input.is_action_pressed("jump") and not Input.is_action_pressed("move_left"),"Focus loss releases touch actions")
	var paused_position: Vector2 = level.player.position
	for i in range(5):
		await get_tree().process_frame
	check(get_tree().paused and level.player.position == paused_position,"Pause freezes gameplay")
	level.hud.toggle_pause()
	check(not get_tree().paused,"Resume restores gameplay")
	level.finish()
	await frames(190)
	check(level.get_node("HUD").completed,"Finish animation reaches result screen")
	check(level.player.locked and level.player.modulate.a < .01,"Finish locks controls and puts squirrel inside hollow")
	get_tree().current_scene = level
	level.restart()
	await frames(12)
	var restarted: Node2D = get_tree().current_scene as Node2D
	check(restarted.nuts == 0 and restarted.player.health == 3 and restarted.get_node("Nuts").get_child_count()==20,"Restart resets hearts, all nuts, and level state")
	check(not restarted.player.locked and restarted.player.position.distance_to(Vector2(180,610)) < 2,"Restart resumes immediately from the beginning")
	restarted.player.hurt(200)
	restarted.player.invulnerability = 0
	restarted.player.hurt(200)
	restarted.player.invulnerability = 0
	restarted.player.hurt(200)
	await frames(120)
	var after_death: Node2D = get_tree().current_scene as Node2D
	check(after_death.player.health==3 and not after_death.player.dead and after_death.nuts==0,"Death automatically reloads the entire level")
	after_death.get_node("Nuts").get_child(0)._on_body_entered(after_death.player)
	after_death.player.position = after_death.lamps[0].position + Vector2(4,-2)
	await frames(8)
	check(after_death.checkpoint == 0,"Safe landing activates lantern")
	after_death.get_node("Nuts").get_child(2)._on_body_entered(after_death.player)
	await frames(2)
	after_death.player.die()
	await frames(120)
	var retry: Node = get_tree().current_scene
	check(retry.player.health == 3 and retry.player.position.distance_to(retry.lamps[0].position)<3,"Lantern respawn restores hearts and location")
	check(retry.nuts == 1 and retry.get_node("Nuts").get_child_count()==19 and retry.hud.total==20,"Only nuts saved at lantern persist")
	retry.finish()
	await frames(190)
	retry.hud.on_primary()
	await frames(15)
	var next: Node = get_tree().current_scene
	check(next.trail==1 and next.nuts==0 and next.checkpoint==-1 and not next.player.locked,"Next trail starts clean")
	next.hud.toggle_pause()
	next.hud.choices.get_child(3).pressed.emit()
	await frames(14)
	var night: Node = get_tree().current_scene
	check(night.trail==3 and not get_tree().paused and night.hud.active,"Trail selection clears pause")
	get_tree().current_scene = null
	night.queue_free()
	await frames(3)
	# Fixed-FPS CI can outrun the real-time dummy audio mixer. Drain stopped
	# voices before shutdown so playback references are released by that thread.
	for voice in Audio.voices:
		voice.stop()
	Audio.music.stop()
	Audio.ambient.stop(); Audio.pulse.stop()
	OS.delay_msec(120)
	await frames(4)
	print("RESULT: ",checks-failures,"/",checks," checks passed")
	get_tree().quit(1 if failures else 0)
