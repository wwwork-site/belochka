extends CanvasLayer
signal start_requested
signal trail_requested(index: int)
const Trails = preload("res://scripts/level/trails.gd")
const Postcard = preload("res://scripts/ui/postcard.gd")
const SETTINGS := {
	"gentle":"Режим", "calm":"Движение",
	"music":"Музыка", "effects":"Эффекты", "ambient":"Лес",
	"large":"Кнопки", "opacity":"Яркость кнопок", "mirror":"Прыжок"
}
const OPTIONS := {
	"quality":["Средняя","Высокая","Экономная"],"contrast":["Обычный","Высокий"], "gentle":["Приключение","Прогулка","Испытание"], "calm":["Обычное","Спокойное"],
	"large":["Обычные","Большие"], "mirror":["Справа","Слева"],
	"assist":["Обычная","Усиленная"],"shake":["Вкл","Выкл"],"height":["Низко","Выше","Высоко"],"inset":["У края","Ближе","По центру"],
	"particles":["Вкл","Выкл"],"keys":["Стрелки","A D W","J L I"],
	"opacity":["100%","75%","50%"]
}
const MORE := {"assist":"Помощь","shake":"Тряска","height":"Кнопки","inset":"Отступ","particles":"Частицы","keys":"Клавиши"}
var trail := 0
var choices := Control.new()
var note: Label
var fade: Tween
var hearts := 3
var nuts := 0
var elapsed := 0.0
var active := false
var completed := false
var root := Control.new()
var counter: Label
var heart_row := HBoxContainer.new()
var pause_button: Button
var overlay := ColorRect.new()
var panel := Postcard.new()
var backdrop := TextureRect.new()
var shade := ColorRect.new()
var mascot := preload("res://scripts/stage/nestling.gd").new()
var portrait: Squirrel
var extra := Control.new()
var options_back: Button
var home := Control.new()
var summary := Control.new()
var settings := Control.new()
const Flock = preload("res://scripts/ui/flock.gd")
var den := Control.new()
var den_stats: Label
var den_back: Button
var card_cursor := 3
var album_labels := []
var book := 0
var album := Control.new()
var album_title: Label
var album_back: Button
var album_source := "home"
var portraits: Array[Label] = []
var atlas := Control.new()
var tally: Label
var title: Label
var detail: Label
var primary: Button
var resume: Button
var footer: Label
var secondary: Button
var fields := {}
var total := 0
var pad := preload("res://scripts/ui/touch_pad.gd").new()
var touch := DisplayServer.is_touchscreen_available()
var rotate := ColorRect.new()
var bold := FontVariation.new()
var transition: Tween

func place(parent: Node, node: Control, x: float, y: float, w: float, h: float) -> void:
	parent.add_child(node)
	node.position = Vector2(x,y)
	node.size = Vector2(w,h)

func label(caption: String, pixels: int, ink := "fff4d4", outline := 5) -> Label:
	var node := Label.new()
	node.text = caption
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_override("font",bold)
	node.add_theme_font_size_override("font_size",pixels)
	node.add_theme_color_override("font_color",Color(ink))
	node.add_theme_color_override("font_outline_color",Color("203d36"))
	node.add_theme_constant_override("outline_size",outline)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

func style(fill: Color, edge: Color, depth := 5) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_corner_radius_all(32)
	box.set_border_width_all(3)
	box.shadow_color = Color("332112a8")
	box.shadow_offset = Vector2(0,depth)
	box.shadow_size = depth
	return box

