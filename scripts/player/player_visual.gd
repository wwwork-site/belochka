extends "res://scripts/stage/studio.gd"
var spine: Node3D
var skull: Node3D
var tail: Node3D
var scarf: MeshInstance3D
var ribbon: MeshInstance3D
var dye := ""
var tail_yaw := 1.
var under := 0.
var floor_dist := -1.
var check_floor := 0.
var stride_phase := 0.
var watch := Vector2.ZERO
var edge_lean := 0.
var clock := 0.
var tail_angle := 0.
var tail_speed := 0.
var idle_time := 0.
var curiosity := 0.
var run_blend := 0.
var tuck := 0.
var delight := 0.
var brake := 0.
var air := 0.
var sail := 0.
var clutch := 0.
var alarm := 0.
var scratch := 0.
var groom := 0.
var previous_speed := 0.
var last_facing := 1.
@onready var p := get_parent() as Squirrel

func _ready() -> void:
	p.nut_collected.connect(celebrate_nut)
	if DisplayServer.get_name()=="headless": return
	mount(212,58,448)
	spine = pivot(animal,Vector3(0,20,0))
	ball(spine,Vector3(0,9,0),Vector3(19,23,18),"d95619")
	ball(spine,Vector3(0,10,9),Vector3(15,18,12),"ffe3af")
	scarf = ball(spine,Vector3(0,27,0),Vector3(20,6,21),"14b9b4")
	ribbon = ball(spine,Vector3(-12,25,-23),Vector3(5,3.5,21),"14b9b4")
	skull = pivot(spine,Vector3(0,47,6))
	ball(skull,Vector3.ZERO,Vector3(27,25,25),FUR)
	for d in [-1,1]:
		var k := str(d)
		var ear := pivot(skull,Vector3(15*d,17,-5))
		parts["ear"+k] = ear
		ball(ear,Vector3(0,8,0),Vector3(8,14,6),"bd4818")
		ball(ear,Vector3(0,9,4),Vector3(5,10,3),"ffb081")
		bone(ear,Vector3(0,15,0),Vector3(2*d,27,-3),5,"943115",true)
		ball(skull,Vector3(12*d,-9,10),Vector3(15,12,14),"ffb252")
		ball(skull,Vector3(8*d,-10,18),Vector3(13,10,11),MILK)
		ball(skull,Vector3(19*d,-6,17),Vector3(5,3,3),"f27c50")
		var brow := ball(skull,Vector3(d*13,15,17),Vector3(6,1.6,2.7),"7c2b17")
		brow.rotation.y = d*.54
		parts["brow"+k] = brow
		parts["leg"+k] = ball(animal,Vector3.ZERO,Vector3(10,12,12),"c85116")
		parts["foot"+k] = ball(animal,Vector3.ZERO,Vector3(7,5,13),PAW)
		parts["arm"+k] = ball(animal,Vector3.ZERO,Vector3.ONE,FUR)
		parts["hand"+k] = ball(animal,Vector3.ZERO,Vector3(5.2,5.4,6),PAW)
	eyes(skull,13.8,3.1,18.5,8.65,"652419")
	ball(skull,Vector3(0,-12.8,25.5),Vector3(6.7,3.6,3.8),"68222b")
	ball(skull,Vector3(0,-14.3,28),Vector3(3.6,1.85,1.5),"ff8384")
	for i in [-1,1]:
		ball(skull,Vector3(i*4,-8,25.5),Vector3(7,5,6),MILK)
	ball(skull,Vector3(0,-4.6,30),Vector3(5.1,3.7,4),INK,.48)
	bone(skull,Vector3(-5,21,4),Vector3(7,30,10),5.3,FUR,true)
	tail = pivot(animal,Vector3(0,16,-9))
	brush(tail,[Vector3.ZERO,Vector3(0,-2,-15),Vector3(0,1,-32),Vector3(0,10,-46),Vector3(0,25,-54),Vector3(0,42,-55),Vector3(0,56,-49),Vector3(0,66,-39),Vector3(0,72,-31),Vector3(0,72,-23),Vector3(0,68,-17),Vector3(0,65,-13)],[6,11,15,19,22,23,21,17,12,9,5,.2],"ed681e")
	for i in [-1,1]:
		var tuft := ball(tail,Vector3(i*14,42,-66),Vector3(7.8,19,9),"ff983b")
		tuft.rotation.x = .28
		bone(tail,Vector3(i*14,51,-63),Vector3(i*12,78,-34),8,"ff993a",true)
	animate(0.)

func celebrate_nut() -> void:
	delight = 1.

func envelope(t: float,start: float,end: float) -> float:
	return smoothstep(start,start+.21,t)*(1.-smoothstep(end-.21,end,t))

