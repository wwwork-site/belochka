extends Node2D

# Each finger owns one action. Sliding across the arrows changes direction.
const ACTIONS := [&"move_left", &"move_right", &"jump"]
const ARROWS := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP]
const Trails = preload("res://scripts/level/trails.gd")
var factor := 1.0
var fingers := {}
var tracking := {}
var centers: Array[Vector2] = []

func _ready() -> void:
	get_viewport().size_changed.connect(layout)
	layout()

func layout() -> void:
	clear()
	var size := get_viewport_rect().size
	factor = 1.17 if Trails.option("large") else 1.0
	modulate.a = 1.0 - .25 * mini(2,Trails.option("opacity"))
	var edge := maxf(size.x*.061,54)+Trails.option("inset")*42
	var x := edge+82*factor
	var y := size.y-103*factor-Trails.option("height")*32
	var jump := size.x-edge-100*factor
	if Trails.option("mirror"):
		jump = edge+100*factor
		x = size.x-x-174*factor
	centers = [Vector2(x,y),Vector2(x+174*factor,y),Vector2(jump,y-6)]
	queue_redraw()

func clear() -> void:
	for action in fingers.values():
		Input.action_release(action)
	fingers.clear()
	tracking.clear()
	queue_redraw()

func _exit_tree() -> void:
	clear()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		update_finger(event.index, event.position, event.pressed and not event.canceled)
		if fingers.has(event.index):
			tracking[event.index] = true
		else:
			tracking.erase(event.index)
	elif event is InputEventScreenDrag and tracking.has(event.index):
		update_finger(event.index, event.position, true)

func update_finger(id: int, point: Vector2, down: bool) -> void:
	var next := -1
	var distance := 115.0*factor
	if down:
		for i in centers.size():
			var d := point.distance_to(centers[i])
			if d < distance:
				distance = d
				next = i
	var previous: StringName = fingers.get(id, &"")
	if down and previous != &"":
		var old := ACTIONS.find(previous)
		var drift := point.distance_to(centers[old])
		if drift < (186.0 if old == 2 else 155.0)*factor and (next < 0 or drift < distance + 22.0):
			return
	if next >= 0 and previous == ACTIONS[next]:
		return
	fingers.erase(id)
	if previous != &"" and not fingers.values().has(previous):
		Input.action_release(previous)
	if next >= 0:
		var action: StringName = ACTIONS[next]
		if not fingers.values().has(action):
			Input.action_press(action)
		fingers[id] = action
	queue_redraw()

func _draw() -> void:
	for i in centers.size():
		var p := centers[i]
		var held := fingers.values().has(ACTIONS[i])
		var radius := (88.0 if i == 2 else 75.0)*factor
		var ink := Color("fff2c7")
		draw_circle(p+Vector2(0,6),radius,Color("15282859"))
		draw_circle(p,radius,Color("c47327ed") if held else Color("123931ba"))
		draw_arc(p,radius-9,PI*1.13,PI*1.82,32,Color("ffeac752"),3,true)
		draw_circle(p,radius,ink,false,5.0,true)
		var axis: Vector2 = ARROWS[i]
		var side := axis.orthogonal()*29
		draw_polyline(PackedVector2Array([p-axis*10+side,p+axis*21,p-axis*10-side]),ink,13,true)
		if i == 2:
			draw_line(p+axis*19,p-axis*34,ink,13,true)
