extends Node3D
## Small, replaceable assemblies on the original two boards. Axes face south.
const Parts=preload("res://view/pieces.gd")
const Map=preload("res://core/strand.gd")
const Rig=preload("res://core/salvage.gd")
const Marine=preload("res://view/marine_part.gd")
const BRONZE="ce9355"
const DARK="26333a"
const PATINA="356566"
const RED="cb4c33"
const HEMP="e5ba77"
const AXIS=Vector3(PI*.5,0.,0.)
const TIP=Vector3(1.34,1.37,0.)
var bearing:=Parts.new()
var base:=Parts.new()
var station:=Marine.new()
var cradle:=Marine.new()
var casing:=Marine.new()
var pawl:=Parts.new()
var rod:=Parts.new()
var slider:=Parts.new()
const ROD:=.198
const THROW:=.054
var spool:=Parts.new()
var boom:=Parts.new()
var buoy:=Parts.new()
var crate:=Parts.new()
var brackets:=Parts.new()
var wheel:=Parts.new()
var locker:=Parts.new()
var engine:=Parts.new()
var flywheel:=Parts.new()
var slipstream:=Parts.new()
var shaft:=Parts.new()
var spin:=0.
var cable:=Parts.new()
var last:=Vector3.ZERO
var reach:=0.

func ring(parent,origin:Vector3,r:float,width:float,col:String,n:=16):
	for i in n:
		var a:=Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/n)
		var b:=Vector3.RIGHT.rotated(Vector3.BACK,(i+1)*TAU/n)
		parent.line(origin+a*r,origin+b*r,width,col)

func _ready():
	weather_station()
	for item in [bearing,base,spool,boom,buoy,crate,brackets,wheel,cable]: add_child(item)
	add_child(station)
	station.position=Map.ground(Map.POINTS.signal)+Vector3(-.203,-.062,0)
	station.mount("tide_beacon",Vector3(.954,1.857,.954),153.)
	base.add_child(cradle)
	cradle.position=Vector3(.53,.008,0)
	cradle.mount("hand_winch",Vector3(.565,.451,.453),61.)
	base.add_child(pawl)
	pawl.position=Vector3(.673,.375,.256)
	pawl.line(Vector3.ZERO,Vector3(-.047,-.058,0),.015,BRONZE)
	pawl.round_part(Vector3.ZERO,.026,.035,DARK,1.,10,AXIS)
	pawl.finish()
	bearing.position=Map.ground(Map.POINTS.rack+Vector2(.65,.51))
	bearing.rotation=Vector3(-.41,-.35,.13)
	bearing.box(Vector3(0,.04,0),Vector3(.53,.24,.41),PATINA,"stone")
	bearing.box(Vector3(0,.06,.21),Vector3(.3,.096,.028),BRONZE)
	bearing.round_part(Vector3(-.39,.126,0),.142,.32,HEMP,1.,12,AXIS)
	for z in [-.173,.173]: bearing.round_part(Vector3(-.39,.126,z),.18,.036,DARK,1.,12,AXIS)
	ring(bearing,Vector3(0,.25,.05),.18,.045,BRONZE)
	ring(bearing,Vector3(0,.25,.05),.10,.028,DARK)
	for i in 10:
		bearing.round_part(Vector3(0,.25,.085)+Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/10.)*.14,.022,.045,HEMP,1.,8,AXIS)
	for z in [-.12,.12]:
		spool.round_part(Vector3(0,0,z),.171,.025,DARK,1.,24,AXIS)
		ring(spool,Vector3(0,0,z),.167,.008,BRONZE,24)
	spool.round_part(Vector3.ZERO,.041,.54,BRONZE,1.,12,AXIS)
	for i in 9: spool.round_part(Vector3(0,0,(i-4)*.024),.131,.022,HEMP,1.,22,AXIS)
	spool.round_part(Vector3(0,0,.243),.09,.03,DARK,1.,24,AXIS)
	for tooth in 12:
		var a:=TAU*tooth/12.
		spool.box(Vector3(.098,0,.243).rotated(Vector3.BACK,a),Vector3(.029,.027,.026),BRONZE,"",Vector3(0,0,a+.18))
	spool.line(Vector3(0,0,.28),Vector3(-.191,0,.28),.023,BRONZE)
	spool.round_part(Vector3(-.191,0,.357),.032,.176,RED,1.,12,AXIS)
	for z in [.288,.436]: spool.round_part(Vector3(-.191,0,z),.035,.012,BRONZE,1.,12,AXIS)
	for z in [-.164,.164]:
		boom.line(Vector3(.67,.08,z),TIP+Vector3(0,0,z*.32),.038,PATINA)
		boom.line(Vector3(.22,.03,z),TIP,.014,HEMP)
	boom.round_part(TIP,.103,.15,BRONZE,1.,14,AXIS)
	boom.round_part(TIP,.04,.166,DARK,1.,10,AXIS)
	boom.line(Vector3(.64,.33,0),TIP+Vector3(.01,.086,0),.018,HEMP)
	cable.line(Vector3.ZERO,Vector3.DOWN,.019,HEMP)
	for i in 3: buoy.round_part(Vector3(0,.018+i*.049,0),.154-i*.019,.052,RED if i!=1 else HEMP)
	buoy.line(Vector3.ZERO,Vector3(.048,.48,0),.021,BRONZE)
	buoy.box(Vector3(.149,.39,0),Vector3(.216,.112,.018),RED,"",Vector3(0,0,-.14))
	buoy.line(Vector3.ZERO,Vector3(.12,-.55,.13),.022,RED)
	crate.box(Vector3.ZERO,Vector3(.64,.42,.414),PATINA,"stone")
	crate.box(Vector3(0,.18,0),Vector3(.68,.09,.46),DARK)
	for x in [-.23,.23]:
		crate.box(Vector3(x,0,0),Vector3(.049,.47,.466),BRONZE)
		crate.line(Vector3(x,.23,0),Vector3(0,.475,0),.019,HEMP)
	crate.box(Vector3(0,.013,.22),Vector3(.29,.122,.02),BRONZE)
	for i in 3: crate.box(Vector3(-.068+i*.066,.013,.233),Vector3(.018,.079,.01),DARK)
	for x in [-.215,.215]:
		brackets.line(Vector3(x,.058,1.12),Vector3(x,.058,1.68),.039,PATINA)
	brackets.round_part(Vector3(0,.058,1.64),.05,.43,DARK,1.,12,AXIS)
	wheel.round_part(Vector3.ZERO,.104,.38,BRONZE,1.,12,AXIS)
	for z in [-.124,.124]:
		ring(wheel,Vector3(0,0,z),.327,.025,PATINA,16)
		for i in 8:
			var v:=Vector3.RIGHT.rotated(Vector3.BACK,i*PI*.25)
			wheel.line(Vector3(0,0,z),v*.361+Vector3(0,0,z),.022,BRONZE)
	for i in 8:
		var angle:=i*PI*.25
		wheel.box(Vector3.RIGHT.rotated(Vector3.BACK,angle)*.351,Vector3(.137,.042,.354),RED if i%4==0 else "bc7941","plank",Vector3(0,0,angle))
	for item in [bearing,base,spool,boom,buoy,crate,brackets,wheel,cable]: item.finish()

