extends Node2D
const LEAVES := preload("res://assets/grove/home.png")
const Trails = preload("res://scripts/level/trails.gd")
const TINTS := [Color("427379"),Color("995565"),Color("376d8f"),Color("303369")]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func _process(_dt: float) -> void:
	queue_redraw()

func _draw() -> void:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var slide := 0. if Trails.option("calm") else view.position.x*.16
	var first := floori((view.position.x+slide)/545.)
	for i in range(first-1,first+ceili(view.size.x/545.)+1):
		var x := i*545.-slide
		var scale_x := .35 + .13*sin(i*73.)
		var h := 36.+20.*cos(i*3.79)
		draw_texture_rect_region(LEAVES,Rect2(x,view.end.y-h,1216*scale_x,75.),Rect2(0,0,1216,210),TINTS[get_parent().trail])