func button(caption: String, callback: Callable, accent := false, pixels := 29) -> Button:
	var node := Button.new()
	node.text = caption
	node.add_theme_font_override("font",bold)
	node.add_theme_font_size_override("font_size",pixels)
	for state in ["normal","hover","pressed","focus","hover_pressed"]:
		var box := style(Color("ffbf48") if accent else Color("184d44"),Color("ffe7a1") if accent else Color("95be99"))
		if state == "focus":
			box.draw_center = false
			box.border_color = Color("fff7cd")
			box.set_border_width_all(5)
			box.shadow_size = 0
		elif state == "hover":
			box.bg_color = box.bg_color.lightened(.14)
		elif state.contains("pressed"):
			box.bg_color = box.bg_color.darkened(.1)
		node.add_theme_stylebox_override(state,box)
		var key: String = "font_color" if state == "normal" else "font_"+state+"_color"
		node.add_theme_color_override(key,Color("512c1c") if accent else Color("fff6d5"))
	node.pressed.connect(func() -> void: Audio.play_sfx("click"); callback.call())
	return node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	bold.base_font = preload("res://assets/ui/Nunito.ttf")
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plaque := Panel.new()
	plaque.add_theme_stylebox_override("panel",style(Color("123931df"),Color("e0d89a"),2))
	place(root,plaque,0,26,338,68)
	heart_row.add_theme_constant_override("separation",6)
	place(plaque,heart_row,18,15,126,38)
	for i in 3:
		var heart := TextureRect.new()
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.texture = preload("res://assets/sprites/heart.svg")
		heart.custom_minimum_size = Vector2(38,38)
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart_row.add_child(heart)
	var nut_icon := TextureRect.new()
	nut_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	nut_icon.texture = preload("res://assets/sprites/nut.svg")
	place(plaque,nut_icon,168,10,42,48)
	counter = label("0 / 0",29)
	place(plaque,counter,212,4,110,60)
	pause_button = button("II",toggle_pause,false,35)
	pause_button.focus_mode = Control.FOCUS_NONE
	place(root,pause_button,0,22,94,86)
	add_child(pad)
	pad.hide()
	note = label("",31,"fff8d9",9)
	root.add_child(note)
	note.hide()
	root.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color("173d36")
	overlay.add_child(backdrop)
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.texture = preload("res://assets/grove/valley.png")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	place(overlay,panel,0,0,1160,680)
	for page in [home,atlas,settings,summary,album,den,extra]:
		place(panel,page,0,0,1160,680)
	build_den()
	build_home()
	build_map()
	build_album()
	if bool(Trails.option("mute")) != Audio.muted:
		Audio.toggle_mute()
	build_settings()
	build_summary()
	pause_button.hide()
	add_child(rotate)
	rotate.color = Color("173d36")
	rotate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var hint := label("Поверни телефон боком",64)
	rotate.add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_viewport().size_changed.connect(check_orientation)
	get_window().focus_exited.connect(auto_pause)
	check_orientation()
	switch_to("home",primary)

func build_home() -> void:
	# Use the live animation graph. The portrait must never participate in play.
	var actor: Squirrel = preload("res://scenes/player/Player.tscn").instantiate()
	portrait = actor
	actor.locked = true
	actor.collision_layer = 0
	actor.collision_mask = 0
	actor.position = Vector2(363,515)
	actor.scale = Vector2.ONE*3.47
	home.add_child(actor)
	mascot.scale = Vector2.ONE*1.42
	mascot.target = -.72
	home.add_child(mascot)
	actor.remove_from_group("player")
	actor.set_physics_process(false)
	home.visibility_changed.connect(func() -> void: actor.art.set_process(home.is_visible_in_tree()))
	var logo := label("Белочка",125,"ffcb54",19)
	logo.add_theme_color_override("font_outline_color",Color("482239"))
	logo.add_theme_color_override("font_shadow_color",Color("482239"))
	logo.add_theme_constant_override("shadow_offset_y",10)
	logo.add_theme_constant_override("shadow_outline_size",18)
	place(home,logo,526,64,590,169)
	logo.pivot_offset = logo.size*.5
	logo.rotation_degrees = -4
	place(home,label("Сердце леса",38,"fff4ca",10),606,219,438,76)
	primary = button("   Играть",on_primary,true,42)
	place(home,primary,618,313,410,97)
	var play := Polygon2D.new()
	play.polygon = PackedVector2Array([Vector2(104,30),Vector2(104,68),Vector2(134,49)])
	play.color = Color("64371f")
	primary.add_child(play)
	place(home,button("Карта леса",show_map),574,430,239,79)
	place(home,button("Настройки",show_settings),827,430,239,79)
	place(home,button("Альбом птенцов",show_album,false,24),574,526,239,74)
	place(home,button("Мой дом",show_den,false,28),827,526,239,74)
	footer = label("",21)
	place(home,footer,451,610,710,52)
	update_help()
	var version := str(ProjectSettings.get_setting("application/config/version","4"))
	place(home,label("Версия  "+version,20),40,612,394,43)

