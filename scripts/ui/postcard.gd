extends Control

const Trails = preload("res://scripts/level/trails.gd")
const Flock = preload("res://scripts/ui/flock.gd")
const POINTS := [Vector2(165,375), Vector2(435,225), Vector2(712,398), Vector2(993,237)]
const NUT = preload("res://assets/sprites/nut.svg")
var page := "home"
var clock := 0.0

func _process(dt: float) -> void:
	if is_visible_in_tree() and not Trails.option("calm"):
		clock += dt
		queue_redraw()

func oval(p: Vector2, w: float, h: float, color: Color, angle := 0.0) -> void:
	draw_set_transform(p,angle,Vector2(w,h)/32.0)
	draw_circle(Vector2.ZERO,32.0,color,true,-1,true)
	draw_set_transform(Vector2.ZERO)

func star(p: Vector2, r: float, color: Color) -> void:
	var shape := PackedVector2Array()
	for i in 10:
		shape.append(p + Vector2.UP.rotated(i*PI/5)*r*(1.0 if i%2==0 else 0.54))
	draw_colored_polygon(shape,color)

func _draw() -> void:
	if page == "home":
		oval(Vector2(321,546),253,86,Color("433426"))
		oval(Vector2(321,529),255,79,Color("35523b"))
		oval(Vector2(321,511),250,76,Color("799636"))
		oval(Vector2(321,504),241,66,Color("b3cb4f"))
		oval(Vector2(341,487),200,43,Color("d6df65"))
		oval(Vector2(317,516),177,29,Color("6a732971"))
		for i in 44:
			var p := Vector2(321 + cos(i*0.15)*236,513 + sin(i*0.15)*68)
			if p.y < 538 and absf(p.x-321)<198:
				continue
			oval(p,11,23,Color("4c8837") if i%2 else Color("91bc39"),i*0.91)
			if i%4 == 0:
				for j in 5:
					draw_circle(p + Vector2.UP.rotated(j*TAU/5)*9,7,Color("fff3cf"))
				draw_circle(p,6,Color("ffae2b"))
		draw_texture_rect(NUT,Rect2(440,462,59,67),false)
		draw_texture_rect(NUT,Rect2(487,487,46,52),false)
	elif page == "album":
		for i in 4:
			var x := 30+i*278
			var tint := Color(["377456","9d4a36","247584","50447a"][i])
			var paper := StyleBoxFlat.new()
			paper.set_corner_radius_all(27)
			paper.set_border_width_all(3)
			paper.bg_color = tint.darkened(.34)
			paper.border_color = Color("ffdfa8")
			draw_style_box(paper,Rect2(x,96,260,379))
			var mask := Trails.sightings(i)
			for j in 3:
				var at := Vector2(x+47,204+99*j)
				var seen := (mask & (1<<j)) != 0
				draw_line(at+Vector2(-29,-49),at+Vector2(184,-49),Color("fff4d53a"),2)
				draw_circle(at,36,tint.lightened(.16) if seen else tint.darkened(.5),true,-1,true)
				Flock.paint(self,at,i*3+j,1.19,clock if seen else 0.0,seen)
	elif page == "map":
		for i in 3:
			var a: Vector2 = POINTS[i]
			var b: Vector2 = POINTS[i+1]
			for j in range(1,16):
				var f := j/16.0
				var pt := Vector2(lerpf(a.x,b.x,f),lerpf(a.y,b.y,smoothstep(0,1,f)))
				draw_circle(pt,8,Color("593628"))
				draw_circle(pt,6,Color("ffdf89"))
		for i in 4:
			var p: Vector2 = POINTS[i]
			draw_circle(p,69,Color("4d342b"))
			draw_circle(p,65,Color("ffdd87"))
			draw_circle(p,59,Color(["bbdd89","ffd69a","88e5e3","2f4569"][i]))
			match i:
				0:
					draw_line(p+Vector2(0,42),p,Color("724735"),16)
					for d in [Vector2(-20,0),Vector2(20,0),Vector2(0,-20)]:
						draw_circle(p+d,24,Color("377340"))
						draw_circle(p+d-Vector2(0,6),22,Color("76ac39"))
				1:
					oval(p+Vector2(0,15),16,29,Color("fff6d4"))
					draw_arc(p,28,PI,TAU,36,Color("d94932"),30,true)
					oval(p,43,10,Color("b23928"))
					for d in [Vector2(-20,-15),Vector2(0,-31),Vector2(20,-19)]:
						draw_circle(p+d,6,Color("fff5c4"))
				2:
					for y in [-17,2,21]:
						for x in [-20,20]:
							draw_arc(p+Vector2(x-10,y),10,PI,TAU,12,Color("256d93"),7,true)
							draw_arc(p+Vector2(x+10,y),10,0,PI,12,Color("256d93"),7,true)
				3:
					draw_circle(p+Vector2(-4,-3),36,Color("ffe995"))
					draw_circle(p+Vector2(11,-14),31,Color("2f4569"))
					star(p+Vector2(21,-8),12,Color("fffcb3"))
					star(p+Vector2(32,19),7,Color("fffcb3"))
			if Trails.star(i):
				star(p+Vector2(50,-46),30,Color("683d2a"))
				star(p+Vector2(50,-46),25,Color("ffcb30"))
	for i in 25:
		var pos := Vector2(fposmod(i*161.0+clock*14,1160),350+sin(i*37+clock*0.4)*300)
		var glow := 3+sin(clock*2+i)
		draw_circle(pos,glow*3,Color("fff79c30"))
		draw_circle(pos,glow,Color("fffcc2bd"))
