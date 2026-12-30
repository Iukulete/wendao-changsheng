extends Node3D
## Decorative motion uses a local clock and never touches quest or save state.
var lens := ShaderMaterial.new()
var rig: Camera3D
var subject: Node3D
var clock := 0.
var leaves := MultiMesh.new()
var seeds: Array[Vector3] = []

func build(camera: Camera3D, actor: Node3D):
	rig = camera
	subject = actor
	var rng := RandomNumberGenerator.new()
	rng.seed = 7109
	var canopy := MultiMeshInstance3D.new()
	var leaf := BoxMesh.new()
	leaf.size = Vector3(.107,.014,.073)
	var dye := StandardMaterial3D.new()
	dye.albedo_color = Color("ffbd43")
	dye.roughness = 1.
	leaf.material = dye
	leaves.transform_format = MultiMesh.TRANSFORM_3D
	leaves.mesh = leaf
	leaves.instance_count = 39
	for i in leaves.instance_count:
		var tree := Vector3(8.1,6.,-7.45) if i%3==0 else Vector3(12.8,4.74,-.65)
		seeds.append(tree + Vector3(rng.randf_range(-1.76,1.21),rng.randf_range(-.96,.33),rng.randf_range(-1.57,1.83)))
	canopy.multimesh = leaves
	canopy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(canopy)
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	var glass := ColorRect.new()
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lens.shader = preload("res://view/lens.gdshader")
	glass.material = lens
	layer.add_child(glass)

func _process(delta: float):
	clock += delta
	var center := rig.unproject_position(subject.position+Vector3.UP*.63)/get_viewport().get_visible_rect().size
	lens.set_shader_parameter("center",center)
	for i in seeds.size():
		var t := fposmod(clock*(.089+.011*(i%4))+.618*i,1.)
		var angle := t*TAU*2.+i
		var offset := Vector3(-4.25*t+.46*sin(angle),-seeds[i].y*t+.12*cos(angle*2.),2.72*t+.39*sin(angle*.5))
		var size := minf(1.,minf(t,1.-t)*9.)
		var b := Basis.from_euler(Vector3(angle*1.8,angle,.7*cos(angle))).scaled(Vector3.ONE*size)
		leaves.set_instance_transform(i,Transform3D(b,seeds[i]+offset))
