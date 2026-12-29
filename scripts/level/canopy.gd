extends Node2D
## Each row gives the flower's feet, first leap, second leap. Negative x leads back.
const Trails = preload("res://scripts/level/trails.gd")
const ROUTES := [
	[[405,610,235,210],[4400,580,-230,-260],[10600,580,-255,-290]],
	[[520,620,225,245],[3700,610,260,275],[7570,600,285,305]],
	[[455,490,260,305],[3010,570,-280,-320],[8030,455,310,350]],
	[[540,630,250,255],[3850,600,300,245],[12510,620,-330,-340]],
	[[390, 600, 240, 265], [7800, 600, -240, -265], [15350, 580, 240, 265]],
	[[390, 600, 240, 265], [7190, 475, -240, -265], [14480, 480, 240, 265]],
	[[390, 600, 240, 265], [7465, 390, -240, -265], [15195, 350, 240, 265]],
	[[390, 600, 240, 265], [7475, 370, -240, -265], [15230, 375, 240, 265]]
]
const STORIES := ["Синичата ищут дорогу домой","Птенцы спрятались в рыжих кронах","Ветер унёс птенцов за реку","Зажги три звёздочки для птенцов","Листья укажут путь","Над арками слышен писк","Согрей птенцов в метель","Отнеси стайку к старому дубу"]
var flowers: Array[Vector2] = []
var leaves: Array[Vector2] = []
var models: Array[Node2D] = []
var birds: Array[Vector2] = []
var saved := 0
var clock := 0.0
var tip := false
const Flock = preload("res://scripts/ui/flock.gd")
var slots: Array[int] = []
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
		var b := a + Vector2(route[2],[-76,-104,20,-60][world.trail%4])
		var c := b + Vector2(route[3],[-62,48,-85,-97][world.trail%4])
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
		var chick := preload("res://scripts/stage/nestling.gd").new()
		chick.plumage = world.trail*3+models.size()
		chick.position = birds.back()
		add_child(chick)
		models.append(chick)

func restore(mask: int) -> void:
	saved = mask
	for i in birds.size():
		if saved & (1<<i):
			slots.append(i)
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
			slots.append(i)
			flock.append(birds[i])
			var fresh := Trails.discover(world.trail,i)
			p.nut_collected.emit()
			p.invulnerability = maxf(p.invulnerability,3.0)
			world.effects.burst(birds[i],"nut")
			Audio.play_sfx("finish",-5)
			if saved == 7:
				Trails.save_star(world.trail)
				world.hud.flash("Все 24 птенцов дома!" if fresh and Trails.count_birds()==24 else "Вся стайка в сборе! Звезда на карте")
			elif fresh:
				world.hud.flash("%s в альбоме   •   %d / 24" % [Flock.NAMES[world.trail*3+i],Trails.count_birds()])
			else:
				world.hud.flash("Птенцы %d/3  •  В полёте работает магнит" % flock.size())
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
	for i in models.size():
		var index := slots.find(i)
		models[i].flying = index>=0
		models[i].position = flock[index] if index>=0 else birds[i]
		models[i].target = p.facing if index>=0 else clampf((p.position.x-birds[i].x)/190.,-.85,.85)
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
		var close := 1.-smoothstep(16.,84.,p.position.distance_to(pos))
		var base := pos-Vector2(0,23.-close*6.)
		draw_set_transform(base)
		draw_circle(Vector2.ZERO,47,Color(1.,.76,.23,.09+close*.18))
		for i in 14:
			var h := fmod(clock*82+i*15,210)
			var at := Vector2(48*sin(i*3.4+h*.025),-h)
			draw_line(at,at+Vector2(0,11),Color(1,1,.78,.75*sin(h*PI/210)),3,true)
		for i in 10:
			var angle := i*TAU/10+.055*sin(clock*2.2)
			var dir := Vector2.from_angle(angle)
			var petal_distance := 24.+1.4*sin(clock*3.+2*i)+close*3.
			draw_set_transform(base+dir*petal_distance,angle,Vector2(1.48,.94))
			draw_circle(Vector2(0,1),10.4,Color("8f6038"),true,-1,true)
			draw_circle(Vector2.ZERO,9.6,Color("ffda8e"),true,-1,true)
			draw_circle(Vector2(1.9,0),8.3,Color("fffae5"),true,-1,true)
		draw_set_transform(base)
		draw_circle(Vector2.ZERO,22,Color("9b4e17"),true,-1,true)
		draw_circle(Vector2(0,-1),20.5,Color("ee8c13"),true,-1,true)
		draw_circle(Vector2(-1,-5),16,Color("ffaf1e"),true,-1,true)
		draw_arc(Vector2.ZERO,18,3.53,5.1,14,Color("ffdf7e"),2.6,true)
		var arrow := PackedVector2Array([Vector2(-10,4),Vector2(0,-6),Vector2(10,4)])
		draw_polyline(arrow,Color("c96b12"),7,true)
		draw_polyline(arrow,Color.WHITE,4.6,true)
	draw_set_transform(Vector2.ZERO)
