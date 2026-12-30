extends Node3D
## The folded planks travel on the original raft. At anchor they open onto the clear side.
const Parts=preload("res://view/pieces.gd")
const Map=preload("res://core/strand.gd")
const Home=preload("res://core/boat_home.gd")
const Kiln=preload("res://view/ceramic_stove.gd")
var salvage:=Parts.new()
var bundle:=Parts.new()
var wing:=Parts.new()
var stove:=Kiln.new()
var cold_stove:=Kiln.new()
var table:=Parts.new()
var net:=Parts.new()
var pennant:=Parts.new()
var marker:=Parts.new()
var lift_age:=1.
var lift_from:=Vector3.ZERO
var second:=Parts.new()
var pole:=Parts.new()
var bob:=Parts.new()
var line:=MeshInstance3D.new()
var thread:=ImmediateMesh.new()
var fire:=OmniLight3D.new()
var vapor:=MeshInstance3D.new()
var coal:=ShaderMaterial.new()
var pearl:=StandardMaterial3D.new()
var ball:=SphereMesh.new()
var weight:=0.
var hot:=0.
var simmer:=0.
var last_batch:=-1
var guest:=Vector3.ZERO
var mark:=Vector3.ZERO
var float_pos:=Vector3.ZERO
var center:=Vector3.ZERO
var side:=1.
var catch_age:=1.
var catch_start:=Vector3.ZERO
var fish:=Parts.new()
var tail:=Parts.new()
var scales:=StandardMaterial3D.new()

func _ready():
	for part in [salvage,bundle,wing,pole,line,bob,net]: add_child(part)
	net.add_child(marker)
	marker.add_child(pennant)
	for part in [stove,table]: wing.add_child(part)
	table.add_child(second)
	stove.add_child(fire)
	stove.add_child(vapor)
	pearl.albedo_color=Color("ffd994")
	pearl.emission_enabled=true
	pearl.emission=Color("ff9a39")
	pearl.emission_energy_multiplier=.96
	ball.radial_segments=10
	ball.rings=5
	wreck()
	hull()
	kitchen()
	tackle()
	add_child(fish)
	fish.add_child(tail)
	fish.visible=false
	scales.emission_enabled=true
	scales.emission_energy_multiplier=.47
	fish.part(ball,scales,Vector3.ZERO,Vector3(.45,.183,.127))
	fish.part(ball,fish.paint("f4dfb4"),Vector3(.016,-.047,.002),Vector3(.359,.097,.105))
	for i in [-1.,1.]:
		fish.part(ball,fish.paint("112331"),Vector3(.15,.02,.049*i),Vector3.ONE*.033)
		fish.part(ball,scales,Vector3(-.022,-.015,.081*i),Vector3(.16,.051,.044),Vector3(0,i*.37,.37))
		tail.part(ball,scales,Vector3(-.068,i*.054,0),Vector3(.216,.065,.041),Vector3(0,0,-i*.56))
	tail.position.x=-.18
	fish.finish()
	tail.finish()
	for part in [salvage,bundle,wing,table,net,marker,pennant,second,pole,bob]: part.finish()

func wreck():
	salvage.position=Map.ground(Home.RACK)
	salvage.rotation.y=-.23
	for i in 6:
		salvage.box(Vector3(0,.104,(i-2.5)*.164),Vector3(1.57+.29*sin(i*3.),.135,.155),"8a623c" if i%2 else "ba8854","plank",Vector3(0,.044*sin(i),0))
	for x in [-.52,.46]:
		salvage.box(Vector3(x,.167,0),Vector3(.125,.11,1.21),"493727","plank")
	salvage.add_child(cold_stove)
	cold_stove.position=Vector3(-.17,.172,.06)
	cold_stove.rotation.y=-.29
	salvage.line(Vector3(-.77,.21,-.3),Vector3(1.,.72,-.3),.033,"ce9a53")
	for i in 3:
		salvage.round_part(Vector3(.56,.38+.068*i,.29),.176,.064,"b6743b",1.,12)
	for i in 3:
		bundle.round_part(Vector3((i-1)*.09,.101,0),.06,1.63,"a8773e",.93,8,Vector3(PI*.5,0,0),"plank")
	for z in [-.57,.57]:
		bundle.box(Vector3(0,.11,z),Vector3(.301,.18,.078),"c38b54")
	bundle.box(Vector3(0,.19,.05),Vector3(.24,.14,.56),"2c6866")

