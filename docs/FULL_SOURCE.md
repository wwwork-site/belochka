# Полные актуальные исходники ACORN RUSH

Каждый раздел — полный файл. Путь заголовка показывает, куда его помещать относительно `project.godot`. Сцены и скрипты уже присутствуют в проекте; копировать их вручную для запуска не нужно. SVG и WAV поставлены отдельно в `assets/`.

## `project.godot`

```ini
; Acorn Rush — Godot 4.4+
config_version=5
[application]
config/name="Acorn Rush"
run/main_scene="res://scenes/level/Level.tscn"
config/features=PackedStringArray("4.4", "GL Compatibility")
config/icon="res://assets/sprites/nut.svg"
[autoload]
Audio="*res://scripts/systems/audio.gd"
[display]
window/size/viewport_width=1280
window/size/viewport_height=720
window/size/window_width_override=1920
window/size/window_height_override=1080
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"
[rendering]
renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
environment/defaults/default_clear_color=Color(0.07, 0.17, 0.19, 1)
textures/default_filters/use_nearest_mipmap_filter=false
[physics]
common/physics_ticks_per_second=120
[debug]
gdscript/warnings/untyped_declaration=0
```

## `export_presets.cfg`

```ini
[preset.0]
name="Windows Desktop"
platform="Windows Desktop"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter="tests/*,docs/*"
export_path="../Builds/Windows/AcornRush.exe"
encryption_include_filters=""
encryption_exclude_filters=""
encrypt_pck=false
encrypt_directory=false
script_export_mode=2
[preset.0.options]
custom_template/debug=""
custom_template/release=""
debug/export_console_wrapper=0
binary_format/embed_pck=true
texture_format/bptc=false
texture_format/s3tc=true
texture_format/etc2=false
binary_format/architecture="x86_64"
application/modify_resources=false
codesign/enable=false
[preset.1]
name="Linux"
platform="Linux"
runnable=true
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter="tests/*,docs/*"
export_path="../Builds/Linux/AcornRush.x86_64"
encryption_include_filters=""
encryption_exclude_filters=""
encrypt_pck=false
encrypt_directory=false
script_export_mode=2
[preset.1.options]
custom_template/debug=""
custom_template/release=""
debug/export_console_wrapper=0
binary_format/embed_pck=true
binary_format/architecture="x86_64"
texture_format/s3tc_bptc=true
texture_format/etc2_astc=false
```

## `scripts/enemies/enemy.gd`

```gdscript
class_name ForestEnemy
extends CharacterBody2D

signal impact(at: Vector2, kind: String)
@export var is_fox: bool = false
@export var patrol_width: float = 220.0
@export var start_direction: float = -1.0
var direction: float = -1.0
var home_x: float = 0.0
var stun_left: float = 0.0
var defeated: bool = false
var clock: float = 0.0
var turn_cooldown: float = 0.0
var aggro: bool = false
var player: Squirrel
@onready var art: Node2D = $Visual

func _ready() -> void:
	home_x = position.x
	direction = start_direction
	player = get_tree().get_first_node_in_group("player") as Squirrel
	floor_snap_length = 7.0

func _physics_process(dt: float) -> void:
	clock += dt
	if defeated:
		return
	stun_left = maxf(0.0, stun_left - dt)
	turn_cooldown = maxf(0.0, turn_cooldown - dt)
	velocity.y = minf(velocity.y + 1800.0 * dt, 900.0)
	aggro = false
	if player != null and is_fox and stun_left <= 0.0 and not player.locked:
		var difference: Vector2 = player.global_position - global_position
		if absf(difference.x) < 330.0 and absf(difference.y) < 75.0:
			var sight := PhysicsRayQueryParameters2D.create(global_position + Vector2(0,-35), player.global_position + Vector2(0,-30), 1)
			if get_world_2d().direct_space_state.intersect_ray(sight).is_empty():
				aggro = true
				if absf(difference.x) > 18.0 and turn_cooldown <= 0.0:
					direction = signf(difference.x)
	var probe := PhysicsRayQueryParameters2D.create(global_position + Vector2(direction * (50.0 if is_fox else 35.0), -12), global_position + Vector2(direction * (50.0 if is_fox else 35.0), 40), 1)
	var edge: bool = is_on_floor() and get_world_2d().direct_space_state.intersect_ray(probe).is_empty()
	var limit_reached: bool = (position.x > home_x + patrol_width * 0.5 and direction > 0.0) or (position.x < home_x - patrol_width * 0.5 and direction < 0.0)
	if (edge or is_on_wall() or limit_reached) and turn_cooldown <= 0.0:
		direction *= -1.0
		turn_cooldown = 0.25
	var speed: float = 170.0 if aggro else (83.0 if is_fox else 58.0)
	velocity.x = direction * speed if stun_left <= 0.0 else 0.0
	move_and_slide()
	if player != null and not player.locked:
		check_player()
	art.queue_redraw()

func check_player() -> void:
	if defeated or stun_left > 0.0:
		return
	var dx: float = absf(player.global_position.x - global_position.x)
	var top: float = global_position.y - (54.0 if is_fox else 34.0)
	var feet: float = player.global_position.y
	var width: float = 49.0 if is_fox else 35.0
	if dx > width:
		return
	# Feet must cross the top while descending; side hits never count as stomps.
	if player.velocity.y > 70.0 and player.previous_feet <= top + 14.0 and feet >= top - 5.0 and feet < top + 27.0:
		player.global_position.y = top - 2.0
		player.bounce()
		if is_fox:
			stun_left = 2.0
			Audio.play_sfx("stun")
			impact.emit(global_position + Vector2(0,-40), "stun")
		else:
			defeated = true
			Audio.play_sfx("stomp")
			impact.emit(global_position + Vector2(0,-15), "stomp")
			var tween: Tween = create_tween()
			tween.tween_property(art, "scale", Vector2(1.35, 0.18), 0.10)
			tween.tween_interval(0.12)
			tween.tween_property(art, "modulate:a", 0.0, 0.16)
			tween.tween_callback(queue_free)
	elif feet > top + 9.0 and feet - 66.0 < global_position.y - 6.0:
		player.hurt(global_position.x)
```

## `scripts/enemies/enemy_visual.gd`

```gdscript
extends Node2D
const BEETLE: Texture2D = preload("res://assets/sprites/beetle.svg")
const FOX: Texture2D = preload("res://assets/sprites/fox.svg")

func _draw() -> void:
	var e: ForestEnemy = get_parent() as ForestEnemy
	var bob: float = sin(e.clock * (20.0 if e.aggro else 11.0)) * 1.4
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(e.direction, 1.0))
	if e.is_fox:
		if e.stun_left > 0.0:
			draw_set_transform(Vector2(0, 0), sin(e.clock * 8.0) * 0.04, Vector2(e.direction * 1.08, 0.87))
			draw_texture_rect(FOX, Rect2(-68, -70, 122, 74), false)
		else:
			draw_texture_rect(FOX, Rect2(-68, -70 + bob, 122, 74), false)
		if e.aggro:
			draw_line(Vector2(23,-89), Vector2(23,-79), Color("ffe0a0"), 3.0, true)
			draw_circle(Vector2(23,-73), 2, Color("ffe0a0"))
	else:
		draw_texture_rect(BEETLE, Rect2(-35,-42 + bob, 75,48), false)
	draw_set_transform(Vector2.ZERO)
	if e.stun_left > 0.0:
		for i in range(3):
			var a: float = e.clock * 4.0 + i * TAU / 3.0
			var at: Vector2 = Vector2(cos(a)*27.0, -83.0 + sin(a)*6.0)
			var points := PackedVector2Array()
			for k in range(8):
				points.append(at + Vector2.from_angle(k * PI / 4.0) * (6.0 if k % 2 == 0 else 2.0))
			draw_colored_polygon(points, Color("ffe4a2"))
```

## `scripts/level/decoration.gd`

```gdscript
extends Node2D
var clock: float = 0.0

func _process(dt: float) -> void:
	clock += dt
	queue_redraw()

func oval(at: Vector2, radius: Vector2, tint: Color) -> void:
	draw_set_transform(at,0,radius)
	draw_circle(Vector2.ZERO,1,tint)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	for surface in get_parent().get_node("Terrain").get_children():
		if surface.size.x < 350 or surface.branch:
			continue
		var at: Vector2 = surface.position+Vector2(surface.size.x*.30,0)
		var sway: float = sin(clock*1.4+at.x)*2
		# Soft, low shrubs stay behind the collision silhouette.
		for i in range(4):
			var v: Vector2 = at+Vector2(i*22-35,-10)
			oval(v+Vector2(sway,-8-absf(sin(i*2))*10),Vector2(29,25),Color("385e47"))
			oval(v+Vector2(sway,-15-absf(sin(i*2))*10),Vector2(24,17),Color("638453"))
			var leaf: Vector2 = v+Vector2(0,-22)
			draw_colored_polygon(PackedVector2Array([leaf,leaf+Vector2(9,-10),leaf+Vector2(12,-5)]),Color("91a767"))
		var stone: Vector2 = surface.position+Vector2(surface.size.x*.72,0)
		draw_colored_polygon(PackedVector2Array([stone+Vector2(-37,0),stone+Vector2(-28,-24),stone+Vector2(-6,-35),stone+Vector2(21,-28),stone+Vector2(35,0)]),Color("566856"))
		draw_colored_polygon(PackedVector2Array([stone+Vector2(-28,-24),stone+Vector2(-6,-35),stone+Vector2(21,-28),stone+Vector2(5,-16)]),Color("8c9871"))
		draw_line(stone+Vector2(4,-15),stone+Vector2(15,-4),Color("738467"),2,true)
```

