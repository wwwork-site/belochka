extends Node2D
var lit := false

func light() -> void:
	lit = true
	queue_redraw()

func _draw() -> void:
	var p := Vector2(0,-102)
	draw_line(Vector2.ZERO,p,Color("563b32"),9,true)
	draw_line(Vector2(-2,0),p,Color("bd8a50"),3,true)
	if lit:
		for r in [70,48,32]:
			draw_circle(p,r,Color(1,.84,.34,.13))
	var frame := StyleBoxFlat.new()
	frame.set_corner_radius_all(9)
	frame.set_border_width_all(5)
	frame.border_color = Color("50322f")
	frame.bg_color = Color("ffdf68") if lit else Color("51726a")
	draw_style_box(frame,Rect2(p-Vector2(19,24),Vector2(38,48)))
	draw_colored_polygon(PackedVector2Array([p+Vector2(-28,-21),p+Vector2(0,-44),p+Vector2(28,-21)]),Color("ac533a"))
	draw_circle(p,8,Color("fffbd0") if lit else Color("b2d6ba"))