func hull():
	for i in 13:
		var at:=Vector3(1.39,-.059,(i-6)*.205)
		wing.box(at,Vector3(1.43+.035*cos(i),.106,.197),["9c623c","b77849","c49262","936041"][i%4],"plank")
		for x in [-.58,.58]:
			wing.round_part(at+Vector3(x,.058,0),.02,.013,"3d3029",1.,7)
	for x in [.71,1.96]:
		wing.round_part(Vector3(x,-.165,0),.135,2.89,"794327",1.,10,Vector3(PI*.5,0,0),"plank")
		for z in [-1.18,-.33,.33,1.18]:
			wing.box(Vector3(x,-.022,z),Vector3(.26,.085,.103),"4a6861")
			wing.round_part(Vector3(x,.027,z),.037,.018,"daa464",1.,8)
	# A reed shade, secured by two stays. Open at the front so the pot stays visible.
	for x in [.66,2.09]:
		wing.line(Vector3(x,0,-1.16),Vector3(x,2.02,-1.16),.041,"936132")
		wing.line(Vector3(x,1.38,-1.16),Vector3(x,1.98,-.47),.024,"aa804a")
		for i in 5: wing.round_part(Vector3(x,1.26+.027*i,-1.16),.054,.024,"c49657")
	for j in 12:
		wing.round_part(Vector3(1.37,2.02+.12*sin(j*.28),-1.36+.081*j),.047,1.93,"99714b" if j%2 else "b78b57",1.,7,Vector3(0,0,PI*.5))
	for z in [-1.35,-.45]:
		wing.line(Vector3(.38,2.024,z),Vector3(2.36,2.024,z),.052,"664332")
	wing.box(Vector3(1.37,1.955,-.424),Vector3(1.87,.115,.039),"246461")
	wing.box(Vector3(1.37,1.902,-.406),Vector3(1.86,.021,.031),"d5a05a")
	for i in 4:
		wing.line(Vector3(2.16+i*.038,1.92,-.41),Vector3(2.15+i*.04,1.59-.048*sin(i),-.4),.015,"b83223")
	wing.line(Vector3(.61,1.98,-.46),Vector3(.61,1.73,-.46),.014,"452b1e")
	wing.part(ball,pearl,Vector3(.61,1.59,-.46),Vector3(.225,.281,.225))
	for y in [1.452,1.738]: wing.round_part(Vector3(.61,y,-.46),.087,.049,"563527")
	for i in 4:
		wing.box(Vector3(1.62,.026,-.71+i*.22),Vector3(.63,.044,.212),"586562" if i%2 else "455c58","plank")

func bowl(batch,p:Vector3):
	batch.round_part(p,.068,.121,"8cbabb",1.76,18)
	batch.round_part(p+Vector3.UP*.059,.117,.016,"f2dec0")
	batch.round_part(p+Vector3.UP*.072,.103,.012,"d98d43")
	for z in [.017,.038]:
		batch.line(p+Vector3(-.14,.09,z),p+Vector3(.18,.093,z-.035),.008,"663c21")

