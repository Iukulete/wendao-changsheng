extends StaticBody3D
## Portable lantern. Local origin is the sole of the lamp, 1 Godot unit = 1 m.
const MODEL := preload("res://art/old_lamp/old_lamp.glb")
const GLASS := preload("res://view/old_lamp.gdshader")
const HEIGHT := .48
const FRONT := 0.
var strength := 0.
var _target := false
var _clock := 0.
var _light := OmniLight3D.new()
var _materials: Array[ShaderMaterial] = []
var _haze := ShaderMaterial.new()
var _carrier := Node3D.new()

func _ready() -> void:
	add_child(_carrier)
	var model := MODEL.instantiate() as Node3D
	_carrier.add_child(model)
	var meshes := model.find_children("*","MeshInstance3D",true,false)
	var box := AABB()
	for m: MeshInstance3D in meshes:
		var bounds: AABB = global_transform.affine_inverse()*m.global_transform*m.get_aabb()
		box = bounds if not box.has_volume() else box.merge(bounds)
	if not box.has_volume():
		push_error("Invalid old lamp bounds")
		return
	var factor := HEIGHT/box.size.y
	_carrier.scale = Vector3.ONE*factor
	_carrier.rotation.y = FRONT
	_carrier.position = -(_carrier.basis*Vector3(box.get_center().x,box.position.y,box.get_center().z))
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.height = HEIGHT*.81
	shape.radius = .112
	collider.shape = shape
	collider.position.y = shape.height/2.
	add_child(collider)
	print("LAMP bounds=",box," height=",HEIGHT," m")
	for m: MeshInstance3D in meshes:
		m.layers = 2
		print("LAMP LOD0 triangles=",m.mesh.surface_get_array_index_len(0)/3)
		for i in m.mesh.get_surface_count():
			var original := m.get_active_material(i) as BaseMaterial3D
			if original == null or original.albedo_texture == null:
				push_error("No color map in imported lantern")
				continue
			var custom := ShaderMaterial.new()
			custom.shader = GLASS
			custom.set_shader_parameter("base_color",original.albedo_texture)
			custom.set_shader_parameter("local_space",global_transform.affine_inverse()*m.global_transform)
			print("LAMP ",original.get_class()," albedo=",original.albedo_texture.get_size()," normal=",original.normal_texture != null," rough=",original.roughness_texture != null," metal=",original.metallic_texture != null)
			if original.normal_texture != null:
				custom.set_shader_parameter("details",original.normal_texture)
			if original.roughness_texture != null:
				custom.set_shader_parameter("orm",original.roughness_texture)
			elif original is ORMMaterial3D and original.orm_texture != null:
				custom.set_shader_parameter("orm",original.orm_texture)
			m.set_surface_override_material(i,custom)
			_materials.append(custom)
	_light.omni_range = 2.8
	_light.omni_attenuation = 1.22
	_light.light_cull_mask = 1
	_light.light_color = Color("ffa246")
	_light.light_energy = 0.
	_light.position.y = .202
	add_child(_light)
	var glow := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(.95,.95)
	glow.mesh = q
	_haze.shader = preload("res://view/lantern.gdshader")
	glow.material_override = _haze
	glow.position.y = .19
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glow)

func set_lit(value: bool) -> void:
	_target = value

func _process(delta: float) -> void:
	_clock += delta
	strength = move_toward(strength,1. if _target else 0.,delta*(1.86 if _target else 2.7))
	var energy := smoothstep(0.,1.,strength)*(1.+.029*sin(_clock*6.8)+.018*cos(_clock*11.2))
	_light.light_energy = energy*.53
	_haze.set_shader_parameter("dusk",energy*.36)
	for mat in _materials:
		mat.set_shader_parameter("flame",energy)
