extends Node2D
const Trails = preload("res://scripts/level/trails.gd")
@onready var level = get_parent()
@onready var hero: Squirrel = level.player
@onready var canopy = level.get_node("Canopy")
var leaf: Vector2
var found := false
var time := 0.
var wind: Array[Vector2] = []
var seals: Array[Vector2] = []
var opened := 0
var storm := -10000.
var storm_started := false
var gate := false
var vine := Vector2.ZERO
var card := false
var vine_tip := false
var tracks: Array[Vector2] = []

func _ready() -> void:
	name = "Seasons"
	z_index = 4
	leaf = canopy.leaves[4]-Vector2(0,49)
	found = Trails.option("leaf%d"%level.trail)>0
	for i in 3:
		seals.append(canopy.leaves[3*i]-Vector2(0,45))
	gate = Trails.option("gold%d"%level.trail)==1
	if level.trail>=4:
		var ledge = level.get_node("Terrain").get_child(1)
		vine = ledge.position+Vector2(590,0)
		card = Trails.option("card%d"%level.trail)==1
	if level.trail in [4,7]:
		for index in [1,4,7]:
			var island = level.get_node("Terrain").get_child(index)
			wind.append(island.position+Vector2(island.size.x-105,0))

func _physics_process(dt: float) -> void:
	if hero.locked: return
	var p := hero.position
	vine_update(p)
	var danger := false
	for enemy in level.get_node("Enemies").get_children():
		if not enemy.defeated and enemy.stun_left<=0 and p.distance_squared_to(enemy.position)<155000:
			danger = true
			break
	if level.trail==7 and level.challenge and p.x>12300:
		if not storm_started:
			storm_started = true
			storm = p.x-930
			level.hud.flash("Гроза за спиной! Скорее к дубу!")
		storm += dt*305
		if p.x<storm+40: hero.hurt(storm-60)
		danger = true
	Audio.intensity(dt,danger)
	if not gate:
		for i in 3:
			if opened&(1<<i): continue
			if (p-Vector2(0,30)).distance_to(seals[i])<46:
				opened |= 1<<i
				Audio.play_sfx("nut")
				level.effects.burst(seals[i],"nut")
				if opened==7:
					gate = true
					Trails.set_option("gold%d"%level.trail,1)
					level.hud.flash("Три печати! Золотой орех ждёт в дупле")
					Audio.play_sfx("finish")
				else: level.hud.flash("Печати на ветках   •   %d / 3"%(1 if opened in [1,2,4] else 2))
	hero.ice = level.trail==6 or (level.trail==7 and p.x>8500 and p.x<11400)
	if hero.ice and hero.is_on_floor() and (tracks.is_empty() or p.distance_to(tracks.back())>38):
		tracks.append(p)
		if tracks.size()>13: tracks.pop_front()
	hero.gust = false
	for source in wind:
		# Straight ascent from under the stream remains optional.
		if absf(source.x-p.x)<79 and p.y<source.y and p.y>source.y-315 and absf(hero.velocity.x)<240:
			hero.gust = true
	if not found and (p-Vector2(0,30)).distance_to(leaf)<61:
		found = true
		Trails.set_option("leaf%d"%level.trail,1)
		level.hud.flash("Золотой лист   •   %d / 8   •   Загляни в домик"%Trails.leaf_count())
		level.effects.burst(leaf,"nut")
		Audio.play_sfx("finish",-3)
	if not Trails.option("calm"): time += dt
	if hero.dash_time>0:
		for nut in level.get_node("Nuts").get_children():
			var center := p-Vector2(0,35)
			if not nut.taken and center.distance_squared_to(nut.position)<19000:
				var ray := PhysicsRayQueryParameters2D.create(center,nut.position,1)
				if get_world_2d().direct_space_state.intersect_ray(ray).is_empty():
					nut.position = nut.position.move_toward(center,1450*dt)
		for enemy in level.get_node("Enemies").get_children():
			if not enemy.defeated and enemy.stun_left<=0 and p.distance_to(enemy.position)<125:
				enemy.stun_left = 1.6
				level.effects.burst(enemy.position,"stun")
				Audio.play_sfx("stun")
	if DisplayServer.get_name()!="headless": queue_redraw()

