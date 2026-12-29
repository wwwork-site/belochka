extends "res://scripts/stage/studio.gd"
@onready var e: ForestEnemy = get_parent()
var kind := 0
var body: Node3D
var head: Node3D
var stride := 0.
var tension := 0.
var last_y := 0.
var fly := 0.
var calm := false
var gait := 0.
var height := 0.
var focus := false

func build() -> void:
	kind = 1 if e.is_fox else e.species
	height = [54.,84.,57.,54.,61.,54.,76.,56.][kind]
	mount(202 if kind==1 else 144,height*.47,288 if kind==1 else 192)
	heading = e.direction
	last_y = e.position.y
	body = pivot(animal,Vector3.ZERO)
	head = pivot(body,Vector3.ZERO)
	match kind:
		0:
			ball(body,Vector3(0,21,-6),Vector3(26,21,32),"45152b")
			ball(body,Vector3(0,25,-7),Vector3(26,21,31),"e30746",.46)
			for d in [-1,1]:
				for j in 3:
					var spot := ball(body,Vector3(20*d,37,-22+13*j),Vector3(3,5,5),INK)
					spot.rotation.z = .55*d
				bone(body,Vector3(d*4,38,19),Vector3(d*12,52,26),1.4,INK)
				ball(body,Vector3(d*12,52,26),Vector3.ONE*3.2,"ffc846")
			head.position = Vector3(0,21,21)
			ball(head,Vector3.ZERO,Vector3(18,17,17),"41213f")
			eyes(head,8,3,13,7.1)
		1:
			ball(body,Vector3(0,32,-5),Vector3(18,18,32),"df471e")
			head.position = Vector3(0,49,24)
			ball(head,Vector3.ZERO,Vector3(25,22,20),"ff6320")
			for d in [-1,1]:
				var ear := pivot(head,Vector3(14*d,10,-5))
				ear.rotation.z = -.3*d
				bone(ear,Vector3.ZERO,Vector3(0,26,0),11,"611b1b",true)
				bone(ear,Vector3(0,1,5),Vector3(0,20,3),7,"ffb185",true)
				parts["ear"+str(d)] = ear
				bone(head,Vector3(d*9,-9,9),Vector3(d*32,-5,0),11,MILK,true)
				var brow := ball(head,Vector3(d*11,11,15),Vector3(8,2,3),"572025")
				brow.rotation.z = d*.37
			ball(head,Vector3(0,-9,15),Vector3(12,9,18),MILK)
			ball(head,Vector3(0,-6,31),Vector3(6,5,4),INK,.55)
			eyes(head,10,2,16,6.4,"bf6b19")
			var tail := pivot(body,Vector3(0,32,-26))
			parts.tail = tail
			brush(tail,[Vector3.ZERO,Vector3(0,-3,-10),Vector3(0,-1,-26),Vector3(0,7,-39),Vector3(0,16,-47)],[6,10,15,14,10],"ee5819")
			bone(tail,Vector3(0,10,-42),Vector3(0,32,-55),13,MILK,true)
		2:
			for j in 5:
				ball(body,Vector3(0,23,-21+7*j),Vector3(14,14,10)*(1.-.05*absf(2-j)),"ffb91d" if j%2==0 else INK)
			bone(body,Vector3(0,23,-28),Vector3(0,23,-39),5,INK,true)
			head.position = Vector3(0,24,14)
			ball(head,Vector3.ZERO,Vector3.ONE*16,"ffab18")
			eyes(head,7.6,2,11.6,7,"42204f")
		3:
			ball(body,Vector3(0,26,-9),Vector3.ONE*21,"69229c",.28)
			head.position = Vector3(0,24,12)
			ball(head,Vector3.ZERO,Vector3.ONE*18,"ae51df")
			eyes(head,8,2,13,8)
			for d in [-1,1]:
				bone(head,Vector3(d*6,-8,12),Vector3(d*6,-17,14),3,MILK,true)
		4:
			ball(body,Vector3(0,23,-8),Vector3(22,21,27),"752333")
			for i in 19:
				var v := Vector3(sin(i*2.4),.5+sin(i*.75)*.43,cos(i*2.4)-.45).normalized()
				var base := Vector3(0,23,-6)
				parts["quill"+str(i)] = bone(body,base+v*15,base+v*36,9,"fc9145" if i%2 else "b14a34",true)
			head.position = Vector3(0,21,15)
			ball(head,Vector3.ZERO,Vector3(17,16,20),"ffd494")
			ball(head,Vector3(0,-2,19),Vector3.ONE*5,INK)
			eyes(head,8,4,12,6)
		5:
			ball(body,Vector3(0,22,0),Vector3(22,24,21),"593353")
			head.position = Vector3(0,26,9)
			eyes(head,8,4,8,6.4)
			ball(head,Vector3(0,-4,10),Vector3(11,7,9),"f99996")
			for d in [-1,1]:
				ball(body,Vector3(17*d,13,15),Vector3(8,6,9),"f59283")
		6:
			ball(body,Vector3(0,28,0),Vector3(23,26,19),"5d2c90")
			ball(body,Vector3(0,21,7),Vector3(16,17,14),"edab87")
			head.position = Vector3(0,43,5)
			ball(head,Vector3.ZERO,Vector3(26,22,20),"8543b6")
			for d in [-1,1]:
				ball(head,Vector3(d*11,0,12),Vector3.ONE*13,MILK)
				bone(head,Vector3(d*14,11,0),Vector3(d*25,29,-4),10,"552473",true)
			eyes(head,11,1,20,8.4,"ff9a25")
			bone(head,Vector3(0,-5,22),Vector3(0,-12,28),5,"ffaa16",true)
		7:
			ball(body,Vector3(0,18,-5),Vector3(23,15,19),"379744")
			head.position = Vector3(0,25,9)
			ball(head,Vector3.ZERO,Vector3(24,15,18),"85d526")
			ball(head,Vector3(0,-9,5),Vector3(19,7,14),"fff3b5")
			for d in [-1,1]:
				ball(head,Vector3(12*d,11,2),Vector3.ONE*11,"8eda31")
				ball(body,Vector3(18*d,15,-11),Vector3(9,12,12),"66bd34")
			eyes(head,12,12,9,8.8)
	if kind in [2,6]:
		for d in [-1,1]:
			var wing := pivot(body,Vector3(d*11,33,-3))
			parts["wing"+str(d)] = wing
			for j in 3:
				ball(wing,Vector3(d*(15-j*3),0,-j*8),Vector3(18-j*2,4,7),"c8faff" if kind==2 else ["673199","9048be","b489fa"][j])
	for i in leg_count():
		parts["upper"+str(i)] = ball(animal,Vector3.ZERO,Vector3.ONE,"9b3521" if kind==1 else INK)
		parts["shin"+str(i)] = ball(animal,Vector3.ZERO,Vector3.ONE,INK)
		parts["toe"+str(i)] = ball(animal,Vector3.ZERO,Vector3(4,3,7),"e8982f" if kind in [6,7] else INK)

