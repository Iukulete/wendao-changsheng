extends "res://view/timber.gd"
const STONE := ["948c7c","a59986","8b867e","b1a592","98938b"]

func build():
	for area in [Plan.PIER,Plan.BRIDGE]:
		boards(area)
	for x in [-.9,1.35,3.65,5.95,8.25,10.85]:
		for z in [-1.92,3.43]:
			if z<0 and x>1. and x<4.5: continue
			piling(Vector3(x,0,z),.46 if z>0 else .16)
	for z in [1.,3.]:
		piling(Vector3(-3.86,0,z),.53)
		piling(Vector3(-1.1,0,z),.53)
		rope(Vector3(-3.86,.42,z),Vector3(-1.1,.42,z))
	crate(Vector3(10,0,-1.25))
	crate(Vector3(10.62,0,-.83))
	crate(Vector3(10.15,.65,-1.16))
	for j in 5:
		var x := -.9+2.28*j
		line(Vector3(x,-.88,3.41),Vector3(x+.77,-.22,3.41),.077,"673d31")
		line(Vector3(x+2.28,-.88,3.41),Vector3(x+1.51,-.22,3.41),.077,"673d31")
	shore()
	shore_garden()
	fishing_gear()
	finish()

func piling(p: Vector3, h: float):
	round_part(p+Vector3.UP*(h-1.55)*.5,.145,h+1.55,"573629",1.,9)
	round_part(p+Vector3.UP*h,.151,.036,"bc8b60",1.,9)
	round_part(p+Vector3.UP*(h+.02),.105,.009,"946344",1.,9)
	for j in 3:
		round_part(p+Vector3.UP*(h-.12-j*.052),.17,.045,"af8455",1.,10)
	round_part(p-Vector3.UP*1.05,.17,.5,"403234")
	shadow(p,.68,.64)

func shore():
	var r := Plan.TERRACE
	var h := Plan.YARD_HEIGHT
	var c := r.get_center()
	box(Vector3(c.x,(h-1.65)*.5,c.y),Vector3(r.size.x,h+1.6,r.size.y),"52545a")
	for row in 5:
		for col in 12:
			var p := Vector3(r.position.x+col+.46+.17*(row%2),h-.478-.39*row,r.end.y-.03)
			box(p,Vector3(.98,.376,.24),STONE[rng.randi_range(0,4)],"stone")
	for j in 6:
		for i in 12:
			box(Vector3(r.position.x+i+.5,h-.135,r.position.y+(j+.5)*r.size.y/6),Vector3(.985,.27,r.size.y/6-.014),STONE[rng.randi_range(0,4)],"stone")
	var s := Plan.STEPS
	var d := s.size.y/Plan.RISERS
	for i in Plan.RISERS:
		var y := (i+1.)*h/Plan.RISERS
		for j in 4:
			box(Vector3(s.position.x+(j+.5)*s.size.x*.25,(y-1.15)*.5,s.end.y-d*(i+.5)),Vector3(s.size.x*.25-.012,y+1.15,d),STONE[rng.randi_range(0,4)],"stone")
	for x in [.73,4.77]:
		for i in Plan.RISERS:
			var height := (i+1.)*h/Plan.RISERS+.1
			box(Vector3(x,(height-1.15)*.5,s.end.y-d*(i+.5)),Vector3(.48,height+1.15,d),"87847c","stone")
		for z in [-2.1,-4.52]:
			var p := Vector3(x,Plan.ground(Vector2(x,z))+.13,z)
			box(p+Vector3.UP*.34,Vector3(.33,.68,.33),"827d72","stone")
			lantern(p+Vector3.UP*.9,.89)
			round_part(p+Vector3.UP*1.16,.4,.19,"374456",.2,4,Vector3(0,PI*.25,0))
	prop(3,Vector3(Plan.MARKS.tea.x,h,-7.36),5.65)
	prop(2,Vector3(Plan.MARKS.fish.x,0,-.62),4.15)
	prop(0,Vector3(8.1,h,-7.62),6.6)
	prop(1,Vector3(.29,h,-8.18),6.7)
	lantern(Vector3(5.82,1.88,-.59))
	line(Vector3(4.36,h,-7.53),Vector3(4.36,h+3.,-7.53),.068,"733e25")
	line(Vector3(4.2,h+2.83,-7.53),Vector3(5.13,h+2.83,-7.53),.065,"673624")
	line(Vector3(4.91,h+2.83,-7.53),Vector3(4.91,h+2.46,-7.53),.02,"402820")
	lantern(Vector3(4.91,h+2.25,-7.53))
	for i in 10:
		var x := 4.53+i*.69
		box(Vector3(x,h+.4,-8.44),Vector3(.12,.84,.12),"633c2a","plank")
		box(Vector3(x,h+.84,-8.44),Vector3(.15,.08,.15),"b68956")
	for y in [.26,.62]:
		box(Vector3(7.63,h+y,-8.44),Vector3(6.38,.095,.085),"8a5437","plank")
	for i in 6:
		var x := 5.16+i*1.11
		box(Vector3(x,h+.31,-4.53),Vector3(.11,.62,.11),"77412d","plank")
		box(Vector3(x,h+.63,-4.53),Vector3(.13,.075,.13),"c59a60")
	box(Vector3(7.94,h+.46,-4.53),Vector3(5.6,.07,.066),"965734","plank")
	for i in 16:
		var x := rng.randf_range(5.,10.91)
		var p := Vector3(x,h,-4.69)
		round_part(p+Vector3.UP*.086,.155,.18,"485936",.71,7)
		for j in 6:
			round_part(p+Vector3(rng.randf_range(-.16,.16),rng.randf_range(.19,.29),rng.randf_range(-.09,.09)),.045,.063,"e8bb45" if i%3 else "e48044",1.2,6)
	for i in 90:
		var p := Vector3(rng.randf_range(4.5,10.95),.012,rng.randf_range(-.61,3.42))
		box(p,Vector3(.08,.01,.049),"cf9528" if i%3 else "dca54a","",Vector3(0,rng.randf()*PI,0))

