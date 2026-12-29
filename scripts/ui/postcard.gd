extends Control

const Trails = preload("res://scripts/level/trails.gd")
const Flock = preload("res://scripts/ui/flock.gd")
var chapter := 0
const POINTS := [Vector2(158,194),Vector2(439,194),Vector2(720,194),Vector2(1001,194),
	Vector2(1001,411),Vector2(720,411),Vector2(439,411),Vector2(158,411)]
const NUT = preload("res://assets/sprites/nut.svg")
var feet := Vector2(230,445)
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
		oval(feet-Vector2(37,1),131,19,Color("51272866"))
		draw_texture_rect(NUT,Rect2(feet+Vector2(70,-40),Vector2(48,54)),false)
		for i in 12:
			var t := clock*.115+i*.39
			var at := Vector2(250+sin(t*4)*214,fposmod(t*754,780)-52)
			oval(at,11,4,Color("f4c239b2") if i%2 else Color("b3d848b3"),t*12)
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
			var mask := Trails.sightings(chapter+i)
			for j in 3:
				var at := Vector2(x+47,204+99*j)
				var seen := (mask & (1<<j)) != 0
				draw_line(at+Vector2(-29,-49),at+Vector2(184,-49),Color("fff4d53a"),2)
				draw_circle(at,36,tint.lightened(.16) if seen else tint.darkened(.5),true,-1,true)
				Flock.paint(self,at,(chapter+i)*3+j,1.19,clock if seen else 0.0,seen)
	elif page == "map":
		for i in 7:
			var a: Vector2 = POINTS[i]
			var b: Vector2 = POINTS[i+1]
			for j in range(1,16):
				var f := j/16.0
				var pt := Vector2(lerpf(a.x,b.x,f),lerpf(a.y,b.y,smoothstep(0,1,f)))
				draw_circle(pt,8,Color("593628"))
				draw_circle(pt,6,Color("ffdf89"))
		for i in 8:
			var p: Vector2 = POINTS[i]
			draw_set_transform(p,0,Vector2.ONE*.71)
			p = Vector2.ZERO
			draw_circle(p,69,Color("4d342b"))
			draw_circle(p,65,Color("ffdd87"))
			draw_circle(p,59,Color(["bbdd89","ffd69a","88e5e3","2f4569","ec8235","328785","527baa","6f385f"][i]))
			match i:
				0:
					draw_line(p+Vector2(0,42),p,Color("724735"),16)
					for d in [Vector2(-20,0),Vector2(20,0),Vector2(0,-20)]:
						draw_circle(p+d,24,Color("377340"))
						draw_circle(p+d-Vector2(0,6),22,Color("76ac39"))
				1:
					oval(POINTS[i]+Vector2(0,10),11,21,Color("fff6d4"))
					draw_set_transform(POINTS[i],0,Vector2.ONE*.71)
					draw_arc(p,28,PI,TAU,36,Color("d94932"),30,true)
					oval(POINTS[i],31,7,Color("b23928"))
					draw_set_transform(POINTS[i],0,Vector2.ONE*.71)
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
				4:
					for j in 5:
						var v := Vector2.UP.rotated((j-2)*.65)
						draw_circle(v*24,16,Color("ffe46c"))
					draw_line(Vector2(0,-26),Vector2(0,38),Color("894529"),6)
				5:
					draw_arc(p+Vector2(0,30),29,PI,TAU,24,Color("ffedb4"),15,true)
					star(p-Vector2(0,26),16,Color("ffdc6d"))
				6:
					for j in 6:
						var v := Vector2.UP.rotated(j*PI/3)
						draw_line(p,v*43,Color.WHITE,6,true)
						for d in [-1,1]: draw_line(v*21,v*21+v.rotated(.85*d)*19,Color.WHITE,5,true)
				7:
					for x in [-12,12]: draw_circle(Vector2(x,-10),19,Color("ff8d98"))
					draw_colored_polygon(PackedVector2Array([Vector2(-29,-3),Vector2(29,-3),Vector2(0,34)]),Color("ff8d98"))
			if Trails.star(i):
				star(p+Vector2(50,-46),30,Color("683d2a"))
				star(p+Vector2(50,-46),25,Color("ffcb30"))
			draw_set_transform(Vector2.ZERO)
	elif page=="den":
		var design := Trails.option("garland")
		if design in [1,2,3]:
			var tint := Color(["ffcf54","90ebff","ff7288"][design-1])
			for side in [-1,1]:
				var prev := Vector2(580+side*400,0)
				for j in 10:
					var pt := Vector2(580+side*(400+j*21),sin(j*.25)*196+18)
					draw_line(prev,pt,Color("433122"),4,true)
					draw_circle(pt,21+2*sin(clock*3+j),Color(tint,.21),true,-1,true)
					star(pt,13,tint)
					prev = pt
		for i in 8:
			if Trails.option("gold%d"%i):
				var nut := Vector2(252+i*91,263)
				draw_circle(nut,32,Color("ffd37247"))
				draw_texture_rect(NUT,Rect2(nut-Vector2(22,25),Vector2(44,50)),false,Color(1.7,1.55,.54))
				star(nut+Vector2(14,-17),8,Color("fffedb"))
		var n := 0
		for i in 8:
			for j in 3:
				if Trails.sightings(i)&(1<<j):
					var at := Vector2(209+(n%12)*67,480-(n/12)*80+sin(clock*3+n)*8)
					Flock.paint(self,at,i*3+j,1.3,clock)
					n+=1
		var a := Vector2(580,532)
		draw_line(a-Vector2(89,0),a+Vector2(89,0),Color("432332"),21,true)
		draw_line(a-Vector2(86,0),a+Vector2(86,0),Trails.ribbon(),15,true)
		for i in Trails.leaf_count(): star(Vector2(396+i*52,198),16,Color("ffdd78"))
	for i in 25:
		var pos := Vector2(fposmod(i*161.0+clock*14,1160),350+sin(i*37+clock*0.4)*300)
		var glow := 3+sin(clock*2+i)
		draw_circle(pos,glow*3,Color("fff79c30"))
		draw_circle(pos,glow,Color("fffcc2bd"))
