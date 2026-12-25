@tool
extends AnimatableBody2D
@export var travel: Vector2 = Vector2(230, 0)
@export var period: float = 3.2
@export var phase: float = 0.0
var origin: Vector2
var clock: float = 0.0

func _ready() -> void:
	origin = position
	clock = phase

func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint():
		return
	clock += dt
	position = origin + travel * (0.5 - cos(clock * TAU / period) * 0.5)

func _draw() -> void:
	draw_style_box(_style(Color("745e43"), Color("354b42")),Rect2(-80,0,160,34))
	draw_line(Vector2(-75,2),Vector2(75,2),Color("d0d895"),5.0,true)
	draw_line(Vector2(-76,9),Vector2(76,9),Color("87a567"),9.0,true)
	for x in [-55,55]:
		draw_line(Vector2(x,13),Vector2(x,35),Color("ccb885"),5,true)
		draw_line(Vector2(x+6,13),Vector2(x+6,35),Color("ccb885"),3,true)
	draw_line(Vector2(-37,25),Vector2(35,25),Color("a18a58"),2,true)

func _style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	return style
