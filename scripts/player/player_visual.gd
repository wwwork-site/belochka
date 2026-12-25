extends Node2D

const TAIL: Texture2D = preload("res://assets/sprites/tail.svg")
const BODY: Texture2D = preload("res://assets/sprites/body.svg")
const HEAD: Texture2D = preload("res://assets/sprites/head.svg")
const FOOT: Texture2D = preload("res://assets/sprites/foot.svg")
var clock: float = 0.0
var tail_angle: float = 0.0
var tail_scale: Vector2 = Vector2.ONE
var head_angle: float = 0.0

func _process(dt: float) -> void:
	clock += dt
	var p: Squirrel = get_parent() as Squirrel
	var target_angle: float = 0.10 + sin(clock * 3.2) * 0.055
	var target_scale: Vector2 = Vector2(0.80, 0.80)
	if p.state == "run":
		target_angle = -0.30 + sin(clock * 18.0) * 0.10
	elif p.state == "jump" or p.state == "wall_jump":
		target_angle = -0.55
		target_scale = Vector2(0.68, 0.90)
	elif p.state == "fall":
		target_angle = 0.36
	elif p.state == "glide":
		target_angle = 0.80 + sin(clock * 8.0) * 0.045
		target_scale = Vector2(1.12, 1.04)
	elif p.state == "cling":
		target_angle = -0.75
	elif p.state == "victory":
		target_angle = 0.20 + sin(clock * 14.0) * 0.18
	tail_angle = lerpf(tail_angle, target_angle, 1.0 - exp(-18.0 * dt))
	tail_scale = tail_scale.lerp(target_scale, 1.0 - exp(-18.0 * dt))
	queue_redraw()

func piece(texture: Texture2D, origin: Vector2, angle: float, size: Vector2, offset: Vector2) -> void:
	draw_set_transform(origin, angle, size)
	draw_texture(texture, offset)

func _draw() -> void:
	var p: Squirrel = get_parent() as Squirrel
	var run: bool = p.state == "run"
	var stride: float = sin(clock * 24.0) if run else 0.0
	var bob: float = -absf(stride) * 3.0 if run else sin(clock * 2.8) * 1.2
	var body_tilt: float = 0.15 if run else -0.04
	if p.state == "cling":
		body_tilt = -0.24
	if p.state == "glide":
		body_tilt = 0.24
	elif p.state == "wall_jump":
		body_tilt = -0.27
	var base: Vector2 = Vector2(p.facing, 1.0) * p.squash
	# A single parent transform gives mirrored, independently animated vector parts.
	scale = base
	piece(TAIL, Vector2(-12, -24 + bob), tail_angle, tail_scale, Vector2(-103, -128))
	piece(FOOT, Vector2(-10 - stride * 12, -10), stride * 0.22, Vector2(0.70, 0.70), Vector2(-16, -9))
	piece(BODY, Vector2(0, -29 + bob), body_tilt, Vector2(0.72, 0.72), Vector2(-36, -48))
	piece(FOOT, Vector2(8 + stride * 14, -9), -stride * 0.32, Vector2(0.76, 0.76), Vector2(-16, -9))
	var arm: Vector2 = Vector2(17, -41 + bob)
	if p.state == "cling":
		arm = Vector2(21, -56)
	elif p.state == "glide":
		arm = Vector2(30, -48)
	piece(FOOT, arm, -0.75 + stride * 0.3, Vector2(0.47, 0.46), Vector2(-16, -9))
	piece(HEAD, Vector2(10, -60 + bob), body_tilt * 0.35, Vector2(0.65, 0.65), Vector2(-42, -49))
	# Occasional small eyelid, without changing the readable eye silhouette.
	if fmod(clock, 4.7) > 4.56 and p.state == "idle":
		draw_set_transform(Vector2.ZERO)
		draw_line(Vector2(19, -63 + bob), Vector2(25, -63 + bob), Color("d9854f"), 7.0, true)
	draw_set_transform(Vector2.ZERO)
