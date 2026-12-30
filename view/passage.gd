extends Node3D
## The split dial is visible across the bay. Its hub, the well and the lotus share a jade glaze.
const Map=preload("res://core/strand.gd")
const P=Map.Passage
const Parts=preload("res://view/pieces.gd")
const MOON:=Vector3(30.16,2.68,-5.4)
var masonry:=Parts.new()
var dial:=Parts.new()
var planter:=Parts.new()
var silk:=MeshInstance3D.new()
var dew:=MeshInstance3D.new()
var pearl:=StandardMaterial3D.new()
var spring:=OmniLight3D.new()
var petal_light:=OmniLight3D.new()
var petal:=SphereMesh.new()
var basin:=Map.ground(P.WELL)
var trail:=MultiMesh.new()

func _ready():
	for child in [masonry,dial,planter,silk,dew,spring,petal_light]: add_child(child)
	pearl.albedo_color=Color("b3ffee")
	pearl.emission_enabled=true
	pearl.emission=Color("53dfd2")
	petal.radial_segments=8
	petal.rings=4
	dew.mesh=petal
	dew.material_override=pearl
	spring.light_color=Color("65e4d0")
	spring.omni_range=4.1
	spring.position=basin+Vector3.UP*1.49
	petal_light.light_color=Color("7be2d3")
	petal_light.omni_range=1.72
	build_jetty()
	build_moon()
	build_spring()
	build_silk()
	for batch in [masonry,dial,planter]: batch.finish()
	trail.transform_format=MultiMesh.TRANSFORM_3D
	trail.mesh=petal
	trail.instance_count=32
	var motes:=MultiMeshInstance3D.new()
	motes.multimesh=trail
	motes.material_override=pearl
	motes.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(motes)

func build_jetty():
	for i in 8:
		masonry.box(Vector3(26.85+.173*i,.395+i*.012,-3.),Vector3(.164,.104,1.58+.1*sin(i*4.)),"96663e" if i%2==0 else "af8557","plank",Vector3(0,.018*sin(i),0))
	for z in [-3.8,-2.2]:
		masonry.line(Vector3(26.76,.27,z),Vector3(28.14,.42,z),.095,"65462e")
		for x in [26.91,27.92]:
			masonry.round_part(Vector3(x,.21,z),.097,1.51,"69442a",.94,8,Vector3.ZERO,"plank")
			for j in 4: masonry.round_part(Vector3(x,.69+j*.044,z),.111,.036,"d2a365")
	# The raised ends frame an actual channel of open water.
	for sign_x in [-1,1]:
		for i in 4:
			var x:float=34.+sign_x*(1.14+.275*i)
			var y:=.55 if sign_x<0 else 1.16
			masonry.box(Vector3(x,y-.12,-3.),Vector3(.27,.25,1.22+.1*cos(i*3.)),"7e8575","stone",Vector3(.02*cos(i),0,.07*sin(i)))
		for z in [-3.58,-2.42]:
			var p:=Vector3(34.+sign_x*1.36,.65 if sign_x<0 else 1.25,z)
			masonry.round_part(p-Vector3.UP*.84,.155,2.29,"43555a",.85,6,Vector3.ZERO,"stone")
			masonry.round_part(p+Vector3.UP*.255,.18,.094,"c59350",.94,6)
			masonry.part(petal,pearl,p+Vector3.UP*.34,Vector3(.13,.16,.13))
	for i in 9:
		var p:=Map.ground(Vector2(28.27+.41*i,-2.94+.09*sin(i)))
		masonry.box(p-Vector3.UP*.03,Vector3(.395,.073,.77+.18*cos(i*3.)),"918b77","stone",Vector3(0,.055*sin(i*2.),0))

func build_moon():
	dial.position=MOON
	var jade:=masonry.paint("4f9989")
	jade.emission_enabled=true
	jade.emission=Color("144842")
	# Broken bronze rim with inlaid divisions and open sky on one side.
	for i in 64:
		if i in [5,6,7,8,9,10,11,12,13,14,15,16,43]: continue
		var a:=i*TAU/64.
		var u:=Vector3(cos(a),sin(a),0)
		masonry.box(MOON+u*2.21,Vector3(.249,.218,.27),"386561" if i%5 else "527269","stone",Vector3(0,0,a))
		for r in [2.1,2.32]:
			masonry.box(MOON+u*r+Vector3.BACK*.129,Vector3(.04,.231,.05),"be8a49","",Vector3(0,0,a))
		masonry.box(MOON+u*2.18+Vector3.BACK*.143,Vector3(.15 if i%4==0 else .071,.028,.036),"e9c180","",Vector3(0,0,a))
		if i%8==0: masonry.part(petal,jade,MOON+u*2.35,Vector3(.28,.28,.34))
	for k in 2:
		var ring:=TorusMesh.new()
		ring.inner_radius=1.54-.49*k
		ring.outer_radius=ring.inner_radius+.065
		ring.rings=52
		ring.ring_segments=8
		dial.part(ring,dial.paint("d9a760" if k==0 else "6abda8"),Vector3.ZERO,Vector3.ONE,Vector3(PI*.5,k*.9,0))
	for i in 8:
		var a:=TAU*i/8.
		var u:=Vector3(cos(a),sin(a),0)
		var r:=1.54 if i%2==0 else .77
		dial.line(u*.29,u*r,.021,"ce9c58")
		dial.part(petal,pearl,u*r,Vector3(.13,.13,.13))
	dial.part(petal,pearl,Vector3.ZERO,Vector3(.39,.65,.39))
	for side in [-1,1]:
		var p:=MOON+Vector3(side*1.37,-2.4,0.)
		masonry.round_part(p,.52,1.98,"445557",.72,8,Vector3.ZERO,"stone")
		for i in 3:
			masonry.round_part(p+Vector3.UP*(.75+.17*i),.56-.055*i,.148,"b3854e" if i==1 else "556967",.96,8)
		masonry.line(p+Vector3.UP,MOON+Vector3(side*1.58,-1.48,0),.104,"97703e")

