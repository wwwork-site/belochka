extends Node2D

const ARROW = preload("res://assets/grove/arrow.png")
const FACE = preload("res://assets/ui/Nunito.ttf")
var font := FontVariation.new()
var angles := {}
var springs := {}
const Prefs = preload("res://scripts/level/trails.gd")
@onready var hero: Squirrel = get_parent().get_node("Player")

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	font.base_font = FACE
	z_index = 1

var signs := [[Vector2(312,610),"БЕГ",18],[Vector2(1030,610),"ПРЫЖОК",16],[Vector2(4810,610),"ВВЕРХ",17],[Vector2(14410,570),"ДОМ",16]]
func _enter_tree() -> void:
	match get_parent().trail:
		1: signs = [[Vector2(650,620),"БЕГ",20],[Vector2(8060,600),"ГРИБ",18],[Vector2(9750,545),"ДОМ",18]]
		2: signs = [[Vector2(765,490),"ПАРИ",18],[Vector2(5120,530),"ПАРИ",18],[Vector2(10500,610),"ДОМ",18]]
		3: signs = [[Vector2(710,630),"БЕГ",18],[Vector2(9410,330),"ПАРИ",18],[Vector2(13550,440),"ДОМ",18]]
		4,5,6,7: signs = [[Vector2(660,600),["ВЕТЕР","КЛЮЧ","ЛЁД","ДУБ"][get_parent().trail-4],17]]

func _process(dt: float) -> void:
	if hero.locked: return
	var redraw := false
	var calm := Prefs.option("calm")!=0
	for item in signs:
		var at: Vector2 = item[0]
		var d := hero.position-at
		var target := 0. if calm or absf(d.y)>85 else (1.-smoothstep(10.,115.,absf(d.x)))*hero.velocity.x*.00016
		var angle := float(angles.get(at,0.))
		if is_zero_approx(angle) and is_zero_approx(target): continue
		var step := minf(dt,.033)
		var speed := float(springs.get(at,0.))+(155.*(target-angle)-12.*float(springs.get(at,0.)))*step
		springs[at] = speed
		angles[at] = angle+speed*step
		redraw = true
	if redraw: queue_redraw()

func _draw() -> void:
	for item in signs:
		var at: Vector2 = item[0]
		var caption := str(item[1])
		var width := 173. if caption.length()>=5 else 147.
		draw_set_transform(at,0,Vector2(1,.14))
		draw_circle(Vector2.ZERO,60,Color("32121957"),true,-1,true)
		draw_set_transform(at,-.028+float(angles.get(at,0.)))
		draw_texture_rect(ARROW,Rect2(-width*.5,-128,width,140),false)
		var point_size := 18 if caption.length()>=5 else 21
		var origin := Vector2(-width*.046-font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,point_size).x*.5,-64)
		draw_string_outline(font,origin+Vector2.DOWN,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,point_size,4,Color("321416"))
		draw_string(font,origin,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,point_size,Color("ffe7a1"))
		draw_set_transform(Vector2.ZERO)
	if get_parent().trail != 0:
		return
	# Marks carved into the first wall indicate a rebound, without a modal tutorial.
	for i in range(3):
		var at := Vector2(5296,480-i*32)
		draw_polyline(PackedVector2Array([at+Vector2(14,7),at,at+Vector2(14,-7)]),Color("c8c78b"),3.0,true)
