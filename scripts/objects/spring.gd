extends Node2D
# A grounded step on the cap launches the squirrel without another button.
@onready var player: Squirrel = get_tree().get_first_node_in_group("player")
var recoil := 0.0

func _physics_process(dt: float) -> void:
	if recoil > 0.0:
		recoil = maxf(0.0, recoil - dt * 3.6)
		queue_redraw()
		return
	if player == null or player.locked or not player.is_on_floor():
		return
	var feet := player.global_position - global_position
	if absf(feet.x) > 58.0 or absf(feet.y) > 6.0:
		return
	recoil = 1.0
	player.spring_jump()

func _draw() -> void:
	var h := 1.0 - sin(recoil * TAU) * recoil * 0.45
	draw_set_transform(Vector2.ZERO,0,Vector2(1,h))
	draw_line(Vector2(0,6), Vector2(0,-17),Color("643c34"),46,true)
	draw_line(Vector2(0,5), Vector2(0,-17),Color("ffe0aa"),35,true)
	for i in range(2):
		var edge := PackedVector2Array()
		for j in range(17):
			var angle := PI * j / 16.0
			edge.append(Vector2((65-i*5)*cos(angle),-5-i*4-(34-i*8)*sin(angle)))
		draw_colored_polygon(edge,Color("622e30") if i==0 else Color("ec6446"))
	for x in [-45,-29,29,45]:
		draw_circle(Vector2(x,-16 if absi(x)>40 else -24),4.0,Color("ffe6ae"),true,-1,true)
	draw_polyline(PackedVector2Array([Vector2(-11,-16),Vector2(0,-26),Vector2(11,-16)]),Color("fff4c5"),5,true)
