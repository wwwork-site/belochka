extends CanvasLayer
signal start_requested
signal trail_requested(index: int)
const Trails = preload("res://scripts/level/trails.gd")
var trail := 0
var choices := GridContainer.new()
var note: Label
var fade: Tween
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
var total := 0
var pad := preload("res://scripts/ui/touch_pad.gd").new()
var touch := DisplayServer.is_touchscreen_available()
var rotate := ColorRect.new()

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
	nut_icon.position = Vector2(211,27)
	nut_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	nut_icon.size = Vector2(34,38)
	nut_icon.texture = preload("res://assets/sprites/nut.svg")
	nut_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	root.add_child(nut_icon)
	counter = label("0 / 0",28)
	counter.position = Vector2(255,26)
	counter.add_theme_color_override("font_shadow_color",Color("142f30"))
	counter.add_theme_constant_override("shadow_offset_y",2)
	counter.add_theme_constant_override("shadow_offset_x",0)
	root.add_child(counter)
	pause_button = button("II",func() -> void: toggle_pause())
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left = -146
	pause_button.offset_right = -46
	pause_button.offset_top = 24
	pause_button.offset_bottom = 116
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.custom_minimum_size = Vector2(90,90)
	root.add_child(pause_button)
	add_child(pad)
	pad.hide()
	overlay = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(.055,.13,.145,.80)
	root.add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	panel = VBoxContainer.new()
	panel.custom_minimum_size = Vector2(530,0)
	panel.add_theme_constant_override("separation",12)
	center.add_child(panel)
	subtitle = label("ЛЕСНОЕ ПРИКЛЮЧЕНИЕ",20)
	subtitle.add_theme_color_override("font_color",Color("aec58a"))
	panel.add_child(subtitle)
	title = label("ACORN RUSH",64)
	panel.add_child(title)
	detail = label("Собери орехи и доберись до дупла!",26)
	panel.add_child(detail)
	choices.columns = 2
	choices.add_theme_constant_override("h_separation",12)
	choices.add_theme_constant_override("v_separation",10)
	panel.add_child(choices)
	for i in Trails.NAMES.size():
		var pick := button("",trail_requested.emit.bind(i))
		pick.custom_minimum_size = Vector2(350,82)
		pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pick.add_theme_font_size_override("font_size",27)
		choices.add_child(pick)
	primary = button("Играть с начала",on_primary)
	panel.add_child(primary)
	secondary = button("",toggle_sound)
	panel.add_child(secondary)
	note = label("",30)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(note)
	note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	note.offset_top = 45
	note.offset_bottom = 95
	note.offset_left = -300
	note.offset_right = 300
	note.add_theme_color_override("font_outline_color",Color("234537"))
	note.add_theme_constant_override("outline_size",7)
	note.hide()
	footer = label("",26)
	update_help()
	update_sound()
	footer.add_theme_color_override("font_color",Color("e7e9cc"))
	panel.add_child(footer)
	primary.grab_focus()
	pause_button.hide()
	add_child(rotate)
	rotate.color = Color("173d36")
	rotate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var hint := label("Поверни телефон боком",64)
	rotate.add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	get_viewport().size_changed.connect(check_orientation)
	get_window().focus_exited.connect(auto_pause)
	check_orientation()

func configure(index: int) -> void:
	trail = index
	subtitle.text = "ВЫБЕРИ ТРОПУ"
	var sum := 0
	for i in Trails.NAMES.size():
		sum += maxi(0, Trails.best(i))
	if sum > 0:
		subtitle.text = "ЛУЧШИЙ СБОР   ·   %d / %d" % [sum,20*Trails.NAMES.size()]
	for i in choices.get_child_count():
		var pick := choices.get_child(i) as Button
		var score := Trails.best(i)
		pick.text = "%d   %s" % [i+1,Trails.NAMES[i]]
		if score >= 0:
			pick.text += "   · %d" % score
			pick.add_theme_color_override("font_color",Color("ffdf92") if score == 20 else Color("c8f4c2"))

