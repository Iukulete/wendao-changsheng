extends Node3D
## The original wharf is scenery here. Its sample ship, actor, clock and save
## never enter this scene. The strand session owns the entire voyage.
const Route=preload("res://core/fairway.gd")
const Islands=preload("res://view/islands.gd")
const Parts=preload("res://view/pieces.gd")
const GOLD:="deaa58"
const DARK:="30454c"
const BRICK:="b73f28"
var reefs:=Islands.new()
var port:=Node3D.new()
var quay:=preload("res://view/wharf.gd").new()
var cliffs:=Islands.new()
var dock:=Parts.new()
var bell:=Parts.new()
var embers:=Parts.new()
var pilot:=StandardMaterial3D.new()
var beacon:=StandardMaterial3D.new()
var lens:=SphereMesh.new()
var wheel:=Node3D.new()
var worker:=preload("res://view/traveler.gd").new()
var neighbors:=preload("res://view/quay_life.gd").new()

func _ready():
	add_child(reefs)
	add_child(port)
	for item in [quay,cliffs,dock,bell,embers,wheel]: port.add_child(item)
	port.position=Vector3(Route.PIER.x,Route.HEIGHT,Route.PIER.y)
	quay.build()
	port.add_child(worker)
	worker.build(dock)
	port.add_child(neighbors)
	cliffs.build()
	reefs.formations=cliffs.formations
	lens.radial_segments=12
	lens.rings=6
	for m in [beacon,pilot]:
		m.emission_enabled=true
		m.albedo_color=Color("b3fff0")
		m.emission=Color("49e2b8")
	for x in [19.88,25.5]: stake(Vector3(x,0.,2.69),true)
	for gate in [Route.INNER,Route.OUTER]: reef(gate)
	for i in 11:
		reefs.rock(Vector3(19.2-.48*sin(i*1.3),-.56,4.85+i*.98),.85+.29*cos(i))
		reefs.rock(Vector3(24.+i*2.9,-.54,15.86+.25*cos(i)),.74+.24*sin(i))
	for i in 16:
		var x:=37.3+i*1.03
		var h:=.94+sin(i*.57)*.64
		reefs.rock(Vector3(x,-.63,2.63+.39*sin(i)),h)
	# The same lead lights are visible both outbound and on the way back.
	reefs.finish()
	slipway()
	foundry()
	for item in [dock,bell,embers]: item.finish()

func stake(p:Vector3,red:bool):
	var col:=BRICK if red else DARK
	reefs.round_part(p+Vector3.UP*.21,.133,2.23,col,.75,10)
	for y in [.43,.5,1.12,1.28]:
		reefs.round_part(p+Vector3.UP*y,.152,.06,GOLD)
	reefs.round_part(p+Vector3.UP*1.72,.294,.26,DARK,.07,8)
	reefs.part(lens,pilot,p+Vector3.UP*1.46,Vector3(.264,.34,.264))
	if red:
		reefs.line(p+Vector3.UP*1.85,p+Vector3(-.81,1.66,.03),.045,BRICK)

func reef(gate:Rect2):
	var x:=gate.get_center().x
	for side in [-1.,1.]:
		var z:float=gate.get_center().y+side*(gate.size.y*.5+1.57)
		stake(Vector3(x,0.,z),false)
		for i in 9:
			var scale_factor:=.42+.2*sin(i*2.37)
			reefs.rock(Vector3(x+.41*sin(i*1.63),-.24,z+side*(i*.76+.31)),scale_factor+(i*.062 if side<0. else .12))
		for j in 5:
			var pt:=Vector3(x+.33*cos(j),-.05,z+side*(.48+j*.45))
			reefs.line(pt,pt+Vector3(-.15,.88+.39*sin(j*4.),-.1),.062,"754733")

