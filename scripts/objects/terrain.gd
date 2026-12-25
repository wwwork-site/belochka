@tool
extends StaticBody2D
@export var size: Vector2 = Vector2(500, 280):
	set(value):
		size = value
		queue_redraw()
		if is_node_ready():
			update_collision()
@export var branch: bool = false
@export var seed_id: int = 1

func _ready() -> void:
	update_collision()
	queue_redraw()

func update_collision() -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	$Collision.shape = shape
	$Collision.position = size * 0.5

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_id * 77 + int(size.x)
	var outline := PackedVector2Array([Vector2(0, 5), Vector2(12, 0), Vector2(size.x-12, 0), Vector2(size.x, 6), Vector2(size.x, size.y-12), Vector2(size.x-18,size.y), Vector2(18,size.y), Vector2(0,size.y-14)])
	draw_colored_polygon(outline, Color("354b42"))
	var inner := PackedVector2Array([Vector2(6,15),Vector2(size.x-6,15),Vector2(size.x-8,size.y-14),Vector2(16,size.y-7)])
	draw_colored_polygon(inner, Color("5c6250") if not branch else Color("82704e"))
	# Broad strata keep the playable top bright and the underside quiet.
	if not branch:
		for i in range(int(size.x / 70.0)):
			var x: float = i * 70.0 + rng.randf_range(0,25)
			var h: float = minf(size.y-20, rng.randf_range(45,150))
			draw_colored_polygon(PackedVector2Array([Vector2(x,25),Vector2(x+43,20),Vector2(x+31,h),Vector2(x+12,h+18)]), Color("686e53"))
			if size.y > 120:
				draw_line(Vector2(x+25,70), Vector2(x+31,minf(size.y-15,130)), Color("4c5949"), 3.0, true)
	else:
		draw_line(Vector2(15,28), Vector2(size.x-18,31), Color("b39760"), 3, true)
		for i in range(int(size.x/65)):
			draw_arc(Vector2(33+i*65,35), 12, 0.0, PI, 10, Color("665a43"), 2.0, true)
	var moss := PackedVector2Array([Vector2(0,6), Vector2(8,-3), Vector2(size.x-8,-3),Vector2(size.x,6),Vector2(size.x,14)])
	for i in range(int(size.x/18.0),-1,-1):
		moss.append(Vector2(minf(size.x, i*18.0), rng.randf_range(14,23)))
	moss.append(Vector2(0,14))
	draw_colored_polygon(moss, Color("789360"))
	draw_line(Vector2(8,0),Vector2(size.x-8,0),Color("c5d28a"),5.0,true)
	for i in range(int(size.x/53)):
		var x: float = rng.randf_range(16,size.x-16)
		var tint := Color("98b66e")
		draw_colored_polygon(PackedVector2Array([Vector2(x-5,0),Vector2(x-8,-12),Vector2(x,-5),Vector2(x+5,-18),Vector2(x+7,0)]),tint)
		if i % 5 == 0 and size.x > 150:
			var mx: float = clampf(x,24,size.x-24)
			draw_line(Vector2(mx,-2),Vector2(mx,-15),Color("ded3a0"),4.0,true)
			draw_colored_polygon(PackedVector2Array([Vector2(mx-10,-13),Vector2(mx-7,-20),Vector2(mx,-23),Vector2(mx+8,-19),Vector2(mx+11,-13)]),Color("c78161"))
	if size.y > 90:
		for i in range(int(size.x/220)):
			var x: float = 45 + i * 220
			var points := PackedVector2Array([Vector2(x,18),Vector2(x-5,45),Vector2(x+7,66),Vector2(x+3,89)])
			draw_polyline(points,Color("75865a"),3.0,true)
			for k in range(3):
				var v: Vector2 = Vector2(x+sin(k*2)*5,38+k*18)
				draw_colored_polygon(PackedVector2Array([v, v+Vector2(-13,-7),v+Vector2(-9,4)]),Color("90a366"))