func flash(message: String) -> void:
	if fade:
		fade.kill()
	note.text = message
	note.modulate.a = 1
	note.show()
	fade = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	fade.tween_interval(1.7)
	fade.tween_property(note,"modulate:a",0.0,0.45)

func check_orientation() -> void:
	var size := get_viewport().get_visible_rect().size
	rotate.visible = touch and size.y > size.x
	if rotate.visible:
		auto_pause()

func auto_pause() -> void:
	if active and not get_tree().paused:
		toggle_pause()

func update_help() -> void:
	footer.text = "Слева беги, справа прыгай\nУдерживай прыжок, чтобы планировать" if touch else "Стрелки  Бег     Пробел  Прыжок и планирование\nEsc  Пауза     M  Звук"

func _input(event: InputEvent) -> void:
	if not touch and event is InputEventScreenTouch:
		touch = true
		update_help()
		check_orientation()
		sync_controls()

func toggle_sound() -> void:
	Audio.toggle_mute()
	update_sound()

func update_sound() -> void:
	secondary.text = "Звук выключен" if Audio.muted else "Звук включён"

func sync_controls() -> void:
	pause_button.visible = active and not get_tree().paused
	pad.visible = touch and pause_button.visible
	if not pad.visible:
		pad.clear()

func label(text_value: String, font_size: int) -> Label:
	var node := Label.new()
	node.text = text_value
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size",font_size)
	return node

func button(text_value: String, callback: Callable) -> Button:
	var node := Button.new()
	node.text = text_value
	node.custom_minimum_size = Vector2(0,92)
	node.add_theme_font_size_override("font_size",32)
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
		toggle_sound()
	if event.is_action_pressed("fullscreen"):
		var full: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func on_primary() -> void:
	if rotate.visible:
		return
	if completed:
		trail_requested.emit((trail+1) % Trails.NAMES.size())
	elif not active:
		active = true
		overlay.hide()
		sync_controls()
		primary.release_focus()
		start_requested.emit()
		flash(["Родной лес", "Беги по шляпкам грибов!", "Держи прыжок над рекой", "От гриба — к звёздам!"][trail])
	else:
		toggle_pause()

func toggle_pause() -> void:
	if not active or completed or (rotate.visible and get_tree().paused):
		return
	get_tree().paused = not get_tree().paused
	note.visible = not get_tree().paused and note.modulate.a > 0.0
	overlay.visible = get_tree().paused
	sync_controls()
	if get_tree().paused:
		subtitle.text = Trails.NAMES[trail]
		title.text = "Пауза"
		detail.text = "Выбор тропы начнёт её заново"
		primary.text = "Продолжить"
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
	counter.text = "%d / %d" % [value,total]
	counter.pivot_offset = counter.size*.5
	var tween := create_tween()
	counter.scale = Vector2(1.16,1.16)
	tween.tween_property(counter,"scale",Vector2.ONE,.18)

func show_result() -> void:
	completed = true
	note.hide()
	pause_button.hide()
	overlay.show()
	configure(trail)
	subtitle.text = Trails.NAMES[trail]
	title.text = "Уровень пройден!"
	title.add_theme_font_size_override("font_size",48)
	detail.text = "Орехи:  %d / %d\nВремя:  %02d:%02d" % [nuts,total,int(elapsed)/60,int(elapsed)%60]
	primary.text = "Дальше  ·  " + Trails.NAMES[trail+1] if trail+1 < Trails.NAMES.size() else "К первой тропе"
	if trail == Trails.NAMES.size()-1:
		title.text = "Белочка дома!"
	footer.text = "Все орехи дома." if nuts == total else "До следующей лесной прогулки."
	primary.grab_focus()

func death_fade() -> void:
	active = false
	sync_controls()
	note.hide()
	panel.hide()
	overlay.color = Color(.055,.13,.145,0)
	overlay.show()
	var tween := create_tween()
	tween.tween_property(overlay,"color:a",1.0,.65)