func _process(dt: float) -> void:
	if not stage or not visible_stage(250): return
	dt = minf(.0667,dt)
	clock += dt
	var target_eye := Vector2.ZERO
	var edge := false
	if not p.locked and p.state=="idle" and p.get_parent().has_node("Enemies"):
		var nearest := 320.*320.
		for group in ["Enemies","Nuts"]:
			for item in p.get_parent().get_node(group).get_children():
				var delta_eye: Vector2 = item.position-p.position+Vector2(0,52)
				delta_eye.x *= p.facing
				if delta_eye.x>0 and delta_eye.length_squared()<nearest:
					nearest = delta_eye.length_squared()
					target_eye = delta_eye.normalized()*3.
		if p.is_on_floor():
			var foot := p.position+Vector2(36*p.facing,-12)
			edge = p.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(foot,foot+Vector2(0,43),1)).is_empty()
	watch = watch.lerp(target_eye,1-exp(-10*dt))
	edge_lean = lerpf(edge_lean,float(edge),1-exp(-8*dt))
	var ease := 1.0-exp(-19.0*dt)
	var pace := clampf(absf(p.velocity.x)/maxf(p.run_speed,1.0),0.0,1.0)
	if p.state == "run":
		stride_phase = fmod(stride_phase + dt * 22.0 * pace, TAU)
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
	var target := -.045-edge_lean*.17-p.dash_time*.92 + sin(clock*3.2)*.066 - run_blend*.215 + air*.19
	target += sail*.22 - clutch*.36 + brake*.29 + delight*.19 + groom*.44
	target += sin(stride_phase*2.0)*run_blend*.055 + (1.0-p.squash.y)*.6
	if p.state == "victory":
		target = .05 + sin(clock*13.0)*.19
	var remaining := minf(dt,.125)
	while remaining > 0.0:
		var step := minf(remaining,1.0/120.0)
		tail_speed += ((target-tail_angle)*275.0 - 23.0*tail_speed)*step
		tail_angle += tail_speed*step
		remaining -= step
	animate(dt)
	queue_redraw()

func animate(dt: float) -> void:
	var portrait := p.locked and p.state=="idle"
	var facing := p.facing
	heading = move_toward(heading,facing,dt*13.5)
	tail_yaw = lerpf(tail_yaw,heading,1.-exp(-16.*dt))
	animal.rotation.y = heading*(.77 if portrait else 1.09)
	animal.scale = Vector3(p.squash.x,p.squash.y,p.squash.x)
	var breath := sin(clock*3.)*(1.-run_blend)
	var lift := (1.-cos(stride_phase*2.))*1.95*run_blend
	var hop := 0. if p.state!="victory" else absf(sin(clock*8.))*10.
	spine.position = Vector3(0,19+lift+breath+hop,run_blend*2.)
	spine.rotation.x = .26*run_blend+.38*sail-.17*brake+.11*edge_lean+.06*air+.44*p.dash_time
	spine.rotation.z = .056*sin(stride_phase)*run_blend
	skull.rotation.x = -.6*spine.rotation.x+.20*air+.27*edge_lean-.11*curiosity-.18*delight+.027*breath
	skull.rotation.y = (-.29-.11*curiosity)*heading+clampf((facing-heading)*.18,-.26,.26)
	skull.rotation.z = .09*curiosity+.12*groom+.05*delight
	skull.position.y = 47+.6*breath+1.2*delight
	tail.rotation.y = clampf((tail_yaw-heading)*1.05,-1.,1.)+.12*sin(clock*2.4)
	tail.rotation.z = .105*sin(clock*3.-.8)+.12*brake+.095*sin(stride_phase-.9)*run_blend
	tail.rotation.x = clampf(tail_angle+.075*sin(stride_phase-1)*run_blend,-.35,.28)
	tail.position.y = 18+lift*.65+hop+12*sail+maxf(0.,-tail_angle*35.)
	tail.scale = Vector3(1.+.24*sail,1.+.16*sail,1.)
	var color := Trails.ribbon().to_html(false)
	if dye!=color:
		dye = color
		scarf.material_override = surface(dye)
		ribbon.material_override = surface(dye)
	ribbon.rotation.x = -.36+.52*run_blend+.14*sin(clock*8)+.25*sail
	blink(clock,1. if p.dead else 0.)
	for d in [-1,1]:
		var k := str(d)
		var wave := stride_phase+(PI if d<0 else 0.)
		var swing := sin(wave)*run_blend
		var step := maxf(0.,cos(wave))*run_blend
		var ear: Node3D = parts["ear"+k]
		ear.rotation.z = -d*(.24+.09*sin(clock*17+d)*curiosity)
		ear.rotation.x = -.17-.38*run_blend-.36*alarm+.09*sin(clock*3.6+d)-.35*sail
		parts["look"+k].position.y = watch.y*-.7-edge_lean*2.
		parts["brow"+k].rotation.z = d*(.1+.3*alarm-.23*delight)
		var toe := Vector3(d*11.,5.+hop+step*10+tuck*(9.+d*3.),4.+16.*swing-tuck*(6.+d*8.)-sail*8.)
		parts["foot"+k].position = toe
		parts["foot"+k].rotation.x = -.5*step+.38*tuck+.23*swing
		parts["leg"+k].position = toe.lerp(spine.position+Vector3(d*12.,0,-6),.57)+Vector3(0,2,-1)
		var shoulder: Vector3 = spine.transform*Vector3(d*14.,18,4)
		var hand := Vector3(d*(10.+13.*tuck+10.*sail),26.+lift+hop+2*breath+8*absf(swing)+tuck*7.+11.*sail,19.-16.*swing+7.*clutch)
		if p.state=="victory": hand += Vector3(d*15.,25,0)
		hand = hand.lerp(Vector3(d*16,59+3*sin(clock*26),23),scratch)
		hand = hand.lerp(Vector3(d*7,47+2*sin(clock*9),30),groom)
		parts["hand"+k].position = hand
		place_bone(parts["arm"+k],shoulder,hand,5.2)
	if not p.locked:
		check_floor -= dt
		if p.is_on_floor(): floor_dist = 0
		elif check_floor<=0.:
			check_floor = .033
			var from := p.global_position-Vector2(0,3)
			var hit := p.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from,from+Vector2(0,380),1))
			under = hit.position.y if hit else -9999.
		if not p.is_on_floor(): floor_dist = under-p.global_position.y

func _draw() -> void:
	if floor_dist>=0 and floor_dist<370:
		shadow(Vector2(0,floor_dist),32.-floor_dist*.035,1.-floor_dist*.0024)
