extends RefCounted
## t runs from transom (-1) to curved stem (+1). h is height on the frame.
## One draw per construction step. The sheer and flare define every plank.
const N:=32
var tool:=SurfaceTool.new()
var timber:=ShaderMaterial.new()

func _init():
	timber.shader=preload("res://view/skiff_timber.gdshader")

static func frame(t:float,h:float,side:float)->Vector3:
	var aft:=maxf(-t,0.)
	var fore:=maxf(t,0.)
	var width:=(1.-.46*pow(aft,3.6)-.985*pow(fore,3.15))*(.43+.59*sqrt(h))
	var lift:=.34*pow(aft,3.8)+.79*pow(fore,4.1)
	return Vector3(t*2.10+.39*fore*fore*h-.09*aft*h,lerpf(-.592,.206,h)+lift*(.74+.26*h),width*side)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,ink:String,u:=0.,v:=1.):
	var tint:=Color(ink).srgb_to_linear() if ink!="lacquer" else Color(0,0,0,0)
	var normal:=(c-a).cross(b-a).normalized()
	var points:=[a,b,c,d]
	for i in [0,1,2,0,2,3]:
		tool.set_color(tint)
		tool.set_normal(normal)
		tool.set_uv(Vector2(u if i==0 or i==3 else v,float(i>=2)))
		tool.add_vertex(points[i])

func sweep(a:Vector3,b:Vector3,c:Vector3,d:Vector3,w:Vector3,color:String,u:float,v:float):
	quad(a,b,c,d,color,u,v)
	quad(d+w,c+w,b+w,a+w,"754029" if color=="lacquer" else color,u,v)
	quad(d,c,c+w,d+w,"dfa462",u,v)
	quad(a+w,b+w,b,a,"39242a",u,v)

func flush(parent:Node3D):
	var part:=MeshInstance3D.new()
	part.mesh=tool.commit()
	part.material_override=timber
	parent.add_child(part)

func skeleton(parent:Node3D):
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in N:
		var t:=2.*i/N-1.
		var n:=2.*(i+1)/N-1.
		var a:=frame(t,0.,0.)-Vector3(.0,.07,.057)
		var b:=frame(n,0.,0.)-Vector3(.0,.07,.057)
		sweep(a,b,b+Vector3.UP*.3,a+Vector3.UP*.3,Vector3.BACK*.114,"60361e",t,n)
		quad(frame(t,0.,-1.),frame(n,0.,-1.),frame(n,0.,1.),frame(t,0.,1.),"69382a",t,n)
	for i in 11:
		var t:=(i-5.)*.176
		for side in [-1.,1.]:
			for j in 6:
				var a:=frame(t,j/6.,side*.925)
				var b:=frame(t,(j+1)/6.,side*.925)
				var lip:=Vector3(0,.032,-.084*side)
				sweep(a,b,b+lip,a+lip,Vector3.RIGHT*.072,"bb7944",0.,1.)
	for t in [-1.,1.]:
		var a:=frame(t,0.,0.)
		var b:=frame(t,1.,0.)
		sweep(a,b,b+Vector3.RIGHT*.082,a+Vector3.RIGHT*.082,Vector3.BACK*.09,"5b3020",0.,1.)
	flush(parent)

func shell(parent:Node3D):
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bands:=[0.,.20,.37,.535,.695,.724,.902,.93,1.]
	var inks:=["48252a","70352a","8f4930","b76636","fbd089","lacquer","edb268","673427"]
	for j in inks.size():
		var lo:float=bands[j]
		var hi:float=bands[j+1]
		for side in [-1.,1.]:
			for i in N:
				var t:=2.*i/N-1.
				var n:=2.*(i+1)/N-1.
				var a:=frame(t,lo,side*1.027)
				var b:=frame(n,lo,side*1.027)
				var c:=frame(n,hi,side)
				var d:=frame(t,hi,side)
				sweep(a,b,c,d,Vector3(0.,0.,-side*(.046 if j<7 else .105)),inks[j],t*4.,n*4.)
		quad(frame(-1.,lo,-1.),frame(-1.,lo,1.),frame(-1.,hi,1.),frame(-1.,hi,-1.),inks[j])
	# Individually cut end planks on either side of the two original deck panels.
	for end in [-1.,1.]:
		for i in 7:
			var l:=.63+i*.052
			var r:=l+.05
			var a:=frame(l*end,.826,-.949)
			var b:=frame(r*end,.826,-.949)
			if end>0.:
				a.x-=.107
				b.x-=.107
			var c:=Vector3(b.x,b.y,-b.z)
			var d:=Vector3(a.x,a.y,-a.z)
			sweep(a,d,c,b,Vector3.DOWN*.072,"cf8850" if i%2 else "ab6134",0.,3.)
	flush(parent)

static func cloth(u:float,v:float)->Vector3:
	var width:=1.62+.27*sin(PI*v)-.59*v*v
	return Vector3(.13-width*u+.24*v,2.18*v+.21*u+v*u*.16,
		.055*u+sin(u*PI)*(.24+.05*sin(v*PI*6.)))

func sail(parent:Node3D,batten):
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var l:=i/14.
		var r:=(i+1)/14.
		for j in 30:
			var b:=j/30.
			var t:=(j+1)/30.
			var corner:=[Vector2(l,b),Vector2(r,b),Vector2(r,t),Vector2(l,t)]
			for k in [0,1,2,0,2,3]:
				var p:Vector2=corner[k]
				tool.set_uv(p)
				tool.set_normal(Vector3.BACK)
				tool.add_vertex(cloth(p.x,p.y))
	for i in 7:
		for j in 6:
			var off:=Vector3.BACK*.018
			batten.line(cloth(j/6.,i/6.)+off,cloth((j+1)/6.,i/6.)+off,.023 if i==0 or i==6 else .012,"704127")
	var sheet:=MeshInstance3D.new()
	sheet.mesh=tool.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://view/skiff_silk.gdshader")
	sheet.material_override=mat
	parent.add_child(sheet)
