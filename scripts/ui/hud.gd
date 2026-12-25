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
var touch_controls: Control
var touch_device: bool = false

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
	touch_device = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	if OS.has_feature("web"):
		secondary.text = "SOUND ON / OFF"
		# Replace the desktop quit button with a browser-safe sound toggle.
		secondary.queue_free()
		secondary = button("SOUND ON / OFF", func() -> void: Audio.toggle_mute())
		panel.add_child(secondary)
		panel.move_child(secondary, footer.get_index())
	if touch_device:
		footer.text = "Поверни телефон горизонтально.\nСтрелки — бег, ↑ — прыжок и планирование."
		pause_button.custom_minimum_size = Vector2(72, 64)
		touch_controls = preload("res://scripts/ui/touch_controls.gd").new()
		root.add_child(touch_controls)
		touch_controls.hide()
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
	if is_instance_valid(touch_controls):
		touch_controls.visible = active and not completed and not get_tree().paused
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