## `scripts/level/foreground.gd`

```gdscript
extends Node2D
var camera: Camera2D

func _process(_dt: float) -> void:
	camera = get_viewport().get_camera_2d()
	queue_redraw()

func _draw() -> void:
	if camera == null:
		return
	var center: Vector2 = camera.get_screen_center_position()
	var view: Vector2 = get_viewport_rect().size
	var left: float = center.x-view.x*.5
	var bottom: float = center.y+view.y*.5
	var first: int = int(floor(left/480.0))
	for i in range(first-1,first+5):
		var x: float = i*480.0 - center.x*.08
		for k in range(5):
			var base: Vector2 = Vector2(x+k*27,bottom+20)
			var tip: Vector2 = base+Vector2(-40+k*15,-28-absf(sin(i+k))*18)
			draw_colored_polygon(PackedVector2Array([base-Vector2(9,0),tip,base+Vector2(9,0)]),Color("193d3d"))
```

## `scripts/level/forest.gd`

```gdscript
extends Node2D
var camera: Camera2D
var clock: float = 0.0
var rng := RandomNumberGenerator.new()

func _process(dt: float) -> void:
	clock += dt
	if camera == null:
		camera = get_viewport().get_camera_2d()
	queue_redraw()

func ellipse(at: Vector2, radius: Vector2, color: Color) -> void:
	draw_set_transform(at,0.0,radius)
	draw_circle(Vector2.ZERO,1.0,color)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if camera == null:
		return
	var center: Vector2 = camera.get_screen_center_position()
	var view: Vector2 = get_viewport_rect().size
	var left: float = center.x-view.x*0.5
	var top: float = center.y-view.y*0.5
	var warmth: float = smoothstep(11000.0,15000.0,center.x)
	# World-anchored geometry transformed by camera position gives stable parallax.
	draw_polygon(PackedVector2Array([Vector2(left-20,top),Vector2(left+view.x+20,top),Vector2(left+view.x+20,top+view.y),Vector2(left-20,top+view.y)]),PackedColorArray([Color("163c40"),Color("163c40"),Color("719079").lerp(Color("a5a476"),warmth),Color("719079").lerp(Color("a5a476"),warmth)]))
	ellipse(Vector2(left+view.x*.72-center.x*.025,top+175),Vector2(125,125),Color(0.91,0.88,0.62,0.07))
	ellipse(Vector2(left+view.x*.72-center.x*.025,top+175),Vector2(90,90),Color(0.97,0.91,0.66,0.06))
	for layer in range(3):
		var factor: float = [0.13,0.29,0.50][layer]
		var spacing: float = [230.0,300.0,410.0][layer]
		var first: int = int(floor((left-center.x*(1.0-factor))/spacing))-2
		for j in range(first,first+12):
			rng.seed = absi(j*913+layer*713)+17
			var x: float = j*spacing+center.x*(1.0-factor)+rng.randf_range(-55,55)
			var base_y: float = 760.0 + center.y*(1.0-factor)*0.22
			var width: float = rng.randf_range(35,68)*(0.7+layer*.25)
			var crown: float = top + rng.randf_range(-160,100) - layer*12
			var tint: Color = [Color("3e6961"),Color("305951"),Color("224a46")][layer]
			var trunk := PackedVector2Array([Vector2(x-width*.75,base_y),Vector2(x-width*.45,crown),Vector2(x+width*.35,crown-18),Vector2(x+width*.65,base_y)])
			draw_colored_polygon(trunk,tint)
			draw_line(Vector2(x+width*.2,base_y),Vector2(x,crown),tint.lightened(0.055),width*.19,true)
			var branch_y: float = crown + rng.randf_range(120,230)
			draw_polyline(PackedVector2Array([Vector2(x,branch_y+70),Vector2(x-90,branch_y),Vector2(x-130,branch_y-70)]),tint,width*.30,true)
			draw_polyline(PackedVector2Array([Vector2(x+12,branch_y+10),Vector2(x+110,branch_y-80),Vector2(x+150,branch_y-90)]),tint,width*.24,true)
			for k in range(4):
				ellipse(Vector2(x+(k-1.5)*82,crown+sin(k*3.0)*27),Vector2(110,75),tint)
	# Long translucent shafts leave foreground collision edges untouched.
	for i in range(3):
		var x: float = left+180+i*460-center.x*.025
		draw_colored_polygon(PackedVector2Array([Vector2(x,top),Vector2(x+65,top),Vector2(x-150,top+view.y),Vector2(x-300,top+view.y)]),Color(1,.91,.60,.022))
	for i in range(30):
		var x: float = left+fposmod(i*149.3-clock*(8+i%4*2)-center.x*.15,view.x)
		var y: float = top+fposmod(i*73.7+clock*(3+i%3),view.y)
		draw_circle(Vector2(x,y),1.2+(i%3)*.4,Color(.94,.91,.66,.14+sin(clock+i)*.08))
```

## `scripts/level/level.gd`

```gdscript
extends Node2D
const TOTAL_NUTS: int = 20
static var skip_title: bool = false
var nuts: int = 0
var finishing: bool = false
@onready var player: Squirrel = $Player
@onready var hud: CanvasLayer = $HUD
@onready var effects: Node2D = $Effects
@onready var camera: Camera2D = $Camera

func _enter_tree() -> void:
	var bindings: Dictionary = {"move_left":KEY_LEFT,"move_right":KEY_RIGHT,"jump":KEY_SPACE,"pause":KEY_ESCAPE,"mute":KEY_M,"fullscreen":KEY_F11}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode = bindings[action]
			InputMap.action_add_event(action,key)

func _ready() -> void:
	player.health_changed.connect(hud.set_health)
	player.feedback.connect(on_feedback)
	player.died.connect(on_death)
	hud.start_requested.connect(begin)
	hud.restart_requested.connect(restart)
	for nut in $Nuts.get_children():
		nut.collected.connect(on_nut)
	for enemy in $Enemies.get_children():
		enemy.impact.connect(on_feedback)
	$FinishTree.reached.connect(finish)
	assert($Nuts.get_child_count() == TOTAL_NUTS,"Level must contain exactly 20 nuts")
	player.locked = true
	if skip_title:
		hud.on_primary()

func begin() -> void:
	player.locked = false

func on_nut(at: Vector2) -> void:
	nuts += 1
	hud.set_nuts(nuts)
	effects.burst(at,"nut")

func on_feedback(at: Vector2, kind: String) -> void:
	effects.burst(at,kind)
	if kind == "hurt":
		camera.shake(.7)
	elif kind in ["stomp","stun"]:
		camera.shake(.3)

func on_death() -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(player,"rotation",-1.0,.35)
	tween.tween_property(player,"position:y",player.position.y-55,.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hud.death_fade()
	await get_tree().create_timer(.8).timeout
	restart()

func restart() -> void:
	get_tree().paused = false
	skip_title = true
	get_tree().reload_current_scene()

func finish() -> void:
	if finishing or player.dead:
		return
	finishing = true
	player.locked = true
	player.velocity = Vector2.ZERO
	player.state = "victory"
	player.facing = 1.0
	player.art.modulate.a = 1.0
	hud.pause_button.hide()
	hud.active = false
	var hole: Vector2 = $FinishTree.global_position+Vector2(0,-64)
	var tween := create_tween()
	tween.tween_property(player,"position",hole+Vector2(-48,54),.25).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(.20)
	tween.tween_callback(func() -> void: Audio.play_sfx("finish"); effects.burst(hole,"nut"))
	tween.tween_property(player,"position",hole+Vector2(-12,-28),.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(player,"position",hole,.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(player,"scale",Vector2(.25,.25),.20)
	tween.parallel().tween_property(player,"modulate:a",0.0,.20)
	tween.tween_interval(.55)
	tween.tween_callback(hud.show_result)
```

## `scripts/level/signs.gd`

