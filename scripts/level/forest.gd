extends Node2D
var camera: Camera2D
var clock: float = 0.0
var rng := RandomNumberGenerator.new()

func _process(dt: float) -> void:
	clock += dt
	if camera == null:
		camera = get_viewport().get_camera_2d()
	queue_redraw()

func ellipse(at: Vector2, radius: Vector2, color: Color) -> void:
	draw_set_transform(at,0.0,radius)
	draw_circle(Vector2.ZERO,1.0,color)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if camera == null:
		return
	var center: Vector2 = camera.get_screen_center_position()
	var view: Vector2 = get_viewport_rect().size
	var left: float = center.x-view.x*0.5
	var top: float = center.y-view.y*0.5
	var warmth: float = smoothstep(11000.0,15000.0,center.x)
	# World-anchored geometry transformed by camera position gives stable parallax.
	draw_polygon(PackedVector2Array([Vector2(left-20,top),Vector2(left+view.x+20,top),Vector2(left+view.x+20,top+view.y),Vector2(left-20,top+view.y)]),PackedColorArray([Color("163c40"),Color("163c40"),Color("719079").lerp(Color("a5a476"),warmth),Color("719079").lerp(Color("a5a476"),warmth)]))
	ellipse(Vector2(left+view.x*.72-center.x*.025,top+175),Vector2(125,125),Color(0.91,0.88,0.62,0.07))
	ellipse(Vector2(left+view.x*.72-center.x*.025,top+175),Vector2(90,90),Color(0.97,0.91,0.66,0.06))
	for layer in range(3):
		var factor: float = [0.13,0.29,0.50][layer]
		var spacing: float = [230.0,300.0,410.0][layer]
		var first: int = int(floor((left-center.x*(1.0-factor))/spacing))-2
		for j in range(first,first+12):
			rng.seed = absi(j*913+layer*713)+17
			var x: float = j*spacing+center.x*(1.0-factor)+rng.randf_range(-55,55)
			var base_y: float = 760.0 + center.y*(1.0-factor)*0.22
			var width: float = rng.randf_range(35,68)*(0.7+layer*.25)
			var crown: float = top + rng.randf_range(-160,100) - layer*12
			var tint: Color = [Color("3e6961"),Color("305951"),Color("224a46")][layer]
			var trunk := PackedVector2Array([Vector2(x-width*.75,base_y),Vector2(x-width*.45,crown),Vector2(x+width*.35,crown-18),Vector2(x+width*.65,base_y)])
			draw_colored_polygon(trunk,tint)
			draw_line(Vector2(x+width*.2,base_y),Vector2(x,crown),tint.lightened(0.055),width*.19,true)
			var branch_y: float = crown + rng.randf_range(120,230)
			draw_polyline(PackedVector2Array([Vector2(x,branch_y+70),Vector2(x-90,branch_y),Vector2(x-130,branch_y-70)]),tint,width*.30,true)
			draw_polyline(PackedVector2Array([Vector2(x+12,branch_y+10),Vector2(x+110,branch_y-80),Vector2(x+150,branch_y-90)]),tint,width*.24,true)
			for k in range(4):
				ellipse(Vector2(x+(k-1.5)*82,crown+sin(k*3.0)*27),Vector2(110,75),tint)
	# Long translucent shafts leave foreground collision edges untouched.
	for i in range(3):
		var x: float = left+180+i*460-center.x*.025
		draw_colored_polygon(PackedVector2Array([Vector2(x,top),Vector2(x+65,top),Vector2(x-150,top+view.y),Vector2(x-300,top+view.y)]),Color(1,.91,.60,.022))
	for i in range(30):
		var x: float = left+fposmod(i*149.3-clock*(8+i%4*2)-center.x*.15,view.x)
		var y: float = top+fposmod(i*73.7+clock*(3+i%3),view.y)
		draw_circle(Vector2(x,y),1.2+(i%3)*.4,Color(.94,.91,.66,.14+sin(clock+i)*.08))
