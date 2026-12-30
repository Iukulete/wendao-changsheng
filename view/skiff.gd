extends Node3D
const Map=preload("res://core/strand.gd")
const Parts=preload("res://view/pieces.gd")
const Loft=preload("res://view/skiff_mesh.gd")
const LAMP:=Vector3(1.666,.53,0.)
const AXLE:=Vector3(PI*.5,0.,0.)
const BRASS:="dba555"
const ROPE:="cb9354"
const TEAK:="643a23"
const RED:="be3521"
var loft:=Loft.new()
var ribs:=Node3D.new()
var skin:=Parts.new()
var rig:=Parts.new()
var helm:=Parts.new()
var oar:=Parts.new()
var stroke:=0.
var rowing:=0.
var sail:=Parts.new()
var salvage:=[]
var props:=Parts.new()
var last:=-1
var drop:=0.
var hoist:=0.
var turn:=0.
var wake:=0.
var yard:=0.

func _ready():
	for part in [ribs,skin,rig,props]: add_child(part)
	rig.add_child(helm)
	rig.add_child(oar)
	rig.add_child(sail)
	loft.skeleton(ribs)
	loft.shell(skin)
	loft.sail(sail,sail)
	rails()
	spars()
	stocks()
	for part in [skin,rig,helm,sail,props,oar]: part.finish()

func stocks():
	for i in 3:
		var pile:=Parts.new()
		add_child(pile)
		var offset:Vector2=[Vector2(.32,.85),Vector2(-1.23,.46),Vector2(.22,1.1)][i]
		pile.position=Map.ground(Map.Skiff.SITES[i]+offset)
		pile.rotation.y=[-.25,.39,.08][i]
		if i==2:
			pile.box(Vector3.UP*.08,Vector3(.76,.14,.36),TEAK,"plank")
			for x in [-.16,.16]:
				pile.round_part(Vector3(x,.23,0),.134,.09,BRASS,1.,14,AXLE)
				pile.round_part(Vector3(x,.23,.05),.082,.03,"382729",1.,14,AXLE)
		else:
			for j in (5 if i==1 else 2):
				pile.box(Vector3(.04*cos(j),.066+j*.126,0),Vector3(1.26,.12,.33),TEAK if i==0 else "bc7944","plank")
			for x in [-.43,.43]:
				pile.box(Vector3(x,.33 if i==1 else .13,0),Vector3(.068,.67 if i==1 else .28,.36),ROPE)
		pile.finish()
		salvage.append(pile)
	# Timber trestles lift the keel clear while fitting the strakes.
	for x in [-1.18,1.15]:
		props.box(Vector3(x,-.59,0),Vector3(.16,.18,2.61),TEAK,"plank")
		for side in [-1.,1.]:
			props.line(Vector3(x,-1.9,side*1.25),Vector3(x,-.22,side*.85),.096,TEAK)
			props.line(Vector3(x,-.6,side*1.13),Vector3(x,-.54,side*1.13),.122,ROPE)

func rails():
	# Gunwale caps, pierced bronze bow eyes and scalloped mooring lines.
	for side in [-1.,1.]:
		for i in 28:
			var a:=Loft.frame(-1.+i/14.,1.,side)
			var b:=Loft.frame(-1.+(i+1)/14.,1.,side)
			skin.line(a,b,.035,TEAK)
			if i%2==0: skin.line(a,a+Vector3.UP*.043,.025,BRASS)
		for x in [-.81,-.26,.36,.76]:
			var p:=Loft.frame(x,1.,side)
			skin.line(p-Vector3.UP*.069,p+Vector3.UP*.13,.037,TEAK)
			skin.line(p+Vector3.UP*.075,p+Vector3.UP*.099,.048,BRASS)
		for i in 16:
			var u:=i/16.
			var a:=Loft.frame(lerpf(-.26,.36,u),1.,side*1.04)
			a.y+=.064-.265*sin(u*PI)
			u+=1./16.
			var b:=Loft.frame(lerpf(-.26,.36,u),1.,side*1.04)
			b.y+=.064-.265*sin(u*PI)
			skin.line(a,b,.014,ROPE)
		var bow:=Loft.frame(.815,.8,side*1.048)
		var rot:=Vector3(PI*.5,0.,-.63*side)
		var out:=Vector3(.59,.0,.81*side)
		for j in 4:
			skin.round_part(bow+out*(j*.023),[.16,.137,.096,.048][j],.042,[TEAK,BRASS,"134443","fff4bd"][j],1.,18,rot)
		var knot:=Loft.frame(.49,1.,side*1.04)
		for j in 3:
			skin.line(knot,knot+Vector3(.033*(j-1),-.31+.034*j,side*.043),.021,RED)
		skin.line(knot-Vector3.UP*.15,knot-Vector3.UP*.095,.053,BRASS)
	# The moving lantern uses the existing imported lamp on a raised seat.
	skin.round_part(LAMP-Vector3.UP*.132,.19,.25,TEAK,.69,8)
	skin.round_part(LAMP-Vector3.UP*.027,.229,.053,BRASS,1.,8)
	skin.line(Vector3(2.09,.27,0),Vector3(2.56,1.06,0),.067,TEAK)
	skin.line(Vector3(2.46,.92,0),Vector3(2.57,1.074,0),.081,BRASS)