```gdscript
extends Node2D

func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	for item in [[Vector2(290,610),"→",26],[Vector2(1030,610),"SPACE",16],[Vector2(4810,610),"↗",28],[Vector2(14410,570),"HOME →",16]]:
		var at: Vector2 = item[0]
		draw_line(at,at-Vector2(0,67),Color("635943"),8.0,true)
		var box := StyleBoxFlat.new()
		box.bg_color = Color("917b52")
		box.border_color = Color("434e3f")
		box.set_border_width_all(3)
		box.set_corner_radius_all(7)
		draw_style_box(box,Rect2(at-Vector2(49,91),Vector2(98,39)))
		var text_value: String = item[1]
		var font_size: int = item[2]
		var text_width: float = font.get_string_size(text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		draw_string(font,at+Vector2(-text_width*.5,-65),text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("ffe4a7"))
	# Marks carved into the first wall indicate a rebound, without a modal tutorial.
	for i in range(3):
		var at := Vector2(5296,480-i*32)
		draw_polyline(PackedVector2Array([at+Vector2(14,7),at,at+Vector2(14,-7)]),Color("c8c78b"),3.0,true)
```

## `scripts/objects/finish_tree.gd`

```gdscript
extends Node2D
signal reached
const TREE: Texture2D = preload("res://assets/sprites/tree.svg")
var triggered: bool = false
var clock: float = 0.0
var player: Squirrel

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Squirrel

func _process(dt: float) -> void:
	clock += dt
	queue_redraw()
	if not triggered and player != null and not player.locked and absf(player.global_position.x-global_position.x) < 65.0 and absf(player.global_position.y-global_position.y) < 90.0:
		triggered = true
		reached.emit()

func _draw() -> void:
	draw_texture(TREE,Vector2(-308,-790))
	var hole := Vector2(0,-108)
	for i in range(5):
		var a: float = clock * 0.45 + i * TAU/5.0
		var at: Vector2 = hole+Vector2(cos(a)*43,sin(a)*58)
		draw_circle(at,2.3,Color(1,0.86,0.53,0.55+sin(clock*3+i)*0.25))
```

## `scripts/objects/hazard.gd`

```gdscript
@tool
extends Area2D
@export var width: float = 130.0:
	set(value):
		width = maxf(24,value)
		queue_redraw()
		if is_node_ready():
			update_collision()
var clock: float = 0.0

func _ready() -> void:
	update_collision()

func update_collision() -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width - 12, 23)
	$Collision.shape = shape
	$Collision.position = Vector2(width*0.5,-11)

func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint():
		return
	clock += dt
	for body in get_overlapping_bodies():
		if body is Squirrel:
			(body as Squirrel).hurt(global_position.x+width*0.5)

func _draw() -> void:
	var points := PackedVector2Array()
	for i in range(15):
		points.append(Vector2(i * width/14.0, -8.0 + sin(i*1.7)*4.0))
	draw_polyline(points,Color("663f49"),9,true)
	for i in range(int(width/21)):
		var x: float = i*21.0+10
		draw_colored_polygon(PackedVector2Array([Vector2(x-9,0),Vector2(x-5,-14),Vector2(x+1,-32),Vector2(x+6,-13),Vector2(x+11,0)]),Color("583e4a"))
		draw_colored_polygon(PackedVector2Array([Vector2(x-4,-9),Vector2(x+1,-30),Vector2(x+5,-10)]),Color("d79885"))
		draw_circle(Vector2(x+9,-5),4,Color("98515d"))
```

## `scripts/objects/moving_platform.gd`

```gdscript
@tool
extends AnimatableBody2D
@export var travel: Vector2 = Vector2(230, 0)
@export var period: float = 3.2
@export var phase: float = 0.0
var origin: Vector2
var clock: float = 0.0

func _ready() -> void:
	origin = position
	clock = phase

func _physics_process(dt: float) -> void:
	if Engine.is_editor_hint():
		return
	clock += dt
	position = origin + travel * (0.5 - cos(clock * TAU / period) * 0.5)

func _draw() -> void:
	draw_style_box(_style(Color("745e43"), Color("354b42")),Rect2(-80,0,160,34))
	draw_line(Vector2(-75,2),Vector2(75,2),Color("d0d895"),5.0,true)
	draw_line(Vector2(-76,9),Vector2(76,9),Color("87a567"),9.0,true)
	for x in [-55,55]:
		draw_line(Vector2(x,13),Vector2(x,35),Color("ccb885"),5,true)
		draw_line(Vector2(x+6,13),Vector2(x+6,35),Color("ccb885"),3,true)
	draw_line(Vector2(-37,25),Vector2(35,25),Color("a18a58"),2,true)

func _style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	return style
```

## `scripts/objects/nut.gd`

```gdscript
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
```

## `scripts/objects/terrain.gd`

```gdscript
@tool
extends StaticBody2D
@export var size: Vector2 = Vector2(500, 280):
	set(value):
		size = value
		queue_redraw()
		if is_node_ready():
			update_collision()
@export var branch: bool = false
@export var seed_id: int = 1

func _ready() -> void:
	update_collision()
	queue_redraw()

func update_collision() -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	$Collision.shape = shape
	$Collision.position = size * 0.5

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_id * 77 + int(size.x)
	var outline := PackedVector2Array([Vector2(0, 5), Vector2(12, 0), Vector2(size.x-12, 0), Vector2(size.x, 6), Vector2(size.x, size.y-12), Vector2(size.x-18,size.y), Vector2(18,size.y), Vector2(0,size.y-14)])
	draw_colored_polygon(outline, Color("354b42"))
	var inner := PackedVector2Array([Vector2(6,15),Vector2(size.x-6,15),Vector2(size.x-8,size.y-14),Vector2(16,size.y-7)])
	draw_colored_polygon(inner, Color("5c6250") if not branch else Color("82704e"))
	# Broad strata keep the playable top bright and the underside quiet.
	if not branch:
		for i in range(int(size.x / 70.0)):
			var x: float = i * 70.0 + rng.randf_range(0,25)
			var h: float = minf(size.y-20, rng.randf_range(45,150))
			draw_colored_polygon(PackedVector2Array([Vector2(x,25),Vector2(x+43,20),Vector2(x+31,h),Vector2(x+12,h+18)]), Color("686e53"))
			if size.y > 120:
				draw_line(Vector2(x+25,70), Vector2(x+31,minf(size.y-15,130)), Color("4c5949"), 3.0, true)
	else:
		draw_line(Vector2(15,28), Vector2(size.x-18,31), Color("b39760"), 3, true)
		for i in range(int(size.x/65)):
			draw_arc(Vector2(33+i*65,35), 12, 0.0, PI, 10, Color("665a43"), 2.0, true)
	var moss := PackedVector2Array([Vector2(0,6), Vector2(8,-3), Vector2(size.x-8,-3),Vector2(size.x,6),Vector2(size.x,14)])
	for i in range(int(size.x/18.0),-1,-1):
		moss.append(Vector2(minf(size.x, i*18.0), rng.randf_range(14,23)))
	moss.append(Vector2(0,14))
	draw_colored_polygon(moss, Color("789360"))
	draw_line(Vector2(8,0),Vector2(size.x-8,0),Color("c5d28a"),5.0,true)
	for i in range(int(size.x/53)):
		var x: float = rng.randf_range(16,size.x-16)
		var tint := Color("98b66e")
		draw_colored_polygon(PackedVector2Array([Vector2(x-5,0),Vector2(x-8,-12),Vector2(x,-5),Vector2(x+5,-18),Vector2(x+7,0)]),tint)
		if i % 5 == 0 and size.x > 150:
			var mx: float = clampf(x,24,size.x-24)
			draw_line(Vector2(mx,-2),Vector2(mx,-15),Color("ded3a0"),4.0,true)
			draw_colored_polygon(PackedVector2Array([Vector2(mx-10,-13),Vector2(mx-7,-20),Vector2(mx,-23),Vector2(mx+8,-19),Vector2(mx+11,-13)]),Color("c78161"))
	if size.y > 90:
		for i in range(int(size.x/220)):
			var x: float = 45 + i * 220
			var points := PackedVector2Array([Vector2(x,18),Vector2(x-5,45),Vector2(x+7,66),Vector2(x+3,89)])
			draw_polyline(points,Color("75865a"),3.0,true)
			for k in range(3):
				var v: Vector2 = Vector2(x+sin(k*2)*5,38+k*18)
				draw_colored_polygon(PackedVector2Array([v, v+Vector2(-13,-7),v+Vector2(-9,4)]),Color("90a366"))
```

## `scripts/player/player.gd`

