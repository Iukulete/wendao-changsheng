extends "res://tools/seed3d/stove_study.gd"
## Offline shipyard patterns. Axes use the same X / Y / Z convention as the game.
const INK:="192b36"
const IRON:="343b42"
const ROPE:="ebc895"
const ENAMEL:="217076"
const SCARLET:="b53223"
const PORCELAIN:="f1dfb6"

func block(at_pos:Vector3,size:Vector3,c:String,rot:=Vector3.ZERO):
	var shape:=BoxMesh.new()
	shape.size=size
	part(shape,at_pos,c).rotation=rot

func rim(p:Vector3,rad:float,b:float,c:String,rot:=Vector3.ZERO):
	var m:=TorusMesh.new()
	m.rings=96
	m.inner_radius=rad-b
	m.outer_radius=rad+b
	part(m,p,c).rotation=rot

func stud(p:Vector3,r:float,c:=GOLD):
	var m:=CylinderMesh.new()
	m.radial_segments=6
	m.top_radius=r*.88
	m.bottom_radius=r
	m.height=r*.85
	part(m,p,c).rotation.x=PI*.5

func badge(p:Vector3,r:float,n:int):
	cord(p-Vector3.BACK*.023,p,r,COPPER)
	cord(p,p+Vector3.BACK*.008,r*.81,INK)
	rim(p+Vector3.BACK*.01,r*.7,r*.052,GOLD,Vector3(PI/2,0,0))
	for i in n:
		var v:=Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/n)
		stud(p+v*r*.88+Vector3.BACK*.007,r*.072)
		cord(p+Vector3.BACK*.01+v*r*.32,p+Vector3.BACK*.01+v*r*.64,r*.056,TEAL)
	bead(p+Vector3.BACK*.011,Vector3(.66,.66,.36)*r,JADE)

func beacon():
	# Salt float, fluted skirt and battered armillary crown. No motor in the casting.
	turn(.0,.16,.33,.464,INK)
	turn(.15,.13,.465,.48,SCARLET)
	turn(.28,.09,.48,.48,PORCELAIN)
	turn(.37,.12,.48,.46,SCARLET)
	turn(.49,.093,.46,.385,TEAL)
	for y in [.16,.49]: band(y,.466,.024,IRON)
	band(.545,.42,.014,COPPER)
	for i in 12:
		var a:=TAU*i/12.
		cord(at(a,.155,.46),at(a,.498,.46),.029,TEAL)
		bead(at(a,.19,.482),Vector3.ONE*.035,COPPER)
		bead(at(a,.467,.48),Vector3.ONE*.035,GOLD)
		cord(at(a,.52,.414),at(a,.61,.256),.021,COPPER)
	turn(.58,.034,.34,.34,COPPER)
	turn(.61,.14,.284,.258,ENAMEL)
	turn(.75,.077,.274,.239,TEAL)
	for i in 16:
		var a:=TAU*i/16.
		cord(at(a,.63,.281),at(a,.734,.261),.012,INK)
	band(.757,.272,.014,GOLD)
	badge(Vector3(0,.655,.302),.102,8)
	turn(.813,.176,.168,.092,IRON)
	band(.86,.147,.021,COPPER)
	for sig in [-1.,1.]:
		cord(Vector3(sig*.19,.73,0),Vector3(sig*.434,1.023,0),.046,TEAL)
		cord(Vector3(sig*.434,1.023,0),Vector3(sig*.455,1.32,0),.041,COPPER)
		cord(Vector3(sig*.455,1.32,0),Vector3(sig*.26,1.32,0),.032,TEAL)
		bead(Vector3(sig*.44,1.32,0),Vector3.ONE*.114,GOLD)
		rim(Vector3(sig*.462,.536,.0),.073,.018,COPPER,Vector3(0.,0.,PI/2))
	var core:=Vector3.UP*1.32
	rim(core,.4,.037,COPPER,Vector3(PI/2,0,0))
	rim(core,.328,.023,GOLD,Vector3(PI/2,-.94,0))
	rim(core,.314,.017,ENAMEL,Vector3(.14,0,.32))
	for i in 20:
		var v:=Vector3.RIGHT.rotated(Vector3.BACK,TAU*i/20.)
		stud(core+v*.4+Vector3.BACK*.035,.019 if i%5==0 else .009,INK)
	cord(core-Vector3.UP*.352,core+Vector3.UP*.374,.034,COPPER)
	bead(core,Vector3.ONE*.302,JADE)
	rim(core,.144,.013,GOLD)
	turn(1.719,.07,.073,.041,TEAL)
	turn(1.783,.094,.041,.006,GOLD)

