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
	var count := maxi(1,roundi(width/25.0))
	var gap := width/count
	var path := PackedVector2Array([Vector2(0,0)])
	for i in count:
		path.append(Vector2((i+.5)*gap,-32))
		path.append(Vector2((i+1)*gap,-5))
	draw_polyline(path,Color("34152b"),12,true)
	draw_polyline(path,Color("fff5cb"),8,true)
	for i in count:
		var x := gap*(i+.5)
		draw_colored_polygon(PackedVector2Array([Vector2(x-gap*.55,0),Vector2(x,-32),Vector2(x+gap*.55,0)]),Color("4c182d"))
		draw_colored_polygon(PackedVector2Array([Vector2(x-gap*.28,-3),Vector2(x,-23),Vector2(x+gap*.28,-3)]),Color("ff4556"))
	draw_line(Vector2(-1,0),Vector2(width+1,0),Color("421830"),5,true)
