extends Node2D
const BEETLE: Texture2D = preload("res://assets/sprites/beetle.svg")
const FOX: Texture2D = preload("res://assets/sprites/fox.svg")
const Trails = preload("res://scripts/level/trails.gd")

func _draw() -> void:
	var e := get_parent() as ForestEnemy
	var delta_x := INF
	var delta_y := INF
	if is_instance_valid(e.player) and not e.player.locked:
		delta_x = absf(e.player.global_position.x-e.global_position.x)
		delta_y = e.player.global_position.y-e.global_position.y
	var focus := Trails.option("contrast") == 1
	var calm := Trails.option("calm") == 1
	var near := delta_x < (590 if focus else 465) and absf(delta_y) < 185
	var dangerous := not e.defeated and e.stun_left <= 0 and Trails.option("gentle")==0
	# The badge clears the jump arc when the squirrel passes right over a creature.
	var warn := dangerous and near and not (delta_x < 88 and delta_y < -21)
	var height := 78.0 if e.is_fox else 52.0
	draw_set_transform(Vector2(0,-2),0,Vector2(1,.16))
	draw_circle(Vector2.ZERO,61 if e.is_fox else 42,Color("1e1427aa"))
	var bob := 0.0 if calm else sin(e.clock*(20.0 if e.aggro else 11.0))*1.8
	var stretch := 1.0
	if e.stun_left>0:
		stretch = .78
	elif e.is_fox and e.aggro:
		stretch = .90
	elif near and dangerous and not calm:
		stretch += .045*sin(e.clock*9)
	draw_set_transform(Vector2(0,bob),0,Vector2(e.direction,stretch))
	if e.is_fox:
		draw_texture_rect(FOX,Rect2(-78,-87,153,101),false)
		if e.aggro:
			for i in 2:
				var pt := Vector2(-65+7*i,-23+11*i)
				draw_line(pt,pt-Vector2(20-6*i,0),Color("ffedbb"),4,true)
	else:
		draw_texture_rect(BEETLE,Rect2(-49,-58,101,71),false)
	draw_set_transform(Vector2.ZERO)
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
		var active := e.is_fox and e.aggro
		for i in 3:
			var r := 30.0-i*4
			draw_colored_polygon(PackedVector2Array([Vector2(-r,0),Vector2(0,-r),Vector2(r,0),Vector2(0,r)]),[ink,gold,Color("c62b3c") if active else Color("ffbe28")][i])
		var color := gold if active else ink
		draw_line(Vector2(0,-12),Vector2(0,3),color,6,true)
		draw_circle(Vector2(0,10),3.5,color,true,-1,true)