func winch():
	# Two cast cheeks support the actual winding drum and pawl added at runtime.
	block(Vector3(0,.03,0),Vector3(.584,.06,.468),INK)
	block(Vector3(0,.071,0),Vector3(.555,.038,.438),TEAL)
	for side in [-1.,1.]:
		block(Vector3(side*.256,.09,0),Vector3(.039,.022,.425),COPPER)
		for j in 5:
			var p:=Vector3(side*.255,.105,(j-2)*.094)
			cord(p-Vector3.UP*.012,p,.016,GOLD)
		var z:float=side*.17
		block(Vector3(0,.115,z),Vector3(.456,.068,.082),ENAMEL)
		block(Vector3(0,.203,z),Vector3(.274,.194,.065),TEAL)
		cord(Vector3(0,.31,z-.031),Vector3(0,.31,z+.031),.142,ENAMEL)
		for dir in [-1.,1.]:
			cord(Vector3(dir*.193,.097,z),Vector3(dir*.096,.36,z),.039,TEAL)
			cord(Vector3(dir*.188,.125,z+side*.027),Vector3(dir*.104,.335,z+side*.027),.014,COPPER)
			stud(Vector3(dir*.188,.121,z+.046),.018)
		cord(Vector3(0,.31,z),Vector3(0,.31,z+side*.042),.13,COPPER)
		rim(Vector3(0,.31,z+side*.047),.092,.018,INK,Vector3(PI/2,0,0))
		for i in 10:
			var v:=Vector3.RIGHT.rotated(Vector3.BACK,i*TAU/10.)
			stud(Vector3(0,.31,z+side*.045)+v*.112,.012)
		cord(Vector3(0,.31,z+side*.042),Vector3(0,.31,z+side*.066),.068,TEAL)
		cord(Vector3(0,.31,z+side*.067),Vector3(0,.31,z+side*.073),.044,BLACK)
	# Red brake housing and brass anchoring pin.
	cord(Vector3(-.213,.155,-.20),Vector3(-.213,.155,.201),.043,COPPER)
	for i in 7:
		var z:float=i*.034-.115
		cord(Vector3(-.213,.155,z),Vector3(-.213,.155,z+.03),.05,SCARLET)
	badge(Vector3(.212,.151,.22),.051,6)
	block(Vector3(0,.053,.237),Vector3(.211,.052,.018),COPPER)
	for i in 7: stud(Vector3((i-3)*.026,.053,.248),.006,INK)

func engine():
	# Finned single cylinder. Coupler and eccentric rod attach to the brass crankcase.
	block(Vector3(0,.025,0),Vector3(.584,.05,.328),INK)
	block(Vector3(-.012,.063,0),Vector3(.535,.035,.314),COPPER)
	block(Vector3(-.022,.124,0),Vector3(.471,.115,.264),TEAL)
	for x in [-.254,.228]:
		for z in [-.121,.121]:
			cord(Vector3(x,.042,z),Vector3(x,.087,z),.019,IRON)
	for i in 8:
		stud(Vector3(-.226+i*.057,.116,.139),.011)
	var head:=Vector3(.047,0,0)
	cord(head+Vector3.UP*.155,head+Vector3.UP*.396,.102,IRON)
	for i in 6:
		var p:=head+Vector3.UP*(.2+i*.032)
		cord(p,p+Vector3.UP*.016,.131-.002*i,INK)
		rim(p+Vector3.UP*.014,.126-i*.002,.004,COPPER if i%3==1 else TEAL)
	cord(head+Vector3.UP*.379,head+Vector3.UP*.424,.12,COPPER)
	cord(head+Vector3.UP*.421,head+Vector3.UP*.443,.102,ENAMEL)
	for i in 8:
		var p:=head+at(i*TAU/8.,.443,.084)
		cord(p,p+Vector3.UP*.011,.009,GOLD)
	cord(Vector3(-.159,.28,-.135),Vector3(-.159,.28,.115),.095,SCARLET)
	for z in [-.12,.08]:
		rim(Vector3(-.159,.28,z),.096,.009,COPPER,Vector3(PI/2,0,0))
	badge(Vector3(-.159,.28,.136),.069,8)
	cord(Vector3(-.16,.37,0),Vector3(-.16,.408,0),.046,IRON)
	cord(Vector3(-.16,.408,0),Vector3(-.16,.422,0),.052,GOLD)
	for sig in [-1.,1.]:
		cord(Vector3(-.159+sig*.06,.136,.047),Vector3(-.159+sig*.06,.231,.047),.026,ENAMEL)
	var a:=Vector3(.126,.334,0)
	var b:=Vector3(.239,.334,0)
	cord(a,b,.036,COPPER)
	bead(b,Vector3.ONE*.077,COPPER)
	cord(b,b+Vector3.UP*.195,.031,IRON)
	cord(b+Vector3.UP*.058,b+Vector3.UP*.132,.049,TEAL)
	for h in [.049,.133,.179]: rim(b+Vector3.UP*h,.042,.008,COPPER)
	cord(b+Vector3.UP*.183,b+Vector3.UP*.197,.024,BLACK)
	cord(Vector3(.019,.16,.072),Vector3(.019,.16,.144),.097,TEAL)
	badge(Vector3(.019,.16,.163),.088,10)
	for i in 2:
		var x:float=.155+i*.033
		cord(Vector3(x,.123,.132),Vector3(x,.24,.132),.01,GOLD)
		cord(Vector3(x,.24,.132),Vector3(x,.24,.017),.01,COPPER)

func build():
	var id:=OS.get_cmdline_user_args()[0].get_file().get_basename()
	var camera:=root.get_camera_3d()
	var target:=Vector3.ZERO
	match id:
		"tide_beacon":
			beacon()
			camera.size=2.24
			target.y=.914
			camera.position=Vector3(.85,1.62,3.15)
		"hand_winch":
			winch()
			camera.size=.87
			target.y=.195
			camera.position=Vector3(-2.94,1.72,2.74)
		"oil_engine":
			engine()
			camera.size=.806
			target.y=.245
			camera.position=Vector3(1.66,1.35,3.34)
	camera.look_at(target)