func lotus(batch,base:Vector3,size:float):
	for tier in 3:
		for i in 8:
			var a:=i*PI*.25+tier*.39
			var u:=Vector3(sin(a),0,cos(a))
			var p:=base+(u*(.27-tier*.074)+Vector3.UP*(.095*tier))*size
			var mat:Material=pearl if tier==2 else batch.paint("21776d" if tier==0 else "6de2c9")
			batch.part(petal,mat,p,Vector3(.205,.09,.44-.031*tier)*size,Vector3(-.1-.42*tier,a,0))

func build_spring():
	for i in 12:
		var a:=TAU*i/12.
		var p:=basin+Vector3(.68*sin(a),.244,.68*cos(a))
		masonry.box(p,Vector3(.352,.56,.18),"525d56","stone",Vector3(0,a,0))
		masonry.box(p+Vector3.UP*.28,Vector3(.361,.117,.275),"8f9183","stone",Vector3(0,a,0))
		masonry.box(p+Vector3.UP*.153,Vector3(.364,.045,.214),"ba8850","",Vector3(0,a,0))
	masonry.round_part(basin+Vector3.UP*.48,.64,.048,"153a43",1.,32)
	lotus(masonry,basin+Vector3.UP*.57,1.13)
	planter.round_part(Vector3.UP*.104,.181,.205,"315f5a",1.25,12)
	for y in [.05,.205]: planter.round_part(Vector3.UP*y,.237,.037,"d8a45c")
	lotus(planter,Vector3.UP*.285,.77)
	planter.part(petal,pearl,Vector3.UP*.565,Vector3(.133,.166,.133))

func build_silk():
	var base:=Map.ground(P.LEDGE)+Vector3(.41,-.08,-.51)
	masonry.round_part(base+Vector3.UP*.86,.085,1.9,"67472f",.72,10,Vector3.ZERO,"plank")
	masonry.round_part(base+Vector3.UP*1.67,.11,.125,"c69958",.89,8)
	masonry.line(base+Vector3(-.32,1.51,0),base+Vector3(.43,1.51,0),.047,"9e7742")
	var strip:=PlaneMesh.new()
	strip.orientation=PlaneMesh.FACE_Z
	strip.size=Vector2(1.68,.29)
	strip.subdivide_width=30
	silk.mesh=strip
	silk.position=base+Vector3(.84,1.43,0)
	var m:=ShaderMaterial.new()
	m.shader=preload("res://view/red_thread.gdshader")
	silk.material_override=m

func sync(s,center:Vector3,dark:float,t:float):
	var a=s.passage
	dial.rotation=Vector3(.13*sin(t*.69),.34+.4*sin(t*.48),t*.17)
	pearl.emission_energy_multiplier=.55+.34*dark+.12*sin(t*2.)
	silk.visible=not a.thread
	dew.visible=a.ready(s.cycle())
	dew.position=basin+Vector3.UP*(1.21+.064*sin(t*2.59))
	dew.scale=Vector3(.226,.294,.226)
	spring.light_energy=(1.52 if dew.visible else .48)*(.87+dark*.47)
	planter.visible=a.planted and s.craft.lit()
	planter.position=center+(Vector3(.98,.018,-.44) if s.skiff.stage>0 else Vector3(-.405,.018,.91))
	petal_light.position=planter.position+Vector3.UP*.61
	petal_light.light_energy=(1.22 if a.blooms(s.cycle()) else .67) if planter.visible else 0.
	var from:=Map.ground(a.launch)
	var to:=Map.ground(s.pos)
	for i in 32:
		var phase:=fposmod(i*.618+t*.24,1.)
		var size:=.017+.034*sin(phase*PI)
		var pt:=basin+Vector3(cos(i+t)*(.51+phase),.57+phase*1.74,sin(i+t)*.69)
		if a.leap>0.:
			var u:=clampf(1.-a.leap/P.FLIGHT-i*.009,0.,1.)
			pt=arc(from,to,u)+Vector3(.066*cos(i),.26*phase,sin(i*4.)*.177)
			size*=1.71
		elif i<15 and a.awakened and not s.aboard:
			pt=Map.ground(Map.BANK if i%2 else Map.POINTS.shore)+Vector3(.39*sin(i+t),.04+.68*phase,.36*cos(i+t))
		trail.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*size),pt))

static func arc(from:Vector3,to:Vector3,u:float)->Vector3:
	var step:=smoothstep(0.,1.,u)
	return from.lerp(to,step)+Vector3.UP*(sin(PI*u)*(.72+.28*cos(4.*PI*u)))
