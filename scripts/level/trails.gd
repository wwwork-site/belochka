extends RefCounted

const NAMES := ["Родной лес", "Грибные горки", "Речные острова", "Светлячки"]
const SCENES := ["Level", "Mushrooms", "River", "Fireflies"]
const SAVE := "user://trails.cfg"
static var records := ConfigFile.new()
static var loaded := false

static func path(index: int) -> String:
	return "res://scenes/level/%s.tscn" % SCENES[index]

static func best(index: int) -> int:
	if not loaded:
		loaded = true
		records.load(SAVE)
	return int(records.get_value("nuts", SCENES[index], -1))

static func record(index: int, count: int) -> void:
	if count > best(index):
		records.set_value("nuts", SCENES[index], count)
		if DisplayServer.get_name() != "headless" and records.save(SAVE) != OK:
			push_warning("Records available only for this session")