func shore_garden():
	# Small clumps bridge the join between the sea wall and the terraces.
	for x in [-.74,-.35,.07,.41,5.28,5.72,6.07,6.33,6.69,7.18]:
		var base := Vector3(x,Plan.YARD_HEIGHT-.14,-4.31)
		round_part(base,.37,.34,"747161",.92,7,Vector3(.1,0,.03),"stone")
		for k in 22:
			var v := base+Vector3(rng.randf_range(-.3,.3),.17,rng.randf_range(-.19,.24))
			var angle := rng.randf()*TAU
			var h := rng.randf_range(.07,.24)
			var offset := Vector3(sin(angle)*.12,h,cos(angle)*.12)
			round_part(v+offset*.5,.061,h*1.3,"839448" if k%2 else "476038",.08,5,Vector3(.62,angle,0))
			if k%3==1:
				round_part(v+offset,.047,.049,"edbc48" if x<3. else "db6650",.68,6)
		for k in 4:
			var length := rng.randi_range(2,9)
			for i in length:
				var leaf := base+Vector3((k-1.5)*.11+.05*sin(i*2.+k),.12-i*.092,.33)
				round_part(leaf,.104,.1,"728341" if i%2 else "506039",.57,6,Vector3(0,.7*i,.35))

func fishing_gear():
	# A narrow equipment shelf behind the playable pier.
	for i in 5:
		box(Vector3(-.44,-.087,-2.15-i*.27),Vector3(1.83,.16,.259),"805539","plank")
	for x in [-1.24,.35]:
		piling(Vector3(x,0,-3.21),.27)
		line(Vector3(x,0,-3.1),Vector3(x,1.57,-3.1),.049,"6f4129")
	line(Vector3(-1.38,1.45,-3.1),Vector3(.48,1.45,-3.1),.054,"ae7840")
	for i in 5:
		var p := Vector3(-1.11+i*.27,1.45,-3.1)
		var len := .34+.06*(i%3)
		line(p,p-Vector3.UP*.16,.013,"e1c99d")
		round_part(p-Vector3.UP*(.16+len*.5),.085,len,"a7bbc0",.23,7)
		round_part(p-Vector3.UP*.16,.021,.141,"7c8b95",3.7,6)
		round_part(p-Vector3.UP*(.17+len),.081,.102,"637887",1.,7)
	for origin in [Vector3(-.86,.01,-2.5),Vector3(-.13,.01,-2.42)]:
		shadow(origin,1.,1.)
		for i in 14:
			var t := i*TAU/14.
			var d := Vector3(cos(t),0,sin(t))
			line(origin+d*.33,origin+d*.18+Vector3.UP*.64,.017,"b8854d")
		for i in 8:
			var r := .33-.02*i
			for j in 14:
				var t := j*TAU/14.
				var d := (j+1)*TAU/14.
				line(origin+Vector3(cos(t)*r,.085*i,sin(t)*r),origin+Vector3(cos(d)*r,.085*i,sin(d)*r),.015,"d8ac70")