func build_map() -> void:
	place(atlas,label("Карта леса",56,"ffe69b",10),230,2,700,88)
	tally = label("",26)
	place(atlas,tally,90,86,980,46)
	place(atlas,choices,0,0,1160,680)
	for i in Trails.NAMES.size():
		var p: Vector2 = Postcard.POINTS[i]
		var pick := button("",select_trail.bind(i),false,22)
		place(choices,pick,p.x-131,p.y+49,262,77)
		var hit := Button.new()
		hit.flat = true
		hit.focus_mode = Control.FOCUS_NONE
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit.pressed.connect(pick.pressed.emit)
		place(atlas,hit,p.x-61,p.y-48,122,96)
	place(atlas,button("Назад",back,true),250,578,273,77)
	place(atlas,button("Альбом птенцов",show_album),542,578,366,77)

func build_album() -> void:
	album_title = label("",49,"ffe392",9)
	place(album,album_title,50,2,1060,84)
	album_back = button("Назад",close_album,true)
	place(album,album_back,435,576,290,77)
	place(album,button("Первая глава",turn.bind(0),false,24),106,576,292,77)
	place(album,button("Вторая глава",turn.bind(4),false,24),761,576,292,77)
	for i in 4:
		var x := 30 + 278*i
		album_labels.append(label("",25,"ffe4a9"))
		place(album,album_labels[i],x,102,260,53)
		for j in 3:
			var caption := label("",23,"fff5dc",3)
			portraits.append(caption)
			place(album,caption,x+75,162+j*99,174,82)
	place(album,label("Прыгни с места на белом цветке и поднимись к гнезду",26),30,477,1100,74)

func show_album() -> void:
	album_source = panel.page
	turn(4 if trail>=4 else 0)
	switch_to("album",album_back)

func turn(start: int) -> void:
	book = start
	panel.chapter = book
	panel.queue_redraw()
	for i in 4: album_labels[i].text = Trails.NAMES[book+i]
	album_title.text = "Альбом птенцов   ·   %d / 24" % Trails.count_birds()
	for i in 12:
		var seen := Trails.sightings(book+i/3) & (1<<(i%3))
		portraits[i].text = Flock.NAMES[book*3+i] if seen else "Гнездо %d" % (i%3+1)

func close_album() -> void:
	if album_source == "map": show_map()
	else: back()

func select_trail(index: int) -> void:
	if not rotate.visible:
		trail_requested.emit(index)

func build_settings() -> void:
	place(settings,button("Назад",back,false,29),99,17,192,73)
	place(settings,label("Настройки",54),200,10,760,86)
	for i in SETTINGS.size():
		var key: String = SETTINGS.keys()[i]
		var field := button("",adjust.bind(key),false,27)
		place(settings,field,99+(i%2)*495,112+floori(i/2.0)*94,468,79)
		fields[key] = field
	var contrast := button("",adjust.bind("contrast"),false,27)
	fields["contrast"] = contrast
	place(settings,contrast,99,488,468,69)
	fields["quality"] = button("",adjust.bind("quality"),false,26)
	place(settings,fields["quality"],594,488,468,69)
	place(settings,button("Ещё",show_extra,false,28),871,17,192,73)
	place(extra,label("Управление и эффекты",46),30,30,1100,80)
	for i in MORE.size():
		var key: String = MORE.keys()[i]
		var control := button("",adjust.bind(key),false,27)
		fields[key] = control
		place(extra,control,99+(i%2)*495,137+floori(i/2.0)*103,468,84)
	place(extra,label("Рывок — в полёте нажми прыжок ещё раз вместе со стрелкой",26),35,443,1090,53)
	place(extra,label("Геймпад — крестовина или стик, кнопка A и Start",26),30,493,1100,54)
	options_back = button("Назад",show_settings,true)
	place(extra,options_back,394,564,372,85)
	secondary = button("",toggle_sound)
	place(settings,secondary,204,566,357,80)
	place(settings,button("Готово",back,true),580,566,357,80)
	update_sound()