func kitchen():
	table.box(Vector3(0,.24,0),Vector3(.78,.084,.58),"99603c","plank")
	for i in [-1,1]:
		table.box(Vector3(.288*i,.116,0),Vector3(.056,.236,.41),"683824","plank")
	bowl(table,Vector3(-.187,.34,.034))
	bowl(second,Vector3(.158,.34,-.078))
	fire.light_color=Color("ffa662")
	fire.omni_range=3.28
	fire.position=Vector3(0,.72,.08)
	vapor.mesh=QuadMesh.new()
	vapor.mesh.size=Vector2(1.91,2.39)
	vapor.position=Vector3(0,1.474,.036)
	coal.shader=preload("res://view/hearth.gdshader")
	vapor.material_override=coal
	vapor.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func tackle():
	# The red bamboo vane stands upright when the entrance shuts.
	marker.round_part(Vector3.UP*.232,.155,.063,"754b2c",.84,12)
	marker.round_part(Vector3.UP*.272,.139,.032,"e6c28c",.92,12)
	marker.line(Vector3.UP*.27,Vector3.UP*.395,.023,"513e33")
	pennant.position=Vector3.UP*.39
	pennant.line(Vector3.ZERO,Vector3.UP*.46,.018,"ecc789")
	pennant.round_part(Vector3.UP*.06,.026,.066,"407a70")
	for i in 5:
		var width:=.218-.029*i
		pennant.box(Vector3(width*.5,.407-i*.028,0),Vector3(width,.029,.018),"bf3727" if i!=1 else "ffbf78")
	for i in 8:
		var a:=TAU*i/8.
		net.line(Vector3(.186*cos(a),-.13,.186*sin(a)),Vector3(.122*cos(a),.23,.122*sin(a)),.011,"bb955b")
	for i in 6:
		net.round_part(Vector3.UP*(i*.062-.107),.177-i*.011,.024,"986e38",1.,10)
	net.line(Vector3(-.32,.045,0),Vector3(0,.259,0),.014,"e6bc7e")
	pole.line(Vector3(.21,.88,.18),Vector3(1.91,1.62,1.59),.024,"bc853f")
	pole.line(Vector3(1.91,1.62,1.59),Vector3(2.36,1.67,1.96),.013,"deab64")
	bob.round_part(Vector3.UP*.085,.044,.217,"f1e2b6",.62,10)
	bob.round_part(Vector3.UP*.216,.028,.101,"e44421")
	bob.part(ball,pearl,Vector3.UP*.29,Vector3.ONE*.071)
	line.mesh=thread
	var m:=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color("e0cca0")
	line.material_override=m
	line.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func lift_net(kind:int):
	lift_from=net.position
	lift_age=0.
	if kind>=0:
		haul(kind==1)
		catch_start=lift_from+Vector3.UP*.25

func show_net(s,dt:float,t:float,snap:bool):
	if snap or not s.home.anchored or s.net.out(): lift_age=1.
	lift_age=minf(1.,lift_age+dt/.88)
	net.visible=s.home.invited and (wing.visible or s.net.out()) and not s.whale.playing
	marker.visible=s.net.out()
	if not net.visible: return
	if marker.visible:
		net.position=Vector3(Map.PIER.x+(5.12 if s.skiff.complete() else 2.75),s.clock().tide_level()+.036+.028*sin(t*3.1),Map.PIER.y-.77)
		net.rotation.z=.06*sin(t*2.3)
		pennant.rotation.z=.075*sin(t*6.) if s.net.ready() else -1.39
	else:
		net.rotation.z=0.
		var hook:=wing.to_global(Vector3(2.29,-.07,.06))
		net.position=lift_from.lerp(hook,lift_age)+Vector3.UP*(lift_age*(1.-lift_age)*2.7)

func haul(rare:bool):
	catch_age=0.
	catch_start=float_pos
	scales.albedo_color=Color("ffba42" if rare else "bcdfd9")
	scales.emission=Color("ff9b28" if rare else "93c4ce")

func leap(dt:float,boat:Vector3):
	catch_age=minf(1.,catch_age+dt/.88)
	fish.visible=catch_age<1.
	if not fish.visible: return
	var u:=catch_age
	var arc:=4.*u*(1.-u)
	fish.position=catch_start.lerp(boat+Vector3(side*.84,.15,.31),u)+Vector3.UP*(1.47*arc)
	var turn:=Basis(Vector3.UP,PI if side>0. else 0.)
	fish.basis=turn*Basis(Vector3.BACK,1.11-2.12*u)*Basis(Vector3.RIGHT,.33*sin(u*25.))
	tail.rotation.y=.84*sin(37.*u)

