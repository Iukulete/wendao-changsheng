extends Node3D
## The wide shot uses the current raft, lamp, outfit and optional kitchen.
## The deep channel is staged beyond the reef and never part of the sailing grid.
var whale:=preload("res://view/cangming.gd").new()
var sky:=ShaderMaterial.new()
var sea:=ShaderMaterial.new()
var spray:=ShaderMaterial.new()
var flock:=MultiMesh.new()
var foam:=MultiMesh.new()
var stage:=Node3D.new()
var previous:=-1.
var origin:=Vector3.ZERO
var foam_light:=OmniLight3D.new()

func plane(mesh:Mesh,mat:ShaderMaterial,pos:Vector3)->MeshInstance3D:
	var instance:=MeshInstance3D.new()
	instance.mesh=mesh
	instance.material_override=mat
	instance.position=pos
	instance.layers=4
	instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(instance)
	return instance

func _ready():
	add_child(stage)
	stage.visible=false
	stage.add_child(whale)
	var horizon:=QuadMesh.new()
	horizon.size=Vector2(891.,526.)
	sky.shader=preload("res://view/whale_sky.gdshader")
	plane(horizon,sky,Vector3(0,0,-238))
	var waves:=PlaneMesh.new()
	waves.size=Vector2(326,261)
	waves.subdivide_width=368
	waves.subdivide_depth=308
	sea.shader=preload("res://view/whale_sea.gdshader")
	plane(waves,sea,Vector3(0,0,-91.5))
	spray.shader=preload("res://view/whale_spray.gdshader")
	var rng:=RandomNumberGenerator.new()
	rng.seed=8134
	var drop:=QuadMesh.new()
	drop.size=Vector2.ONE
	drop.material=spray
	foam.mesh=drop
	foam.transform_format=MultiMesh.TRANSFORM_3D
	foam.use_custom_data=true
	foam.instance_count=4130
	foam.custom_aabb=AABB(Vector3(-138,-40,-113),Vector3(278,166,142))
	for i in foam.instance_count:
		foam.set_instance_transform(i,Transform3D.IDENTITY)
		var k:=.1 if i<1850 else (.3 if i<2480 else (.5 if i<3150 else (.7 if i<4070 else .9)))
		foam.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),k))
	var cloud:=MultiMeshInstance3D.new()
	cloud.multimesh=foam
	cloud.layers=4
	cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(cloud)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [Vector3(0,0,.16),Vector3(0,0,-.26),Vector3(.68,.02,-.21),Vector3(0,0,.16),Vector3(.68,.02,-.21),Vector3(1.12,-.082,.11)]:
		st.add_vertex(v)
	var feathers:=StandardMaterial3D.new()
	feathers.cull_mode=BaseMaterial3D.CULL_DISABLED
	feathers.albedo_color=Color("242e36")
	feathers.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	st.set_material(feathers)
	flock.mesh=st.commit()
	flock.transform_format=MultiMesh.TRANSFORM_3D
	flock.instance_count=58
	var gulls:=MultiMeshInstance3D.new()
	gulls.multimesh=flock
	gulls.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(gulls)
	stage.add_child(foam_light)
	foam_light.light_color=Color("86e6da")
	foam_light.position=Vector3(1.4,1.95,-1.7)
	foam_light.omni_range=6.

func set_reflection(reflection:Texture2D):
	sea.set_shader_parameter("reflection",reflection)

func frame(s,view):
	var a=s.whale
	var active:bool=a.playing
	if not active and previous<0.: return
	if active!=stage.visible:
		stage.visible=active
		view.land.visible=not active
		view.east.visible=not active
		view.camp.visible=not active
		view.home.salvage.visible=not active and not s.home.kit
		view.cam.far=365. if active else 120.
		view.reflected.far=240. if active else 110.
	if not active:
		previous=-1.
		return
	view.home.salvage.visible=false
	var t:float=a.age
	previous=t
	origin=Vector3(s.boat.x,s.clock().tide_level(),s.boat.y)
	position=origin
	whale.pose(t)
	var nose:=whale.point(6.)
	var back:=whale.point(29.)
	var tail:=whale.point(72.)
	var vent:=whale.point(16.)+Vector3(0,8.34,-.41)
	for mat in [sea,spray]:
		mat.set_shader_parameter("moment",t)
		mat.set_shader_parameter("nose",nose)
		mat.set_shader_parameter("back",back)
		mat.set_shader_parameter("tail",tail)
	spray.set_shader_parameter("vent",vent)
	sea.set_shader_parameter("roll",.33 if a.steady else 1.)
	sky.set_shader_parameter("moment",t)
	foam_light.light_energy=1.12+.54*sin(t*1.27)
	for i in 29:
		var start:=maxf(0.,t-1.4-.061*i)
		var seed:=i*8.7
		var x:=12.+sin(seed)*9.-start*(3.41+sin(seed*7.))
		var y:=5.+3.17*sin(seed*.35)+minf(start,6.)*(1.16+.45*cos(seed))+.68*sin(seed*.6+start)
		var z:=-33.+sin(1.8*seed)*4.5+start*.85
		var size:=.28+.168*(1.+sin(seed*.87))
		for k in 2:
			var side:=1. if k==0 else -1.
			var angle:=.69*sin(seed+t*6.4)*(.7+.3*sin(t*1.61+seed))+.16
			var b:=Basis(Vector3.UP,.82)*Basis(Vector3.BACK,angle*side)*Basis.from_scale(Vector3(size*side,size,size))
			flock.set_instance_transform(i*2+k,Transform3D(b,Vector3(x,y,z)))
	var reveal:=smoothstep(.27,5.18,t)
	var settle:=smoothstep(18.93,21.94,t)
	var eye:=Vector3(2.91,4.34,12.74).lerp(Vector3(3.7,4.15,18.6),reveal)
	var aim:=Vector3(3.92,.09,-26.27).lerp(Vector3(2.3,6.35,-33.),reveal)
	var fov:=lerpf(35.1,32.,reveal)
	var lens:=smoothstep(6.,9.19,t)*(1.-smoothstep(11.,15.,t))
	fov+=4.72*lens
	if t>=8.83 and t<11.26 and not a.steady:
		# A low shot just over the reef. The eye is wider than the lamp.
		eye=Vector3(-22.1,3.21,-5.46)
		aim=whale.point(13.)+Vector3(2.46,1.14,9.36)
		fov=lerpf(24.3,21.4,(t-8.83)/2.43)
	elif t>=11.26:
		var trail:=smoothstep(11.26,18.69,t)
		eye=Vector3(4.44,4.46,20.1)
		aim=Vector3(6.2,6.12+2.25*trail,-37.3)
		fov=37.4
	if a.steady:
		eye=Vector3(3.6,4.45,19.1)
		aim=Vector3(4.6,7.1,-34.)
		fov=38.5
	else:
		eye=eye.lerp(Vector3(2.68,4.74,15.5),settle)
		aim=aim.lerp(Vector3(2.86,.14,-30.),settle)
		var bump:=exp(-absf(t-6.08)*2.23)+.53*exp(-absf(t-17.63)*2.4)
		eye.y+=.115*bump*sin(26.*t)
		aim.y+=.099*bump*cos(22.*t)
	view.focus=origin+aim
	view.cam.fov=fov
	view.cam.position=origin+eye
	view.cam.look_at(view.focus)
