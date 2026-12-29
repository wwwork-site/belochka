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
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	update_collision()
	queue_redraw()

func update_collision() -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	$Collision.shape = shape
	$Collision.position = size * 0.5

const MEADOW := preload("res://assets/grove/meadow.png")
const TINTS := [Color.WHITE,Color("ffcc97"),Color("c2f4ff"),Color("bba9ef"),Color("ffc578"),Color("95edcc"),Color("acdafe"),Color("efb0ee")]

func _draw() -> void:
	var tint := Color.WHITE
	if is_inside_tree() and get_parent() and get_parent().get_parent():
		var trail = get_parent().get_parent().get("trail")
		if trail is int and trail < TINTS.size():
			tint = TINTS[trail]
	# Preserve the moss line at y=0, regardless of the depth of the wall.
	if branch:
		draw_texture_rect_region(MEADOW,Rect2(-9,-14,size.x+18,size.y+42),Rect2(0,530,1774,357),tint)
		return
	var lip := minf(size.y*.41,55.)
	var edge := minf(size.x*.23,110.)
	var xs := [0.,edge,size.x-edge,size.x]
	var us := [0.,232.,1542.,1774.]
	var ys := [-lip,lip*.64,lip+minf(90.,(size.y-lip)*.42),size.y+3.]
	var vs := [0.,197.,328.,465.]
	for col in 3:
		for row in 3:
			var dst := Rect2(xs[col]-.5,ys[row]-.5,xs[col+1]-xs[col]+1.,ys[row+1]-ys[row]+1.)
			var src := Rect2(us[col],vs[row],us[col+1]-us[col],vs[row+1]-vs[row])
			draw_texture_rect_region(MEADOW,dst,src,tint)
	var shade := Color(.035,.025,.12,.70)
	var clear := Color(.035,.025,.12,0.)
	var corners := PackedVector2Array([Vector2(8,12),Vector2(size.x-8,12),Vector2(size.x-8,size.y-9),Vector2(8,size.y-9)])
	draw_polygon(corners,PackedColorArray([clear,clear,shade,shade]))
	if is_inside_tree() and get_parent() and get_parent().get_parent() and get_parent().get_parent().get("trail")==6:
		draw_line(Vector2(0,1),Vector2(size.x,1),Color("82b8db"),17,true)
		draw_line(Vector2(0,-4),Vector2(size.x,-4),Color("f2ffff"),12,true)
		for j in int(size.x/36):
			var at := Vector2(14+36*j,5)
			draw_colored_polygon(PackedVector2Array([at,at+Vector2(7,12+fposmod(j*53,24)),at+Vector2(14,0)]),Color("9ee9ff9f"))
