extends Node3D
## A continuous loft from the lip to the peduncle. All attachments share the same spine.
const Pieces=preload("res://view/islands.gd")
const BONES:=39
# longitudinal station, vertical radius, beam, elevation
const FORM:=[
	Vector4(0,.02,.04,1.53),Vector4(.58,1.28,2.52,1.5),Vector4(1.6,2.47,4.78,1.31),
	Vector4(4.,3.94,6.85,.97),Vector4(8.,5.64,8.74,.4),Vector4(13.,7.33,9.73,.26),
	Vector4(18.,8.61,10.48,.17),Vector4(25.,9.23,10.84,0),Vector4(32.,9.11,10.26,-.18),
	Vector4(40.,8.12,8.91,-.45),Vector4(48.,6.19,6.43,-.81),Vector4(56.,4.52,4.16,-1.18),
	Vector4(64.,2.77,2.14,-1.28),Vector4(70.,1.75,1.36,-.79),Vector4(74.,1.14,1.05,0),
	Vector4(76.,.12,.18,.03)]
var shell:=MeshInstance3D.new()
var skin:=ShaderMaterial.new()
var nodes:=PackedVector4Array()
var groves:Array[Node3D]=[]
var rng:=RandomNumberGenerator.new()
var surface:=SurfaceTool.new()
var count:=0

func _ready():
	rng.seed=915887
	nodes.resize(BONES)
	add_child(shell)
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	grid(236,64,body)
	for side in [-1.,1.]:
		grid(58,20,flipper.bind(side))
		grid(60,24,fluke.bind(side))
	grid(26,12,crest)
	surface.generate_normals()
	shell.mesh=surface.commit()
	skin.shader=preload("res://view/whale_skin.gdshader")
	shell.material_override=skin
	shell.custom_aabb=AABB(Vector3(-105,-62,-105),Vector3(211,139,126))
	shell.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 6: grove(i)

func grid(length:int,width:int,shape:Callable):
	var start:=count
	count+=(length+1)*(width+1)
	for i in length+1:
		for j in width+1:
			var u:=float(i)/length
			var v:=TAU*float(j%width)/width
			var pt:Vector4=shape.call(u,v)
			surface.set_uv(Vector2(u,float(j)/width))
			surface.set_uv2(Vector2(pt.w,0.))
			surface.add_vertex(Vector3(pt.x,pt.y,pt.z))
			if i==0 or j==0: continue
			var k:=start+i*(width+1)+j
			for idx in [k-width-2,k-width-1,k,k,k-1,k-width-2]: surface.add_index(idx)

static func section(x:float)->Vector4:
	for i in FORM.size()-1:
		if x<=FORM[i+1].x:
			var a:Vector4=FORM[i]
			var b:Vector4=FORM[i+1]
			var t:float=(x-a.x)/(b.x-a.x)
			var p:Vector4=FORM[maxi(i-1,0)]
			var q:Vector4=FORM[mini(i+2,FORM.size()-1)]
			var slope1:Vector4=(b-p)*((b.x-a.x)/(b.x-p.x))
			var slope2:Vector4=(q-a)*((b.x-a.x)/(q.x-a.x))
			return a.lerp(b,t*t*(3.-2.*t))+t*(1.-t)*((1.-t)*slope1-t*slope2)
	return FORM.back()

func body(u:float,v:float)->Vector4:
	var x:=76.*pow(u,1.24)
	var r:=section(x)
	var y:=cos(v)
	var z:=sin(v)
	var lip:=(1.-smoothstep(.0,.26,absf(r.y*y+r.w-mouth(x))))*(1.-smoothstep(11.,14.,x))
	var throat:=smoothstep(0.,.54,-y)*(1.-smoothstep(20.,31.,x))
	var pleat:=.067*cos(58.*v)*throat
	var crown:=pow(maxf(0.,cos(18.*v)),5.)*smoothstep(.45,.84,y)*(1.-smoothstep(7.,19.,x))*.2
	return Vector4(x,r.w+y*(r.y+pleat+crown),z*(r.z+pleat-.17*lip),0.)

static func mouth(x:float)->float:
	return 1.49-.128*x+.2*sin(x*.48)

func flipper(u:float,v:float,side:float)->Vector4:
	var breadth:float=3.22*pow(maxf(.0001,sin(PI*pow(u,.7))),.55)+.23*(1.-u)
	var scallop:=.31*pow(maxf(0.,cos(55.*u)),3.)*(1.-u)
	var edge:=cos(v)*breadth
	return Vector4(18.6+20.3*pow(u,1.55)+edge-scallop,-.76-5.67*u+1.54*sin(u*5.)+sin(v)*breadth*.193,
		side*(7.1+16.*u-.44*edge),1.)