func weather_station():
	for node in [locker,engine,flywheel,shaft,slipstream]: add_child(node)
	locker.position=Map.ground(Map.POINTS.signal+Vector2(.79,.25))
	locker.box(Vector3(0,.03,0),Vector3(.98,.16,.6),DARK,"plank")
	locker.box(Vector3(0,.38,-.26),Vector3(.98,.68,.085),PATINA,"stone",Vector3(-.16,0,0))
	for x in [-.417,.417]:
		locker.box(Vector3(x,.38,-.21),Vector3(.043,.67,.034),BRONZE,"",Vector3(-.16,0,0))
		locker.line(Vector3(x,.57,-.18),Vector3(x,.126,.26),.013,HEMP)
	locker.box(Vector3(0,.58,-.236),Vector3(.35,.137,.023),BRONZE)
	locker.finish()
	engine.add_child(casing)
	casing.mount("oil_engine",Vector3(.586,.519,.322),55.,PI*.5)
	# The same detachable casting sits in the maintenance box and on the deck.
	for piece in [rod,slider]: engine.add_child(piece)
	rod.line(Vector3.ZERO,Vector3.UP*ROD,.011,BRONZE)
	for y in [.0,ROD]:
		rod.round_part(Vector3.UP*y,.023,.022,DARK,1.,12,AXIS)
		rod.round_part(Vector3(0,y,.014),.012,.012,HEMP,1.,10,AXIS)
	slider.box(Vector3.ZERO,Vector3(.054,.045,.03),BRONZE)
	slider.round_part(Vector3(0,0,.018),.012,.04,DARK,1.,10,AXIS)
	for x in [.012,.082]: engine.line(Vector3(x,.265,.187),Vector3(x,.427,.187),.008,DARK)
	ring(flywheel,Vector3.ZERO,.137,.019,BRONZE,28)
	ring(flywheel,Vector3.ZERO,.119,.01,DARK,28)
	for i in 6:
		flywheel.line(Vector3.ZERO,Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/6.)*.131,.012,PATINA if i else RED)
	flywheel.round_part(Vector3(THROW,0,.028),.016,.05,BRONZE,1.,10,AXIS)
	flywheel.round_part(Vector3.ZERO,.046,.069,DARK,1.,10,AXIS)
	shaft.line(Vector3(.35,.16,1.36),Vector3(0,.058,1.535),.029,BRONZE)
	for i in 6:
		var a:=i*TAU/6.
		slipstream.line(Vector3(-.43,.02,.08*cos(a)),Vector3(-.65-.29*i/6.,.02,.18*cos(a)),.013,"a2daca")
	for node in [rod,slider,engine,flywheel,shaft,slipstream]: node.finish()

