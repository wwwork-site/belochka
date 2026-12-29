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
	if kind=="dash":
		count = 20
		tint = Color("85fff3")
		power = 275
	var prefs = preload("res://scripts/level/trails.gd")
	if prefs.option("particles"): return
	if prefs.option("quality")==2 or prefs.option("calm"): count = mini(3,count)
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