func slipway():
	# The old ways disappear beneath the tide, below the fixed market pier.
	for i in 16:
		var z:=3.65+i*.23
		dock.box(Vector3(2.7,-.718,z),Vector3(2.48,.131,.207),"68432d" if i%2 else "754e34","plank")
	for x in [2.,3.4]:
		dock.box(Vector3(x,-.634,5.35),Vector3(.11,.058,3.7),GOLD)
		for j in 6: dock.round_part(Vector3(x,-.595,3.75+j*.58),.046,.035,DARK)
	# Bronze tide bell and a curved double roof on the edge of the quay.
	for x in [2.06,3.34]:
		dock.round_part(Vector3(x,1.,2.91),.085,2.1,BRICK)
		for y in [.08,.41,1.68]: dock.round_part(Vector3(x,y,2.91),.12,.069,GOLD)
	for i in 19:
		var u:=(i-9.)/9.
		var height:=2.13-.21*absf(u)+.18*pow(u,4.)
		dock.box(Vector3(2.7+u, height,2.89),Vector3(.13,.128,1.11),DARK if i%2 else "3e555b")
		dock.round_part(Vector3(2.7+u,height,3.468),.061,.042,GOLD,1.,8,Vector3(PI*.5,0,0))
	dock.box(Vector3(2.7,1.853,2.91),Vector3(1.72,.126,.23),"794123","plank")
	bell.position=Vector3(2.7,1.79,2.91)
	bell.line(Vector3.ZERO,Vector3.DOWN*.4,.037,GOLD)
	bell.round_part(Vector3.DOWN*.678,.403,.723,"587566",.65,16)
	for y in [.35,.47,.93,1.038]:
		bell.round_part(Vector3.DOWN*y,.257+y*.157,.042,GOLD,1.,16)
	bell.line(Vector3.DOWN*.96,Vector3.DOWN*1.44,.027,BRICK)
	bell.part(lens,beacon,Vector3.DOWN*1.269,Vector3.ONE*.139)
	for j in 8:
		embers.part(lens,beacon,Vector3(2.7,-.573,3.87+j*.43),Vector3(.11,.05,.18))

func foundry():
	# A treadwheel crane, its block and tackle and a drying rack of spare spars.
	for x in [-.73,.32]:
		dock.line(Vector3(x,0,-1.48),Vector3(-.39,3.54,-1.48),.108,"81472a")
	var peak:=Vector3(-3.45,3.24,-1.48)
	dock.line(Vector3(.76,2.21,-1.48),peak,.107,"a3633c")
	dock.line(Vector3(.65,.07,-1.48),Vector3(-.39,3.54,-1.48),.042,"52342b")
	dock.line(Vector3(-.39,3.54,-1.48),peak,.032,"52342b")
	for dx in [-.08,.08]:
		dock.line(peak+Vector3.RIGHT*dx,peak+Vector3(dx,-1.89,0),.017,"cd9354")
	dock.box(peak-Vector3.UP*2.,Vector3(.56,.38,.53),"975a36","plank")
	var tread:=Parts.new()
	wheel.add_child(tread)
	wheel.position=Vector3(-.52,1.39,-1.29)
	for i in 16:
		var angle:=TAU*i/16.
		var p:=Vector3(cos(angle),sin(angle),0.)
		var q:=Vector3(cos(angle+TAU/16.),sin(angle+TAU/16.),0.)
		tread.line(p,q,.081,"864534")
		if i%2==0: tread.line(Vector3.ZERO,p,.043,"bb8044")
		tread.round_part(p+Vector3.BACK*.084,.038,.046,GOLD,1.,8,Vector3(PI*.5,0,0))
	tread.round_part(Vector3.ZERO,.149,.25,DARK,1.,12,Vector3(PI*.5,0,0))
	tread.finish()
	for x in [-3.84,-1.07]:
		dock.lantern(Vector3(x,.94,3.),.72)
	for j in 3:
		dock.line(Vector3(5.29,.11+.14*j,3.16),Vector3(8.91,.11+.14*j,3.16),.08,"91653f")

func sync(s,dark:float,t:float):
	reefs.visible=s.skiff.complete() and s.pos.x>13.2 and s.pos.x<62.
	port.visible=s.boat.x>=38.
	pilot.emission_energy_multiplier=.54+dark*1.21
	if not port.visible: return
	quay.dusk(dark)
	cliffs.dusk(dark)
	dock.dusk(dark)
	wheel.rotation.z=t*.147
	var minute:float=s.clock().minute()+s.seconds
	neighbors.sync(s,minute,dark,t)
	worker.visible=minute>=360. and minute<1200.
	worker.contact.visible=worker.visible
	var at:=Route.keeper(minute)
	var step:=Route.keeper(minute+.04)-at
	var facing:=0
	if absf(step.x)>.0001: facing=1 if step.x>0. else 3
	elif s.in_port() and s.pos.distance_to(at)<1.6: facing=1 if s.pos.x>at.x else 3
	worker.sync({"pos":at-Route.PIER,"facing":facing,"distance":at.x},absf(step.x)>.0001,dark)
	var ringing:bool=s.echo==s.Echo.BELL
	var shake:float=sin(t*10.)*exp(-s.echo_age*1.23) if ringing else 0.
	bell.rotation.z=shake*.27
	embers.visible=s.route.answered
	beacon.emission_energy_multiplier=(.84+.6*dark if s.route.answered else .02)+2.1*absf(shake)
