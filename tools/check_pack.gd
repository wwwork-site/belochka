extends SceneTree

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1 or not ProjectSettings.load_resource_pack(args[0]):
		quit(1)
		return
	for scene in ["Level","Mushrooms","River","Fireflies","Autumn","Ruins","Snow","Heart"]:
		var path: String = "res://scenes/level/"+scene+".tscn"
		if FileAccess.file_exists(path+".remap"):
			var remap := ConfigFile.new()
			if remap.load(path+".remap") != OK:
				quit(1)
				return
			path = remap.get_value("remap","path","")
		var packed := FileAccess.open(path,FileAccess.READ)
		if packed == null or packed.get_length() < 100:
			push_error(path)
			quit(1)
			return
		print("PCK OK ",scene)
	quit(0)
