extends Node2D
# Small animated layer above the cached tree silhouettes, below the gameplay.
var clock := 0.0
var theme_id := 0

func _process(dt: float) -> void:
	clock += dt
	queue_redraw()

func _draw() -> void:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var left := view.position.x
	var width := view.size.x
	if theme_id == 2:
		var water := minf(665.0, view.end.y - 84.0)
		draw_rect(Rect2(left-4,water,width+8,550),Color("29667e"))
		draw_line(Vector2(left-4,water),Vector2(view.end.x+4,water),Color("89d6ce"),5,true)
		for i in range(32):
			var x := left + fposmod(i*193.0+clock*12-left*.9,width+150)-75
			var y := water+8+fmod(i*37,118)+sin(clock*1.8+i)*3
			draw_line(Vector2(x,y),Vector2(x+18+(i%4)*12,y),Color("71bbc3"),2,true)
	for i in range(26):
		var x := left+fposmod(i*149.3-clock*(8+i%4*2)-left*.15,width)
		var y := view.position.y+fposmod(i*73.7+clock*(3+i%3),view.size.y)
		var p := Vector2(x,y)
		if theme_id == 3:
			var glow := .5 + .5*sin(clock*1.9+i*3.6)
			p.x += 12*sin(clock+i)
			draw_circle(p,8+glow*6,Color(.72,1,.55,glow*.12))
			draw_circle(p,2.2,Color(.9,1,.6,.33+glow*.66))
		elif theme_id == 1 and i%2 == 0:
			var axis := Vector2.from_angle(clock*1.2+i)*8
			var side := axis.orthogonal()*.45
			draw_colored_polygon(PackedVector2Array([p-axis,p+side,p+axis,p-side]),Color(1,.71,.27,.48))
		else:
			draw_circle(p,1.2+(i%3)*.4,Color(.94,.91,.66,.14+sin(clock+i)*.08))
