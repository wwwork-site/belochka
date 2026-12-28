extends Node2D
# Authored in design pixels. Texture import density never enters the pose math.
const TAIL: Texture2D = preload("res://assets/sprites/tail.svg")
const BODY: Texture2D = preload("res://assets/sprites/body.svg")
const HEAD: Texture2D = preload("res://assets/sprites/head.svg")
const EAR: Texture2D = preload("res://assets/sprites/ear.svg")
const EYE: Texture2D = preload("res://assets/sprites/eye.svg")
const FOOT: Texture2D = preload("res://assets/sprites/foot.svg")
const BANDS := 9
var clock := 0.0
var tail_angle := 0.0
var tail_speed := 0.0
var tip := 0.0
var idle_time := 0.0
var curiosity := 0.0
var stride_phase := 0.0
var run_blend := 0.0
var tuck := 0.0
var delight := 0.0
var brake := 0.0
var air := 0.0
var sail := 0.0
var clutch := 0.0
var alarm := 0.0
var scratch := 0.0
var groom := 0.0
var previous_speed := 0.0
var last_facing := 1.0
var pose := Transform2D.IDENTITY
var plume := Polygon2D.new()
var points := PackedVector2Array()
@onready var p := get_parent() as Squirrel

func _ready() -> void:
	p.nut_collected.connect(celebrate_nut)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	plume.show_behind_parent = true
	plume.texture = TAIL
	var uv := PackedVector2Array()
	var quads: Array[PackedInt32Array] = []
	for i in BANDS+1:
		var y := TAIL.get_height() * float(i) / BANDS
		uv.append(Vector2(0,y))
		uv.append(Vector2(TAIL.get_width(),y))
		if i < BANDS:
			var k := 2*i
			quads.append(PackedInt32Array([k,k+1,k+3,k+2]))
	points.resize(uv.size())
	plume.uv = uv
	plume.polygons = quads
	add_child(plume)
	_process(0.0)

func celebrate_nut() -> void:
	delight = 1.0

func envelope(t: float, start: float, end: float) -> float:
	return smoothstep(start, start+.21,t) * (1.0-smoothstep(end-.21,end,t))

func _process(dt: float) -> void:
	clock += dt
	var ease := 1.0-exp(-19.0*dt)
	var pace := clampf(absf(p.velocity.x)/maxf(p.run_speed,1.0),0.0,1.0)
	if p.state == "run":
		stride_phase = fmod(stride_phase + dt * 29.0 * pace, TAU)
	run_blend = lerpf(run_blend, pace if p.state == "run" else 0.0, ease)
	tuck = lerpf(tuck, float(p.state in ["jump","wall_jump","glide"]), ease)
	sail = lerpf(sail, float(p.state == "glide"),ease)
	clutch = lerpf(clutch,float(p.state == "cling"),ease)
	air = lerpf(air,clampf(p.velocity.y / 720.0,-1,1),ease)
	alarm = lerpf(alarm,float(p.dead or (p.invulnerability > 1.0 and p.input_lock > 0.0)),ease)
	idle_time = idle_time + dt if p.state == "idle" else 0.0
	var t := fmod(idle_time,11.4)
	curiosity = lerpf(curiosity,envelope(t,1.6,3.1),ease)
	scratch = lerpf(scratch,envelope(t,4.8,5.85),ease)
	groom = lerpf(groom,envelope(t,8.1,9.6),ease)
	delight = move_toward(delight,0.0,dt*2.6)
	brake = move_toward(brake,0.0,dt*5.5)
	var speed := p.velocity.x*p.facing
	if last_facing != p.facing:
		brake = pace
		tail_speed = 4.2 * pace
	if p.is_on_floor() and previous_speed - speed > 1600.0*dt:
		brake = maxf(brake, clampf(previous_speed/330.0,0,1))
	last_facing = p.facing
	previous_speed = speed

	# Damped torsion at the root, delayed curl in the outer strands.
	var target := -.06 + sin(clock*3.2)*.055 - run_blend*.34 + air*.33
	target += sail*.54 - clutch*.36 + brake*.29 + delight*.19 + groom*.44
	target += sin(stride_phase*2.0)*run_blend*.055 + (1.0-p.squash.y)*.6
	if p.state == "victory":
		target = .05 + sin(clock*13.0)*.19
	var remaining := minf(dt,.125)
	while remaining > 0.0:
		var step := minf(remaining,1.0/120.0)
		tail_speed += ((target-tail_angle)*275.0 - 23.0*tail_speed)*step
		tail_angle += tail_speed*step
		tip = lerpf(tip,-tail_speed*3.6+sin(clock*4.8)*3.0,1.0-exp(-11.0*step))
		remaining -= step
	# Mirror final draw coordinates only. Never mutate Node2D.scale inside _draw.
	var shape := Vector2.ONE.lerp(p.squash,.54)
	pose = Transform2D.IDENTITY.scaled(shape * Vector2(p.facing,1.0))
	var root := pose * Transform2D(tail_angle, Vector2(-10,-19+bob()))
	var size := Vector2(.73+.16*sail,.77+.21*sail)
	for i in BANDS+1:
		var f := float(i)/BANDS
		var bend := clampf(tip,-14,14)*(1.0-f)*(1.0-f)
		points[2*i] = root * (Vector2(-103+bend,f*140-119)*size)
		points[2*i+1] = root * (Vector2(21+bend,f*140-119)*size)
	plume.polygon = points
	queue_redraw()