func sync(s,boat:Vector3,dark:float,dt:float,t:float,snap:bool):
	var h=s.home
	var setting:bool=h.screen=="layout"
	var active:bool=setting or h.anchored
	var eating:bool=h.screen in ["alone","supper","lesson"]
	var fishing:bool=h.screen=="line"
	var large:bool=s.skiff.stage>0
	var front:bool=large and absf(s.boat.x-Map.MARKER.x)<2.38 and s.boat.y>Map.MARKER.y
	var rail:=1. if front else -1.
	side=1. if large else h.wing(s.boat)
	if snap or not active or fishing: catch_age=1.
	leap(dt,boat)
	center=boat+Vector3(side*.72,.81,0)
	guest=boat+Vector3(side*1.58,.018,-.384)
	mark=boat+Vector3(0,.018,-.19)
	if large:
		center=boat+Vector3(.22,1.02,rail*.94)
		guest=boat+Vector3(-.384,.248,rail*1.89)
		mark=boat+Vector3(.08,.018,-.08)
	weight=float(active) if snap else move_toward(weight,float(active),dt*3.05)
	if snap or not active: simmer=0.
	elif last_batch>=0 and s.motor.batches>last_batch: simmer=1.8
	last_batch=s.motor.batches
	simmer=maxf(0.,simmer-dt)
	var cooking:=maxf(float(eating),smoothstep(.0,1.27,simmer))
	if h.screen=="cook": cooking=maxf(.36,cooking)
	hot=move_toward(hot,cooking,1. if snap else dt*2.6)
	salvage.visible=not h.kit
	bundle.visible=h.kit and s.craft.lit() and not active
	bundle.position=boat+(Vector3(.17,.01,-.588) if large else Vector3(-.53,0,-.136))
	bundle.rotation.y=PI*.5 if large else 0.
	bundle.scale=Vector3.ONE*(.69 if large else 1.)
	wing.visible=active
	wing.position=boat
	wing.basis=Basis(Vector3.BACK,-side*.62*(1.-smoothstep(0.,1.,weight)))*Basis.from_scale(Vector3(side,1.,1.))
	if large:
		wing.position+=Vector3(0.,.23,rail*.31)
		wing.basis=Basis(Vector3.UP,PI*.5)*wing.basis
		if front: wing.basis=Basis.from_scale(Vector3(1.,1.,-1.))*wing.basis
	var reverse:bool=h.proposed if setting else h.aft
	stove.position=Vector3(1.78 if reverse else .97,.016,.823)
	table.position=Vector3(1.02 if reverse else 1.77,.016,.72)
	second.visible=h.invited
	show_net(s,dt,t,snap)
	fire.light_energy=(.53+.63*dark+.97*hot)*(.95+.079*sin(t*9.1))
	coal.set_shader_parameter("strength",.41+.59*hot)
	coal.set_shader_parameter("dusk",dark*.53)
	pole.visible=fishing
	line.visible=fishing
	bob.visible=fishing
	if not fishing: return
	pole.position=boat
	pole.scale.x=side
	var dip:=.32 if h.hooked() else .083*exp(-18.*absf(h.age-h.bite*.54))
	float_pos=boat+Vector3(side*3.11,s.clock().tide_level()-boat.y+.024*sin(t*6.7)-dip,2.39)
	bob.position=float_pos
	var tip:=boat+Vector3(side*2.36,1.67,1.96)
	thread.clear_surfaces()
	thread.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for i in 13:
		var u:=i/12.
		var slack:=.067 if h.hooked() else .19
		thread.surface_add_vertex(tip.lerp(float_pos+Vector3.UP*.27,u)-Vector3.UP*slack*sin(u*PI))
	thread.surface_end()