func _draw() -> void:
	draw_vine()
	if storm_started and level.challenge:
		draw_rect(Rect2(storm-1650,-680,1650,1900),Color("272046a5"))
		for i in 31:
			var x := storm-20+24*sin(i*4.3+time*2.)
			var y := -390+i*45.
			draw_circle(Vector2(x-33,y),62,Color("614890c4"))
			draw_line(Vector2(x,y),Vector2(x+19,y+54),Color("a7e4ff"),3,true)
	if not gate:
		for i in 3:
			if opened&(1<<i): continue
			var pt := seals[i]+Vector2(0,4*sin(time*3))
			draw_circle(pt,20,Color("29213f"))
			draw_circle(pt,16,Color("ffcd58"),false,3,true)
			var poly := PackedVector2Array()
			for j in 8: poly.append(pt+Vector2.UP.rotated(j*PI/4)*(12 if j%2==0 else 5))
			draw_colored_polygon(poly,Color("fff4a8"))
	for i in tracks.size():
		draw_circle(tracks[i]+Vector2(0,2),5,Color("508fa3a8"))
	for source in wind:
		for i in 14:
			var h := fposmod(time*140+23*i,320)
			var at := source+Vector2(sin(i*3+h*.016)*65,-h)
			draw_line(at,at+Vector2(0,21),Color(1.,.97,.78,.7*sin(h*.0098)),3,true)
			if i%3==0:
				draw_set_transform(at,h*.024,Vector2(1,.5))
				draw_circle(Vector2.ZERO,11,Color("ffcf47"))
				draw_set_transform(Vector2.ZERO)
	if not found:
		draw_set_transform(leaf+Vector2(0,6*sin(time*3)),.34*sin(time*2))
		var pts := PackedVector2Array([Vector2(0,-38),Vector2(9,-16),Vector2(22,-22),Vector2(17,-3),Vector2(33,-6),Vector2(23,12),Vector2(4,21),Vector2(-18,16),Vector2(-30,-8),Vector2(-15,-4),Vector2(-18,-20),Vector2(-7,-15)])
		draw_circle(Vector2.ZERO,47,Color("ffef7944"))
		draw_colored_polygon(pts,Color("ffcf33"))
		pts.append(pts[0])
		draw_polyline(pts,Color("703330"),4,true)
		draw_line(Vector2(0,-19),Vector2(0,32),Color("aa5423"),4,true)
		draw_set_transform(Vector2.ZERO)
	if hero.dash_time>0:
		for i in 3:
			var a := hero.position+Vector2(0,-20-i*18)
			draw_line(a,a-Vector2(hero.facing*(125-i*19),0),Color("bcffffce"),5,true)

func vine_update(p: Vector2) -> void:
	if vine==Vector2.ZERO: return
	var local := p-vine
	if absf(local.x)<45 and local.y<=3 and local.y > -281:
		if not vine_tip:
			vine_tip = true
			level.hud.flash("На лиане держи прыжок без стрелок")
		if Input.is_action_pressed("jump") and absf(hero.velocity.x)<65 and hero.velocity.y>=-385:
			hero.velocity.y = -326.
			hero.cling_left = hero.cling_duration
			hero.can_dash = true
			hero.state = "cling"
	if not card and (local+Vector2(0,297)).length()<49:
		card = true
		Trails.set_option("card%d"%level.trail,1)
		level.hud.flash("Открытка в дупле   •   "+Trails.NAMES[level.trail])
		Audio.play_sfx("finish",-4)
		level.effects.burst(p,"nut")

func draw_vine() -> void:
	if vine==Vector2.ZERO: return
	for i in 15:
		var pos := vine+Vector2(0,-i*21-20)
		var direction := 1 if i%2 else -1
		draw_line(pos,pos+Vector2(0,21),Color("4b3824"),11,true)
		draw_line(pos,pos+Vector2(0,21),Color("9fd647"),6,true)
		draw_set_transform(pos,.53*direction,Vector2(1,.48))
		draw_circle(Vector2(15*direction,0),14,Color("284033"))
		draw_circle(Vector2(16*direction,-3),11,Color("85ca44"))
		draw_set_transform(Vector2.ZERO)
	if not card:
		var p := vine+Vector2(0,-325+4*sin(time*2))
		draw_set_transform(p,-.15)
		draw_rect(Rect2(-29,-21,58,43),Color("4f2834"))
		draw_rect(Rect2(-26,-18,52,37),Color("fff2c9"))
		draw_polyline(PackedVector2Array([Vector2(-24,-15),Vector2(0,4),Vector2(24,-15)]),Color("a76532"),3,true)
		draw_circle(Vector2.ZERO,7,Color("cc3152"))
		draw_set_transform(Vector2.ZERO)
