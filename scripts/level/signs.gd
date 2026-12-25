extends Node2D

func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	for item in [[Vector2(290,610),"БЕГ",18],[Vector2(1030,610),"ПРЫЖОК",16],[Vector2(4810,610),"ВВЕРХ",17],[Vector2(14410,570),"ДОМ",16]]:
		var at: Vector2 = item[0]
		draw_line(at,at-Vector2(0,67),Color("635943"),8.0,true)
		var box := StyleBoxFlat.new()
		box.bg_color = Color("917b52")
		box.border_color = Color("434e3f")
		box.set_border_width_all(3)
		box.set_corner_radius_all(7)
		draw_style_box(box,Rect2(at-Vector2(49,91),Vector2(98,39)))
		var text_value: String = item[1]
		var font_size: int = item[2]
		var text_width: float = font.get_string_size(text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		draw_string(font,at+Vector2(-text_width*.5,-65),text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("ffe4a7"))
	# Marks carved into the first wall indicate a rebound, without a modal tutorial.
	for i in range(3):
		var at := Vector2(5296,480-i*32)
		draw_polyline(PackedVector2Array([at+Vector2(14,7),at,at+Vector2(14,-7)]),Color("c8c78b"),3.0,true)