```gdscript
class_name Squirrel
extends CharacterBody2D

signal health_changed(value: int)
signal died
signal feedback(at: Vector2, kind: String)

@export var run_speed: float = 440.0
@export var acceleration: float = 4200.0
@export var air_acceleration: float = 3100.0
@export var gravity: float = 1900.0
@export var jump_speed: float = 720.0
@export var coyote_duration: float = 0.11
@export var buffer_duration: float = 0.13
@export var glide_duration: float = 0.85
@export var cling_duration: float = 0.65

var health: int = 3
var facing: float = 1.0
var state: String = "idle"
var locked: bool = false
var dead: bool = false
var previous_feet: float = 0.0
var invulnerability: float = 0.0
var glide_left: float = 0.85
var cling_left: float = 0.65
var coyote: float = 0.0
var jump_buffer: float = 0.0
var input_lock: float = 0.0
var wall_normal: float = 0.0
var wall_grace: float = 0.0
var wall_detach: float = 0.0
var squash: Vector2 = Vector2.ONE
var dust_clock: float = 0.0
@onready var art: Node2D = $Visual

func _ready() -> void:
	add_to_group("player")
	floor_snap_length = 8.0
	platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_ADD_UPWARD_VELOCITY

func _physics_process(dt: float) -> void:
	previous_feet = global_position.y
	invulnerability = maxf(0.0, invulnerability - dt)
	input_lock = maxf(0.0, input_lock - dt)
	wall_detach = maxf(0.0, wall_detach - dt)
	wall_grace = maxf(0.0, wall_grace - dt)
	squash = squash.lerp(Vector2.ONE, 1.0 - exp(-14.0 * dt))
	if locked:
		art.queue_redraw()
		return
	var axis: float = Input.get_axis("move_left", "move_right")
	var grounded: bool = is_on_floor()
	var was_falling: float = velocity.y
	if grounded:
		coyote = coyote_duration
		glide_left = glide_duration
		cling_left = cling_duration
	else:
		coyote = maxf(0.0, coyote - dt)
	jump_buffer = maxf(0.0, jump_buffer - dt)
	if Input.is_action_just_pressed("jump"):
		jump_buffer = buffer_duration
	if absf(axis) > 0.1 and input_lock <= 0.0:
		facing = signf(axis)
	if input_lock <= 0.0:
		velocity.x = move_toward(velocity.x, axis * run_speed, (acceleration if grounded else air_acceleration) * dt)
	var touching: bool = is_on_wall_only() and wall_detach <= 0.0
	if touching:
		wall_normal = get_wall_normal().x
		wall_grace = 0.10
	var clinging: bool = touching and axis * wall_normal < -0.1 and cling_left > 0.0 and velocity.y >= 0.0
	if clinging:
		cling_left = maxf(0.0, cling_left - dt)
		velocity.y = minf(velocity.y + gravity * dt * 0.15, 45.0)
		state = "cling"
	else:
		velocity.y = minf(velocity.y + gravity * dt, 1050.0)
		state = "jump" if velocity.y < 0.0 else "fall"
	if jump_buffer > 0.0:
		if coyote > 0.0:
			velocity.y = -jump_speed
			coyote = 0.0
			jump_buffer = 0.0
			grounded = false
			squash = Vector2(0.85, 1.16)
			Audio.play_sfx("jump")
			feedback.emit(global_position, "jump")
		elif wall_grace > 0.0:
			velocity = Vector2(wall_normal * 510.0, -740.0)
			facing = wall_normal
			input_lock = 0.15
			wall_detach = 0.20
			wall_grace = 0.0
			jump_buffer = 0.0
			state = "wall_jump"
			squash = Vector2(0.76, 1.22)
			Audio.play_sfx("wall_jump")
			feedback.emit(global_position + Vector2(-wall_normal * 22, -30), "wall")
	if Input.is_action_just_released("jump") and velocity.y < -270.0:
		velocity.y *= 0.57
	var gliding: bool = not grounded and not clinging and velocity.y > 45.0 and Input.is_action_pressed("jump") and glide_left > 0.0 and jump_buffer <= 0.0
	if gliding:
		if state != "glide" and glide_left == glide_duration:
			Audio.play_sfx("glide")
		glide_left = maxf(0.0, glide_left - dt)
		velocity.y = move_toward(velocity.y, 130.0, 5500.0 * dt)
		state = "glide"
	if wall_detach > 0.0 and velocity.y < 0.0:
		state = "wall_jump"
	move_and_slide()
	if is_on_floor():
		state = "run" if absf(velocity.x) > 30.0 else "idle"
		if not grounded and was_falling > 180.0:
			squash = Vector2(1.21, 0.80)
			Audio.play_sfx("land")
			feedback.emit(global_position, "land")
		dust_clock -= dt
		if state == "run" and dust_clock <= 0.0:
			dust_clock = 0.12
			feedback.emit(global_position, "step")
	if invulnerability > 0.0:
		art.modulate.a = 0.38 if sin(invulnerability * 44.0) > 0.0 else 1.0
	else:
		art.modulate.a = 1.0
	if global_position.y > 1060.0:
		die()

func bounce() -> void:
	velocity.y = -560.0
	coyote = 0.0
	glide_left = maxf(glide_left, 0.4)
	squash = Vector2(0.82, 1.20)

func hurt(source_x: float) -> void:
	if locked or invulnerability > 0.0:
		return
	health -= 1
	health_changed.emit(health)
	feedback.emit(global_position + Vector2(0, -30), "hurt")
	if health <= 0:
		die()
		return
	Audio.play_sfx("hurt")
	invulnerability = 1.35
	input_lock = 0.23
	wall_detach = 0.23
	var push: float = signf(global_position.x - source_x)
	if push == 0.0:
		push = -facing
	velocity = Vector2(push * 350.0, -360.0)
	squash = Vector2(1.18, 0.83)

func die() -> void:
	if dead or locked:
		return
	dead = true
	locked = true
	state = "dead"
	Audio.play_sfx("death")
	feedback.emit(global_position + Vector2(0, -30), "hurt")
	died.emit()
```

## `scripts/player/player_visual.gd`

```gdscript
extends Node2D

const TAIL: Texture2D = preload("res://assets/sprites/tail.svg")
const BODY: Texture2D = preload("res://assets/sprites/body.svg")
const HEAD: Texture2D = preload("res://assets/sprites/head.svg")
const FOOT: Texture2D = preload("res://assets/sprites/foot.svg")
var clock: float = 0.0
var tail_angle: float = 0.0
var tail_scale: Vector2 = Vector2.ONE
var head_angle: float = 0.0

func _process(dt: float) -> void:
	clock += dt
	var p: Squirrel = get_parent() as Squirrel
	var target_angle: float = 0.10 + sin(clock * 3.2) * 0.055
	var target_scale: Vector2 = Vector2(0.80, 0.80)
	if p.state == "run":
		target_angle = -0.30 + sin(clock * 18.0) * 0.10
	elif p.state == "jump" or p.state == "wall_jump":
		target_angle = -0.55
		target_scale = Vector2(0.68, 0.90)
	elif p.state == "fall":
		target_angle = 0.36
	elif p.state == "glide":
		target_angle = 0.80 + sin(clock * 8.0) * 0.045
		target_scale = Vector2(1.12, 1.04)
	elif p.state == "cling":
		target_angle = -0.75
	elif p.state == "victory":
		target_angle = 0.20 + sin(clock * 14.0) * 0.18
	tail_angle = lerpf(tail_angle, target_angle, 1.0 - exp(-18.0 * dt))
	tail_scale = tail_scale.lerp(target_scale, 1.0 - exp(-18.0 * dt))
	queue_redraw()

func piece(texture: Texture2D, origin: Vector2, angle: float, size: Vector2, offset: Vector2) -> void:
	draw_set_transform(origin, angle, size)
	draw_texture(texture, offset)

func _draw() -> void:
	var p: Squirrel = get_parent() as Squirrel
	var run: bool = p.state == "run"
	var stride: float = sin(clock * 24.0) if run else 0.0
	var bob: float = -absf(stride) * 3.0 if run else sin(clock * 2.8) * 1.2
	var body_tilt: float = 0.15 if run else -0.04
	if p.state == "cling":
		body_tilt = -0.24
	if p.state == "glide":
		body_tilt = 0.24
	elif p.state == "wall_jump":
		body_tilt = -0.27
	var base: Vector2 = Vector2(p.facing, 1.0) * p.squash
	# A single parent transform gives mirrored, independently animated vector parts.
	scale = base
	piece(TAIL, Vector2(-12, -24 + bob), tail_angle, tail_scale, Vector2(-103, -128))
	piece(FOOT, Vector2(-10 - stride * 12, -10), stride * 0.22, Vector2(0.70, 0.70), Vector2(-16, -9))
	piece(BODY, Vector2(0, -29 + bob), body_tilt, Vector2(0.72, 0.72), Vector2(-36, -48))
	piece(FOOT, Vector2(8 + stride * 14, -9), -stride * 0.32, Vector2(0.76, 0.76), Vector2(-16, -9))
	var arm: Vector2 = Vector2(17, -41 + bob)
	if p.state == "cling":
		arm = Vector2(21, -56)
	elif p.state == "glide":
		arm = Vector2(30, -48)
	piece(FOOT, arm, -0.75 + stride * 0.3, Vector2(0.47, 0.46), Vector2(-16, -9))
	piece(HEAD, Vector2(10, -60 + bob), body_tilt * 0.35, Vector2(0.65, 0.65), Vector2(-42, -49))
	# Occasional small eyelid, without changing the readable eye silhouette.
	if fmod(clock, 4.7) > 4.56 and p.state == "idle":
		draw_set_transform(Vector2.ZERO)
		draw_line(Vector2(19, -63 + bob), Vector2(25, -63 + bob), Color("d9854f"), 7.0, true)
	draw_set_transform(Vector2.ZERO)
```