func streamer(at:Vector3,length:float,width:float):
	var ribbon:=MeshInstance3D.new()
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 14:
		for k in [0,1,2,0,2,3]:
			var u:float=(j+int(k==1 or k==2))/14.
			var v:=float(k>=2)
			st.set_normal(Vector3.BACK)
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3(-length*u,width*(v-.5)*(.98-.58*u)-.16*u,.05*sin(u*6.)))
	ribbon.mesh=st.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://view/skiff_silk.gdshader")
	mat.set_shader_parameter("streamer",true)
	ribbon.material_override=mat
	ribbon.position=at
	rig.add_child(ribbon)

func spars():
	# The scull rests along the coaming. Its handle ends beside the sailor.
	oar.position=Vector3(-.14,.32,.99)
	rig.line(oar.position-Vector3.UP*.13,oar.position,.046,BRASS)
	oar.line(Vector3.FORWARD*.84,Vector3.BACK*1.49,.031,TEAK)
	oar.line(Vector3.FORWARD*.87,Vector3.FORWARD*.67,.04,ROPE)
	oar.line(Vector3.FORWARD*.1,Vector3.BACK*.09,.051,BRASS)
	oar.box(Vector3.BACK*1.32,Vector3(.143,.039,.55),"b67337","plank")
	oar.box(Vector3.BACK*1.54,Vector3(.15,.045,.063),RED)
	var foot:=Vector3(-.64,0.,-.51)
	rig.round_part(foot+Vector3.UP*1.86,.061,3.72,TEAK,.67,12,Vector3.ZERO,"plank")
	for y in [.13,.24,.88,3.19,3.47,3.66]:
		rig.round_part(foot+Vector3.UP*y,.076,.053,BRASS)
	for p in [Vector3(1.54,.34,-.54),Vector3(-2.08,.47,-.41)]:
		rig.line(p,foot+Vector3.UP*3.47,.012,ROPE)
		rig.line(p,p.lerp(foot+Vector3.UP*3.47,.058),.028,RED)
	streamer(foot+Vector3.UP*3.64,1.23,.17)
	streamer(foot+Vector3.UP*3.57,.84,.11)
	sail.position=foot+Vector3.UP*.85
	helm.position=Vector3(-2.23,.31,0.)
	helm.round_part(Vector3.DOWN*.205,.066,1.42,TEAK)
	helm.box(Vector3(-.145,-.73,0),Vector3(.32,.69,.085),TEAK,"plank",Vector3(0,0,-.21))
	for y in [-.34,.13,.38]: helm.round_part(Vector3.UP*y,.085,.081,BRASS)
	helm.line(Vector3.UP*.45,Vector3(.92,.59,0.),.041,TEAK)
	helm.line(Vector3(.74,.56,0.),Vector3(.94,.59,0.),.048,RED)

func scull(s,dt:float,t:float,snap:bool,walking:bool):
	var manual:bool=walking and s.aboard and not s.rig.engaged and not (s.wright.raised and s.heading.x>0.)
	rowing=move_toward(rowing,float(manual),1. if snap else dt*2.7)
	if rowing>0.:
		stroke=fmod(stroke+dt*4.15,TAU)
	else:
		stroke=0.
	var f:=smoothstep(0.,1.,rowing)
	var direction:float=-1. if s.heading.x<0. else 1.
	oar.rotation=Vector3(f*(.435+.114*cos(stroke)),lerpf(1.64,-direction*.34*sin(stroke),f),.32*f*sin(stroke))
	turn=lerpf(turn,s.heading.y*.49 if walking and s.aboard else 0.,1.-exp(-dt*4.8))
	helm.rotation.y=turn+.095*sin(t*4.6)*wake

func sync(s,center:Vector3,t:float,dt:float,snap:bool,walking:bool)->Vector3:
	var boat=s.skiff
	yard=lerpf(yard,float(boat.open),1. if snap else 1.-exp(-dt*5.))
	for i in 3:
		var pile=salvage[i]
		pile.visible=s.passage.landed and not boat.has(i)
		pile.position.y=Map.height(Vector2(pile.position.x,pile.position.z))
	# Salvage remains on shore, independently of hull motion.
	if not snap and last==2 and boat.complete(): drop=1.
	if snap or not boat.complete(): drop=0.
	last=boat.stage
	drop=maxf(0.,drop-dt*.675)
	ribs.visible=boat.stage>=1
	skin.visible=boat.stage>=2
	props.visible=boat.fitting()
	rig.visible=boat.complete()
	wake=move_toward(wake,float(walking and s.aboard and boat.complete()),dt*2.5 if not snap else 1.)
	if boat.stage==0: return center
	center.y+=.126
	if boat.fitting(): center.y+=.65
	if drop>0.: center.y+=.65*pow(drop,4.)-.22*drop*sin((1.-drop)*PI*3.)
	for part in [ribs,skin,props,rig]: part.position=center
	loft.timber.set_shader_parameter("lacquer",Color("238883" if boat.paint==0 else "c6452d"))
	var full:bool=boat.complete() and (s.wright.raised or boat.open)
	hoist=move_toward(hoist,float(full),1. if snap else dt*1.52)
	sail.scale.y=lerpf(.073,1.,smoothstep(0.,1.,hoist))
	scull(s,dt,t,snap,walking)
	return center
