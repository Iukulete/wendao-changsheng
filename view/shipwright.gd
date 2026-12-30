extends Node3D
const Map=preload("res://core/strand.gd")
const W=preload("res://core/shipwright.gd")
const Parts=preload("res://view/pieces.gd")
const SHAO=preload("res://art/Shao.png")
const LOFT=preload("res://art/Loft.png")
var camp:=Parts.new()
var shrine:=Sprite3D.new()
var man:=Sprite3D.new()
var feet:MeshInstance3D
var fire:=OmniLight3D.new()
var lantern:=OmniLight3D.new()
var vapor:=MeshInstance3D.new()
var stove:=ShaderMaterial.new()
var rig:=Parts.new()
var cloth:=ShaderMaterial.new()
var canvas:=MeshInstance3D.new()
var raised:=0.
var hot:=0.
var actor:=Map.ground(W.CAMP)
var ashes:=Map.ground(W.STOVE)
var frame:=-1

func _ready():
	add_child(camp)
	add_child(rig)
	build_loft()
	build_fire()
	build_rig()
	camp.finish()
	rig.finish()

func cutout(sp:Sprite3D,asset:Texture2D):
	sp.texture=asset
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://view/firelight.gdshader")
	mat.set_shader_parameter("sprite",asset)
	mat.set_shader_parameter("canopy",sp==shrine)
	mat.set_shader_parameter("bounds",Vector2(0,1))
	sp.material_override=mat
	sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	sp.alpha_scissor_threshold=.43
	sp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(sp)

func build_loft():
	var base:=Map.ground(Vector2(.90,-5.08))
	cutout(shrine,LOFT)
	shrine.pixel_size=.00268
	shrine.position=base+Vector3(0,1.22,0)
	camp.shadow(base,4.15,1.14)
	cutout(man,SHAO)
	man.pixel_size=.00234
	man.region_enabled=true
	feet=camp.shadow(actor,1.32,.68)
	add_child(lantern)
	lantern.position=base+Vector3(1.83,1.26,.24)
	lantern.light_color=Color("ffaf5e")
	lantern.omni_range=2.28
	# One low stool and a second glazed bowl by the fire.
	var seat:=Map.ground(Vector2(-.29,-3.14))
	camp.shadow(seat,.84,.46)
	for i in [-.21,.21]:
		camp.box(seat+Vector3(i,.10,0),Vector3(.09,.24,.24),"51321e","plank",Vector3(0,0,i*.41))
	camp.box(seat+Vector3.UP*.245,Vector3(.68,.083,.32),"a4693e","plank")
	var bowl:=seat+Vector3(.135,.36,0)
	camp.round_part(bowl,.070,.124,"a1c6c4",1.77,16)
	camp.round_part(bowl+Vector3.UP*.051,.123,.014,"1b4751",1.,16)
	camp.round_part(bowl+Vector3.UP*.065,.113,.009,"f9cc88",1.,16)
	for z in [-.017,.017]:
		camp.line(bowl+Vector3(-.17,.086,z),bowl+Vector3(.125,.07,z-.013),.009,"603421")