## `scripts/systems/audio.gd`

```gdscript
extends Node
var sounds: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var music: AudioStreamPlayer
var voice_index: int = 0
var muted: bool = false
var quitting: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().auto_accept_quit = false
	get_tree().root.close_requested.connect(quit_game)
	for key in ["jump","wall_jump","land","glide","nut","stomp","stun","hurt","death","finish","click"]:
		sounds[key] = load("res://assets/audio/" + key + ".wav")
	for i in range(10):
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -12.0
		add_child(voice)
		voices.append(voice)
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/audio/forest.wav")
	music.volume_db = -17.0
	add_child(music)
	music.finished.connect(func() -> void: music.play())
	music.play()

func play_sfx(key: String) -> void:
	if not sounds.has(key):
		return
	var voice: AudioStreamPlayer = voices[voice_index]
	voice_index = (voice_index+1) % voices.size()
	voice.stream = sounds[key] as AudioStream
	voice.pitch_scale = randf_range(0.96,1.04) if key in ["land","stomp","nut"] else 1.0
	voice.volume_db = -18.0 if key in ["land","glide"] else -10.0
	voice.play()

func toggle_mute() -> void:
	muted = not muted
	AudioServer.set_bus_mute(0,muted)

func _exit_tree() -> void:
	for voice in voices:
		voice.stop()
		voice.stream = null
	if music != null:
		music.stop()
		music.stream = null
	sounds.clear()

func quit_game() -> void:
	if quitting:
		return
	quitting = true
	get_tree().paused = true
	for voice in voices:
		voice.stop()
	music.stop()
	# Allow the audio mixer to release playback handles before tree shutdown.
	await get_tree().create_timer(0.12, true).timeout
	get_tree().quit()
```

## `scripts/systems/effects.gd`

```gdscript
extends Node2D
var particles: Array[Dictionary] = []

func burst(at: Vector2, kind: String) -> void:
	var count: int = 10
	var tint := Color("d9d9a0")
	var power: float = 120.0
	if kind == "step":
		count = 2
		power = 35.0
	elif kind == "nut":
		count = 12
		tint = Color("ffe5a0")
		power = 150.0
	elif kind in ["hurt","stomp","stun"]:
		count = 16
		power = 200.0
		tint = Color("f2b080") if kind == "hurt" else Color("ffdf9b")
	for i in range(count):
		var angle: float = randf_range(-PI,0.0) if kind in ["step","land","jump"] else randf()*TAU
		particles.append({"p":at,"v":Vector2.from_angle(angle)*randf_range(power*.3,power),"life":randf_range(.22,.48),"max":.48,"r":randf_range(2,4),"c":tint})

func _process(dt: float) -> void:
	for i in range(particles.size()-1,-1,-1):
		var p: Dictionary = particles[i]
		p["life"] -= dt
		if p["life"] <= 0:
			particles.remove_at(i)
			continue
		p["v"] += Vector2(0,240)*dt
		p["p"] += p["v"]*dt
	queue_redraw()

func _draw() -> void:
	for p in particles:
		var tint: Color = p["c"]
		tint.a = clampf(p["life"]/p["max"],0,1)
		draw_circle(p["p"],p["r"]*tint.a,tint)
```

## `scripts/systems/follow_camera.gd`

```gdscript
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
```

## `scripts/ui/hud.gd`

```gdscript
extends CanvasLayer
signal start_requested
signal restart_requested
var hearts: int = 3
var nuts: int = 0
var elapsed: float = 0.0
var active: bool = false
var completed: bool = false
var root: Control
var counter: Label
var heart_row: HBoxContainer
var pause_button: Button
var overlay: ColorRect
var panel: VBoxContainer
var title: Label
var subtitle: Label
var detail: Label
var primary: Button
var secondary: Button
var footer: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.add_theme_color_override("font_color",Color("f7e8bc"))
	root.add_theme_color_override("font_shadow_color",Color("213d3b"))
	root.add_theme_constant_override("shadow_offset_y",2)
	root.add_theme_font_size_override("font_size",22)
	heart_row = HBoxContainer.new()
	heart_row.position = Vector2(38,29)
	heart_row.add_theme_constant_override("separation",9)
	root.add_child(heart_row)
	for i in range(3):
		var heart := TextureRect.new()
		heart.texture = preload("res://assets/sprites/heart.svg")
		heart.custom_minimum_size = Vector2(34,34)
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart_row.add_child(heart)
	var nut_icon := TextureRect.new()
	nut_icon.texture = preload("res://assets/sprites/nut.svg")
	nut_icon.position = Vector2(211,27)
	nut_icon.size = Vector2(31,36)
	nut_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	nut_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	root.add_child(nut_icon)
	counter = label("0 / 20",24)
	counter.position = Vector2(255,31)
	root.add_child(counter)
	pause_button = button("Ⅱ",func() -> void: toggle_pause())
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.position = Vector2(-82,24)
	pause_button.custom_minimum_size = Vector2(48,44)
	root.add_child(pause_button)
	overlay = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(.055,.13,.145,.80)
	root.add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	panel = VBoxContainer.new()
	panel.custom_minimum_size = Vector2(530,0)
	panel.add_theme_constant_override("separation",18)
	center.add_child(panel)
	subtitle = label("A WOODLAND ADVENTURE",15)
	subtitle.add_theme_color_override("font_color",Color("aec58a"))
	panel.add_child(subtitle)
	title = label("ACORN RUSH",64)
	panel.add_child(title)
	detail = label("Один лес. Двадцать орехов. Дорога домой.",19)
	panel.add_child(detail)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 18
	panel.add_child(spacer)
	primary = button("PLAY",on_primary)
	panel.add_child(primary)
	secondary = button("QUIT",func() -> void: Audio.quit_game())
	panel.add_child(secondary)
	footer = label("← →  Бежать     SPACE  Прыжок / хвост / стена\nESC  Пауза     M  Звук     F11  Полный экран",15)
	footer.add_theme_color_override("font_color",Color("adbbb0"))
	panel.add_child(footer)
	primary.grab_focus()
	pause_button.hide()

func label(text_value: String, font_size: int) -> Label:
	var node := Label.new()
	node.text = text_value
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size",font_size)
	return node

func button(text_value: String, callback: Callable) -> Button:
	var node := Button.new()
	node.text = text_value
	node.custom_minimum_size = Vector2(0,54)
	node.add_theme_font_size_override("font_size",20)
	for state_name in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("3b5b4d") if state_name == "normal" else Color("587456")
		style.border_color = Color("a1b77a") if state_name in ["hover","focus"] else Color("6f8760")
		style.set_border_width_all(2 if state_name == "focus" else 1)
		style.set_corner_radius_all(12)
		style.content_margin_left = 22
		style.content_margin_right = 22
		node.add_theme_stylebox_override(state_name,style)
	node.pressed.connect(func() -> void: Audio.play_sfx("click"); callback.call())
	return node

func _process(dt: float) -> void:
	if active and not completed and not get_tree().paused:
		elapsed += dt

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("mute"):
		Audio.toggle_mute()
	if event.is_action_pressed("fullscreen"):
		var full: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func on_primary() -> void:
	if completed:
		restart_requested.emit()
	elif not active:
		active = true
		overlay.hide()
		pause_button.show()
		primary.release_focus()
		start_requested.emit()
	else:
		toggle_pause()

func toggle_pause() -> void:
	if not active or completed:
		return
	get_tree().paused = not get_tree().paused
	overlay.visible = get_tree().paused
	if get_tree().paused:
		subtitle.text = "TAKE A BREATHER"
		title.text = "PAUSED"
		detail.text = "Лес подождёт."
		primary.text = "RESUME"
		primary.grab_focus()
	else:
		primary.release_focus()

func set_health(value: int) -> void:
	hearts = value
	for i in range(3):
		var heart: TextureRect = heart_row.get_child(i) as TextureRect
		heart.modulate = Color.WHITE if i < value else Color(.35,.46,.43,.55)

func set_nuts(value: int) -> void:
	nuts = value
	counter.text = "%d / 20" % value
	counter.pivot_offset = counter.size*.5
	var tween := create_tween()
	counter.scale = Vector2(1.16,1.16)
	tween.tween_property(counter,"scale",Vector2.ONE,.18)

func show_result() -> void:
	completed = true
	pause_button.hide()
	overlay.show()
	subtitle.text = "HOME, SWEET HOLLOW"
	title.text = "LEVEL COMPLETE"
	title.add_theme_font_size_override("font_size",48)
	detail.text = "Орехи:  %d / 20\nВремя:  %02d:%02d" % [nuts,int(elapsed)/60,int(elapsed)%60]
	primary.text = "RESTART"
	footer.text = "Все орехи дома." if nuts == 20 else "До следующей лесной прогулки."
	primary.grab_focus()

func death_fade() -> void:
	active = false
	pause_button.hide()
	panel.hide()
	overlay.color = Color(.055,.13,.145,0)
	overlay.show()
	var tween := create_tween()
	tween.tween_property(overlay,"color:a",1.0,.65)
```