func bob() -> float:
	return -absf(sin(stride_phase))*run_blend*2.5 + sin(clock*2.8)*(1.0-run_blend) - delight*2.0

func part(tex: Texture2D, at: Vector2, angle: float, factor: float, rect: Rect2, tint := Color.WHITE) -> void:
	var joint := Transform2D(angle,at).scaled_local(Vector2.ONE*factor)
	draw_set_transform_matrix(pose * joint)
	draw_texture_rect(tex,rect,false,tint)

func _draw() -> void:
	var stride := sin(stride_phase)*run_blend
	var lift := cos(stride_phase)*run_blend
	var bounce := bob()
	var cheering := float(p.state == "victory")
	var tilt := .15*run_blend - .23*brake - .13*curiosity + .22*sail - .18*clutch - .14*alarm
	var feet := Rect2(-16,-10,43,24)
	if p.is_on_floor() and not p.locked:
		draw_set_transform(Vector2(0,-1),0,Vector2(1,.16))
		draw_circle(Vector2.ZERO,22,Color("32142b55"),true,-1,true)
	var rear := Vector2(-11-stride*14,-10-tuck*6-maxf(-lift,0)*8)
	draw_set_transform_matrix(pose)
	draw_line(Vector2(-6,-18+bounce),rear,Color("532035"),13,true)
	draw_line(Vector2(-6,-18+bounce),rear,Color("a44728"),8,true)
	part(FOOT,rear,stride*.27+tuck*.56,.72,feet,Color("c68c88"))
	part(FOOT,Vector2(15+stride*11+clutch*7+sail*9,-32+bounce-8*clutch-6*cheering),-.48-stride*.44,.54,feet,Color("be8582"))
	# The neckerchief shares its anchor with the shoulder.
	draw_set_transform_matrix(pose*Transform2D(tilt,Vector2(-8,-37+bounce)))
	var flap := sin(clock*8.0)*3.0-run_blend*11.0-sail*17.0
	var ribbon := PackedVector2Array([Vector2(5,-4),Vector2(-17,-1),Vector2(-34,flap+5),Vector2(-28,flap+10),Vector2(-31,flap+16),Vector2(-15,9),Vector2(4,6)])
	draw_colored_polygon(ribbon,Color("19ae9e"))
	ribbon.append(ribbon[0])
	draw_polyline(ribbon,Color("43203a"),2.4,true)
	draw_line(Vector2(-14,3),Vector2(-28,flap+6),Color("87f9d6"),2,true)
	part(BODY,Vector2(0,-26+bounce),tilt,.73,Rect2(-36,-48,76,88))
	var front := Vector2(6+stride*15+brake*6,-10-tuck*8-maxf(lift,0)*9)
	draw_set_transform_matrix(pose)
	draw_line(Vector2(-3,-18+bounce),front,Color("582033"),13,true)
	draw_line(Vector2(-3,-18+bounce),front,Color("ea7028"),8,true)
	part(FOOT,front,-stride*.24-.5*tuck-.44*brake,.76,feet)
	var sniff := curiosity*sin(idle_time*17.0)*1.5
	var head := Vector2(7+sniff+tilt*23-4*groom,-60+bounce-curiosity*3+scratch*2+groom*4)
	var angle := tilt*.32+air*.18-curiosity*.24-delight*.22+scratch*.18+groom*.24
	var face := pose * Transform2D(angle,head).scaled_local(Vector2.ONE*.75)
	draw_set_transform_matrix(face)
	draw_texture_rect(HEAD,Rect2(-44,-46,94,90),false)
	var flick := sin(clock*22)*envelope(fmod(clock,3.7),.3,.86)*.19
	draw_set_transform_matrix(face*Transform2D(flick-.21*run_blend-.59*alarm,Vector2(-17,-10)))
	draw_texture_rect(EAR,Rect2(-22,-41,42,50),false)
	draw_set_transform_matrix(face)
	var eye := Vector2(13+2*curiosity, -5)
	var wink := fmod(clock,3.95) > 3.81 or scratch>.45 or groom>.45 or p.dead
	if wink or delight>.56 or cheering>0:
		var arc := 4.0 if wink else -5.0
		draw_polyline(PackedVector2Array([eye+Vector2(-8,0),eye+Vector2(0,arc),eye+Vector2(9,0)]),Color("41162d"),3.5,true)
	else:
		draw_texture_rect(EYE,Rect2(eye-Vector2(17,17),Vector2(34,34)),false)
	draw_arc(eye+Vector2(0,-11-alarm*3),7.0,-2.46,-1.06,8,Color("90342b"),2.6,true)
	var arm := Vector2(1-stride*9+clutch*9+sail*10,-24+bounce-5*clutch-2*tuck-7*cheering)
	arm = arm.lerp(Vector2(-10,-47+sin(clock*27)*5),scratch)
	arm = arm.lerp(Vector2(-16,-36+sin(clock*10)*7),groom)
	part(FOOT,arm,-.37+.63*stride-.8*scratch-1.65*groom-.65*cheering,.64,feet)
	draw_set_transform(Vector2.ZERO)
