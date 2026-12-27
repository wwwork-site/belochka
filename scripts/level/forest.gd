extends Node2D
var camera: Camera2D
const PALETTES := [
	["163c40","719079","3e6961","305951","224a46"],
	["a25245","ffdb87","c67d45","9c5440","60373b"],
	["29617c","a5dfce","508994","356177","23455c"],
	["151932","755887","484377","33345f","24254c"]
]
var last_view := Rect2()
var theme_id: int
var palette: Array

func _ready() -> void:
	theme_id = get_parent().trail
	palette = PALETTES[theme_id]
	var sky := preload("res://scripts/level/atmosphere.gd").new()
	sky.theme_id = theme_id
	add_child(sky)

var rng := RandomNumberGenerator.new()

func _process(_dt: float) -> void:
	if camera == null:
		camera = get_viewport().get_camera_2d()
	if camera != null:
		var view := Rect2(camera.get_screen_center_position(),get_viewport_rect().size)
		if view != last_view:
			last_view = view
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
	var zenith := Color(palette[0])
	var horizon := Color(palette[1])
	if theme_id == 0:
		horizon = horizon.lerp(Color("a5a476"),warmth)
	draw_polygon(PackedVector2Array([Vector2(left-20,top),Vector2(left+view.x+20,top),Vector2(left+view.x+20,top+view.y),Vector2(left-20,top+view.y)]),PackedColorArray([zenith,zenith,horizon,horizon]))
	var sun := Vector2(left+view.x*.74-center.x*.014,top+175)
	for r in [125,90]:
		draw_circle(sun,r,Color(.99,.91,.65,.08))
	if theme_id == 3:
		draw_circle(sun,55,Color("fff1c4"),true,-1,true)
		draw_circle(sun+Vector2(19,-9),48,zenith.lerp(horizon,.21),true,-1,true)
		for i in range(42):
			draw_circle(Vector2(left+fposmod(i*99.1-left*.04,view.x),top+fmod(i*61.1,360)),1.8,Color("f2d6ad"))
	elif theme_id > 0:
		draw_circle(sun,51,Color("fff3b5"),true,-1,true)
	for layer in range(3):
		var factor: float = [0.13,0.29,0.50][layer]
		var spacing: float = [230.0,300.0,410.0][layer]
		var first: int = int(floor((left-center.x*(1.0-factor))/spacing))-2
		for j in range(first,first+ceili(view.x/spacing)+5):
			rng.seed = absi(j*913+layer*713)+17
			var x: float = j*spacing+center.x*(1.0-factor)+rng.randf_range(-55,55)
			var base_y: float = maxf(top + view.y + 30, 760.0 + center.y*(1.0-factor)*0.22)
			var width: float = rng.randf_range(35,68)*(0.7+layer*.25)
			var crown: float = top + rng.randf_range(-160,100) - layer*12
			var tint := Color(palette[2+layer])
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