## `scenes/enemies/Beetle.tscn`

```ini
[gd_scene load_steps=4 format=3]
[ext_resource type="Script" path="res://scripts/enemies/enemy.gd" id="1"]
[ext_resource type="Script" path="res://scripts/enemies/enemy_visual.gd" id="2"]
[sub_resource type="RectangleShape2D" id="Body"]
size = Vector2(48, 32)
[node name="Beetle" type="CharacterBody2D"]
collision_layer = 4
collision_mask = 1
script = ExtResource("1")
is_fox = false
[node name="Collision" type="CollisionShape2D" parent="."]
position = Vector2(0, -16.0)
shape = SubResource("Body")
[node name="Visual" type="Node2D" parent="."]
script = ExtResource("2")
```

## `scenes/enemies/Fox.tscn`

```ini
[gd_scene load_steps=4 format=3]
[ext_resource type="Script" path="res://scripts/enemies/enemy.gd" id="1"]
[ext_resource type="Script" path="res://scripts/enemies/enemy_visual.gd" id="2"]
[sub_resource type="RectangleShape2D" id="Body"]
size = Vector2(76, 49)
[node name="Fox" type="CharacterBody2D"]
collision_layer = 4
collision_mask = 1
script = ExtResource("1")
is_fox = true
[node name="Collision" type="CollisionShape2D" parent="."]
position = Vector2(0, -24.5)
shape = SubResource("Body")
[node name="Visual" type="Node2D" parent="."]
script = ExtResource("2")
```

## `scenes/level/Level.tscn`

```ini
[gd_scene load_steps=17 format=3]

[ext_resource type="Script" path="res://scripts/level/level.gd" id="level"]

[ext_resource type="PackedScene" path="res://scenes/objects/Terrain.tscn" id="terrain"]

[ext_resource type="PackedScene" path="res://scenes/player/Player.tscn" id="player"]

[ext_resource type="PackedScene" path="res://scenes/objects/Nut.tscn" id="nut"]

[ext_resource type="PackedScene" path="res://scenes/enemies/Beetle.tscn" id="beetle"]

[ext_resource type="PackedScene" path="res://scenes/enemies/Fox.tscn" id="fox"]

[ext_resource type="PackedScene" path="res://scenes/objects/Hazard.tscn" id="hazard"]

[ext_resource type="PackedScene" path="res://scenes/objects/MovingPlatform.tscn" id="moving"]

[ext_resource type="PackedScene" path="res://scenes/objects/FinishTree.tscn" id="finish"]

[ext_resource type="PackedScene" path="res://scenes/ui/HUD.tscn" id="hud"]

[ext_resource type="Script" path="res://scripts/level/forest.gd" id="forest"]

[ext_resource type="Script" path="res://scripts/level/foreground.gd" id="foreground"]

[ext_resource type="Script" path="res://scripts/systems/follow_camera.gd" id="camera"]

[ext_resource type="Script" path="res://scripts/systems/effects.gd" id="effects"]

[ext_resource type="Script" path="res://scripts/level/signs.gd" id="signs"]

[ext_resource type="Script" path="res://scripts/level/decoration.gd" id="decoration"]

[node name="Level" type="Node2D"]

script = ExtResource("level")

[node name="Background" type="Node2D" parent="."]

z_index = -20

script = ExtResource("forest")

[node name="Terrain" type="Node2D" parent="."]

[node name="Surface00" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(0, 610)

size = Vector2(1150, 330)

branch = false

seed_id = 1

[node name="Surface01" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(550, 494)

size = Vector2(220, 40)

branch = true

seed_id = 2

[node name="Surface02" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(1400, 610)

size = Vector2(900, 330)

branch = false

seed_id = 3

[node name="Surface03" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(1770, 491)

size = Vector2(220, 40)

branch = true

seed_id = 4

[node name="Surface04" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(2550, 545)

size = Vector2(360, 395)

branch = false

seed_id = 5

[node name="Surface05" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(3100, 470)

size = Vector2(320, 470)

branch = false

seed_id = 6

[node name="Surface06" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(3560, 580)

size = Vector2(950, 360)

branch = false

seed_id = 7

[node name="Surface07" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(4700, 610)

size = Vector2(850, 330)

branch = false

seed_id = 8

[node name="Surface08" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(5290, 365)

size = Vector2(90, 245)

branch = false

seed_id = 9

[node name="Surface09" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(5060, 440)

size = Vector2(140, 38)

branch = true

seed_id = 10

[node name="Surface10" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(5550, 425)

size = Vector2(230, 38)

branch = true

seed_id = 11

[node name="Surface11" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(5900, 560)

size = Vector2(500, 380)

branch = false

seed_id = 12

[node name="Surface12" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(6950, 560)

size = Vector2(650, 380)

branch = false

seed_id = 13

[node name="Surface13" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(7350, 325)

size = Vector2(95, 235)

branch = false

seed_id = 14

[node name="Surface14" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(7120, 405)

size = Vector2(140, 38)

branch = true

seed_id = 15

[node name="Surface15" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(7620, 385)

size = Vector2(240, 38)

branch = true

seed_id = 16

[node name="Surface16" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(8060, 490)

size = Vector2(680, 450)

branch = false

seed_id = 17

[node name="Surface17" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(8460, 375)

size = Vector2(200, 38)

branch = true

seed_id = 18

[node name="Surface18" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(8940, 560)

size = Vector2(370, 380)

branch = false

seed_id = 19

[node name="Surface19" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(9490, 455)

size = Vector2(310, 485)

branch = false

seed_id = 20

[node name="Surface20" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(10000, 580)

size = Vector2(680, 360)

branch = false

seed_id = 21

[node name="Surface21" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(10880, 530)

size = Vector2(480, 410)

branch = false

seed_id = 22

[node name="Surface22" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(11070, 410)

size = Vector2(180, 38)

branch = true

seed_id = 23

[node name="Surface23" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(11870, 500)

size = Vector2(450, 440)

branch = false

seed_id = 24

[node name="Surface24" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(12080, 280)

size = Vector2(90, 220)

branch = false

seed_id = 25

[node name="Surface25" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(11890, 355)

size = Vector2(120, 36)

branch = true

seed_id = 26

[node name="Surface26" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(12380, 355)

size = Vector2(220, 38)

branch = true

seed_id = 27

[node name="Surface27" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(12800, 460)

size = Vector2(430, 480)

branch = false

seed_id = 28

[node name="Surface28" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(13430, 550)

size = Vector2(320, 390)

branch = false

seed_id = 29

[node name="Surface29" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(14000, 570)

size = Vector2(1200, 370)

branch = false

seed_id = 30

[node name="Surface30" parent="Terrain" instance=ExtResource("terrain")]

position = Vector2(13810, 466)

size = Vector2(110, 90)

branch = false

seed_id = 31

[node name="Platforms" type="Node2D" parent="."]

[node name="MovingPlatform0" parent="Platforms" instance=ExtResource("moving")]

position = Vector2(6490, 515)

travel = Vector2(330, 0)

period = 3.2

phase = 0

[node name="MovingPlatform1" parent="Platforms" instance=ExtResource("moving")]

position = Vector2(11480, 467)

travel = Vector2(245, -35)

period = 3.0

phase = 0.6

[node name="MovingPlatform2" parent="Platforms" instance=ExtResource("moving")]

position = Vector2(13275, 470)

travel = Vector2(60, 0)

period = 2.5

phase = 0

[node name="Hazards" type="Node2D" parent="."]

[node name="Thorns0" parent="Hazards" instance=ExtResource("hazard")]

position = Vector2(3990, 580)

width = 138.0

[node name="Thorns1" parent="Hazards" instance=ExtResource("hazard")]

position = Vector2(7040, 560)

width = 114.0

[node name="Thorns2" parent="Hazards" instance=ExtResource("hazard")]

position = Vector2(10280, 580)

width = 114.0

[node name="Thorns3" parent="Hazards" instance=ExtResource("hazard")]

position = Vector2(11250, 530)

width = 84.0

[node name="Thorns4" parent="Hazards" instance=ExtResource("hazard")]

position = Vector2(12930, 460)

width = 96.0

[node name="Nuts" type="Node2D" parent="."]

[node name="Nut01" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(420, 567)

[node name="Nut02" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(715, 451)

[node name="Nut03" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(1210, 486)

[node name="Nut04" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(1880, 447)

[node name="Nut05" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(2660, 498)

[node name="Nut06" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(3210, 426)

[node name="Nut07" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(4050, 455)

[node name="Nut08" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(5130, 397)

[node name="Nut09" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(5340, 323)

[node name="Nut10" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(6090, 514)

[node name="Nut11" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(6670, 465)

[node name="Nut12" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(7185, 362)

[node name="Nut13" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(8500, 329)

[node name="Nut14" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(9580, 410)

[node name="Nut15" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(11090, 365)

[node name="Nut16" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(11590, 405)

[node name="Nut17" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(11945, 314)

[node name="Nut18" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(12475, 311)

[node name="Nut19" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(13525, 506)

[node name="Nut20" parent="Nuts" instance=ExtResource("nut")]

position = Vector2(14560, 526)

[node name="Player" parent="." instance=ExtResource("player")]

position = Vector2(180,610)

z_index = 5

[node name="Enemies" type="Node2D" parent="."]

z_index = 3

[node name="Beetle1" parent="Enemies" instance=ExtResource("beetle")]

position = Vector2(875, 610)

patrol_width = 280.0

[node name="Beetle2" parent="Enemies" instance=ExtResource("beetle")]

position = Vector2(2120, 610)

patrol_width = 230.0

[node name="Beetle3" parent="Enemies" instance=ExtResource("beetle")]

position = Vector2(3780, 580)

patrol_width = 230.0

[node name="Beetle4" parent="Enemies" instance=ExtResource("beetle")]

position = Vector2(6180, 560)

patrol_width = 240.0

[node name="Beetle5" parent="Enemies" instance=ExtResource("beetle")]

position = Vector2(9100, 560)

patrol_width = 200.0

[node name="Beetle6" parent="Enemies" instance=ExtResource("beetle")]

position = Vector2(13030, 460)

patrol_width = 240.0

[node name="Fox1" parent="Enemies" instance=ExtResource("fox")]

position = Vector2(4930, 610)

patrol_width = 340.0

[node name="Fox2" parent="Enemies" instance=ExtResource("fox")]

position = Vector2(8270, 490)

patrol_width = 300.0

[node name="Fox3" parent="Enemies" instance=ExtResource("fox")]

position = Vector2(10390, 580)

patrol_width = 360.0

[node name="FinishTree" parent="." instance=ExtResource("finish")]

position = Vector2(14830,570)

z_index = 1

[node name="Signs" type="Node2D" parent="."]

script = ExtResource("signs")

[node name="Effects" type="Node2D" parent="."]

z_index = 8

script = ExtResource("effects")

[node name="Camera" type="Camera2D" parent="."]

position = Vector2(640,360)

script = ExtResource("camera")

[node name="Foreground" type="Node2D" parent="."]

z_index = 9

script = ExtResource("foreground")

[node name="HUD" parent="." instance=ExtResource("hud")]

[node name="Decoration" type="Node2D" parent="."]
z_index = -1
script = ExtResource("decoration")
```