func build_fire():
	camp.shadow(ashes,1.46,1.18)
	for i in 10:
		var a:=TAU*i/10.
		var p:=ashes+Vector3(.396*cos(a),.043,.353*sin(a))
		camp.round_part(p,.142,.14+.044*sin(i*1.4),"53483e",.78,6,Vector3(.2,a,.1),"stone")
	for i in 5:
		var a:=TAU*i/5.
		camp.line(ashes+Vector3(.3*cos(a),.052,.3*sin(a)),ashes+Vector3(-.14*cos(a),.172,-.14*sin(a)),.055,"74351d")
	# Split bamboo tripod, black pot, bright rim and bail.
	var top:=ashes+Vector3(0,.95,-.06)
	for i in 3:
		var a:=TAU*i/3.+.38
		var bottom:=ashes+Vector3(.43*cos(a),.04,.41*sin(a))
		camp.line(bottom,top+(top-bottom)*.09,.027,"694028")
	camp.line(top,ashes+Vector3(0,.58,0),.012,"241f20")
	camp.round_part(ashes+Vector3.UP*.457,.158,.222,"2e2623",1.43,16)
	camp.round_part(ashes+Vector3.UP*.57,.235,.031,"75462a",1.,16)
	camp.round_part(ashes+Vector3.UP*.595,.22,.038,"332a27",.78,16)
	camp.round_part(ashes+Vector3.UP*.635,.044,.063,"b17238",1.,8)
	add_child(fire)
	fire.position=ashes+Vector3.UP*.44
	fire.light_color=Color("ff9e4d")
	fire.omni_range=3.68
	fire.omni_attenuation=1.14
	add_child(vapor)
	var plane:=QuadMesh.new()
	plane.size=Vector2(3.6,4.5)
	vapor.mesh=plane
	vapor.position=ashes+Vector3(0,2.34,.08)
	stove.shader=preload("res://view/hearth.gdshader")
	vapor.material_override=stove
	vapor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func build_rig():
	rig.round_part(Vector3(0,1.12,0),.049,2.24,"7a4927",.74,9,Vector3.ZERO,"plank")
	for y in [.41,.46,1.82,2.1]:
		rig.round_part(Vector3.UP*y,.059,.032,"d7ac69")
	rig.line(Vector3(.06,.45,0),Vector3(-1.45,.59,0),.038,"603622")
	rig.line(Vector3(0,2.1,0),Vector3(-1.45,.59,0),.011,"aa825a")
	var m:=ArrayMesh.new()
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 17:
		for i in 17:
			var u:=i/16.
			var v:=j/16.
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3(-.057-u*(.49+.84*v),2.05-.28*u-v*(1.56-.385*u),.01))
			if i>0 and j>0:
				var k:=j*17+i
				for l in [k-18,k-17,k,k,k-1,k-18]: st.add_index(l)
	st.generate_normals()
	st.commit(m)
	canvas.mesh=m
	cloth.shader=preload("res://view/reed_sail.gdshader")
	canvas.material_override=cloth
	rig.add_child(canvas)

func pose(idx:int):
	if frame==idx: return
	frame=idx
	var rect:Rect2=[Rect2(36,215,611,585),Rect2(760,1,398,800),Rect2(1260,1,585,800)][idx]
	man.region_rect=rect
	man.material_override.set_shader_parameter("bounds",Vector2(rect.position.x,rect.size.x)/float(SHAO.get_width()))
	man.position=actor+Vector3(0.,(rect.size.y*.5-2.)*man.pixel_size,.0)

func sync(s,center:Vector3,dark:float,dt:float,t:float,snap:bool,seat:=Vector3.ZERO):
	var here:bool=s.wright.present(s.clock().minute())
	var guest:bool=s.home.screen in ["supper","lesson"]
	var target:=1. if here else 0.
	hot=target if snap else move_toward(hot,target,dt*1.6)
	man.visible=here
	feet.visible=here and not guest
	vapor.visible=hot>.001
	var flame:=.848+.112*sin(t*8.43)+.068*sin(t*13.76)
	fire.light_energy=hot*flame*(1.94+dark*1.23)
	lantern.light_energy=hot*(.33+dark*.6)
	stove.set_shader_parameter("dusk",dark)
	stove.set_shader_parameter("strength",hot)
	pose((2 if s.wright.topic=="gift" else 1) if s.wright.talking() else 0)
	man.flip_h=not guest and s.wright.talking() and s.pos.x>W.CAMP.x
	var offset:float=[-58.5,-7.,-51.5][frame]
	var stand:Vector3=seat if guest else actor
	man.position=stand+Vector3(offset*man.pixel_size*(-1. if man.flip_h else 1.),(man.region_rect.size.y*.5-2.)*man.pixel_size,0.)
	for sprite in [man,shrine]:
		sprite.material_override.set_shader_parameter("warmth",hot*(.53+.47*flame))
		sprite.material_override.set_shader_parameter("dusk",dark)
	raised=float(s.wright.raised) if snap else move_toward(raised,float(s.wright.raised),dt*2.12)
	rig.visible=raised>.001 and s.aboard and not s.skiff.complete()
	rig.position=center+Vector3(-.55,0,-.91)
	rig.scale.y=maxf(.015,smoothstep(0.,1.,raised))
	cloth.set_shader_parameter("wind",raised)
	cloth.set_shader_parameter("dusk",dark)
