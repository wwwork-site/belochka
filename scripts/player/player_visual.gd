extends Node2D

const TAIL: Texture2D = preload("res://assets/sprites/tail.svg")
const BODY: Texture2D = preload("res://assets/sprites/body.svg")
const HEAD: Texture2D = preload("res://assets/sprites/head.svg")
const FOOT: Texture2D = preload("res://assets/sprites/foot.svg")
var clock: float = 0.0
var tail_angle: float = 0.0
var tail_scale: Vector2 = Vector2.ONE
var head_angle := 0.0
var idle_time := 0.0
var curiosity := 0.0
var stride_phase := 0.0
var run_blend := 0.0
var tuck := 0.0
var delight := 0.0

func _ready() -> void:
	(get_parent() as Squirrel).nut_collected.connect(celebrate_nut)

func celebrate_nut() -> void:
	delight = 1.0

func _process(dt: float) -> void:
	clock += dt
	var p: Squirrel = get_parent() as Squirrel
	var ease := 1.0 - exp(-16.0 * dt)
	var pace := clampf(absf(p.velocity.x) / maxf(p.run_speed, 1.0), 0.0, 1.0)
	if p.state == "run":
		stride_phase = fmod(stride_phase + dt * 24.0 * pace, TAU)
	run_blend = lerpf(run_blend, pace if p.state == "run" else 0.0, ease)
	tuck = lerpf(tuck, 1.0 if p.state in ["jump","wall_jump","glide"] else 0.0, ease)
	idle_time = idle_time + dt if p.state == "idle" else 0.0
	# Look up, sniff twice, then settle. Never block input for an idle pose.
	var t := fmod(idle_time, 5.8)
	var look := smoothstep(1.7,2.1,t) * (1.0 - smoothstep(2.8,3.25,t))
	curiosity = lerpf(curiosity, look, ease)
	delight = move_toward(delight, 0.0, dt * 3.2)
	var gaze := clampf(p.velocity.y / 4800.0, -0.14, 0.12)
	head_angle = lerpf(head_angle, gaze - curiosity * 0.22 - delight * 0.14, ease)
	var target_angle: float = 0.10 + sin(clock * 3.2) * 0.055
	var target_scale: Vector2 = Vector2(0.80, 0.80)
	if p.state == "run":
		target_angle = lerpf(0.10, -0.30 + sin(stride_phase) * 0.10, pace)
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
	target_angle += curiosity * 0.13 + delight * 0.24 + (1.0 - p.squash.y) * 0.6
	tail_angle = lerpf(tail_angle, target_angle, 1.0 - exp(-18.0 * dt))
	tail_scale = tail_scale.lerp(target_scale, 1.0 - exp(-18.0 * dt))
	queue_redraw()

func piece(texture: Texture2D, origin: Vector2, angle: float, size: Vector2, offset: Vector2) -> void:
	draw_set_transform(origin, angle, size)
	# The SVGs are rasterized at 2x. Animation pivots stay in design units.
	draw_texture_rect(texture, Rect2(offset, texture.get_size() * 0.5), false)

func _draw() -> void:
	var p: Squirrel = get_parent() as Squirrel
	var stride := sin(stride_phase) * run_blend
	var bob := -absf(stride) * 3.0 + sin(clock * 2.8) * (1.0 - run_blend) * 1.2
	var body_tilt := lerpf(-0.04,0.15,run_blend) - curiosity * 0.07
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
	piece(FOOT, Vector2(-10 - stride * 12 - tuck * 5, -10 - tuck * 4), stride * 0.22, Vector2(0.70, 0.70), Vector2(-16, -9))
	piece(BODY, Vector2(0, -29 + bob), body_tilt, Vector2(0.72, 0.72), Vector2(-36, -48))
	piece(FOOT, Vector2(8 + stride * 14 + tuck * 3, -9 - tuck * 8), -stride * 0.32, Vector2(0.76, 0.76), Vector2(-16, -9))
	var arm: Vector2 = Vector2(17 - stride * 5, -41 + bob - curiosity * 5 - tuck * 4)
	if p.state == "cling":
		arm = Vector2(21, -56)
	elif p.state == "glide":
		arm = Vector2(30, -48)
	piece(FOOT, arm, -0.75 + stride * 0.3, Vector2(0.47, 0.46), Vector2(-16, -9))
	var sniff := curiosity * sin(idle_time * 17.0) * 1.4
	var head := Vector2(10 + sniff, -60 + bob - curiosity * 4.0 - delight * 2.0)
	piece(HEAD, head, body_tilt * 0.35 + head_angle, Vector2(0.65, 0.65), Vector2(-42, -49))
	# Use head-local coordinates so the eyelid follows the head and its tilt.
	if fmod(idle_time, 4.7) > 4.58:
		draw_circle(Vector2(17,-5), 11.0, Color("ed9254"), true, -1, true)
		draw_polyline(PackedVector2Array([Vector2(11,-5),Vector2(17,-3),Vector2(23,-5)]), Color("713a36"), 2.5, true)
	draw_set_transform(Vector2.ZERO)