func sync_motor(s,center:Vector3,t:float,dt:float,fitted:bool):
	var stock:bool=s.motor.found<0
	var mounted:bool=fitted and s.motor.installed()
	engine.visible=stock or mounted
	flywheel.visible=engine.visible
	shaft.visible=mounted
	shaft.position=center
	var powered:bool=s.under_power() and dt>0.
	engine.position=locker.position+Vector3.UP*.119 if stock else center+Vector3(.315,.012,1.171)
	if powered:
		spin=fmod(spin+dt*20.,TAU)
		engine.position.y+=.007*sin(spin*2.)
	flywheel.position=engine.position+Vector3(.047,.166,.19)
	flywheel.rotation.z=spin
	if engine.visible:
		var crank:=Vector3.RIGHT.rotated(Vector3.BACK,spin)*THROW
		var axial:=sqrt(ROD*ROD-crank.x*crank.x)
		rod.position=Vector3(.047,.166,.239)+crank
		rod.rotation.z=atan2(crank.x,axial)
		slider.position=Vector3(.047,rod.position.y+axial,.202)
	slipstream.visible=powered
	if powered:
		slipstream.position=Vector3(center.x,s.clock().tide_level()+.024,center.z+1.62)
		slipstream.rotation.y=-s.heading.angle()
		slipstream.scale.x=1.+.19*sin(23.*t)

func sync(s,center:Vector3,t:float,dt:float,snap:bool):
	var r=s.rig
	visible=not s.whale.playing
	var fitted:bool=s.craft.lit() and r.stage>=Rig.Stage.WINCH
	var large:bool=s.skiff.stage>0
	var stern:=center+(Vector3(-1.36,.007,-.725) if large else Vector3.ZERO)
	sync_motor(s,stern,t,dt,fitted)
	var mount:=Transform3D(Basis(Vector3.UP,-PI*.5),center+Vector3(.96,.01,-.098)) if large else Transform3D(Basis.IDENTITY,center)
	bearing.visible=r.stage==Rig.Stage.BURIED
	base.visible=fitted
	base.transform=mount
	spool.visible=fitted
	spool.position=mount*Vector3(.53,.32,0.)
	spool.basis=mount.basis*Basis(Vector3.BACK,-r.lift*TAU*4.)
	pawl.rotation.z=.32 if r.slip>0. else (.16*absf(sin(spool.rotation.z*6.)) if r.winding else 0.)
	boom.visible=r.hauling
	boom.transform=mount
	var tag:=Rig.MOORING+(Vector2(.96,TIP.x-.098) if large else Vector2(TIP.x,0.))
	buoy.position=Vector3(tag.x,s.clock().tide_level()+sin(t*3.)*.036,tag.y)
	buoy.rotation.z=.11*sin(t*2.7)
	buoy.visible=fitted and r.stage==Rig.Stage.WINCH and not r.hauling and (absf(tag.x-s.boat.x)>.88 or absf(tag.y-s.boat.y)>1.57)
	crate.visible=r.hauling or (fitted and r.stage==Rig.Stage.CARGO)
	cable.visible=r.hauling
	if r.hauling:
		var hook:=mount*TIP
		var top:=hook+mount.basis*Vector3(.103,0.,0.)
		var drop:float=lerpf(3.16,.23,r.lift)
		cable.position=top
		cable.scale.y=drop
		crate.position=top-Vector3.UP*(drop+.475)
	else:
		crate.position=center+(Vector3(-1.12,.239,.25) if large else Vector3(.018,.239,1.139))
	if snap: reach=0.
	reach=move_toward(reach,float(r.hauling),dt*3.2)
	brackets.visible=fitted and r.stage==Rig.Stage.DRIVE
	brackets.position=stern
	wheel.visible=brackets.visible
	wheel.position=stern+Vector3(0,.058,1.64)
	if wheel.visible and r.engaged and s.aboard and not snap:
		var step:=center-last
		wheel.rotation.z-=(step.x if absf(step.x)>absf(step.z) else step.z)*2.55
	last=center
