extends Node2D
const Trails = preload("res://scripts/level/trails.gd")
const VALLEY = preload("res://assets/grove/valley.png")
var grade := ShaderMaterial.new()
var elapsed := 0.0
var view := Rect2()
var trail: int
var contrast := -1

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	trail = get_parent().trail
	grade.shader = preload("res://assets/grove/day.gdshader")
	grade.set_shader_parameter("trail",trail)
	material = grade
	var sky := preload("res://scripts/level/atmosphere.gd").new()
	sky.theme_id = trail
	add_child(sky)

func _process(dt: float) -> void:
	var mode := Trails.option("contrast")
	if mode != contrast:
		contrast = mode
		grade.set_shader_parameter("focus_mode",mode == 1)
	var calm := Trails.option("calm") == 1
	if trail == 2 and not calm:
		elapsed += dt
		grade.set_shader_parameter("seconds",elapsed)
	var next := get_canvas_transform().affine_inverse() * get_viewport_rect()
	if next == view:
		return
	view = next
	var total := maxf(view.size.y*1.09,780.)
	var extent := view.size / Vector2(total*2,total)
	var x := view.position.x * (.034 if calm else .122) / (total*2)
	var y := clampf((view.get_center().y-155.)*.14/total,0.,1.-extent.y)
	grade.set_shader_parameter("extent",extent)
	grade.set_shader_parameter("shift",Vector2(x+.024,y))
	if trail == 2:
		grade.set_shader_parameter("river_y",(minf(665.,view.end.y-84.)-view.position.y)/view.size.y)
	queue_redraw()

func _draw() -> void:
	if view.has_area():
		draw_texture_rect(preload("res://assets/grove/seasons.png") if trail>=4 else VALLEY,view.grow(1.0),false)
