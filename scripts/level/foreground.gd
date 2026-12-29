extends Node2D
const LEAVES = preload("res://assets/grove/fern.png")
const Trails = preload("res://scripts/level/trails.gd")
const TINTS := ["e0fff2","ffcca0","a0dfec","908dbc","ffad74","8ce6ca","b3deff","d795fa"]
var clock := 0.
func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
func _process(dt: float) -> void:
	if not Trails.option("calm"): clock += dt
	queue_redraw()

func _draw() -> void:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var calm := Trails.option("calm")!=0
	var shade := Color(TINTS[get_parent().trail])
	var layers := 1 if Trails.option("quality")==2 else 2
	for n in layers:
		var speed := .09 if n==0 else .32
		var w := 630. if n==0 else 850.
		var slide := 0. if calm else view.position.x*speed
		var first := floori((view.position.x+slide)/w)
		for i in range(first-1,first+ceili(view.size.x/w)+1):
			var drift := sin(clock*1.55+i)*3.
			var x := i*w-slide+drift-12
			var h := (113. if n==0 else 91.)+18.*sin(i*4.87+clock*.8)
			var hue := shade if n==0 else shade.darkened(.47)
			draw_texture_rect(LEAVES,Rect2(x,view.end.y-h,w+27.,w/3.),false,hue)
