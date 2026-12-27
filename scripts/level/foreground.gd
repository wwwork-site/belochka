extends Node2D
var camera: Camera2D

func _process(_dt: float) -> void:
	camera = get_viewport().get_camera_2d()
	queue_redraw()

func _draw() -> void:
	if camera == null:
		return
	var center: Vector2 = camera.get_screen_center_position()
	var view: Vector2 = get_viewport_rect().size
	var left: float = center.x-view.x*.5
	var bottom: float = center.y+view.y*.5
	var first: int = int(floor((left+center.x*.08)/480.0))
	for i in range(first-1,first+ceili(view.x/480.0)+1):
		var x: float = i*480.0 - center.x*.08
		for k in range(5):
			var base: Vector2 = Vector2(x+k*27,bottom+20)
			var tip: Vector2 = base+Vector2(-40+k*15,-28-absf(sin(i+k))*18)
			draw_colored_polygon(PackedVector2Array([base-Vector2(9,0),tip,base+Vector2(9,0)]),Color("193d3d"))
