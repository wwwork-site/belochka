extends Control

var fingers: Dictionary = {}
var actions := ["move_left", "move_right", "jump"]

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		clear_inputs()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		clear_inputs()

func clear_inputs() -> void:
	for action in fingers.values():
		Input.action_release(action)
	fingers.clear()
	queue_redraw()

func centers() -> Array[Vector2]:
	return [Vector2(95, size.y-95), Vector2(245, size.y-95), Vector2(size.x-105, size.y-105)]

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if not event.pressed:
			if fingers.has(event.index):
				var action: String = fingers[event.index]
				fingers.erase(event.index)
				if not fingers.values().has(action):
					Input.action_release(action)
				get_viewport().set_input_as_handled()
		else:
			var points := centers()
			for i in range(points.size()):
				if event.position.distance_to(points[i]) <= 70.0:
					fingers[event.index] = actions[i]
					Input.action_press(actions[i])
					get_viewport().set_input_as_handled()
					break
		queue_redraw()

func _draw() -> void:
	var points := centers()
	var labels := ["←", "→", "↑"]
	for i in range(points.size()):
		var p: Vector2 = points[i]
		draw_circle(p, 65, Color(0.20, 0.36, 0.27, 0.85) if fingers.values().has(actions[i]) else Color(0.08, 0.18, 0.16, 0.58))
		draw_arc(p, 65, 0, TAU, 48, Color(0.85, 0.91, 0.72, 0.8), 3, true)
		var font := ThemeDB.fallback_font
		var w := font.get_string_size(labels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x
		draw_string(font, p + Vector2(-w/2, 17), labels[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 48, Color.WHITE)
