extends Camera2D
const Trails = preload("res://scripts/level/trails.gd")
@export var world_end: float = 15200.0
var player: Squirrel
var look_ahead := 90.0
var trauma := 0.0
var clock := 0.0
var intent := 1.0
var still := 0.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Squirrel
	position_smoothing_enabled = false
	if player != null:
		global_position = Vector2(get_viewport_rect().size.x*.5,player.global_position.y-140)

func _physics_process(dt: float) -> void:
	if player == null:
		return
	clock += dt
	var half := get_viewport_rect().size*.5 / zoom
	var calm := Trails.option("calm") != 0
	var velocity := player.velocity
	if absf(velocity.x) > 135.0 and player.input_lock <= 0.0:
		intent = signf(velocity.x)
		still = 0.0
	else:
		still += dt
	var forward := minf(half.x*.23,170.0) if not calm else 85.0
	var aim := lerpf(forward,46.0,smoothstep(.32,1.1,still))
	look_ahead = lerpf(look_ahead,intent*aim,1.0-exp(-3.7*dt))
	var target := player.global_position+Vector2(look_ahead,-140)
	# Expose landing ground while falling. Keep short hops in the dead zone.
	target.y += smoothstep(180,790,velocity.y) * (32.0 if calm else 81.0)
	target.y = clampf(target.y,200,480)
	global_position.x = clampf(lerpf(global_position.x,target.x,1.0-exp(-11.5*dt)),half.x,world_end-half.x)
	var dy := target.y - global_position.y
	var zone := 77.0 if calm else 52.0
	var damping := 4.0 if calm or dy < 0.0 else 6.7
	global_position.y += (dy-clampf(dy,-zone,zone*.65))*(1.0-exp(-damping*dt))
	trauma = maxf(0,trauma-dt*3.8)
	offset = Vector2.ZERO if calm else Vector2(sin(clock*63),cos(clock*79))*trauma*trauma*4.0

func shake(amount: float) -> void:
	trauma = minf(1.0,trauma+amount)
