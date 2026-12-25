extends Node2D
var clock: float = 0.0

func _process(dt: float) -> void:
	clock += dt
	queue_redraw()

func oval(at: Vector2, radius: Vector2, tint: Color) -> void:
	draw_set_transform(at,0,radius)
	draw_circle(Vector2.ZERO,1,tint)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	for surface in get_parent().get_node("Terrain").get_children():
		if surface.size.x < 350 or surface.branch:
			continue
		var at: Vector2 = surface.position+Vector2(surface.size.x*.30,0)
		var sway: float = sin(clock*1.4+at.x)*2
		# Soft, low shrubs stay behind the collision silhouette.
		for i in range(4):
			var v: Vector2 = at+Vector2(i*22-35,-10)
			oval(v+Vector2(sway,-8-absf(sin(i*2))*10),Vector2(29,25),Color("385e47"))
			oval(v+Vector2(sway,-15-absf(sin(i*2))*10),Vector2(24,17),Color("638453"))
			var leaf: Vector2 = v+Vector2(0,-22)
			draw_colored_polygon(PackedVector2Array([leaf,leaf+Vector2(9,-10),leaf+Vector2(12,-5)]),Color("91a767"))
		var stone: Vector2 = surface.position+Vector2(surface.size.x*.72,0)
		draw_colored_polygon(PackedVector2Array([stone+Vector2(-37,0),stone+Vector2(-28,-24),stone+Vector2(-6,-35),stone+Vector2(21,-28),stone+Vector2(35,0)]),Color("566856"))
		draw_colored_polygon(PackedVector2Array([stone+Vector2(-28,-24),stone+Vector2(-6,-35),stone+Vector2(21,-28),stone+Vector2(5,-16)]),Color("8c9871"))
		draw_line(stone+Vector2(4,-15),stone+Vector2(15,-4),Color("738467"),2,true)
