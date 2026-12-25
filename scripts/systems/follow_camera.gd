extends Camera2D
@export var world_end: float = 15200.0
var player: Squirrel
var look_ahead: float = 90.0
var trauma: float = 0.0
var clock: float = 0.0

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Squirrel
	position_smoothing_enabled = false
	if player != null:
		global_position = Vector2(640,player.global_position.y-140)

func _physics_process(dt: float) -> void:
	if player == null:
		return
	clock += dt
	var half: Vector2 = get_viewport_rect().size*.5
	var ahead_target: float = player.facing * 115.0 if absf(player.velocity.x) > 40.0 else look_ahead
	look_ahead = lerpf(look_ahead,ahead_target,1.0-exp(-5.0*dt))
	var target: Vector2 = player.global_position+Vector2(look_ahead,-140)
	target.x = clampf(target.x,half.x,world_end-half.x)
	target.y = clampf(target.y,200,480)
	global_position.x = lerpf(global_position.x,target.x,1.0-exp(-10.5*dt))
	if absf(target.y-global_position.y) > 26.0:
		global_position.y = lerpf(global_position.y,target.y,1.0-exp(-3.8*dt))
	trauma = maxf(0,trauma-dt*2.8)
	offset = Vector2(sin(clock*83),cos(clock*97))*trauma*trauma*5.0

func shake(amount: float) -> void:
	trauma = minf(1.0,trauma+amount)
