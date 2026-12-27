extends Node2D

func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	var signs := [[Vector2(290,610),"БЕГ",18],[Vector2(1030,610),"ПРЫЖОК",16],[Vector2(4810,610),"ВВЕРХ",17],[Vector2(14410,570),"ДОМ",16]]
	match get_parent().trail:
		1: signs = [[Vector2(650,620),"БЕГ",20],[Vector2(8060,600),"ГРИБ",18],[Vector2(9750,545),"ДОМ",18]]
		2: signs = [[Vector2(765,490),"ПАРИ",18],[Vector2(5120,530),"ПАРИ",18],[Vector2(10500,610),"ДОМ",18]]
		3: signs = [[Vector2(710,630),"БЕГ",18],[Vector2(9410,330),"ПАРИ",18],[Vector2(13550,440),"ДОМ",18]]
	for item in signs:
		var at: Vector2 = item[0]
		draw_line(at,at-Vector2(0,67),Color("635943"),8.0,true)
		var box := StyleBoxFlat.new()
		box.bg_color = Color("795b3e")
		box.border_color = Color("434e3f")
		box.set_border_width_all(3)
		box.set_corner_radius_all(7)
		draw_style_box(box,Rect2(at-Vector2(49,91),Vector2(98,39)))
		draw_line(at+Vector2(-41,-87),at+Vector2(41,-87),Color("c89c69"),1.5,true)
		var text_value: String = item[1]
		var font_size: int = item[2]
		var text_width: float = font.get_string_size(text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		draw_string(font,at+Vector2(-text_width*.5,-65),text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("ffedbd"))
	if get_parent().trail != 0:
		return
	# Marks carved into the first wall indicate a rebound, without a modal tutorial.
	for i in range(3):
		var at := Vector2(5296,480-i*32)
		draw_polyline(PackedVector2Array([at+Vector2(14,7),at,at+Vector2(14,-7)]),Color("c8c78b"),3.0,true)
