class_name ForestEnemy
extends CharacterBody2D

signal impact(at: Vector2, kind: String)
@export var is_fox: bool = false
@export var patrol_width: float = 220.0
@export var start_direction: float = -1.0
var direction: float = -1.0
var home_x: float = 0.0
var stun_left: float = 0.0
var defeated: bool = false
var clock: float = 0.0
var turn_cooldown: float = 0.0
var aggro: bool = false
var player: Squirrel
@onready var art: Node2D = $Visual

func _ready() -> void:
	home_x = position.x
	direction = start_direction
	player = get_tree().get_first_node_in_group("player") as Squirrel
	floor_snap_length = 7.0

func _physics_process(dt: float) -> void:
	clock += dt
	if defeated:
		return
	stun_left = maxf(0.0, stun_left - dt)
	turn_cooldown = maxf(0.0, turn_cooldown - dt)
	velocity.y = minf(velocity.y + 1800.0 * dt, 900.0)
	aggro = false
	if player != null and is_fox and stun_left <= 0.0 and not player.locked:
		var difference: Vector2 = player.global_position - global_position
		if absf(difference.x) < 330.0 and absf(difference.y) < 75.0:
			var sight := PhysicsRayQueryParameters2D.create(global_position + Vector2(0,-35), player.global_position + Vector2(0,-30), 1)
			if get_world_2d().direct_space_state.intersect_ray(sight).is_empty():
				aggro = true
				if absf(difference.x) > 18.0 and turn_cooldown <= 0.0:
					direction = signf(difference.x)
	var probe := PhysicsRayQueryParameters2D.create(global_position + Vector2(direction * (50.0 if is_fox else 35.0), -12), global_position + Vector2(direction * (50.0 if is_fox else 35.0), 40), 1)
	var edge: bool = is_on_floor() and get_world_2d().direct_space_state.intersect_ray(probe).is_empty()
	var limit_reached: bool = (position.x > home_x + patrol_width * 0.5 and direction > 0.0) or (position.x < home_x - patrol_width * 0.5 and direction < 0.0)
	if (edge or is_on_wall() or limit_reached) and turn_cooldown <= 0.0:
		direction *= -1.0
		turn_cooldown = 0.25
	var speed: float = 170.0 if aggro else (83.0 if is_fox else 58.0)
	velocity.x = direction * speed if stun_left <= 0.0 else 0.0
	move_and_slide()
	if player != null and not player.locked:
		check_player()
	art.queue_redraw()

func check_player() -> void:
	if defeated or stun_left > 0.0:
		return
	var dx: float = absf(player.global_position.x - global_position.x)
	var top: float = global_position.y - (54.0 if is_fox else 34.0)
	var feet: float = player.global_position.y
	var width: float = 49.0 if is_fox else 35.0
	if dx > width:
		return
	# Feet must cross the top while descending; side hits never count as stomps.
	if player.velocity.y > 70.0 and player.previous_feet <= top + 14.0 and feet >= top - 5.0 and feet < top + 27.0:
		player.global_position.y = top - 2.0
		player.bounce()
		if is_fox:
			stun_left = 2.0
			Audio.play_sfx("stun")
			impact.emit(global_position + Vector2(0,-40), "stun")
		else:
			defeated = true
			Audio.play_sfx("stomp")
			impact.emit(global_position + Vector2(0,-15), "stomp")
			var tween: Tween = create_tween()
			tween.tween_property(art, "scale", Vector2(1.35, 0.18), 0.10)
			tween.tween_interval(0.12)
			tween.tween_property(art, "modulate:a", 0.0, 0.16)
			tween.tween_callback(queue_free)
	elif feet > top + 9.0 and feet - 66.0 < global_position.y - 6.0:
		player.hurt(global_position.x)
