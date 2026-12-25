extends Node2D
const TOTAL_NUTS: int = 20
static var skip_title: bool = false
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

func _ready() -> void:
	player.health_changed.connect(hud.set_health)
	player.feedback.connect(on_feedback)
	player.died.connect(on_death)
	hud.start_requested.connect(begin)
	hud.restart_requested.connect(restart)
	for nut in $Nuts.get_children():
		nut.collected.connect(on_nut)
	for enemy in $Enemies.get_children():
		enemy.impact.connect(on_feedback)
	$FinishTree.reached.connect(finish)
	assert($Nuts.get_child_count() == TOTAL_NUTS,"Level must contain exactly 20 nuts")
	player.locked = true
	if skip_title:
		hud.on_primary()

func begin() -> void:
	player.locked = false

func on_nut(at: Vector2) -> void:
	nuts += 1
	hud.set_nuts(nuts)
	effects.burst(at,"nut")

func on_feedback(at: Vector2, kind: String) -> void:
	effects.burst(at,kind)
	if kind == "hurt":
		camera.shake(.7)
	elif kind in ["stomp","stun"]:
		camera.shake(.3)

func on_death() -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(player,"rotation",-1.0,.35)
	tween.tween_property(player,"position:y",player.position.y-55,.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hud.death_fade()
	await get_tree().create_timer(.8).timeout
	restart()

func restart() -> void:
	get_tree().paused = false
	skip_title = true
	get_tree().reload_current_scene()

func finish() -> void:
	if finishing or player.dead:
		return
	finishing = true
	player.locked = true
	player.velocity = Vector2.ZERO
	player.state = "victory"
	player.facing = 1.0
	player.art.modulate.a = 1.0
	hud.pause_button.hide()
	hud.active = false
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
