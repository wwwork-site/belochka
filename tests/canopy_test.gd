extends Node
const Trails = preload("res://scripts/level/trails.gd")

func _ready() -> void:
	run.call_deferred()

func run() -> void:
	var failures := 0
	for id in 4:
		var scene: Node = load(Trails.path(id)).instantiate()
		add_child(scene)
		scene.hud.on_primary()
		var grove := scene.get_node("Canopy")
		var p: Squirrel = scene.player
		for i in 3:
			# Isolate each entrance. All three jumps then use regular input and physics.
			p.position = grove.flowers[i] - Vector2(0,2)
			p.velocity = Vector2.ZERO
			for j in 10: await get_tree().physics_frame
			for step in 3:
				var target: Vector2 = grove.leaves[i*3+step]
				Input.action_press("jump")
				for frame in 230:
					await get_tree().physics_frame
					var dx := target.x - p.position.x
					for action in ["move_left","move_right"]:
						Input.action_release(action)
					if absf(dx)>26:
						Input.action_press("move_right" if dx>0 else "move_left")
					if frame>12 and p.is_on_floor(): break
				Input.action_release("move_left")
				Input.action_release("move_right")
				Input.action_release("jump")
				for j in 15: await get_tree().physics_frame
				if absf(p.position.y-target.y)>3 or absf(p.position.x-target.x)>75:
					print("Miss ",id," ",i," ",step," at ",p.position," target ",target)
					failures += 1
					break
		print("Trail ",id+1," birds ",grove.flock.size())
		if not Trails.star(id): failures += 1
		scene.queue_free()
		await get_tree().process_frame
	Audio.music.stop()
	Audio.ambient.stop()
	for voice in Audio.voices: voice.stop()
	OS.delay_msec(120)
	get_tree().quit(int(failures > 0))
