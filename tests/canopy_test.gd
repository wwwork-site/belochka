extends Node
const Trails = preload("res://scripts/level/trails.gd")

func _ready() -> void:
	run.call_deferred()

func run() -> void:
	var failures := 0
	Trails.ensure_loaded()
	Trails.save_star(3)
	if Trails.count_birds() != 3 or Trails.discover(3,1): failures += 1
	Trails.records.clear()
	if not Trails.discover(1,2) or Trails.discover(1,2) or Trails.count_birds()!=1: failures += 1
	Trails.records.clear()
	var view := SubViewport.new()
	view.size = Vector2i(1280,720)
	add_child(view)
	var lowest_margin := INF
	var highest_margin := INF
	var actual_clearance := INF
	for id in 8:
		var scene: Node = load(Trails.path(id)).instantiate()
		view.add_child(scene)
		if id==0:
			var hud = scene.hud
			for screen in [Vector2i(568,320),Vector2i(667,375),Vector2i(740,360),Vector2i(844,390),Vector2i(915,412),Vector2i(1024,768),Vector2i(1280,720),Vector2i(1366,768),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3440,1440)]:
				var ratio := minf(screen.x/1280.,screen.y/720.)
				view.size = Vector2i(Vector2(screen)/ratio)
				await get_tree().process_frame
				for action in [hud.show_settings,hud.show_extra,hud.show_den,hud.show_map,hud.show_album,hud.back]:
					action.call()
					await get_tree().process_frame
					for item in hud.panel.find_children("*","Button",true,false):
						if item.is_visible_in_tree() and not view.get_visible_rect().encloses(item.get_global_rect()):
							printerr("Offscreen ",screen," ",item.text)
							failures += 1
				hud.back()
				print("Layout ",screen," cumulative failures=",failures)
			for dims in [Vector2i(2081,720),Vector2i(1280,960),Vector2i(960,510),Vector2i(1280,720)]:
				view.size = dims
				await get_tree().process_frame
				hud.show_album()
				if not hud.album.visible or not view.get_visible_rect().encloses(hud.album_back.get_global_rect()): failures += 1
				hud.album_back.pressed.emit()
				if not hud.home.visible: failures += 1
				hud.show_settings()
				for expected in [1,0]:
					hud.fields["contrast"].pressed.emit()
					if Trails.option("contrast") != expected: failures += 1
				hud.back()
				for caption in ["Назад","Готово"]:
					hud.show_settings()
					var found := false
					for item in hud.settings.get_children():
						if item is Button and item.text == caption:
							found = true
							if not view.get_visible_rect().encloses(item.get_global_rect()):
								printerr("Clipped: ",caption," at ",dims)
								failures += 1
							item.pressed.emit()
					if not found or not hud.home.visible: failures += 1
		scene.hud.on_primary()
		var grove := scene.get_node("Canopy")
		var p: Squirrel = scene.player
		print("View ",scene.camera.get_viewport_rect().size," zoom ",scene.camera.zoom)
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
					var cam: Camera2D = scene.camera
					var half := cam.get_viewport_rect().size.y*.5/cam.zoom.y
					lowest_margin = minf(lowest_margin,cam.position.y+half-650.0)
					actual_clearance = minf(actual_clearance,cam.position.y+half-cam.floor_y)
					highest_margin = minf(highest_margin,p.position.y-(cam.position.y-half)-110.0)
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
		if not Trails.option("leaf%d"%id) or not Trails.option("gold%d"%id):
			printerr("Missing upper reward at ",id)
			failures += 1
		if id>=4:
			var vine := scene.get_node("Terrain").get_child(1) as Node2D
			p.position = vine.position+Vector2(590,-1)
			p.velocity = Vector2.ZERO
			for j in 12: await get_tree().physics_frame
			Input.action_press("jump")
			for j in 120: await get_tree().physics_frame
			Input.action_release("jump")
			if not Trails.option("card%d"%id):
				printerr("Missing postcard ",id," ",p.position)
				failures += 1
		scene.queue_free()
		await get_tree().process_frame
	print("Minimum margins (ground / head) ", lowest_margin, " / ", highest_margin)
	print("Minimum clearance under level floor ",actual_clearance)
	if lowest_margin < 90 or highest_margin < 10 or actual_clearance < 125: failures += 1
	print("Album ",Trails.count_birds(),"/24, failures ",failures)
	if Trails.count_birds()!=24: failures += 1
	Audio.music.stop()
	Audio.ambient.stop(); Audio.pulse.stop()
	for voice in Audio.voices: voice.stop()
	OS.delay_msec(120)
	get_tree().quit(int(failures > 0))
