extends Node2D
const Trails = preload("res://scripts/level/trails.gd")
var clock := 0.0
var flights := {}
var clearings: Array[Node] = []
var hero: Node2D

func _ready() -> void:
	hero = get_parent().get_node("Player")
	for tile in get_parent().get_node("Terrain").get_children():
		if not tile.branch and tile.size.x >= 350:
			clearings.append(tile)

func _process(dt: float) -> void:
	if not Trails.option("calm"):
		clock += dt
	queue_redraw()

func oval(at: Vector2, radius: Vector2, tint: Color, angle := 0.) -> void:
	draw_set_transform(at,angle,radius)
	draw_circle(Vector2.ZERO,1,tint,true,-1,true)
	draw_set_transform(Vector2.ZERO)

func bluebird(p: Vector2, id: int) -> void:
	if hero.global_position.distance_squared_to(p)<15876 and not flights.has(id) and clock > 0:
		flights[id] = clock
	var t := clock - float(flights.get(id,clock))
	if t > 4.0:
		return
	p += Vector2(t*178.,-140.*t-64.*t*t)
	var blue := Color("1b536a")
	var wing := sin(clock*22.) if t > 0 else -.22
	draw_line(p+Vector2(-9,2),p+Vector2(-23,-3),blue,5.,true)
	oval(p,Vector2(13,10),blue)
	oval(p+Vector2(4,3),Vector2(8,6),Color("ffc58a"))
	draw_circle(p+Vector2(8,-6),8.,Color("217a94"),true,-1,true)
	draw_circle(p+Vector2(10,-7),2.,Color.WHITE)
	draw_line(p+Vector2(15,-5),p+Vector2(21,-4),Color("f69f3c"),3.,true)
	oval(p+Vector2(-8,-2-wing*8.),Vector2(12,5),Color("49c2cf"),wing)

func _draw() -> void:
	var view := (get_canvas_transform().affine_inverse() * get_viewport_rect()).grow(560.)
	for tile in clearings:
		if tile.position.x > view.end.x or tile.position.x + tile.size.x < view.position.x:
			continue
		var id: int = tile.seed_id
		var anchor: Vector2 = tile.position + Vector2(tile.size.x*(.37+.17*sin(id)),0)
		var dx := anchor.x - hero.global_position.x
		var bend := signf(dx)*maxf(0.,1.-hero.global_position.distance_to(anchor)/92.)*25.
		for j in 4:
			var foot := anchor+Vector2(j*15,3)
			var p := foot + Vector2(sin(clock*2.+j)*4.+bend+6.*j-11.,-49.+sin(id+j)*14.)
			draw_line(foot,p,Color("497829"),2.,true)
			oval(foot.lerp(p,.5)+Vector2(-6,0),Vector2(9,4),Color("78a52b"),.62)
			oval(foot.lerp(p,.4)+Vector2(7,0),Vector2(9,4),Color("97b737"),-.62)
			for k in 5:
				draw_circle(p+Vector2.from_angle(k*TAU/5)*4.,3.4,Color("fff4cc") if j%2 else Color("ff9999"),true,-1,true)
			draw_circle(p,3.3,Color("f9b528"))
		if id%3 != 0:
			bluebird(tile.position+Vector2(tile.size.x*.69,-15),id)
		var insect: Vector2 = anchor+Vector2(40.*sin(clock*1.6+id),-93.+cos(clock*2.3)*16.)
		for side in [-1.,1.]:
			var flap := 1.+absf(sin(clock*11.))*5.
			oval(insect+Vector2(side*flap,-4),Vector2(flap,9),Color("ff995e"),side*.52)
			oval(insect+Vector2(side*flap,4),Vector2(flap*.8,5),Color("ffc064"))
		oval(insect,Vector2(1.8,6),Color("553248"))
