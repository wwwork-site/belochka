extends Node2D
const BEETLE: Texture2D = preload("res://assets/sprites/beetle.svg")
const FOX: Texture2D = preload("res://assets/sprites/fox.svg")

func _draw() -> void:
	var e: ForestEnemy = get_parent() as ForestEnemy
	var alert := e.player != null and not e.player.locked and absf(e.player.global_position.x-e.global_position.x) < 265
	draw_set_transform(Vector2(0,-2),0,Vector2(1,.16))
	draw_circle(Vector2.ZERO,44 if e.is_fox else 31,Color("26223970"))
	var bob: float = sin(e.clock * (20.0 if e.aggro else 11.0)) * 1.4
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(e.direction, 1.0))
	if e.is_fox:
		if e.stun_left > 0.0:
			draw_set_transform(Vector2(0, 0), sin(e.clock * 8.0) * 0.04, Vector2(e.direction * 1.08, 0.87))
			draw_texture_rect(FOX, Rect2(-68, -70, 122, 74), false)
		else:
			draw_texture_rect(FOX, Rect2(-68, -70 + bob, 122, 74), false)
		if e.aggro:
			draw_circle(Vector2(23,-81),16+sin(e.clock*12),Color("813439"))
			draw_line(Vector2(23,-89), Vector2(23,-79), Color("ffe0a0"), 3.0, true)
			draw_circle(Vector2(23,-73), 2, Color("ffe0a0"))
	else:
		var tilt := .07*sin(e.clock*10) if alert else 0.0
		draw_set_transform(Vector2(0,bob),tilt,Vector2(e.direction,1))
		draw_texture_rect(BEETLE, Rect2(-35,-42,75,48),false)
		if alert:
			for i in 2:
				var pt := Vector2(25+10*i,-43+4*sin(e.clock*8+i))
				draw_line(pt,pt+Vector2(i*5,-9),Color("47243b"),5,true)
				draw_line(pt,pt+Vector2(i*5,-9),Color("fff2a7"),2,true)
	draw_set_transform(Vector2.ZERO)
	if e.stun_left > 0.0:
		for i in range(3):
			var a: float = e.clock * 4.0 + i * TAU / 3.0
			var at: Vector2 = Vector2(cos(a)*27.0, -83.0 + sin(a)*6.0)
			var points := PackedVector2Array()
			for k in range(8):
				points.append(at + Vector2.from_angle(k * PI / 4.0) * (6.0 if k % 2 == 0 else 2.0))
			draw_colored_polygon(points, Color("ffe4a2"))
