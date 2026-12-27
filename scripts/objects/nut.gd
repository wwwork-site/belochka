extends Area2D
signal collected(at: Vector2)
const ART: Texture2D = preload("res://assets/sprites/nut.svg")
var clock: float = 0.0
var taken: bool = false

func _ready() -> void:
	clock = position.x * 0.017
	body_entered.connect(_on_body_entered)

func _process(dt: float) -> void:
	clock += dt
	var x := (get_global_transform_with_canvas() * Vector2.ZERO).x
	if x > -60 and x < get_viewport_rect().size.x + 60:
		queue_redraw()

func _draw() -> void:
	var bob: float = sin(clock * 3.0) * 5.0
	draw_circle(Vector2(0, bob), 24.0, Color(1.0, 0.77, 0.37, 0.07))
	draw_texture_rect(ART, Rect2(-15, -18 + bob, 30, 34), false)
	var sparkle: Vector2 = Vector2(cos(clock * 1.5) * 24.0, sin(clock * 1.5) * 22.0)
	draw_line(sparkle - Vector2(3, 0), sparkle + Vector2(3, 0), Color("ffe7a4"), 1.5, true)
	draw_line(sparkle - Vector2(0, 3), sparkle + Vector2(0, 3), Color("ffe7a4"), 1.5, true)

func _on_body_entered(body: Node2D) -> void:
	if taken or not body is Squirrel or (body as Squirrel).locked:
		return
	taken = true
	Audio.play_sfx("nut")
	collected.emit(global_position)
	set_deferred("monitoring", false)
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(self, "position:y", position.y - 42.0, 0.18)
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.18)
	tween.tween_property(self, "modulate:a", 0.0, 0.18)
	tween.chain().tween_callback(queue_free)