func adjust(key: String) -> void:
	var audio := not OPTIONS.has(key)
	var count: int = 5 if audio else OPTIONS[key].size()
	var value := Trails.option(key,4 if audio else 0)
	Trails.set_option(key,(value+count+(-1 if audio else 1))%count)
	if audio:
		Audio.apply_settings()
	if key=="keys":
		get_parent().apply_keys()
		update_help()
	pad.layout()
	update_sound()
	panel.queue_redraw()

func update_sound() -> void:
	secondary.text = "Звук выключен" if Audio.muted else "Звук включён"
	for key in fields:
		var value := Trails.option(key,0 if OPTIONS.has(key) else 4)
		var caption: String = OPTIONS[key][value%OPTIONS[key].size()] if OPTIONS.has(key) else str(value*25)+"%"
		fields[key].text = str(SETTINGS.get(key,MORE.get(key,"Графика" if key=="quality" else "Контраст")))+"   ·   "+caption

func build_summary() -> void:
	title = label("",56,"ffde85",10)
	place(summary,title,50,43,1060,91)
	detail = label("",31)
	place(summary,detail,30,135,1100,143)
	resume = button("",on_primary,true,34)
	place(summary,resume,280,295,600,85)
	place(summary,button("Карта леса",show_map),280,403,292,79)
	place(summary,button("Настройки",show_settings),588,403,292,79)
	place(summary,button("Начать тропу заново",func() -> void: select_trail(trail),false,25),280,505,390,79)
	place(summary,button("Мой дом",show_den),687,505,193,79)

func switch_to(page: String, focus: Button) -> void:
	if panel.page=="den" and page!="den" and (active or completed): Audio.start_music(trail)
	panel.page = page
	panel.queue_redraw()
	home.visible = page == "home"
	settings.visible = page == "settings"
	atlas.visible = page == "map"
	den.visible = page == "den"
	backdrop.texture = preload("res://assets/grove/room.png") if den.visible else (preload("res://assets/grove/title.png") if home.visible else preload("res://assets/grove/valley.png"))
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE if home.visible else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	extra.visible = page == "extra"
	album.visible = page == "album"
	summary.visible = page == "summary"
	shade.color = Color("00000000") if home.visible or den.visible else (Color("0e342f55") if atlas.visible else Color("0e342fbc"))
	focus.grab_focus()
	if transition:
		transition.kill()
	panel.modulate.a = 1
	if page != "home" and not Trails.option("calm"):
		transition = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		transition.tween_property(panel,"modulate:a",1.0,.16).from(.56)

func show_map() -> void:
	configure(trail)
	switch_to("map",choices.get_child(trail))

func show_extra() -> void:
	switch_to("extra",options_back)

func show_settings() -> void:
	switch_to("settings",fields["gentle"])

func back() -> void:
	if active or completed:
		switch_to("summary",resume)
	else:
		switch_to("home",primary)

func configure(index: int) -> void:
	trail = index
	var sum := 0
	var stars := 0
	for i in choices.get_child_count():
		var pick := choices.get_child(i) as Button
		var score := Trails.best(i)
		sum += maxi(0,score)
		stars += int(Trails.star(i))
		pick.text = "%d   %s" % [i+1,Trails.NAMES[i]]
		if score >= 0:
			pick.text += "\n%d / 20" % score
			var time := int(Trails.best_time(i))
			if time > 0: pick.text += "    %02d:%02d" % [time/60,time%60]
	tally.text = "Орехи   %d / 160      ·      Звёзды   %d / 8" % [sum,stars]
	if active:
		tally.text = "Выбери тропу, чтобы начать её заново"
	panel.queue_redraw()