## `scenes/objects/FinishTree.tscn`

```ini
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/objects/finish_tree.gd" id="1"]
[node name="FinishTree" type="Node2D"]
script = ExtResource("1")
```

## `scenes/objects/Hazard.tscn`

```ini
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/objects/hazard.gd" id="1"]
[node name="Hazard" type="Area2D"]
collision_layer = 0
collision_mask = 2
script = ExtResource("1")
[node name="Collision" type="CollisionShape2D" parent="."]
```

## `scenes/objects/MovingPlatform.tscn`

```ini
[gd_scene load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/objects/moving_platform.gd" id="1"]
[sub_resource type="RectangleShape2D" id="Shape"]
size = Vector2(160, 30)
[node name="MovingPlatform" type="AnimatableBody2D"]
collision_layer = 1
collision_mask = 0
script = ExtResource("1")
[node name="Collision" type="CollisionShape2D" parent="."]
position = Vector2(0, 15)
shape = SubResource("Shape")
```

## `scenes/objects/Nut.tscn`

```ini
[gd_scene load_steps=3 format=3]
[ext_resource type="Script" path="res://scripts/objects/nut.gd" id="1"]
[sub_resource type="CircleShape2D" id="Shape"]
radius = 25.0
[node name="Nut" type="Area2D"]
collision_layer = 0
collision_mask = 2
script = ExtResource("1")
[node name="Collision" type="CollisionShape2D" parent="."]
shape = SubResource("Shape")
```

## `scenes/objects/Terrain.tscn`

```ini
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/objects/terrain.gd" id="1"]
[node name="Terrain" type="StaticBody2D"]
collision_layer = 1
collision_mask = 0
script = ExtResource("1")
[node name="Collision" type="CollisionShape2D" parent="."]
```

## `scenes/player/Player.tscn`

```ini
[gd_scene load_steps=4 format=3]
[ext_resource type="Script" path="res://scripts/player/player.gd" id="1"]
[ext_resource type="Script" path="res://scripts/player/player_visual.gd" id="2"]
[sub_resource type="CapsuleShape2D" id="Body"]
radius = 17.0
height = 70.0
[node name="Player" type="CharacterBody2D"]
collision_layer = 2
collision_mask = 1
script = ExtResource("1")
[node name="Collision" type="CollisionShape2D" parent="."]
position = Vector2(0, -35)
shape = SubResource("Body")
[node name="Visual" type="Node2D" parent="."]
script = ExtResource("2")
```

## `scenes/ui/HUD.tscn`

```ini
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://scripts/ui/hud.gd" id="1"]
[node name="HUD" type="CanvasLayer"]
layer = 10
script = ExtResource("1")
```

## `tests/capture.gd`

```gdscript
extends Node
func _ready() -> void:
	var level: Node2D = load("res://scenes/level/Level.tscn").instantiate()
	add_child(level)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://../title.png")
	level.get_node("HUD").on_primary()
	for i in range(12):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://../opening.png")
	level.player.position = Vector2(5150,440)
	level.player.velocity = Vector2.ZERO
	for i in range(130):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://../middle.png")
	level.player.position = Vector2(14500,570)
	level.player.velocity = Vector2.ZERO
	for i in range(130):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://../home.png")
	level.finish()
	await get_tree().create_timer(2.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://../result.png")
	get_tree().quit()
```

## `tests/gameplay_test.gd`

