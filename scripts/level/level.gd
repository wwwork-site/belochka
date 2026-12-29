extends Node2D
const Trails = preload("res://scripts/level/trails.gd")
@export_range(0,7) var trail := 0
static var skip_title := false
# A one-shot handoff to the reloaded scene, never to a different trail.
static var retry := {}
var challenge := false
var checkpoint := -1
var picked: Array[StringName] = []
var saved: Array[StringName] = []
var lamps: Array[Node] = []
var nuts: int = 0
var finishing: bool = false
@onready var player: Squirrel = $Player
@onready var hud: CanvasLayer = $HUD
@onready var effects: Node2D = $Effects
@onready var camera: Camera2D = $Camera

func _enter_tree() -> void:
	var bindings: Dictionary = {"move_left":KEY_LEFT,"move_right":KEY_RIGHT,"jump":KEY_SPACE,"pause":KEY_ESCAPE,"mute":KEY_M,"fullscreen":KEY_F11}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode = bindings[action]
			InputMap.action_add_event(action,key)
			var buttons := {"jump":JOY_BUTTON_A,"move_left":JOY_BUTTON_DPAD_LEFT,"move_right":JOY_BUTTON_DPAD_RIGHT,"pause":JOY_BUTTON_START}
			if buttons.has(action):
				var press := InputEventJoypadButton.new()
				press.button_index = buttons[action]
				InputMap.action_add_event(action,press)
			if action in ["move_left","move_right"]:
				var stick := InputEventJoypadMotion.new()
				stick.axis = JOY_AXIS_LEFT_X
				stick.axis_value = -1 if action=="move_left" else 1
				InputMap.action_add_event(action,stick)

	apply_keys()

func apply_keys() -> void:
	var codes: Array = [[KEY_LEFT,KEY_RIGHT,KEY_SPACE],[KEY_A,KEY_D,KEY_W],[KEY_J,KEY_L,KEY_I]][Trails.option("keys")%3]
	for i in 3:
		var action: String = ["move_left","move_right","jump"][i]
		for event in InputMap.action_get_events(action):
			if event is InputEventKey: InputMap.action_erase_event(action,event)
		var key := InputEventKey.new()
		key.physical_keycode = codes[i]
		InputMap.action_add_event(action,key)

func _ready() -> void:
	player.health_changed.connect(hud.set_health)
	player.feedback.connect(on_feedback)
	player.died.connect(on_death)
	hud.start_requested.connect(begin)
	hud.trail_requested.connect(go_to, CONNECT_DEFERRED)
	hud.configure(trail)
	lamps = $Lanterns.get_children()
	hud.total = $Nuts.get_child_count()
	if retry.get("scene","") == scene_file_path:
		checkpoint = retry.index
		saved.assign(retry.picked)
		picked.assign(saved)
		nuts = picked.size()
		hud.elapsed = retry.elapsed
		player.position = lamps[checkpoint].position
		player.invulnerability = 2.0
		camera.position.x = player.position.x + 90
		camera.reset_smoothing()
		for i in range(checkpoint+1):
			lamps[i].light()
	var flock_mask := int(retry.get("birds",0)) if retry.get("scene","") == scene_file_path else 0
	var saved_seals := int(retry.get("seals",0)) if retry.get("scene","")==scene_file_path else 0
	retry = {}
	for nut in $Nuts.get_children():
		if nut.name in picked:
			nut.queue_free()
		else:
			nut.collected.connect(on_nut.bind(nut.name))
	for enemy in $Enemies.get_children():
		enemy.impact.connect(on_feedback)
	$FinishTree.reached.connect(finish)
	hud.set_nuts(nuts)
	player.locked = true
	add_child(preload("res://scripts/level/canopy.gd").new())
	$Canopy.restore(flock_mask)
	add_child(preload("res://scripts/level/seasons.gd").new())
	$Seasons.opened = saved_seals
	reset_physics_interpolation()
	if skip_title:
		skip_title = false
		hud.on_primary()

func _physics_process(_dt: float) -> void:
	if challenge and Trails.option("gentle")!=2: challenge = false
	if player.locked or not player.is_on_floor():
		return
	for i in range(lamps.size()-1,checkpoint,-1):
		if player.position.x >= lamps[i].position.x:
			checkpoint = i
			saved.assign(picked)
			for k in range(i+1):
				lamps[k].light()
			effects.burst(lamps[i].position - Vector2(0,102),"nut")
			Audio.play_sfx("nut",-3)
			player.nut_collected.emit()
			hud.flash("Фонарик зажжён!")
			break

func go_to(index: int) -> void:
	if index < 0 or index >= Trails.SCENES.size():
		return
	retry = {}
	get_tree().paused = false
	skip_title = true
	get_tree().change_scene_to_file(Trails.path(index))

func begin() -> void:
	Audio.start_music(trail)
	player.locked = false
	challenge = Trails.option("gentle")==2
	if challenge:
		player.health = 1
		hud.set_health(1)

func on_nut(at: Vector2, id: StringName) -> void:
	picked.append(id)
	nuts += 1
	hud.set_nuts(nuts)
	player.nut_collected.emit()
	if nuts == hud.total:
		hud.flash("Все орехи собраны!")
	effects.burst(at,"nut")

func on_feedback(at: Vector2, kind: String) -> void:
	effects.burst(at,kind)
	if kind == "step":
		Audio.play_sfx("land",-15)
	elif kind == "hurt":
		camera.shake(.7)
	elif kind in ["stomp","stun"]:
		camera.shake(.3)

func on_death() -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(player,"rotation",-1.0,.35)
	tween.tween_property(player,"position:y",player.position.y-55,.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hud.death_fade()
	await get_tree().create_timer(.8).timeout
	if checkpoint >= 0:
		retry = {"scene":scene_file_path,"index":checkpoint,"picked":saved.duplicate(),"elapsed":hud.elapsed,"birds":$Canopy.saved,"seals":$Seasons.opened}
	restart()

func restart() -> void:
	get_tree().paused = false
	skip_title = true
	get_tree().reload_current_scene()

func finish() -> void:
	if finishing or player.dead:
		return
	finishing = true
	Audio.intensity(2.,false)
	if challenge and player.health==1:
		Trails.set_option("medal%d"%trail,1)
	Trails.record(trail,nuts)
	Trails.record_time(trail,hud.elapsed)
	player.locked = true
	player.velocity = Vector2.ZERO
	player.state = "victory"
	player.facing = 1.0
	player.art.modulate.a = 1.0
	hud.active = false
	hud.sync_controls()
	var hole: Vector2 = $FinishTree.global_position+Vector2(0,-64)
	var tween := create_tween()
	tween.tween_property(player,"position",hole+Vector2(-48,54),.25).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(.20)
	tween.tween_callback(func() -> void: Audio.play_sfx("finish"); effects.burst(hole,"nut"))
	tween.tween_property(player,"position",hole+Vector2(-12,-28),.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(player,"position",hole,.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(player,"scale",Vector2(.25,.25),.20)
	tween.parallel().tween_property(player,"modulate:a",0.0,.20)
	tween.tween_interval(.55)
	tween.tween_callback(hud.show_result)
