@tool
extends Area2D
@export var width: float = 130.0:
	set(value):
		width = maxf(24,value)
		queue_redraw()
		if is_node_ready():
			update_collision()
var clock: float = 0.0

func _ready() -> void:
	update_collision()

func update_collision() -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width - 12, 23)
	$Collision.shape = shape
	$Collision.position = Vector2(width*0.5,-11)

func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint():
		return
	clock += dt
	for body in get_overlapping_bodies():
		if body is Squirrel:
			(body as Squirrel).hurt(global_position.x+width*0.5)

func _draw() -> void:
	var points := PackedVector2Array()
	for i in range(15):
		points.append(Vector2(i * width/14.0, -8.0 + sin(i*1.7)*4.0))
	draw_polyline(points,Color("663f49"),9,true)
	for i in range(int(width/21)):
		var x: float = i*21.0+10
		draw_colored_polygon(PackedVector2Array([Vector2(x-9,0),Vector2(x-5,-14),Vector2(x+1,-32),Vector2(x+6,-13),Vector2(x+11,0)]),Color("583e4a"))
		draw_colored_polygon(PackedVector2Array([Vector2(x-4,-9),Vector2(x+1,-30),Vector2(x+5,-10)]),Color("d79885"))
		draw_circle(Vector2(x+9,-5),4,Color("98515d"))
