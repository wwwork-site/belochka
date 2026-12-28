extends Node2D
## Each row gives the flower's feet, first leap, second leap. Negative x leads back.
const Trails = preload("res://scripts/level/trails.gd")
const ROUTES := [
	[[405,610,235,210],[4400,580,-230,-260],[10600,580,-255,-290]],
	[[520,620,225,245],[3700,610,260,275],[7570,600,285,305]],
	[[455,490,260,305],[3010,570,-280,-320],[8030,455,310,350]],
	[[540,630,250,255],[3850,600,300,245],[12510,620,-330,-340]]
]
const STORIES := ["Синичата ищут дорогу домой","Птенцы спрятались в рыжих кронах","Ветер унёс птенцов за реку","Зажги три звёздочки для птенцов"]
var flowers: Array[Vector2] = []
var leaves: Array[Vector2] = []
var birds: Array[Vector2] = []
var saved := 0
var clock := 0.0
var tip := false
var flock: Array[Vector2] = []
@onready var world = get_parent()
@onready var p: Squirrel = world.player

func _ready() -> void:
	name = "Canopy"
	z_index = 2
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for route in ROUTES[world.trail]:
		var base := Vector2(route[0],route[1])
		flowers.append(base)
		var a := base + Vector2(0,-236)
		var b := a + Vector2(route[2],[-76,-104,20,-60][world.trail])
		var c := b + Vector2(route[3],[-62,48,-85,-97][world.trail])
		for spot: Vector2 in [a,b,c]:
			leaves.append(spot)
			var body := StaticBody2D.new()
			body.position = spot
			body.collision_mask = 0
			var hit := CollisionShape2D.new()
			var box := RectangleShape2D.new()
			box.size = Vector2(166,15)
			hit.shape = box
			hit.position.y = 7.5
			hit.one_way_collision = true
			body.add_child(hit)
			add_child(body)
		birds.append(c+Vector2(0,-26))

func restore(mask: int) -> void:
	saved = mask
	for i in birds.size():
		if saved & (1<<i):
			flock.append(p.position-Vector2(0,90))

func _physics_process(dt: float) -> void:
	if p.locked and not world.finishing:
		return
	for i in flowers.size():
		if world.finishing: break
		var d := p.position - flowers[i]
		if not tip and absf(d.x)<105 and absf(d.y)<20:
			tip = true
			world.hud.flash("Стой на цветке и прыгни вверх!")
		# A deliberate vertical jump opens the high path without hijacking a running jump.
		if absf(d.x)<66 and d.y >= -30 and d.y <= 2 and absf(p.velocity.x)<100 and p.velocity.y < -570 and not p.spring_flight:
			p.spring_jump()
			p.velocity.y = -1060
			world.effects.burst(flowers[i],"nut")
			world.hud.flash(STORIES[world.trail])
		if not (saved & (1<<i)) and (p.position-Vector2(0,31)).distance_to(birds[i])<60:
			saved |= 1<<i
			flock.append(birds[i])
			p.nut_collected.emit()
			p.invulnerability = maxf(p.invulnerability,3.0)
			world.effects.burst(birds[i],"nut")
			Audio.play_sfx("finish",-5)
			if saved == 7:
				Trails.save_star(world.trail)
				world.hud.flash("Вся стайка в сборе! На карте сияет звезда")
			else:
				world.hud.flash("Птенцы  %d / 3   •   В полёте орехи тянутся к тебе" % flock.size())
	# A flock pulls nearby acorns through open air while the tail is spread.
	if not flock.is_empty() and p.state == "glide":
		var center := p.position - Vector2(0,38)
		for nut in world.get_node("Nuts").get_children():
			if nut.taken or center.distance_squared_to(nut.position) > pow(95+flock.size()*25,2): continue
			var ray := PhysicsRayQueryParameters2D.create(center,nut.position,1)
			if get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
				nut.position = nut.position.move_toward(center,900*dt)
	for i in flock.size():
		var dest := p.position + Vector2(-p.facing*(70+40*i),-97-12*sin(clock*4+i))
		if world.finishing:
			dest = world.get_node("FinishTree").position+Vector2(-95+55*i,-156+12*sin(clock*6+i))
		flock[i] = flock[i].lerp(dest,1-exp(-dt*(6-i)))

func _process(dt: float) -> void:
	if not Trails.option("calm"): clock += dt
	queue_redraw()

func _draw() -> void:
	var cx := get_viewport().get_camera_2d()
	if not cx: return
	var radius := get_viewport_rect().size.x*.5/cx.zoom.x + 130
	for pos in leaves:
		if absf(pos.x-cx.position.x)>radius: continue
		draw_texture_rect_region(preload("res://assets/grove/meadow.png"), Rect2(pos-Vector2(94,14),Vector2(188,72)),Rect2(0,530,1774,357),Color("aaffef"))
		for j in 6:
			var glow := pos + Vector2(27*j-66,6*sin(clock*2+j)-6)
			draw_circle(glow,8,Color(1,.94,.49,.16))
			draw_circle(glow,2.3,Color("fff9bc"))
	for pos in flowers:
		if absf(pos.x-cx.position.x)>radius: continue
		draw_set_transform(pos-Vector2(0,18))
		for i in 14:
			var h := fmod(clock*82+i*15,210)
			var at := Vector2(48*sin(i*3.4+h*.025),-h)
			draw_line(at,at+Vector2(0,11),Color(1,1,.78,.75*sin(h*PI/210)),3,true)
		for i in 12:
			var dir := Vector2.from_angle(i*TAU/12)
			draw_circle(dir*27,11,Color("f1b45e"),true,-1,true)
			draw_circle(dir*26-Vector2(0,2),10,Color("fff4d3"),true,-1,true)
		draw_circle(Vector2.ZERO,22,Color("ee9638"),true,-1,true)
		draw_polyline(PackedVector2Array([Vector2(-12,5),Vector2(0,-7),Vector2(12,5)]),Color.WHITE,5,true)
	for i in birds.size():
		if not saved & (1<<i): chick(birds[i],i)
	for i in flock.size(): chick(flock[i],i)

func chick(at: Vector2, i: int) -> void:
	draw_set_transform(at+Vector2(0,sin(clock*4+i)*4))
	var tint := Color(["ffbf4c","80e5f2","ffa68e"][i])
	draw_circle(Vector2.ZERO,30,Color(1,.84,.3,.18))
	draw_circle(Vector2.ZERO,20,Color("453846"),true,-1,true)
	draw_circle(Vector2.ZERO,17,tint,true,-1,true)
	draw_circle(Vector2(1,7),10,Color("fff6da"))
	for side in [-1,1]:
		draw_circle(Vector2(side*18,sin(clock*18+i)*6),7,tint,true,-1,true)
		draw_circle(Vector2(side*7,-4),3.6,Color("382239"))
		draw_circle(Vector2(side*7-1,-5),1.3,Color.WHITE)
	draw_colored_polygon(PackedVector2Array([Vector2(-5,0),Vector2(5,0),Vector2(0,6)]),Color("dc6732"))