```gdscript
extends Node
@onready var root: Window = get_tree().root
var checks: int = 0
var failures: int = 0
var world: Node2D
var player: Squirrel
var floor_body: StaticBody2D

func _ready() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if condition:
		print("PASS: ",message)
	else:
		failures += 1
		push_error("FAIL: "+message)

func frames(count: int) -> void:
	for i in range(count):
		await get_tree().physics_frame

func release_all() -> void:
	for action in ["move_left","move_right","jump"]:
		Input.action_release(action)

func reset_player(at: Vector2 = Vector2(100,610)) -> void:
	release_all()
	player.global_position = at
	player.velocity = Vector2.ZERO
	player.health = 3
	player.invulnerability = 0
	player.locked = false
	player.dead = false
	player.coyote = 0
	player.jump_buffer = 0
	player.input_lock = 0
	player.wall_grace = 0
	player.wall_detach = 0
	player.cling_left = player.cling_duration
	player.glide_left = player.glide_duration
	await frames(3)

func box(at: Vector2,size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collider.shape = shape
	collider.position = size*.5
	body.add_child(collider)
	body.position = at
	world.add_child(body)
	return body

func run() -> void:
	for action in ["move_left","move_right","jump","pause","mute","fullscreen"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	world = Node2D.new()
	root.add_child(world)
	floor_body = box(Vector2(-1000,610),Vector2(5000,100))
	player = load("res://scenes/player/Player.tscn").instantiate() as Squirrel
	player.position = Vector2(100,610)
	world.add_child(player)
	await frames(5)
	check(player.is_on_floor(),"Player rests on terrain")
	Input.action_press("move_right")
	await frames(15)
	check(player.velocity.x >= 430,"Full running speed within 125 ms")
	Input.action_release("move_right")
	Input.action_press("move_left")
	await frames(27)
	check(player.velocity.x < -430,"Fast full direction reversal")
	await reset_player()
	Input.action_press("jump")
	await frames(3)
	check(player.velocity.y < -600,"Ground jump launches immediately")
	var glide_frames: int = 0
	var peak: float = player.position.y
	for i in range(190):
		await get_tree().physics_frame
		peak = minf(peak,player.position.y)
		if player.state == "glide":
			glide_frames += 1
	check(610-peak > 125 and 610-peak < 145,"Jump apex within designed 125–145 px band")
	check(glide_frames >= 85 and glide_frames <= 105,"Tail glide lasts 0.7–0.875 s")
	check(player.is_on_floor(),"Glide expires and player lands")
	await reset_player()
	floor_body.position.y += 1000
	await frames(4)
	Input.action_press("jump")
	await frames(2)
	check(player.velocity.y < -600,"Coyote jump works after leaving a ledge")
	floor_body.position.y -= 1000
	await reset_player(Vector2(100,550))
	player.velocity.y = 600
	Input.action_press("jump")
	await frames(14)
	check(player.velocity.y < -450,"Buffered jump fires on landing")
	await reset_player(Vector2(577,460))
	var wall: StaticBody2D = box(Vector2(600,200),Vector2(80,410))
	player.velocity.y = 200
	Input.action_press("move_right")
	await frames(12)
	check(player.state == "cling","Wall contact enters cling")
	Input.action_press("jump")
	await frames(3)
	check(player.velocity.x < -450 and player.velocity.y < -650,"Wall jump gives a decisive upward/outward impulse")
	await reset_player(Vector2(581,420))
	player.velocity.y = 180
	Input.action_press("move_right")
	await frames(100)
	check(player.cling_left <= 0 and player.state != "cling","Cling expires instead of allowing infinite wall hold")
	wall.queue_free()
	await reset_player()
	player.hurt(130)
	player.hurt(130)
	check(player.health == 2,"Damage removes one of three hearts; i-frames block repeat hits")
	check(player.velocity.x < 0 and player.velocity.y < 0,"Damage applies away/up knockback")
	player.invulnerability = 0
	player.hurt(130)
	player.invulnerability = 0
	player.hurt(130)
	check(player.dead and player.health == 0,"Three valid hits cause death")
	await reset_player()
	for is_fox in [false,true]:
		var path: String = "res://scenes/enemies/Fox.tscn" if is_fox else "res://scenes/enemies/Beetle.tscn"
		var enemy: ForestEnemy = load(path).instantiate() as ForestEnemy
		enemy.position = Vector2(500,610)
		world.add_child(enemy)
		enemy.set_physics_process(false)
		var top: float = 556 if is_fox else 576
		player.position = Vector2(500,top+2)
		player.previous_feet = top-4
		player.velocity.y = 300
		enemy.check_player()
		check(player.velocity.y < -500,"Enemy stomp bounces squirrel")
		check(enemy.stun_left == 2 if is_fox else enemy.defeated,"Fox stuns / beetle dies")
		if is_fox:
			enemy._physics_process(2.01)
			check(enemy.stun_left == 0 and not enemy.defeated,"Fox recovers after two seconds")
		enemy.queue_free()
	await reset_player(Vector2(1500,430))
	var moving: AnimatableBody2D = load("res://scenes/objects/MovingPlatform.tscn").instantiate() as AnimatableBody2D
	moving.position = Vector2(1500,430)
	moving.travel = Vector2(220,0)
	world.add_child(moving)
	await frames(8)
	var relative_x: float = player.position.x-moving.position.x
	await frames(95)
	check(player.is_on_floor() and absf(player.position.x-moving.position.x-relative_x) < 12,"Moving platform carries the player without drift")
	world.queue_free()
	await frames(3)
	var level: Node2D = load("res://scenes/level/Level.tscn").instantiate()
	root.add_child(level)
	await frames(4)
	check(level.get_node("Nuts").get_child_count()==20,"Level contains exactly 20 nuts")
	check(level.get_node("Enemies").get_child_count()==9,"Level contains six beetles and three foxes")
	check(level.get_node("HUD").hearts==3,"HUD starts with exactly three hearts")
	level.get_node("HUD").on_primary()
	var nut: Area2D = level.get_node("Nuts").get_child(0) as Area2D
	nut._on_body_entered(level.player)
	nut._on_body_entered(level.player)
	check(level.nuts==1,"Nut pickup is counted once")
	level.hud.toggle_pause()
	var paused_position: Vector2 = level.player.position
	for i in range(5):
		await get_tree().process_frame
	check(get_tree().paused and level.player.position == paused_position,"Pause freezes gameplay")
	level.hud.toggle_pause()
	check(not get_tree().paused,"Resume restores gameplay")
	level.finish()
	await frames(190)
	check(level.get_node("HUD").completed,"Finish animation reaches result screen")
	check(level.player.locked and level.player.modulate.a < .01,"Finish locks controls and puts squirrel inside hollow")
	get_tree().current_scene = level
	level.restart()
	await frames(12)
	var restarted: Node2D = get_tree().current_scene as Node2D
	check(restarted.nuts == 0 and restarted.player.health == 3 and restarted.get_node("Nuts").get_child_count()==20,"Restart resets hearts, all nuts, and level state")
	check(not restarted.player.locked and restarted.player.position.distance_to(Vector2(180,610)) < 2,"Restart resumes immediately from the beginning")
	restarted.player.hurt(200)
	restarted.player.invulnerability = 0
	restarted.player.hurt(200)
	restarted.player.invulnerability = 0
	restarted.player.hurt(200)
	await frames(120)
	var after_death: Node2D = get_tree().current_scene as Node2D
	check(after_death.player.health==3 and not after_death.player.dead and after_death.nuts==0,"Death automatically reloads the entire level")
	get_tree().current_scene = null
	after_death.queue_free()
	await frames(3)
	# Fixed-FPS CI can outrun the real-time dummy audio mixer. Drain stopped
	# voices before shutdown so playback references are released by that thread.
	for voice in Audio.voices:
		voice.stop()
	Audio.music.stop()
	OS.delay_msec(120)
	await frames(4)
	print("RESULT: ",checks-failures,"/",checks," checks passed")
	get_tree().quit(1 if failures else 0)
```

## `tests/traverse.gd`

```gdscript
extends Node
var level: Node2D
var player: Squirrel
var time: float = 0.0
var air: float = 0.0
var wall_cool: float = 0.0
var ledge_target: float = -1
var last_report: int = -1
var max_x: float = 0
var stalled: float = 0
var ground_frames: int = 0
var done: bool = false

func _ready() -> void:
	level = load("res://scenes/level/Level.tscn").instantiate()
	add_child(level)
	player = level.get_node("Player") as Squirrel
	level.hud.on_primary()
	# Measure traversal independently from enemy-combat tests.
	for e in level.get_node("Enemies").get_children():
		e.queue_free()
	for h in level.get_node("Hazards").get_children():
		h.queue_free()

func _physics_process(dt: float) -> void:
	if player == null or done:
		return
	time += dt
	wall_cool = maxf(0,wall_cool-dt)
	if player.position.x > max_x+3:
		max_x = player.position.x
		stalled = 0
	else:
		stalled += dt
	if int(player.position.x/1000) != last_report:
		last_report = int(player.position.x/1000)
		print("ROUTE ",snappedf(time,.1)," s: ",player.position)
	if player.dead or stalled > 8 or time > 180:
		print("STOP ",player.position," state ",player.state," t ",time)
		end_test(1)
		return
	if level.finishing:
		print("TRAVERSED in ",time," seconds; collected ",level.nuts)
		end_test(0)
		return
	Input.action_release("move_left")
	Input.action_press("move_right")
	if ledge_target > 0:
		if player.position.x > ledge_target+5:
			Input.action_release("move_right")
			Input.action_press("move_left")
		else:
			Input.action_release("move_right")
		if player.is_on_floor():
			ledge_target = -1
	if player.is_on_floor():
		air = 0
		ground_frames += 1
		if ground_frames == 1:
			Input.action_release("jump")
			return
		var ahead := PhysicsRayQueryParameters2D.create(player.position+Vector2(130,-10),player.position+Vector2(130,50),1)
		var wall := PhysicsRayQueryParameters2D.create(player.position+Vector2(0,-35),player.position+Vector2(110,-35),1)
		if player.get_world_2d().direct_space_state.intersect_ray(ahead).is_empty() or not player.get_world_2d().direct_space_state.intersect_ray(wall).is_empty():
			press_jump()
		else:
			Input.action_release("jump")
	else:
		ground_frames = 0
		air += dt
		press_jump()
		if player.is_on_wall_only() and wall_cool <= 0:
			Input.action_release("jump")
			wall_cool = .35
			if absf(player.position.x - 12063) < 20:
				ledge_target = 11955
			elif absf(player.position.x - 7333) < 20:
				ledge_target = 7195
			elif absf(player.position.x - 5273) < 20:
				ledge_target = 5130
			else:
				ledge_target = -1

func press_jump() -> void:
	if not Input.is_action_pressed("jump"):
		Input.action_press("jump")

func end_test(code: int) -> void:
	done = true
	for voice in Audio.voices:
		voice.stop()
	Audio.music.stop()
	OS.delay_msec(120)
	for i in range(4):
		await get_tree().process_frame
	get_tree().quit(code)
```

## `tests/Capture.tscn`

```ini
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://tests/capture.gd" id="1"]
[node name="Capture" type="Node"]
script = ExtResource("1")
```

## `tests/Tests.tscn`

```ini
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://tests/gameplay_test.gd" id="1"]
[node name="Tests" type="Node"]
script = ExtResource("1")
```

## `tests/Traverse.tscn`

```ini
[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://tests/traverse.gd" id="1"]
[node name="Traverse" type="Node"]
script = ExtResource("1")
```
