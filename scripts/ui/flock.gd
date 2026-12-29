extends RefCounted
## Compact album portraits share their plumage palette with the live rigs.
const NAMES := ["Искорка","Капля","Малинка","Клёныш","Янтарь","Рябинка","Бирюза","Пенка","Лотос","Луна","Соня","Звёздочка","Огонёк","Корица","Персик","Ирис","Мята","Роса","Снежок","Иней","Вьюга","Рубин","Искра","Сердечко"]
const PLUMAGE := ["ffb42a","53c4fc","ff7389","ff763d","f1c937","cb5176","33c5bb","a5daff","ec8ace","a084f7","688bec","ffc657","ff9332","de8760","ffbc98","9685ff","4deca2","6ddbfa","e2f8ff","82bdfa","b5d5fe","ff4265","ffac29","ff86cd"]
const INK := Color("38213b")

static func paint(canvas: CanvasItem, at: Vector2, id: int, size: float, t: float, known := true) -> void:
	canvas.draw_set_transform(at,0,Vector2.ONE*size)
	var tint := Color(PLUMAGE[id]) if known else Color("55716f")
	var border := INK if known else Color("b9d6c8")
	var flap := sin(t*14+id)*4
	for side in [-1,1]:
		var wing := Vector2(side*18,flap)
		canvas.draw_circle(wing,8,border,true,-1,true)
		canvas.draw_circle(wing,6,tint.darkened(.16),true,-1,true)
	for j in (id%3)+1:
		var end := Vector2(-6+j*6,-22-3*cos(j*1.1))
		canvas.draw_line(Vector2(0,-12),end,border,6,true)
		canvas.draw_circle(end,3.4,border,true,-1,true)
		canvas.draw_line(Vector2(0,-12),end,tint,3,true)
	canvas.draw_circle(Vector2.ZERO,20,border,true,-1,true)
	if known:
		canvas.draw_circle(Vector2.ZERO,18,tint.darkened(.29),true,-1,true)
		canvas.draw_circle(Vector2(-.5,-1.5),16.6,tint,true,-1,true)
		canvas.draw_circle(Vector2(-4,-8),8,tint.lightened(.16),true,-1,true)
	else:
		canvas.draw_circle(Vector2.ZERO,17.6,tint,true,-1,true)
	if known:
		canvas.draw_circle(Vector2(0,7),10.4,Color("fff3d3"),true,-1,true)
		for side in [-1,1]:
			var eye := Vector2(7*side,-4)
			canvas.draw_circle(eye,3.8,INK,true,-1,true)
			canvas.draw_circle(eye-Vector2(1,1),1.4,Color.WHITE)
			canvas.draw_circle(Vector2(12*side,2),2.4,Color("f47873"))
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(-5,0),Vector2(5,0),Vector2(0,6)]),Color("e56124"))
	else:
		canvas.draw_arc(Vector2(0,-5),5,PI,TAU*1.2,18,border,3.4,true)
		canvas.draw_line(Vector2(2,-1),Vector2(0,4),border,3.4,true)
		canvas.draw_circle(Vector2(0,9),2,border)
	canvas.draw_set_transform(Vector2.ZERO)