func leg_count() -> int:
	return [6,4,0,8,4,0,2,4][kind]

func _process(dt: float) -> void:
	dt = minf(dt,.067)
	if not visible_stage(165): return
	if not stage:
		build()
		queue_redraw()
	calm = Trails.option("calm")==1
	focus = Trails.option("contrast")==1
	var t := e.clock
	var ease := 1.-exp(-14.*dt)
	heading = move_toward(heading,e.direction,dt*11.)
	var frozen := e.stun_left>0 or e.defeated
	tension = lerpf(tension,float(e.aggro),ease)
	gait = lerpf(gait,0. if frozen else 1.,ease)
	stride += dt*(9.+tension*7.)*gait
	animal.rotation.y = heading*(1.15 if kind in [0,1,2] else .59)
	animal.scale.y = lerpf(animal.scale.y,.74 if frozen else 1.,ease)
	fly = lerpf(fly,clampf((last_y-e.position.y)/maxf(.001,dt)/430.,-1.,1.),ease)
	last_y = e.position.y
	var amp := .27 if calm else 1.
	body.position.y = (sin(t*3.7)*.87+absf(sin(stride))*1.35*gait)*amp
	body.rotation.x = .23*tension-.21*fly
	head.rotation.y = -.31*heading+.13*sin(t*2.8)*amp
	head.rotation.x = -.1*tension+.08*sin(t*3.1)*amp-.23*fly
	blink(t+.173*kind,.87 if frozen else 0.)
	if kind==1:
		parts.tail.rotation.x = .22*sin(t*5.)-.22*tension
		parts.tail.rotation.y = .22*sin(t*3.4)
		for d in [-1,1]: parts["ear"+str(d)].rotation.x = -.4*tension+.13*sin(6*t+d)
	if kind in [2,6]:
		for d in [-1,1]: parts["wing"+str(d)].rotation.z = d*(.3+(.96 if kind==6 else .78)*sin(t*(12 if kind==6 else 34))*amp)
	if kind==4:
		for i in 19: parts["quill"+str(i)].scale.y = 10.5+4*tension
	if kind==5:
		sprite.visible = e.position.y-e.origin.y<25
	if kind==7:
		body.scale.y = 1.+.24*fly
	for i in leg_count():
		var d := 1 if i%2 else -1
		var row := i/2
		var phase := stride+(row+i%2)*PI
		var loc := (row-leg_count()/4.+.5)*(33 if kind==1 else 12)
		var width := 11 if kind==1 else 15
		var a := Vector3(width*d,25 if kind==1 else 15,loc)
		var b := Vector3(d*(width+3),3+maxf(0.,cos(phase))*6*gait,loc+sin(phase)*gait*(12 if kind==1 else 5))
		var knee := a.lerp(b,.5)+Vector3(0,0,-4. if row==0 else 4.)
		if kind in [0,3]:
			knee += Vector3(d*(19 if kind==3 else 11),16,0)
			b.x += d*(24 if kind==3 else 13)
		place_bone(parts["upper"+str(i)],a,knee,6. if kind==1 else 3.4)
		place_bone(parts["shin"+str(i)],knee,b,4. if kind==1 else 2.35)
		parts["toe"+str(i)].position = b+Vector3(0,0,2)

