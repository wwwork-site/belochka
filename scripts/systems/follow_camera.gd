extends Camera2D
const Trails = preload("res://scripts/level/trails.gd")
@export var world_end: float = 15200.0
var player: Squirrel
var look_ahead := 90.0
var trauma := 0.0
var clock := 0.0
var intent := 1.0
var still := 0.0
# World Y grows downwards. Reserve the lowest landing and a strip below its edge.
var floor_y := 0.0
var view_height := 780.0
var bottom := 830.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Squirrel
	position_smoothing_enabled = false
	var level := get_parent()
	for tile in level.get_node("Terrain").get_children():
		floor_y = maxf(floor_y,tile.position.y)
	for platform in level.get_node("Platforms").get_children():
		floor_y = maxf(floor_y,platform.position.y+maxf(platform.travel.y,0))
	if player != null:
		global_position = player.global_position + Vector2(90,-140)
		frame_landings(0.0, Trails.option("calm") != 0)
		global_position.x = get_viewport_rect().size.x*.5/zoom.x

func frame_landings(dt: float, calm: bool) -> void:
	var screen_h := get_viewport_rect().size.y
	if screen_h <= 0: return
	var feet := player.global_position.y
	var rise := maxf(0.0,-player.velocity.y)
	# Look ahead by the remaining ballistic rise, capped to avoid abrupt changes.
	var predicted := feet-minf(145.0,rise*rise/(2.0*player.gravity))
	var lower_bound := floor_y+155.0
	var aim_bottom := lower_bound + 128.0*smoothstep(225,435,feet)
	var base := maxf(780.0,screen_h)
	var desired := maxf(base,lower_bound-predicted+210.0)
	if calm:
		# Steady composition even when hopping repeatedly between high branches.
		desired = maxf(base,1060.0)
		aim_bottom = lower_bound+168.0
	var rate := 7.0 if desired>view_height else 2.2
	view_height = desired if dt == 0 else lerpf(view_height,desired,1.0-exp(-rate*dt))
	view_height = maxf(view_height,maxf(base,lower_bound-feet+158.0))
	bottom = aim_bottom if dt == 0 else lerpf(bottom,aim_bottom,1.0-exp(-4.2*dt))
	bottom = clampf(bottom,lower_bound,feet+view_height-158.0)
	zoom = Vector2.ONE * (screen_h/view_height)
	global_position.y = bottom-view_height*.5

func _physics_process(dt: float) -> void:
	if player == null:
		return
	clock += dt
	var calm := Trails.option("calm") != 0
	frame_landings(dt,calm)
	var half := get_viewport_rect().size*.5 / zoom
	var velocity := player.velocity
	if absf(velocity.x) > 135.0 and player.input_lock <= 0.0:
		intent = signf(velocity.x)
		still = 0.0
	else:
		still += dt
	var forward := minf(half.x*.28,140.0+absf(velocity.x)*.14) if not calm else 85.0
	var aim := lerpf(forward,46.0,smoothstep(.32,1.1,still))
	look_ahead = lerpf(look_ahead,intent*aim,1.0-exp(-3.7*dt))
	var aim_x := player.global_position.x + look_ahead
	global_position.x = clampf(lerpf(global_position.x,aim_x,1.0-exp(-11.5*dt)),half.x,world_end-half.x)
	trauma = maxf(0,trauma-dt*3.8)
	offset = Vector2.ZERO if calm or Trails.option("shake") else Vector2(sin(clock*63),cos(clock*79))*trauma*trauma*4.0

func shake(amount: float) -> void:
	trauma = minf(1.0,trauma+amount)
