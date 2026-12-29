extends Node2D
# Character review at large scale, independent of collisions and the game camera.
const TITLES = ["Жук","Лиса","Оса","Паук","Ёж","Крот","Сова","Лягушка"]
const FONT = preload("res://assets/ui/Nunito.ttf")
func _ready() -> void:
	for id in 8:
		var e := preload("res://scenes/enemies/Beetle.tscn").instantiate() as ForestEnemy
		e.is_fox = id==1
		e.species = id
		e.position = Vector2(160+320*(id%4),300+304*(id/4))
		e.start_direction = 1. if id%2==0 else -1.
		e.scale = Vector2.ONE*(1.97 if id==1 else 2.92)
		add_child(e)
		e.set_physics_process(false)
		e.direction = e.start_direction

func _process(dt: float) -> void:
	for e in get_children():
		e.clock += dt
		e.aggro = fmod(e.clock,4.)>2.

func _draw() -> void:
	draw_rect(Rect2(-1800,-2000,5000,5000),Color("102e2c"))
	draw_string(FONT,Vector2(0,62),"Белочка    •    Обитатели леса",HORIZONTAL_ALIGNMENT_CENTER,1280,40,Color("ffdf93"))
	for i in 8:
		var corner := Vector2(10+320*(i%4),87+304*(i/4))
		var card := StyleBoxFlat.new()
		card.bg_color = Color(["9dbfa1","abceb8","97c7ca","d6b69b"][i%4])
		card.set_corner_radius_all(32)
		draw_style_box(card,Rect2(corner,Vector2(300,283)))
		draw_string(FONT,corner+Vector2(0,259),TITLES[i],HORIZONTAL_ALIGNMENT_CENTER,300,31,Color("132e33"))