func _draw() -> void:
	if not stage or not sprite.visible: return
	var base := maxf(0.,e.origin.y-e.position.y) if kind>=2 else 0.
	if kind==3 and e.player: draw_line(Vector2(0,-380),Vector2(0,-28),Color("fff8c6bc"),2,true)
	shadow(Vector2(0,base),50 if kind==1 else 34,1.-minf(.84,base/320.))
	var dx := INF
	var dy := INF
	if is_instance_valid(e.player) and not e.player.locked:
		dx = absf(e.player.position.x-e.position.x)
		dy = e.player.position.y-e.position.y
	var warn := dx<(590 if focus else 465) and absf(dy)<185 and not (dx<88 and dy< -21) and not e.defeated and Trails.option("gentle")!=1
	if e.stun_left>0:
		for i in 3:
			var a := (0.0 if calm else e.clock*4)+i*TAU/3.0
			var at := Vector2(cos(a)*30,-85+sin(a)*7)
			var points := PackedVector2Array()
			for k in 8: points.append(at+Vector2.from_angle(k*PI/4)*(10 if k%2==0 else 4))
			draw_colored_polygon(points,Color("ffe486"))
	elif warn:
		var at := Vector2(0,-height-32-(0.0 if calm else 2.5*sin(e.clock*6)))
		draw_set_transform(at,0,Vector2.ONE*(1.2 if focus else 1.0))
		var ink := Color("35182d")
		var gold := Color("fff5cc")
		var active := e.aggro
		for i in 3:
			var r := 30.0-i*4
			draw_colored_polygon(PackedVector2Array([Vector2(-r,0),Vector2(0,-r),Vector2(r,0),Vector2(0,r)]),[ink,gold,Color("c62b3c") if active else Color("ffbe28")][i])
		var color := gold if active else ink
		draw_line(Vector2(0,-12),Vector2(0,3),color,6,true)
		draw_circle(Vector2(0,10),3.5,color,true,-1,true)
