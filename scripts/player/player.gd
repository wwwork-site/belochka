class_name Squirrel
extends CharacterBody2D

const Trails = preload("res://scripts/level/trails.gd")

signal nut_collected
signal health_changed(value: int)
signal died
signal feedback(at: Vector2, kind: String)

@export var run_speed: float = 440.0
@export var acceleration: float = 4200.0
@export var air_acceleration: float = 3100.0
@export var gravity: float = 1900.0
@export var jump_speed: float = 720.0
@export var coyote_duration: float = 0.13
@export var buffer_duration: float = 0.15
@export var glide_duration: float = 0.85
@export var cling_duration: float = 0.65

var can_dash := false
var dash_time := 0.
var ice := false
var gust := false
var health: int = 3
var facing: float = 1.0
var state: String = "idle"
var locked: bool = false
var dead: bool = false
var previous_feet: float = 0.0
var invulnerability: float = 0.0
var glide_left: float = 0.85
var cling_left: float = 0.65
var coyote: float = 0.0
var jump_buffer: float = 0.0
var input_lock: float = 0.0
var wall_normal: float = 0.0
var wall_grace: float = 0.0
var wall_detach: float = 0.0
var squash: Vector2 = Vector2.ONE
var spring_flight := false
var corner_hit := KinematicCollision2D.new()
var dust_clock: float = 0.0
@onready var art: Node2D = $Visual

func _ready() -> void:
	add_to_group("player")
	floor_snap_length = 8.0
	platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_ADD_UPWARD_VELOCITY

func _physics_process(dt: float) -> void:
	previous_feet = global_position.y
	invulnerability = maxf(0.0, invulnerability - dt)
	input_lock = maxf(0.0, input_lock - dt)
	wall_detach = maxf(0.0, wall_detach - dt)
	wall_grace = maxf(0.0, wall_grace - dt)
	squash = squash.lerp(Vector2.ONE, 1.0 - exp(-14.0 * dt))
	if locked:
		art.queue_redraw()
		return
	var axis: float = Input.get_axis("move_left", "move_right")
	if velocity.y >= 0.0:
		spring_flight = false
	var grounded: bool = is_on_floor() and not spring_flight

	dash_time = maxf(0,dash_time-dt)
	if grounded:
		can_dash = false
		dash_time = 0
		coyote = coyote_duration + .08*Trails.option("assist")
		glide_left = glide_duration
		cling_left = cling_duration
	else:
		coyote = maxf(0.0, coyote - dt)
	jump_buffer = maxf(0.0, jump_buffer - dt)
	if not spring_flight and Input.is_action_just_pressed("jump"):
		jump_buffer = buffer_duration + .09*Trails.option("assist")
	if absf(axis) > 0.1 and input_lock <= 0.0:
		facing = signf(axis)
	if input_lock <= 0.0:
		var rate := acceleration if grounded else air_acceleration
		if grounded and axis * velocity.x <= 0.0:
			rate *= 1.52 if axis != 0.0 else 1.35
		if ice and grounded and absf(axis)<.1: rate *= .23
		velocity.x = move_toward(velocity.x, axis * run_speed, rate * dt)
	var touching: bool = is_on_wall_only() and wall_detach <= 0.0
	if touching:
		wall_normal = get_wall_normal().x
		wall_grace = 0.10
	var clinging: bool = touching and axis * wall_normal < -0.1 and cling_left > 0.0 and velocity.y >= 0.0
	if clinging:
		cling_left = maxf(0.0, cling_left - dt)
		velocity.y = minf(velocity.y + gravity * dt * 0.15, 45.0)
		state = "cling"
	else:
		velocity.y = minf(velocity.y + gravity * dt, 1050.0)
		state = "jump" if velocity.y < 0.0 else "fall"
	if jump_buffer > 0.0:
		if coyote > 0.0:
			state = "jump"
			can_dash = true
			velocity.y = -jump_speed
			coyote = 0.0
			jump_buffer = 0.0
			grounded = false
			squash = Vector2(0.85, 1.16)
			Audio.play_sfx("jump")
			feedback.emit(global_position, "jump")
		elif wall_grace > 0.0:
			velocity = Vector2(wall_normal * 510.0, -740.0)
			facing = wall_normal
			input_lock = 0.15
			wall_detach = 0.20
			wall_grace = 0.0
			jump_buffer = 0.0
			state = "wall_jump"
			squash = Vector2(0.76, 1.22)
			Audio.play_sfx("wall_jump")
			feedback.emit(global_position + Vector2(-wall_normal * 22, -30), "wall")
		elif can_dash and Input.is_action_just_pressed("jump") and absf(axis)>.1 and velocity.y<100 and input_lock<=0:
			can_dash = false
			dash_time = .145
			jump_buffer = 0.
			velocity.y = minf(velocity.y,-75)
			Audio.play_sfx("glide",5)
			feedback.emit(position-Vector2(0,30),"dash")
	if dash_time>0:
		velocity.x = facing*760.
		squash = Vector2(1.16,.87)
	if not spring_flight and Input.is_action_just_released("jump") and velocity.y < -270.0:
		velocity.y *= 0.57
	var gliding: bool = not grounded and not clinging and velocity.y > 45.0 and Input.is_action_pressed("jump") and glide_left > 0.0 and jump_buffer <= 0.0
	if gliding:
		if glide_left == glide_duration:
			Audio.play_sfx("glide")
		glide_left = maxf(0.0, glide_left - dt)
		velocity.y = move_toward(velocity.y, -145.0 if gust else 130.0, 5500.0 * dt)
		state = "glide"
	if wall_detach > 0.0 and velocity.y < 0.0:
		state = "wall_jump"
	if velocity.y < -40.0 and not touching:
		correct_ceiling(dt)
	var impact := velocity.y
	move_and_slide()
	if is_on_floor():
		state = "run" if absf(velocity.x) > 30.0 else "idle"
		if not grounded and impact > 90.0:
			var weight := smoothstep(120.0, 850.0, impact)
			squash = Vector2(1.05, 0.96).lerp(Vector2(1.23, 0.79), weight)
			dust_clock = 0.09
			if impact > 180.0:
				Audio.play_sfx("land", lerpf(-7.0, 0.0, weight))
				feedback.emit(global_position, "land")
		dust_clock -= dt
		if state == "run" and dust_clock <= 0.0:
			dust_clock = 0.12
			feedback.emit(global_position, "step")
	if invulnerability > 0.0:
		art.modulate.a = 0.82 + .17 * cos(invulnerability * 15.0) if Trails.option("calm") == 0 else .86
	else:
		art.modulate.a = 1.0
	if global_position.y > 1060.0:
		die()

