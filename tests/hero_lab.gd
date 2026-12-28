extends Node2D
func _ready():
	var i:=0
	for name_s in ["idle","run","jump","fall","glide","cling","wall_jump","victory"]:
		var p = preload("res://scenes/player/Player.tscn").instantiate()
		add_child(p)
		p.scale = Vector2(1.9,1.9)
		p.position = Vector2(190+i%4*310,320+floori(i/4.0)*330)
		p.locked = true
		p.state = name_s
		if i==1: p.velocity.x = 440
		if i==2: p.velocity.y = -720
		if i==3: p.velocity.y = 720
		if i==5: p.facing = -1; p.position.x -= 65
		if i==6: p.velocity.y = -740; p.position.x += 35
		if i==4: p.velocity.y = 130
		i+=1
