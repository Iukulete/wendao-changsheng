extends "res://view/pieces.gd"
const Plan = preload("res://core/port_plan.gd")
const PLANKS := ["ae7953","b17d5b","99654a","c18a60","b2805b","a06e50"]

func boards(r: Rect2):
	var center := r.get_center()
	var rows := roundi(r.size.y/.31)
	var depth := r.size.y/rows
	box(Vector3(center.x,-.225,center.y),Vector3(r.size.x,.26,r.size.y),"523332","plank")
	for j in rows:
		var z := r.position.y+(j+.5)*depth
		var x := r.position.x
		while x<r.end.x-.001:
			var length := minf(r.end.x-x,rng.randf_range(2.3,4.6))
			if r.end.x-x-length<.82: length=r.end.x-x
			box(Vector3(x+length*.5,-.063,z),Vector3(length-.011,.126,depth-.01),PLANKS[rng.randi_range(0,5)],"plank")
			for edge in [x+.08,x+length-.08]:
				round_part(Vector3(edge,.001,z),.018,.008,"53352a",1.,6)
			x += length
	for z in [r.position.y,r.end.y]:
		box(Vector3(center.x,-.12,z),Vector3(r.size.x,.12,.1),"895636","plank")

func rope(a: Vector3,b: Vector3, sag := .17):
	var prev := a
	for j in range(1,13):
		var t := j/12.
		var next := a.lerp(b,t)-Vector3.UP*sag*sin(PI*t)
		line(prev,next,.026,"a17a52")
		prev = next

func crate(p: Vector3):
	box(p+Vector3.UP*.32,Vector3(.68,.64,.68),"945431","plank")
	for y in [.06,.6]: box(p+Vector3.UP*y,Vector3(.72,.085,.72),"c58b4f","plank")
	for x in [-.23,.23]: box(p+Vector3(x,.33,0),Vector3(.062,.68,.72),"4a3c37")
	box(p+Vector3(0,.43,.36),Vector3(.13,.15,.05),"deb459")
	shadow(p,1.34,1.24)

func cask(p: Vector3, size := 1.):
	for side in [-1,1]:
		round_part(p+Vector3.UP*size*(.42+.21*side),size*(.37 if side>0 else .31),.42*size,"965b35",.84 if side>0 else 1.19,14,Vector3.ZERO,"plank")
		for j in 2:
			round_part(p+Vector3.UP*size*(.42+side*(.17+j*.19)),size*(.36-j*.024),.055*size,"473735",1.,14)
	round_part(p+Vector3.UP*.845*size,.28*size,.018,"ae7b4e",1.,14,Vector3.ZERO,"plank")
	shadow(p,1.16*size,1.16*size)