func flash(message: String) -> void:
	if fade:
		fade.kill()
	note.text = message
	note.modulate.a = 1
	note.show()
	check_orientation()
	fade = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	fade.tween_interval(1.7)
	fade.tween_property(note,"modulate:a",0.0,.45)

func check_orientation() -> void:
	var size := get_viewport().get_visible_rect().size
	# Keep the full panel and both exit controls inside a padded viewport.
	var room := size - Vector2(64,64)
	var fit := clampf(minf(room.x/panel.size.x,room.y/panel.size.y),.01,1.0)
	panel.scale = Vector2.ONE * fit
	panel.position = (size-panel.size*fit)*.5
	portrait.position = Vector2(clampf((size.x*.263-panel.position.x)/fit,170,325),clampf((size.y*.643-panel.position.y)/fit,430,529))
	panel.feet = portrait.position
	mascot.position = portrait.position+Vector2(127,-40)
	panel.queue_redraw()
	var margin := maxf(32,size.x*.064 if touch else 32)
	# Keep hints in the HUD row, clear of the airborne character.
	var left := margin + 362.0
	var right := size.x - margin - 120.0
	var width := maxf(note.get_minimum_size().x+16.0,1.0)
	var factor := clampf((right-left)/width,.01,1.0)
	note.size = Vector2(width,54)
	note.scale = Vector2.ONE*factor
	var x := clampf((size.x-width*factor)*.5,left,maxf(left,right-width*factor))
	note.position = Vector2(x,52.0-27.0*factor)
	heart_row.get_parent().position.x = margin
	pause_button.position.x = size.x-margin-pause_button.size.x
	rotate.visible = touch and size.y > size.x
	if rotate.visible:
		auto_pause()

func auto_pause() -> void:
	pad.clear()
	if active and not get_tree().paused:
		toggle_pause()

func update_help() -> void:
	footer.text = "Держи для полёта  •  Нажми ещё раз в прыжке для рывка" if touch else ["Стрелки — бег   Пробел — прыжок   Дважды — рывок","A D — бег   W — прыжок   Дважды — рывок","J L — бег   I — прыжок   Дважды — рывок"][Trails.option("keys")%3]

func _input(event: InputEvent) -> void:
	if not touch and event is InputEventScreenTouch:
		touch = true
		update_help()
		check_orientation()
		sync_controls()

func toggle_sound() -> void:
	Audio.toggle_mute()
	Trails.set_option("mute",int(Audio.muted))
	update_sound()

func sync_controls() -> void:
	pause_button.visible = active and not get_tree().paused
	pad.visible = touch and pause_button.visible
	if not pad.visible:
		pad.clear()

func _process(dt: float) -> void:
	if active and not completed and not get_tree().paused:
		elapsed += dt

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if overlay.visible and panel.page=="extra":
			show_settings()
		elif overlay.visible and panel.page == "album":
			close_album()
		elif overlay.visible and panel.page in ["settings","map","den"]:
			back()
		else:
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
		if trail==7: show_den()
		else: trail_requested.emit(trail+1)
	elif not active:
		active = true
		overlay.hide()
		sync_controls()
		primary.release_focus()
		start_requested.emit()
		flash(["Родной лес", "Беги по шляпкам грибов!", "Держи прыжок над рекой", "От гриба — к звёздам!", "Парящие листья подхватят тебя", "Три печати на ветках откроют золотой орех", "На льду тормози заранее", "Собери стайку у древнего дуба"][trail])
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
		title.text = "Пауза"
		detail.text = Trails.NAMES[trail]+"\nОрехи   %d / %d" % [nuts,total]
		resume.text = "Продолжить"
		switch_to("summary",resume)
	else:
		resume.release_focus()

func set_health(value: int) -> void:
	hearts = value
	for i in 3:
		var heart := heart_row.get_child(i) as TextureRect
		heart.modulate = Color.WHITE if i < value else Color(.35,.46,.43,.55)

