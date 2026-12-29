extends Node2D
const Trails = preload("res://scripts/level/trails.gd")
# Small animated layer above the painted valley, below the gameplay.
var clock := 0.0
var theme_id := 0

func _process(dt: float) -> void:
	if not Trails.option("calm"):
		clock += dt
	queue_redraw()

func _draw() -> void:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var left := view.position.x
	var width := view.size.x
	if theme_id == 2:
		var water := minf(665.0, view.end.y - 84.0)
		draw_line(Vector2(left-4,water),Vector2(view.end.x+4,water),Color("89d6ce"),5,true)
		for i in range(32):
			var x := left + fposmod(i*193.0+clock*12-left*.9,width+150)-75
			var y := water+8+fmod(i*37,118)+sin(clock*1.8+i)*3
			draw_line(Vector2(x,y),Vector2(x+18+(i%4)*12,y),Color("71bbc3"),2,true)
	var quality := Trails.option("quality")
	if quality==2: return
	for i in range(49 if quality==1 else 26):
		var x := left+fposmod(i*149.3-clock*(8+i%4*2)-left*.15,width)
		var y := view.position.y+fposmod(i*73.7+clock*(3+i%3),view.size.y)
		var p := Vector2(x,y)
		if theme_id==6:
			p.y = view.position.y + fposmod(i*73.7+clock*(42+i%7*7),view.size.y)
			draw_circle(p,2+i%4,Color("ffffffcd"))
		elif theme_id in [3,7]:
			var glow := .5 + .5*sin(clock*1.9+i*3.6)
			p.x += 12*sin(clock+i)
			draw_circle(p,8+glow*6,Color(.72,1,.55,glow*.06),true,-1,true)
			draw_circle(p,4+glow*3,Color(.72,1,.55,glow*.15),true,-1,true)
			draw_circle(p,2.2,Color(.9,1,.6,.33+glow*.66))
		elif theme_id in [1,4] and i%2 == 0:
			var axis := Vector2.from_angle(clock*1.2+i)*8
			var side := axis.orthogonal()*.45
			draw_colored_polygon(PackedVector2Array([p-axis,p+side,p+axis,p-side]),Color(1,.71,.27,.48))
		else:
			draw_circle(p,1.2+(i%3)*.4,Color(1.,.99,.83,.42+sin(clock+i)*.24))
	if theme_id == 2:
		for i in 8:
			var x := left+fposmod(i*284.+clock*(57+i*4)-left,width+180.)-90.
			var y := minf(665.,view.end.y-84.)+30.+sin(clock*3.+i)*11.+i*7
			var fish := Color("225376b9")
			draw_set_transform(Vector2(x,y),.12*sin(clock*3.+i),Vector2(12,5))
			draw_circle(Vector2.ZERO,1.,fish)
			draw_set_transform(Vector2.ZERO)
			var tail := Vector2(x-17.+sin(clock*11.+i)*2.,y)
			draw_colored_polygon(PackedVector2Array([tail+Vector2(0,-6),Vector2(x-9,y),tail+Vector2(0,6)]),fish)
			draw_circle(Vector2(x+6,y-1),1.,Color("ffe292"))
	if theme_id < 3:
		for i in range(6):
			var beam := left + fposmod(362.*i-left*.33,width+740.) - 90.
			var p := Vector2(beam+20.*sin(clock*.36+i),view.position.y)
			var high := Color(1.,.9,.62,.09+.04*sin(clock*.8+i))
			var low := Color(1.,.9,.62,0.)
			var end := p+Vector2(-418,view.size.y*.93)
			draw_polygon(PackedVector2Array([p,p+Vector2(45+i*5,0),end+Vector2(162,0),end]),PackedColorArray([high,high,low,low]))