func fluke(u:float,v:float,side:float)->Vector4:
	var width:=4.97*pow(1.-u,.66)*(.85+.34*sin(PI*u))
	var x:=73.4+10.6*pow(u,1.56)-2.12*exp(-12.*u)+width*cos(v)
	return Vector4(x,-.46+1.4*u*u+.16*cos(v)*width+width*.149*sin(v),side*16.5*u,2.)

func crest(u:float,v:float)->Vector4:
	var r:=4.57*pow(1.-u,1.65)
	return Vector4(47.+4.*u+cos(v)*r,4.33+5.97*u,sin(v)*r*.22,3.)

func pine(p,base:Vector3,size:float):
	var top:=base
	var angle:=rng.randf_range(-.48,.27)
	for i in 6:
		var end:=top+Vector3(angle+.19*sin(i*.93),1.,.073*cos(i))*size/6.
		p.line(top,end,(.046-.0057*i)*size,"343438")
		top=end
		if i<2: continue
		var direction:=Vector3(-1. if i%2==0 else 1.,.23,.42*sin(i*4.25))
		var point:=top+direction*size*(.39-.051*i)
		p.line(top-Vector3.UP*.12*size,point,.019*size,"403532")
		for j in 4:
			var c:=point+Vector3(.072*cos(j*2.),.034*sin(j*1.4),.079*sin(j*2.))*size
			var hue:String=["153339","20504b","345950","4b6450"][j]
			p.part(p.formations[(i+j)%4],p.paint(hue),c,Vector3(.164,.056,.136)*size,Vector3(.03,j*2.,.13))
	p.round_part(top+Vector3.UP*.018*size,.129*size,.146*size,"395c50",.1,7)

func grove(i:int):
	var p:=Pieces.new()
	p.rng.seed=423+i
	add_child(p)
	groves.append(p)
	for j in 4: p.formations.append(p.chipped_stone(i*4+j))
	for j in 12:
		var loc:=Vector3(rng.randf_range(-2.,2.),-.41,rng.randf_range(-2.34,2.34))
		var h:=rng.randf_range(1.41,3.64)*sin(.43+i*.46)
		p.part(p.formations[j%4],p.paint(["535c59","3b4846","344247"][j%3],"cliff"),loc,Vector3(1.35,h,1.32),Vector3(.08,i,.15))
		if j%3==0: pine(p,loc+Vector3.UP*h*.61,rng.randf_range(1.17,3.71))
	if i==2: pine(p,Vector3(0,1.06,0),5.86)
	if i==3:
		# A broken lookout with two upturned eaves, dwarfed by the trees.
		for x in [-.71,.71]:
			for z in [-.57,.57]: p.line(Vector3(x,0,z),Vector3(x,3.53,z),.095,"7a4331")
		for tier in 2:
			var peak:=Vector3.UP*(3.57+.96*tier)
			p.round_part(peak,1.86-.41*tier,.87,"254140",.08,6)
			for j in 6:
				var a:=TAU*j/6.
				var end:=peak+Vector3(cos(a),0,sin(a))*(1.86-.41*tier)
				p.line(peak+Vector3.UP*.42,end-Vector3.UP*.37,.033,"b3915c")
				p.line(end-Vector3.UP*.37,end+Vector3(cos(a)*.37,-.21,sin(a)*.37),.064,"384644")
		p.line(Vector3.UP*4.66,Vector3.UP*5.58,.036,"af8052")
	p.finish()

func point(x:float)->Vector3:
	var u:=clampf(x*.5,0.,37.999)
	var k:=floori(u)
	var v:=nodes[k].lerp(nodes[k+1],u-k)
	return Vector3(v.x,v.y,v.z)

func pose(t:float):
	var lead:=-10.6-t*1.37-2.38*maxf(0.,t-9.)
	var twist:=smoothstep(10.6,16.81,t)
	for i in BONES:
		var x:=i*2.
		var rear:=smoothstep(41.,76.,x)
		var surface_at:=smoothstep(3.08+x*.036,7.31+x*.037,t)
		var dive:=smoothstep(9.68+x*.089,13.62+x*.096,t)
		var lift:=rear*smoothstep(12.04,16.37,t)
		var y:=-9.58+14.43*surface_at-26.74*dive+lift*7.68
		y+=sin(t*1.21-x*.105)*(.29+1.13*rear)
		var angle:=-.11*surface_at+.07*sin(.8*t-x*.08)+rear*twist*1.19
		nodes[i]=Vector4(lead+x-8.8*rear*twist,y,-44.-.112*x+rear*twist*11.6,angle)
	skin.set_shader_parameter("spine",nodes)
	skin.set_shader_parameter("moment",t)
	for i in groves.size():
		var x:=22.+4.25*i
		var tilt:=(point(x+1.)-point(x-1.)).normalized()
		var cross_axis:=tilt.cross(Vector3.UP).normalized()
		var frame:=Basis(tilt,cross_axis.cross(tilt),cross_axis)
		var r:=section(x)
		groves[i].transform=Transform3D(frame,point(x)+frame*Vector3(0,r.y+r.w-.48,-.71))
