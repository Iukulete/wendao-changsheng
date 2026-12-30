extends "res://view/pieces.gd"
const ROCK := ["555968","646572","74727a","6c7079","495367"]

var formations := []

func build():
	for i in 7: formations.append(chipped_stone(i))
	for i in 39:
		var x := rng.randf_range(-1.15,11.6)
		if x>.4 and x<5.: continue
		rock(Vector3(x,-.52,rng.randf_range(-4.9,-3.47)),rng.randf_range(.66,1.22))
	for center in [Vector3(13,0,-5),Vector3(9,-1.8,6.9),Vector3(-3,-1.38,-9),Vector3(-9,-1.75,-5),Vector3(1,-1.83,8.9)]:
		for i in 22:
			var off := Vector3(rng.randf_range(-2.,2.),-.27,rng.randf_range(-1.3,1.3))
			rock(center+off,rng.randf_range(.55,1.66))
	prop(1,Vector3(12.7,.75,-3),6.5)
	prop(1,Vector3(-3.,-.61,-9.),3.68)
	for i in 12:
		rock(Vector3(12.8+rng.randf_range(-.72,.72),-.86,rng.randf_range(-1.3,.35)),rng.randf_range(.61,.92))
	prop(0,Vector3(12.55,.09,-.55),5.42)
	for i in 18:
		rock(Vector3(rng.randf_range(-2.31,-1.48),-.34,rng.randf_range(-7.81,-4.61)),rng.randf_range(.91,1.27))
	beacon()
	finish()

func beacon():
	for j in 7:
		var r := 1.58-.11*j
		var center := Vector3(12.,1.22+j*.82,-8.)
		round_part(center,r,.82,"ba4733" if j>1 else "9d9993",.94,16,Vector3.ZERO,"stone")
		if j in [2,4,6]:
			for i in 6:
				var angle := i*PI/3.
				var rot := Vector3(0,angle,0)
				var radial := Vector3(sin(angle),0.,cos(angle))
				var side := Vector3(cos(angle),0.,-sin(angle))
				var p := center+radial*(r*.97)
				box(p,Vector3(.335,.49,.065),"342b2e","",rot)
				box(p+radial*.043,Vector3(.194,.34,.028),"ffbb60","",rot)
				for s in [-1.,1.]:
					box(p+side*s*.146+radial*.03,Vector3(.048,.5,.066),"da935c","",rot)
					box(p+Vector3.UP*s*.221+radial*.03,Vector3(.43,.066,.078),"e4b874","",rot)
				box(p+radial*.07,Vector3(.028,.37,.03),"624035","",rot)
				box(p+radial*.071,Vector3(.22,.033,.03),"624035","",rot)
		round_part(Vector3(12.,1.61+j*.82,-8.),r+.07,.1,"583b35" if j>1 else "b8a298",1.,16)
	round_part(Vector3(12.,7.34,-8.),1.71,1.02,"344056",.08,8)
	round_part(Vector3(12.,8.2,-8.),.08,.86,"ca9857",.42)
	for i in 16:
		var t := i*PI/8.
		line(Vector3(12.,7.91,-8.),Vector3(12.+1.68*sin(t),6.88,-8.+1.68*cos(t)),.049,"586479")

func rock(p: Vector3,r: float):
	var rot := Vector3(rng.randf_range(-.26,.26),rng.randf()*PI,rng.randf_range(-.3,.3))
	var hue: String = ROCK[rng.randi_range(0,4)]
	part(formations[rng.randi_range(0,6)],paint(hue,"cliff"),p,Vector3(r,2.38*r,r),rot)
	for j in 4:
		var offset := Vector3(rng.randf_range(-.87,.87),rng.randf_range(.27,.91),rng.randf_range(-.87,.87))
		var q := p+offset*r
		var shape: Mesh = formations[rng.randi_range(0,6)]
		var stone := paint(ROCK[rng.randi_range(0,4)],"cliff")
		part(shape,stone,q,Vector3(.38,.91,.4)*r,rot*1.6)

## Reuse seven fractured profiles across the islands. Each shelf has a sloped cap.
func chipped_stone(index: int) -> Mesh:
	var local := RandomNumberGenerator.new()
	local.seed = 5818+index
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var rings := []
	var sides := 9
	var lean := local.randf_range(-.24,.24)
	var slope := local.randf_range(-.17,.17)
	var contour := []
	for i in sides:
		var a := TAU*i/sides+local.randf_range(-.18,.18)
		contour.append(Vector3(cos(a),0.,sin(a))*local.randf_range(.86,1.16))
	for section in [Vector2(-.6,.99),Vector2(.13,.91),Vector2(.36,.77),Vector2(.47,.51),Vector2(.495,.19)]:
		var ring := []
		for dir in contour:
			var p: Vector3 = dir*section.y*local.randf_range(.85,1.1)
			p.y = section.x+p.x*slope+local.randf_range(-.033,.033)
			p.x += p.y*lean
			ring.append(p)
		rings.append(ring)
	for j in rings.size():
		for i in sides:
			var n := (i+1)%sides
			var a: Vector3 = rings[j][i]
			var b: Vector3 = rings[j][n]
			if j==rings.size()-1:
				for v in [a,b,Vector3(lean*.5,.513,0)]: surface.add_vertex(v)
			else:
				var c: Vector3 = rings[j+1][n]
				var d: Vector3 = rings[j+1][i]
				for v in [a,b,c,a,c,d]: surface.add_vertex(v)
	surface.generate_normals()
	return surface.commit()