func set_nuts(value: int) -> void:
	nuts = value
	counter.text = "%d / %d" % [value,total]
	if not Trails.option("calm"):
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
	title.text = "Белочка дома!" if trail==7 else "Тропа пройдена!"
	detail.text = Trails.NAMES[trail]+"\nОрехи  %d / %d     ·     %02d:%02d" % [nuts,total,int(elapsed)/60,int(elapsed)%60]
	if Trails.option("medal%d"%trail): detail.text += "   •   Медаль"
	if Trails.star(trail):
		detail.text += "\nЗвезда тропы открыта!"
	resume.text = "Дальше  ·  " + Trails.NAMES[trail+1] if trail+1 < Trails.NAMES.size() else "В родное дупло"
	switch_to("summary",resume)

func death_fade() -> void:
	active = false
	sync_controls()
	note.hide()
	panel.hide()
	backdrop.hide()
	shade.hide()
	overlay.color = Color(.055,.13,.145,0)
	overlay.show()
	var tween := create_tween()
	tween.tween_property(overlay,"color:a",1.0,.65)

func build_den() -> void:
	place(den,label("Дупло старого дуба",50,"ffe1a6",10),40,12,1080,86)
	var strip := Panel.new()
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_theme_stylebox_override("panel",style(Color("1b2f32cf"),Color("dfb05f"),2))
	place(den,strip,93,94,974,85)
	den_stats = label("",27,"fff8da",7)
	place(den,den_stats,18,94,1124,84)
	den_back = button("Назад",back,true)
	place(den,button("Открытки",read_card,false,23),333,303,236,65)
	place(den,button("Украшения",decorate,false,23),591,303,236,65)
	place(den,den_back,36,575,226,80)
	place(den,button("Цвет ленты",dye),278,575,284,80)
	place(den,button("Музыка",listen),578,575,220,80)
	place(den,button("Карта леса",show_map),814,575,312,80)

func show_den() -> void:
	refresh_den()
	switch_to("den",den_back)

func refresh_den() -> void:
	var count := 0
	var nuts_home := 0
	for i in 8:
		count += int(Trails.best(i)>=0)
		nuts_home += maxi(0,Trails.best(i))
	den_stats.text = "Запасы  %d / 160     •     Птенцы  %d / 24     •     Листья  %d / 8" % [nuts_home,Trails.count_birds(),Trails.leaf_count()]
	den_stats.text += "\n"+("Лес снова поёт. Все дома!" if count==8 and Trails.count_birds()==24 else "После грозы гнёзда опустели. Верни птенцов домой!" if not count else "Каждый найденный лист открывает новый цвет ленты")
	panel.queue_redraw()

func decorate() -> void:
	var completed_count := 0
	for i in 8: completed_count += int(Trails.best(i)>=0)
	if not completed_count:
		den_stats.text = "Пройди тропу, чтобы зажечь гирлянду"
		return
	var style_id := (Trails.option("garland")+1)%mini(4,1+completed_count)
	Trails.set_option("garland",style_id)
	den_stats.text = ["Гирлянда снята","Медовые огоньки","Ледяные звёзды","Лесные ягоды"][style_id]
	panel.queue_redraw()

func read_card() -> void:
	for j in 4:
		card_cursor = (card_cursor+1)%4
		if Trails.option("card%d"%(4+card_cursor)):
			den_stats.text = Trails.NAMES[4+card_cursor]+"   •   "+["У мельницы ветер пахнет яблоками.","Под старой аркой снова слышно ручей.","На снегу рядом с моими следами ещё три пары.","В окне горит свет. Меня ждут!"][card_cursor]
			return
	den_stats.text = "Открытки висят на лианах второй главы"

func dye() -> void:
	var colors := mini(5,1+Trails.leaf_count())
	Trails.set_option("dye",(Trails.option("dye")+1)%colors)
	den_stats.text = "Найди золотой лист на верхней ветке" if colors==1 else "Лента   •   "+["Мята","Рябина","Лаванда","Мёд","Небо"][Trails.option("dye")]
	panel.queue_redraw()

func listen() -> void:
	var song := Audio.playing_id
	for i in 8:
		song = (song+1)%8
		if song==0 or Trails.best(song)>=0: break
	Audio.start_music(song)
	den_stats.text = "Сейчас играет   •   "+Trails.NAMES[song]
