extends RefCounted

const NAMES := ["Родной лес", "Грибные горки", "Речные острова", "Светлячки","Янтарная осень","Древние руины","Снежные пики","Сердце леса"]
const SCENES := ["Level", "Mushrooms", "River", "Fireflies","Autumn","Ruins","Snow","Heart"]
const SAVE := "user://trails.cfg"
const VERSION := 2
static var records := ConfigFile.new()
static var loaded := false
static var writable := true

static func path(index: int) -> String:
	return "res://scenes/level/%s.tscn" % SCENES[index]

static func ensure_loaded() -> void:
	if loaded:
		return
	loaded = true
	if DisplayServer.get_name() == "headless":
		return
	var sources := [SAVE,SAVE+".bak"]
	# Godot also namespaces Web saves by project name inside IndexedDB.
	if OS.has_feature("web") or OS.get_name() in ["Windows","Linux","macOS"]:
		var previous := OS.get_user_data_dir().get_base_dir().path_join("Acorn Rush/trails.cfg")
		sources.append_array([previous,previous+".bak"])
	for source in sources:
		if FileAccess.file_exists(source) and records.load(source) == OK:
			# V1 stored only the nuts section. Keep it untouched.
			writable = int(records.get_value("meta","version",1)) <= VERSION
			return
		records.clear()

static func persist() -> void:
	if not writable or DisplayServer.get_name() == "headless":
		return
	records.set_value("meta","version",VERSION)
	if records.save(SAVE+".tmp") != OK:
		push_warning("Session only: couldn't write save")
		return
	var previous := ConfigFile.new()
	if previous.load(SAVE) == OK:
		previous.save(SAVE+".bak")
	if DirAccess.rename_absolute(SAVE+".tmp",SAVE) != OK:
		push_warning("Session only: couldn't replace save")

static func best(index: int) -> int:
	ensure_loaded()
	return clampi(int(records.get_value("nuts",SCENES[index],-1)),-1,20)

static func record(index: int, count: int) -> void:
	if count > best(index):
		records.set_value("nuts", SCENES[index], count)
		persist()

static func option(key: String, fallback: int = 0) -> int:
	ensure_loaded()
	return clampi(int(records.get_value("options",key,fallback)),0,4)

static func set_option(key: String, value: int) -> void:
	ensure_loaded()
	records.set_value("options",key,value)
	persist()

static func star(index: int) -> bool:
	return option("secret%d" % index) == 1

static func save_star(index: int) -> void:
	set_option("secret%d" % index,1)

static func best_time(index: int) -> float:
	ensure_loaded()
	return float(records.get_value("time",SCENES[index],0.0))

static func record_time(index: int, seconds: float) -> void:
	var previous := best_time(index)
	if seconds > 0 and (previous <= 0 or seconds < previous):
		records.set_value("time",SCENES[index],seconds)
		persist()

# The album accumulates sightings across runs. A trail star still requires a full flock.
static func sightings(index: int) -> int:
	if star(index): return 7
	return int(records.get_value("flock",SCENES[index],0)) & 7

static func discover(index: int, slot: int) -> bool:
	var before := sightings(index)
	var mask := before | (1 << slot)
	if before == mask: return false
	records.set_value("flock",SCENES[index],mask)
	persist()
	return true

static func count_birds() -> int:
	var total := 0
	for i in SCENES.size():
		var bits := sightings(i)
		for j in 3: total += (bits >> j) & 1
	return total

static func leaf_count() -> int:
	var found := 0
	for i in 8: found += option("leaf%d"%i)
	return found

static func ribbon() -> Color:
	return Color(["19ae9e","ff4e4e","b892ff","ffbf37","53c6ff"][option("dye")])
