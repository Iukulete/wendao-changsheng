extends "res://view/timber.gd"
## The traversable deck stays level. Rails follow the rising ends of the hull.
const FLAG = preload("res://view/pennant.gdshader")
const RIBS := [
	Vector3(-14.52,.10,1.30),Vector3(-14.02,1.08,.76),
	Vector3(-13.24,1.99,.38),Vector3(-12.,2.59,.16),Vector3(-10.2,2.69,.085),
	Vector3(-8.15,2.73,.07),Vector3(-6.,2.69,.085),Vector3(-4.,2.57,.16)
]
const HUES := ["77412c","9b6039","60382b","905036","6b402f","512b26","442c29"]
var hull := SurfaceTool.new()

func build():
	boards(Plan.DECK)
	build_hull()
	cabin()
	rigging()
	crate(Vector3(-5.6,0,.52))
	cask(Vector3(-8.93,0,2.82),.9)
	for i in 5:
		var r := .17+i*.047
		for j in 24:
			var origin := Vector3(-7.67,.036,1.1)
			var angle := TAU/24.
			line(origin+Vector3(cos(j*angle),0,sin(j*angle))*r,origin+Vector3(cos((j+1)*angle),0,sin((j+1)*angle))*r,.027,"c89658")
	finish()

func vertex_at(i: int, side: int, depth: float) -> Vector3:
	var rib: Vector3 = RIBS[i]
	var f := depth/7.
	var inset := f*f
	return Vector3(rib.x+maxf(0.,-rib.x-12.)*inset*.63,rib.z-depth*.24-inset*.65,(rib.y*(1.-inset*.36))*side+2.5)

func panel(a: Vector3,b: Vector3,c: Vector3,d: Vector3,hue: String):
	hull.set_color(Color(hue))
	for p in [a,b,c,a,c,d]:
		hull.add_vertex(p)

func build_hull():
	hull.begin(Mesh.PRIMITIVE_TRIANGLES)
	hull.set_smooth_group(-1)
	for side in [-1,1]:
		for i in range(1,RIBS.size()):
			var a := vertex_at(i-1,side,0)
			var b := vertex_at(i,side,0)
			for j in HUES.size():
				panel(vertex_at(i-1,side,j),vertex_at(i,side,j),vertex_at(i,side,j+1),vertex_at(i-1,side,j+1),HUES[j])
				line(vertex_at(i-1,side,j),vertex_at(i,side,j),.021,"422a26")
			for h in [0.,.43]:
				line(a+Vector3.UP*h,b+Vector3.UP*h,.073,"522c23")
				line(a+Vector3.UP*(h+.063),b+Vector3.UP*(h+.063),.029,"ce9450")
			for p in [a,a.lerp(b,.5),b]:
				line(p,p+Vector3.UP*.47,.066,"834427")
				round_part(p+Vector3.UP*.46,.097,.091,"cc954e")
			line(a,vertex_at(i-1,side,5),.064,"4d3029")
			line(vertex_at(i-1,side,2),vertex_at(i,side,2),.039,"bf8245")
			if i<=3:
				panel(a,b,Vector3(b.x,b.y,2.5),Vector3(a.x,a.y,2.5),"935c39")
			else:
				panel(a,b,Vector3(b.x,-.06,2.5+side*2.4),Vector3(a.x,-.06,2.5+side*2.4),"884928")
	for i in [0,RIBS.size()-1]:
		for j in HUES.size():
			panel(vertex_at(i,-1,j),vertex_at(i,1,j),vertex_at(i,1,j+1),vertex_at(i,-1,j+1),HUES[j])
	hull.generate_normals()
	var model := MeshInstance3D.new()
	model.mesh = hull.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .96
	model.material_override = mat
	add_child(model)
	round_part(Vector3(-14.52,1.72,2.5),.22,.37,"d39e58",.74,8)
	line(Vector3(-14.55,1.65,2.5),Vector3(-13.98,.08,2.5),.14,"6b3524")
	cask(Vector3(-12.47,.42,2.96),.87)
	cask(Vector3(-12.99,.51,2.26),.71)
	for s in [-1,1]:
		rope(Vector3(-14.38,1.69,2.5),Vector3(-12.,.6,2.5+s*2.55),.31)

func cabin():
	var center := Vector3(-10.48,0,1.55)
	box(center+Vector3.UP,Vector3(3.04,2.,3.05),"663d28","plank")
	for x in [-11.9,-10.5,-9.07]:
		box(Vector3(x,1.,3.1),Vector3(.12,2.,.13),"482c27")
	for x in [-11.18,-9.8]:
		box(Vector3(x,1.1,3.1),Vector3(1.04,1.06,.07),"f2b86b")
		for j in 5: box(Vector3(x-.48+j*.24,1.1,3.15),Vector3(.036,1.12,.06),"563528")
		for j in 4: box(Vector3(x,.56+j*.36,3.16),Vector3(1.08,.042,.06),"573123")
	for y in [.19,.47,1.71,1.95]:
		box(Vector3(-10.48,y,3.15),Vector3(3.24,.069,.1),"a6693a","plank")
	for j in 8:
		box(Vector3(-12.03,1.,.26+j*.38),Vector3(.12,1.96,.335),"74442c","plank")
	for side in [-1,1]:
		var tilt := Vector3(.27*side,0,0)
		box(Vector3(-10.5,2.23,1.57+side*.95),Vector3(3.6,.21,2.06),"344454","",tilt)
		for j in 20:
			var lift := .19*pow(absf(j-9.5)/9.5,5.)
			var tile := Vector3(-12.3+j*.19,2.34+lift,1.57+side*.95)
			round_part(tile,.104,2.09,"4e6070" if j%3 else "405368",1.,9,Vector3(PI*.5+tilt.x,0,0))
			round_part(tile+Vector3(0,-.28,side*1.009),.062,.039,"a48e63",1.,8,Vector3(PI*.5,0,0))
	line(Vector3(-12.46,2.72,1.57),Vector3(-8.55,2.72,1.57),.13,"374657")
	for x in [-12.35,-8.89]:
		round_part(Vector3(x,2.85,1.57),.13,.35,"c78f47",.38)
		lantern(Vector3(x,1.78,3.38),.93)

func rigging():
	var m: Vector2 = Plan.MARKS.lamp
	var mast := Vector3(m.x,0,m.y)
	round_part(mast+Vector3.UP*2.4,.117,4.8,"653621",.72)
	for y in [.22,2.84,3.55,4.11,4.68]:
		round_part(mast+Vector3.UP*y,.139,.105,"c89755")
	line(mast+Vector3(-.52,3.55,0),mast+Vector3(1.24,3.55,0),.064,"945632")
	rope(mast+Vector3(0,4.,0),Vector3(-4.,.63,0))
	rope(mast+Vector3(0,4.41,0),Vector3(-12.4,2.84,1.57),.41)
	line(mast+Vector3(.81,3.56,0),mast+Vector3(.81,2.65,0),.018,"643620")
	lantern(mast+Vector3(.81,2.29,0),1.4)
	var flag := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(2.23,.59)
	mesh.subdivide_width = 34
	mesh.subdivide_depth = 7
	flag.mesh = mesh
	flag.position = mast+Vector3(1.15,4.39,0)
	var dye := ShaderMaterial.new()
	dye.shader = FLAG
	flag.material_override = dye
	add_child(flag)