# Nudge a grazing capsule past a corner only after testing both legs of
# the move. A ceiling over the centre or a blocked side always wins.
func correct_ceiling(dt: float) -> void:
	var motion := velocity * dt
	if not test_move(global_transform,motion,corner_hit):
		return
	var n := corner_hit.get_normal()
	if n.y < .18 or absf(n.x) < .28:
		return
	for distance in range(1,5):
		var slide := Vector2(signf(n.x)*distance,0.0)
		if test_move(global_transform,slide):
			return
		if not test_move(global_transform.translated(slide),motion):
			global_position += slide
			return

func spring_jump() -> void:
	spring_flight = true
	velocity.y = -1010.0
	coyote = 0.0
	jump_buffer = 0.0
	glide_left = glide_duration
	state = "jump"
	squash = Vector2(.81,1.21)
	feedback.emit(global_position,"jump")
	Audio.play_sfx("spring",-3)

func bounce() -> void:
	velocity.y = -560.0
	coyote = 0.0
	glide_left = maxf(glide_left, 0.4)
	squash = Vector2(0.82, 1.20)

func hurt(source_x: float) -> void:
	if locked or invulnerability > 0.0:
		return
	if Trails.option("gentle") == 1:
		invulnerability = .6
		return
	dash_time = 0.
	health -= 1
	health_changed.emit(health)
	if health <= 0:
		die()
		return
	feedback.emit(global_position + Vector2(0, -30), "hurt")
	Audio.play_sfx("hurt")
	invulnerability = 1.35
	input_lock = 0.23
	wall_detach = 0.23
	var push: float = signf(global_position.x - source_x)
	if push == 0.0:
		push = -facing
	velocity = Vector2(push * 350.0, -360.0)
	squash = Vector2(1.18, 0.83)

func die() -> void:
	if dead or locked:
		return
	dead = true
	locked = true
	state = "dead"
	Audio.play_sfx("death")
	feedback.emit(global_position + Vector2(0, -30), "hurt")
	died.emit()
