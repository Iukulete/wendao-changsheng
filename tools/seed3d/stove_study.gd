extends SceneTree
## Offline 3D maquette for the galley. Only geometry and flat metal/ceramic materials.
var root3:=Node3D.new()
const COPPER:="d98a44"
const GOLD:="fac675"
const CLAY:="b9462a"
const EARTH:="612e26"
const TEAL:="215b5d"
const JADE:="55aa98"
const BLACK:="231f20"

func _initialize():
	run.call_deferred()

func part(mesh:Mesh,where:Vector3,color:String)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.metallic=.36 if color in [GOLD,COPPER] else .045
	mat.roughness=.34 if color in [TEAL,JADE] else .57
	m.mesh=mesh
	m.position=where
	m.material_override=mat
	root3.add_child(m)
	return m

func turn(y:float,height:float,r1:float,r2:float,color:String):
	var m:=CylinderMesh.new()
	m.height=height
	m.radial_segments=96
	m.bottom_radius=r1
	m.top_radius=r2
	part(m,Vector3.UP*(y+height*.5),color)

func bead(p:Vector3,sz:Vector3,c:String):
	var m:=SphereMesh.new()
	part(m,p,c).scale=sz

func cord(a:Vector3,b:Vector3,r:float,c:String):
	var m:=CylinderMesh.new()
	m.height=a.distance_to(b)
	m.top_radius=r
	m.bottom_radius=r
	var q:=part(m,(a+b)*.5,c)
	q.quaternion=Quaternion(Vector3.UP,a.direction_to(b))

func band(y:float,r:float,width:float,c:String):
	var m:=TorusMesh.new()
	m.outer_radius=r+width
	m.inner_radius=r-width
	m.rings=96
	part(m,Vector3.UP*y,c)

func at(phi:float,y:float,r:float)->Vector3:
	return Vector3(sin(phi)*r,y,cos(phi)*r)

func build():
	# Flared foot, terracotta firebox and bronze wind collar.
	turn(0,.031,.23,.23,EARTH)
	turn(.03,.039,.235,.211,TEAL)
	band(.033,.232,.008,COPPER)
	turn(.063,.145,.209,.256,CLAY)
	band(.073,.215,.008,COPPER)
	turn(.207,.043,.256,.258,CLAY)
	band(.213,.255,.006,EARTH)
	band(.241,.26,.012,COPPER)
	turn(.245,.037,.254,.259,TEAL)
	band(.282,.258,.009,GOLD)
	turn(.279,.059,.226,.211,BLACK)
	for i in 8:
		var a:=TAU*(i+.5)/8.
		cord(at(a,.275,.244),at(a,.356,.231),.025,EARTH)
		bead(at(a,.269,.263),Vector3.ONE*.022,GOLD)
	# A soot-dark arched door, copper lip and five ribs.
	for i in 25:
		var a:float=(i-12)*.039
		var h:=sqrt(maxf(0.,1.-pow(a/.48,2.)))
		cord(at(a,.091,.225),at(a,.134+.055*h,.24+.018*h),.011,BLACK)
		bead(at(a,.135+.056*h,.251+.018*h),Vector3.ONE*.022,COPPER)
		if i%4==0:
			cord(at(a,.093,.232),at(a,.135+.055*h,.251+.018*h),.007,EARTH)
		cord(at(a,.091,.226),at(a,.091,.233),.011,COPPER)
	# Three riveted wave scrolls around the chamber.
	for j in 3:
		var last:=Vector3.ZERO
		for i in 52:
			var t:=i/51.
			var phi:=1.54+TAU*j/4.+.88*(t-.5)+.24*sin(1.8*TAU*t)*t
			var y:=.146+.043*cos(1.8*TAU*t)*t
			var p:=at(phi,y,.214+(y-.063)*.325)
			if i>0: cord(last,p,.0065,GOLD)
			last=p
		bead(last,Vector3.ONE*.026,JADE)
	# Jade glazed stockpot with a raised rim. Steam and soup remain separate at runtime.
	turn(.319,.052,.177,.221,EARTH)
	turn(.37,.053,.219,.249,TEAL)
	turn(.422,.077,.249,.241,TEAL)
	band(.393,.233,.005,JADE)
	band(.492,.245,.006,COPPER)
	turn(.498,.042,.241,.224,TEAL)
	band(.529,.23,.008,JADE)
	turn(.539,.021,.226,.247,COPPER)
	band(.56,.24,.012,GOLD)
	turn(.559,.004,.224,.224,EARTH)
	turn(.562,.002,.204,.204,"b26031")
	for side in [-1.,1.]:
		for z in [-.081,.081]:
			var foot:=Vector3(side*.218,.451,z)
			var lip:=Vector3(side*.315,.513,z)
			cord(foot,lip,.021,COPPER)
			bead(lip,Vector3.ONE*.042,COPPER)
			bead(foot,Vector3.ONE*.078,COPPER)
		cord(Vector3(side*.315,.513,-.081),Vector3(side*.315,.513,.081),.026,EARTH)
		for i in 6:
			var z:float=(i-3)*.018
			cord(Vector3(side*.315,.513,z),Vector3(side*.315,.513,z+.013),.028,CLAY)
	for i in 14:
		var a:=i*TAU/14.
		bead(at(a,.448,.249),Vector3.ONE*.019,GOLD)
	bead(Vector3(0,.446,.247),Vector3(.083,.068,.022),COPPER)
	bead(Vector3(0,.446,.259),Vector3(.059,.048,.019),JADE)

func run():
	root.add_child(root3)
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("e5e7e5")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("fff6e6")
	env.ambient_light_energy=.64
	var e:=WorldEnvironment.new()
	e.environment=env
	root3.add_child(e)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=.856
	root3.add_child(camera)
	camera.position=Vector3(.89,1.32,2.69)
	camera.look_at(Vector3.UP*.289)
	camera.current=true
	for p in [Vector3(-3,5,3),Vector3(4,3,-2)]:
		var key:=DirectionalLight3D.new()
		root3.add_child(key)
		key.position=p
		key.look_at(Vector3.ZERO)
		key.light_energy=1.12 if p.x<0 else .83
		key.shadow_enabled=true
		key.directional_shadow_max_distance=6.
	build()
	for i in 5: await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	var path:=OS.get_cmdline_user_args()[0]
	if FileAccess.file_exists(path) or img.save_png(path)!=OK: quit(1)
	else:
		print("stove maquette ",img.get_size()," parts ",root3.get_child_count())
		quit()
