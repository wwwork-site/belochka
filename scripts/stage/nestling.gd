extends "res://scripts/stage/studio.gd"
const Flock = preload("res://scripts/ui/flock.gd")
var plumage := 0
var flying := false
var target := 0.
var time := 0.
var flutter := 0.
var wings: Array[Node3D] = []

func create_chick() -> void:
	mount(86,0,112)
	var color: String = Flock.PLUMAGE[plumage]
	ball(animal,Vector3.ZERO,Vector3(19,19,18),color)
	ball(animal,Vector3(0,-7,7),Vector3(14,11,13),MILK)
	eyes(animal,7,3,15,5.25)
	bone(animal,Vector3(0,-2,17),Vector3(0,-5,27),4.9,"ff8e11",true)
	for d in [-1,1]:
		var wing := pivot(animal,Vector3(15*d,1,0))
		wings.append(wing)
		ball(wing,Vector3(7*d,0,-2),Vector3(10,4,8),color)
		ball(animal,Vector3(7*d,-18,2),Vector3(4,2.5,5),"f89d2b")
	for j in 1+plumage%3:
		bone(animal,Vector3(5*j-4,14,0),Vector3(9*j-6,27-j,-7),4,color,true)

func _process(dt: float) -> void:
	if not visible_stage(90): return
	if not stage: create_chick()
	if not Trails.option("calm"): time += dt
	flutter = lerpf(flutter,float(flying),1.-exp(-8.*dt))
	heading = lerpf(heading,target,1.-exp(-6.*dt))
	animal.rotation.y = .85*heading+.15*sin(time*2.+plumage)
	animal.rotation.x = .23*flutter+.09*sin(time*3.+plumage)
	animal.position.y = (2.+flutter*4.)*sin(time*4.+plumage)
	blink(time+.61*plumage)
	for i in 2:
		wings[i].rotation.z = (2*i-1)*lerpf(-.81+.11*sin(time*5),sin(time*20+plumage)*1.02,flutter)
