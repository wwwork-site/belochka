extends Node2D
## A private orthographic stage. Metres on the rig correspond to logical pixels.
const Trails = preload("res://scripts/level/trails.gd")
const SOFT = preload("res://scripts/stage/velvet.gdshader")
const INK := "2a1824"
const MILK := "fff1cd"
const FUR := "ef7123"
const PAW := "873018"
static var surfaces := {}
static var globe: SphereMesh
static var bead: SphereMesh
static var point: CylinderMesh
var stage: SubViewport
var animal: Node3D
var cover: Control
var tracked := false
var nominal := 0
var tier := -1
var heading := 1.
var parts := {}
var outline := ShaderMaterial.new()
var mode := -1
var sprite: Sprite2D

func mount(span: float, height: float, pixels: int) -> void:
	nominal = pixels
	stage = SubViewport.new()
	tier = Trails.option("quality")
	pixels = target_pixels()
	stage.size = Vector2i(pixels,pixels)
	stage.transparent_bg = true
	stage.own_world_3d = true
	stage.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	stage.handle_input_locally = false
	add_child(stage)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = span
	camera.position = Vector3(0,height,200)
	camera.far = 450
	stage.add_child(camera)
	animal = Node3D.new()
	animal.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	stage.add_child(animal)
	sprite = Sprite2D.new()
	sprite.texture = stage.get_texture()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	outline.shader = preload("res://scripts/stage/resolve.gdshader")
	sprite.material = outline
	sprite.position.y = -height
	sprite.scale = Vector2.ONE*span/pixels
	add_child(sprite)
	if not globe:
		globe = SphereMesh.new()
		globe.radius = 1
		globe.height = 2
		globe.radial_segments = 22
		globe.rings = 12
		bead = SphereMesh.new()
		bead.radius = 1
		bead.height = 2
		bead.radial_segments = 12
		bead.rings = 7
		point = CylinderMesh.new()
		point.bottom_radius = 1
		point.top_radius = .06
		point.height = 2
		point.radial_segments = 16

func surface(tint: String, shine := .095) -> ShaderMaterial:
	var key := tint+str(shine)
	if not surfaces.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = SOFT
		mat.set_shader_parameter("dye",Color(tint))
		mat.set_shader_parameter("gloss",shine)
		surfaces[key] = mat
	return surfaces[key]

func pivot(parent: Node3D, at: Vector3) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = at
	return node

func ball(parent: Node3D, at: Vector3, radii: Vector3, tint: String, shine := .095, tapered := false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = point if tapered else (bead if radii.length_squared()<108. else globe)
	node.material_override = surface(tint,shine)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	node.position = at
	node.scale = radii
	return node

func bone(parent: Node3D, a: Vector3, b: Vector3, width: float, tint: String, tapered := false) -> MeshInstance3D:
	var node := ball(parent,a,Vector3.ONE,tint,.085,tapered)
	place_bone(node,a,b,width,tapered)
	return node

func place_bone(node: Node3D, a: Vector3, b: Vector3, width: float, tapered := false) -> void:
	var d := b-a
	var rot := Quaternion(Vector3.UP,d.normalized())
	node.transform = Transform3D(Basis(rot).scaled_local(Vector3(width,d.length()*.5+(0. if tapered else width*.62),width)),(a+b)*.5)

func eyes(face: Node3D, x: float, y: float, z: float, r: float, iris := "633021") -> void:
	for sign_x in [-1,1]:
		var eye := pivot(face,Vector3(sign_x*x,y,z))
		eye.rotation.y = .44*sign_x
		parts["eye"+str(sign_x)] = eye
		ball(eye,Vector3.ZERO,Vector3(.99,1.2,.58)*r,"491c24")
		ball(eye,Vector3(0,-.03,.09)*r,Vector3(.94,1.1,.6)*r,MILK)
		var pupil := pivot(eye,Vector3(-sign_x*.07,0,.3)*r)
		parts["look"+str(sign_x)] = pupil
		ball(pupil,Vector3.ZERO,Vector3(.765,.99,.53)*r,iris,.26)
		ball(pupil,Vector3(0,.108,.22)*r,Vector3(.68,.83,.43)*r,"1b1121",.37)
		ball(pupil,Vector3(-.245,.48,.58)*r,Vector3.ONE*.226*r,"ffffff")
		ball(pupil,Vector3(.309,-.23,.585)*r,Vector3.ONE*.093*r,"ffeabf")

func blink(t: float, extra := 0.) -> void:
	var f := fmod(t,4.81)
	var shut := maxf(0.,1.-absf(f-2.7)*12.)
	shut = maxf(shut,1.-absf(f-4.31)*15.)
	for side in [-1,1]:
		parts["eye"+str(side)].scale.y = maxf(.081,1.-maxf(extra,shut))

func target_pixels() -> int:
	# Cap render targets by projected size. The title and closeups use denser meshes.
	var scale_factor := 1. if get_global_transform().get_scale().length()>2.0 else .76
	if tier==2: scale_factor *= .7
	if tier==1: scale_factor = 1.
	return maxi(80,roundi(nominal*scale_factor))

func visible_stage(margin: float) -> bool:
	if DisplayServer.get_name()=="headless": return false
	if not tracked:
		tracked = true
		var n := get_parent()
		while n and not n is CanvasLayer:
			if n.has_node("HUD"):
				cover = n.get_node("HUD").overlay
				break
			n = n.get_parent()
	if is_instance_valid(cover) and cover.visible:
		if sprite: sprite.visible = false
		return false
	var pos := get_global_transform_with_canvas().origin
	var active := is_visible_in_tree() and get_viewport_rect().grow(margin).has_point(pos)
	if sprite:
		sprite.visible = active
		if active and tier!=Trails.option("quality"):
			tier = Trails.option("quality")
			var pixels := target_pixels()
			sprite.scale *= float(stage.size.x)/pixels
			stage.size = Vector2i(pixels,pixels)
		if active and mode!=Trails.option("contrast"):
			mode = Trails.option("contrast")
			outline.set_shader_parameter("edge_strength",.95 if mode else .66)
	return active

func shadow(center: Vector2,radius: float,strength := 1.) -> void:
	draw_set_transform(center,0,Vector2(1,.19))
	for i in 6: draw_circle(Vector2.ZERO,radius*(1.-.11*i),Color(.10,.032,.105,.135*strength),true,-1,true)
	draw_set_transform(Vector2.ZERO)

# Sweep a changing oval section along an arched spine. Normals follow the taper.
func brush(parent: Node3D, centers: Array, widths: Array, tint: String) -> MeshInstance3D:
	var geom := SurfaceTool.new()
	geom.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 20
	for i in centers.size():
		var before := maxi(0,i-1)
		var after := mini(centers.size()-1,i+1)
		var tangent: Vector3 = centers[after]-centers[before]
		var slope: float = (widths[after]-widths[before])/tangent.length()
		var side := Vector3.RIGHT.cross(tangent).normalized()
		for j in N:
			var a := TAU*j/N
			var unit := Vector3.RIGHT*cos(a)+side*sin(a)
			geom.set_normal((unit-tangent.normalized()*slope).normalized())
			geom.add_vertex(centers[i]+unit*widths[i])
			if i>0:
				var b := i*N+j
				var c := i*N+(j+1)%N
				for index in [b-N,c-N,b,b,c-N,c]: geom.add_index(index)
	var plume := MeshInstance3D.new()
	plume.mesh = geom.commit()
	plume.material_override = surface(tint)
	parent.add_child(plume)
	return plume
