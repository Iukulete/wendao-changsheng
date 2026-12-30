extends Camera3D
const Plan = preload("res://core/port_plan.gd")
const BAY = preload("res://art/Bay.png")
const TIDE = preload("res://view/tide.gdshader")
var sky := StandardMaterial3D.new()
var ocean := ShaderMaterial.new()
var sun := DirectionalLight3D.new()
var focus := Vector3.ZERO
var zoom := 14.2
var yaw := -.32
var dusk := 0.0
var backdrop := MeshInstance3D.new()

func build():
	projection = PROJECTION_ORTHOGONAL
	size = zoom
	far = 110.
	current = true
	environment = Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("d3dffa")
	sun.rotation_degrees = Vector3(-44,128,0)
	sun.light_color = Color("ffdfb0")
	sun.shadow_enabled = true
	sun.shadow_bias = .035
	sun.shadow_normal_bias = .65
	sun.directional_shadow_max_distance = 50
	get_parent().add_child(sun)
	sky.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sky.albedo_texture = BAY
	var quad := QuadMesh.new()
	quad.size = Vector2(2,1)
	backdrop.mesh = quad
	backdrop.material_override = sky
	backdrop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(backdrop)
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(120,120)
	water.mesh = plane
	ocean.shader = TIDE
	var areas := {"pier":Plan.PIER,"bridge":Plan.BRIDGE,"deck":Plan.DECK}
	for id in areas:
		var r: Rect2 = areas[id]
		ocean.set_shader_parameter(id,Vector4(r.get_center().x,r.get_center().y,r.size.x*.5,r.size.y*.5))
	water.material_override = ocean
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.position.y = -1.12
	get_parent().add_child(water)

func sync(world,delta: float, snap := false):
	var p: Vector2 = world.pos
	var follow := clampf(.59+(14.2-zoom)*.06,.52,.95)
	var lift := minf(2.72,zoom*.22)
	var aim := Vector3(1.5,3.23,.74).lerp(Vector3(p.x,Plan.ground(p)+lift,p.y),follow)
	aim.x -= smoothstep(2.,6.,-p.x)*1.22*clampf((zoom-8.)/6.,0.,1.)
	aim.y -= smoothstep(1.,5.,-p.x)*.48
	var weight := 1. if snap else 1.-exp(-6.*delta)
	focus = focus.lerp(aim,weight)
	size = lerpf(size,zoom,weight)
	position = focus+Vector3(sin(yaw),.54,cos(yaw))*24.
	look_at(focus)
	var span := maxf(1.06,get_viewport().get_visible_rect().size.aspect()*.54)*size
	backdrop.scale = Vector3.ONE*span
	backdrop.position = Vector3(-focus.x*.04,span*.28,-72)
	dusk = move_toward(dusk,1. if world.night else 0.,1. if snap else delta*.84)
	sky.albedo_color = Color.WHITE.lerp(Color("4f5488"),dusk)
	ocean.set_shader_parameter("night",dusk)
	sun.light_energy = lerpf(.65,.23,dusk)
	sun.light_color = Color("ffe8d1").lerp(Color("86aeff"),dusk)
	environment.ambient_light_energy = lerpf(.51,.31,dusk)
