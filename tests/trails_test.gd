extends Node
const Trails = preload("res://scripts/level/trails.gd")
# Input-only traversal. Each x coordinate is a take-off point, negative means a short hop.
const JUMPS := [
	[405,950,1620,1945,2800,3380,4310,-5310,5670,6320,7340,7760,8700,9240,9720,10200,10920,11230,11860,12130,12530,13000,13590],
	[2010,-2480,3050,5110,-5535,5950,-6460,7110,9160],
	[910,-1570,2030,3140,4100,-4620,5200,-6000,6480,-6870,7360,8440,-9240,9700],
	[1960,-2570,3190,-3540,5340,-5990,6590,-6980,-8220,8710,9500,-10210,10780,-11430,11980],
	[1265, 2665, 3580, 4545, 5610, 6835, 8465, 9335, 10340, 11210, 12355, 13360, 14325, 15755, 16670],
	[965, 2340, 3210, 4355, 5270, 6215, 7875, 8940, 9845, 10715, 11620, 12490, 13535, 15105, 16090],
	[1225, 2540, 3575, 4600, 5470, 6655, 8010, 9005, 10230, 11265, 12290, 13160, 14385, 15580, 16585],
	[1065, 2540, 3410, 4635, 5640, 6665, 7960, 9025, 10070, 11115, 12340, 13255, 14420, 15915, 16785]
]
func _ready() -> void:
	call_deferred("run")

func run() -> void:
	for id in range(8):
		var level: Node = load(Trails.path(id)).instantiate()
		add_child(level)
		var p: Squirrel = level.player
		level.hud.on_primary()
		Input.action_press("move_right")
		var step := 0
		var release := -1
		var takeoff := -20
		var high := 0.0
		var t := 0
		while not level.finishing and not p.dead and t < 6000:
			await get_tree().physics_frame
			t += 1
			high = maxf(high,p.position.x)
			if t == release or (t > takeoff+5 and p.is_on_floor() and Input.is_action_pressed("jump")):
				Input.action_release("jump")
			elif step < JUMPS[id].size() and p.is_on_floor() and p.position.x >= absf(JUMPS[id][step]):
				Input.action_press("jump")
				takeoff = t
				release = t+40 if JUMPS[id][step] < 0 else -1
				step += 1
		Input.action_release("jump")
		Input.action_release("move_right")
		for nut in level.get_node("Nuts").get_children():
			if not nut.taken: print("miss ",nut.name," ",nut.position)
		print("Trail ",id+1," finish=",level.finishing," x=",high," t=",t/120.0," health=",p.health," nuts=",level.nuts," step=",step)
		if not level.finishing or level.hud.total != 20 or level.nuts != 20 or p.health != 3:
			get_tree().quit(1)
			return
		for frame in range(190):
			await get_tree().physics_frame
		if not level.hud.completed or Trails.best(id) < level.nuts:
			get_tree().quit(1)
			return
		level.queue_free()
		await get_tree().process_frame
	for voice in Audio.voices:
		voice.stop()
	Audio.music.stop()
	Audio.ambient.stop(); Audio.pulse.stop()
	OS.delay_msec(120)
	for frame in range(4):
		await get_tree().process_frame
	get_tree().quit(0)
