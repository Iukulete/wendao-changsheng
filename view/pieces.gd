extends Node3D
## Per-scene pool. Batch static meshes that use the same geometry and material.
const CLIFF = preload("res://view/cliff.gdshader")
const SURFACE = preload("res://view/surface.gdshader")
const MARKET = preload("res://art/Market.png")
var batches := {}
var cube := BoxMesh.new()
var cylinders := {}
var mats := {}
var sprites := []
var lights := []
var glows := []
var paper := StandardMaterial3D.new()
var rng := RandomNumberGenerator.new()

func _init():
	rng.seed = 471

func paint(color: String, texture := "") -> Material:
	var key := color + texture
	if not mats.has(key):
		if texture == "":
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(color)
			m.roughness = 1
			m.metallic_specular = 0.
			mats[key] = m
		else:
			var m := ShaderMaterial.new()
			m.shader = CLIFF if texture=="cliff" else SURFACE
			m.set_shader_parameter("tint",Color(color))
			m.set_shader_parameter("wood",texture=="plank")
			mats[key] = m
	return mats[key]

func part(mesh: Mesh, material: Material, p: Vector3, size: Vector3, rot := Vector3.ZERO):
	var key := str(mesh.get_instance_id()) + "_" + str(material.get_instance_id())
	if not batches.has(key): batches[key] = [mesh,material,[]]
	var b := Basis.from_euler(rot) * Basis.from_scale(size)
	batches[key][2].append(Transform3D(b,p))

func finish():
	for batch in batches.values():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = batch[0]
		mm.instance_count = batch[2].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,batch[2][i])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.material_override = batch[1]
		add_child(mi)
	batches.clear()

func box(p: Vector3, size: Vector3, color: String, texture := "", rot := Vector3.ZERO):
	part(cube,paint(color,texture),p,size,rot)

func round_part(p: Vector3, r: float, h: float, color: String, taper := 1.0, sides := 12, rot := Vector3.ZERO, texture := ""):
	var key := str(taper)+"_"+str(sides)
	if not cylinders.has(key):
		var mesh := CylinderMesh.new()
		mesh.radial_segments = sides
		mesh.rings = 1
		mesh.top_radius = taper
		mesh.bottom_radius = 1
		mesh.height = 1
		cylinders[key] = mesh
	part(cylinders[key],paint(color,texture),p,Vector3(r,h,r),rot)

func line(a: Vector3, b: Vector3, r: float, color: String):
	var diff := b-a
	round_part((a+b)*.5,r,diff.length(),color,1.,8,Quaternion(Vector3.UP,diff.normalized()).get_euler())

func shadow(p: Vector3, w: float, d: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(w,d)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("261b26df")
	var tex := GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(.5,.5)
	tex.fill_to = Vector2(1,.5)
	tex.gradient = Gradient.new()
	tex.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,0)])
	m.albedo_texture = tex
	plane.material = m
	node.mesh = plane
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = p + Vector3.UP*.022
	add_child(node)
	return node

func prop(idx: int, p: Vector3, height: float):
	var s := Sprite3D.new()
	s.texture = MARKET
	s.hframes = 2
	s.vframes = 2
	s.frame = idx
	s.pixel_size = height / (MARKET.get_height()*.5)
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.position = p + Vector3.UP*height*(.378 if idx<2 else .45)
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(s)
	sprites.append(s)
	shadow(p,height, height*.37)

func lantern(p: Vector3, size := 1.):
	paper.albedo_color = Color("ba3618")
	paper.emission_enabled = true
	paper.emission = Color("ff6e20")
	var globe := SphereMesh.new()
	globe.radial_segments = 12
	globe.rings = 7
	part(globe,paper,p,Vector3(.396,.52,.396)*size)
	var halo := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE*1.95*size
	halo.mesh = quad
	var flare := ShaderMaterial.new()
	flare.shader = preload("res://view/lantern.gdshader")
	halo.material_override = flare
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.position = p
	add_child(halo)
	glows.append(flare)
	for y in [-.22,.22]:
		round_part(p+Vector3.UP*y*size,.145*size,.07*size,"603b25")
	for y in [-.13,0.,.13]:
		round_part(p+Vector3.UP*y*size,(.178 if y!=0 else .204)*size,.022*size,"ffb94d")
	line(p-Vector3.UP*.22*size,p-Vector3.UP*.42*size,.031*size,"b23e24")
	var l := OmniLight3D.new()
	l.light_color = Color("ffad55")
	l.omni_range = 3.7*size
	l.position = p
	add_child(l)
	lights.append(l)

func dusk(f: float):
	paper.emission_energy_multiplier = .13+f*1.08
	for flare in glows:
		flare.set_shader_parameter("dusk",f)
	for l in lights: l.light_energy = .09+f*2.16
	for s in sprites:
		s.modulate = Color("f7ecdc").lerp(Color("777dae") if s.frame<2 else Color("c2a394"),f)
