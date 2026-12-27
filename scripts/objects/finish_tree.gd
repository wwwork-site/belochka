extends Node2D
signal reached
const TREE: Texture2D = preload("res://assets/sprites/tree.svg")
var triggered: bool = false
var clock: float = 0.0
var player: Squirrel

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Squirrel

func _process(dt: float) -> void:
	if player == null or absf(player.global_position.x - global_position.x) > get_viewport_rect().size.x + 360:
		return
	clock += dt
	queue_redraw()
	if not triggered and player != null and not player.locked and absf(player.global_position.x-global_position.x) < 65.0 and absf(player.global_position.y-global_position.y) < 90.0:
		triggered = true
		reached.emit()

func _draw() -> void:
	draw_texture_rect(TREE, Rect2(-308,-790,620,800), false)
	var hole := Vector2(0,-108)
	for i in range(5):
		var a: float = clock * 0.45 + i * TAU/5.0
		var at: Vector2 = hole+Vector2(cos(a)*43,sin(a)*58)
		draw_circle(at,2.3,Color(1,0.86,0.53,0.55+sin(clock*3+i)*0.25))
