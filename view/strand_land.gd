extends "res://view/islands.gd"
const Map = preload("res://core/strand.gd")
const SHEET = preload("res://art/Strand.png")
var ocean := ShaderMaterial.new()
var beach := ShaderMaterial.new()
var loose := {}
var flora: Array[Sprite3D] = []
var stakes := []
var sand: MeshInstance3D

func relief():
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	# One indexed surface. The sea shader reads the same vertex heights as the land.
	const W := 452
	const H := 203
	for j in H:
		for i in W:
			var p := Vector2((i-132)*.12,(j-101)*.12)
			if j in [0,H-1]: p.y *= 5
			if i in [0,W-1]: p.x *= 4
			s.add_vertex(Map.ground(p))
			if i==0 or j==0: continue
			var k := j*W+i
			for l in [k-W-1,k-W,k,k,k-1,k-W-1]: s.add_index(l)
	s.generate_normals()
	var mesh := s.commit()
	ocean.shader=preload("res://view/lagoon.gdshader")
	ocean.set_shader_parameter("vista",preload("res://art/Cape.png"))
	beach.shader=preload("res://view/shore.gdshader")
	for mat in [beach,ocean]:
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.material_override = mat
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		if mat==beach: sand=node
		node.layers=4

func grow(idx:int, x:float,z:float,h:float,flip:=false,offset:=0.) -> Sprite3D:
	var sp := Sprite3D.new()
	sp.texture = SHEET
	sp.region_enabled=true
	sp.region_rect=Rect2((idx%3)*512,512 if idx>=3 else 0,512,512)
	sp.flip_h=flip
	sp.pixel_size=h/512.
	sp.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	sp.alpha_scissor_threshold=.38
	sp.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.position=Map.ground(Vector2(x,z))+Vector3.UP*(h*.447+offset)
	sp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(sp)
	flora.append(sp)
	return sp

func marker(x:float,z:float,y:float,small:bool):
	var base:=Vector3(x,y,z)
	var r:=.4 if small else .49
	round_part(base,r,.62,"354a49",.84,10)
	for k in 3:
		round_part(base+Vector3.UP*(.09+.24*k),r*(1.-k*.24),.088,"b58854",.94,14)
	round_part(base+Vector3.UP*.75,.136,1.25,"33424c",.62,8)
	for side in [-1,1]:
		var a:=base+Vector3.UP*.67
		line(a,a+Vector3(side*.35,.5,0),.054,"af8254")
		line(a+Vector3(side*.35,.5,0),a+Vector3(side*.28,.81,0),.043,"cfab6e")
	for k in 2:
		var ring:=TorusMesh.new()
		ring.inner_radius=.368-k*.105
		ring.outer_radius=ring.inner_radius+.032
		part(ring,paint("dfb875"),base+Vector3.UP*1.27,Vector3.ONE,Vector3(PI/2,k*.65,0))
	var pearl:=SphereMesh.new()
	part(pearl,paper,base+Vector3.UP*1.26,Vector3.ONE*.22)

func fixtures():
	var a:=Map.ground(Map.POINTS.rack)
	var rig = preload("res://view/pieces.gd").new()
	add_child(rig)
	loose.rack=rig
	for x in [-.91,.91]:
		rig.line(a+Vector3(x,-.31,.24),a+Vector3(x,1.6,-.09),.052,"7d4d2d")
		rig.line(a+Vector3(x,-.19,-.31),a+Vector3(x,1.54,.04),.05,"8d6439")
		for i in 4: rig.round_part(a+Vector3(x,1.28+.035*i,0),.112,.031,"d0a968")
	rig.line(a+Vector3(-1.18,1.36,0),a+Vector3(1.16,1.4,0),.058,"ab7a44")
	for i in 10:
		var pt:=a+Vector3(-.58+i*.095,1.016+sin(i)*.027,.06+.024*sin(i*2.5))
		rig.box(pt,Vector3(.098,.741,.025),"efe4c2" if i%3 else "dbd1b6","",Vector3(.07,0,0))
	rig.finish()
	loose.vines=grow(4,-7.9,.1,1.38)
	for id in ["shore","tideline"]:
		var m=preload("res://view/pieces.gd").new()
		add_child(m)
		loose[id]=m
		var pt:=Map.ground(Map.POINTS[id])
		m.position=pt
		for j in 3:
			m.box(Vector3(.13*j,.062+j*.065,-j*.13),Vector3(1.35-j*.05,.115,.196),
				["a37756","75523c","bb9267"][j],"plank",Vector3(.04,.34-j*.23,.013))
		m.shadow(Vector3.ZERO,2.,.71)
		m.finish()
	marker(Map.MARKER.x,Map.MARKER.y,.24,true)
	for z in [-3.63,-.81]:
		var pt:=Vector3(9.82,.38,z)
		round_part(pt,.108,1.38,"6c4830",.88,9,Vector3(0,0,.11),"plank")
		for i in 5: round_part(pt+Vector3(-.04,.32+.036*i,0),.125,.033,"c09965")
		var cloth:=PlaneMesh.new()
		cloth.size=Vector2(.86,.24)
		cloth.subdivide_width=10
		var flag:=ShaderMaterial.new()
		flag.shader=preload("res://view/pennant.gdshader")
		part(cloth,flag,pt+Vector3(-.46,.55,0),Vector3.ONE,Vector3(-PI/2,PI,0))

func splitter(at:Vector3,scale_factor:float,lean:float):
	var peak:=at+Vector3(lean,2.14,0)*scale_factor
	round_part((at+peak)*.5,.11*scale_factor,at.distance_to(peak),"7b4c32",.83,11,Quaternion(Vector3.UP,at.direction_to(peak)).get_euler(),"plank")
	for i in 5:
		var p:=peak.lerp(at,.11+i*.02)
		round_part(p,.126*scale_factor,.034*scale_factor,"ad8952",1.,9,Vector3(0,0,-lean*.42))
	return peak

func weathered_path():
	# The old maintenance route climbs from the broken mast to the abandoned kiln.
	for i in 13:
		var z:=1.48-i*.427
		var x:float=-3.55+.74*smoothstep(.0,11.,i)
		for k in 3:
			var p:=Map.ground(Vector2(x+(k-1)*.61,z))
			var rot:=Vector3(rng.randf_range(-.07,.07),rng.randf_range(-.067,.067),.016*(k-1))
			var dye:String=["90806c","6e6258","9b886b","ab9d7b"][rng.randi_range(0,3)]
			box(p-Vector3.UP*.085,Vector3(.602,.216,.417),dye,"stone",rot)
		if i%3==0:
			var post:=Map.ground(Vector2(x-1.06,z))
			round_part(post+Vector3.UP*.236,.088,.62,"4d3224",.78,9,Vector3(.03,0,-.072),"plank")
			for j in 3: round_part(post+Vector3.UP*(.415+.03*j),.1,.027,"a0804e")
			if i>0:
				var prev:Vector3=stakes.back()
				for k in 7:
					var t:=k/7.
					var top:=post+Vector3.UP*.462
					line(prev.lerp(top,t)-Vector3.UP*.156*sin(PI*t),prev.lerp(top,t+.143)-Vector3.UP*.156*sin(PI*(t+.143)),.024,"766242")
			stakes.append(post+Vector3.UP*.462)
	var base:=Map.ground(Map.POINTS.cave)
	for x in [-1.37,1.37]:
		var post:=base+Vector3(x,-.15,-.28)
		var top:=post+Vector3(.04*signf(x),2.63,0)
		line(post,top,.163,"4a3229")
		for z in [-1,1]: line(top-Vector3.UP*.77,top+Vector3(0,0,z*.83),.068,"75442c")
		for y in [.22,1.69,2.1]:
			round_part(post+Vector3.UP*y,.185,.12,"8a6743",.99,10)
		line(top-Vector3.UP*.88,top-Vector3(.6*signf(x),.24,0),.084,"623624")
	box(base+Vector3(0,2.38,-.28),Vector3(3.88,.21,.27),"633e28","plank")
	for z in [-1.,-.43,.31]:
		box(base+Vector3(0,2.55,z),Vector3(4.02,.135,.166),"503327","plank")
	for i in range(-10,11):
		if i in [5,6,-7]: continue
		var x:=i*.214
		var h:=absf(x)*absf(x)*.062
		box(base+Vector3(x,2.71+h,-.52),Vector3(.21,.12,rng.randf_range(1.66,1.97)),"3c4141","plank",Vector3(.19,0,.106*x))
		round_part(base+Vector3(x-.1,2.765+h,-.51),.044,1.83,"5a5951",1.,7,Vector3(PI/2+.19,0,.1))
		if i in [-8,-7,-6,-5,1,2,10]: grow(4,base.x+x,-4.46,.39+.21*cos(i),false,2.67+h)
	for x in [-1.18,-.82,.95,1.39]:
		grow(1,base.x+x,-5.4,2.44+x*.26,x<0.,-.21)
	for z in [-.92,-.76]:
		box(base+Vector3(.2,2.21,z),Vector3(2.9,.14,.16),"492e24","plank")
	for x in [-.71,.71]:
		lantern(base+Vector3(x,1.39,-.80),.45)
	for i in 8:
		var pos:=base+Vector3(-.79+i*.215,2.27,-.05)
		box(pos,Vector3(.205,.34+.087*sin(i+1),.025),"2c4649" if i!=4 else "843226","",Vector3(.18,.008*cos(i),0))
	for side in [-1.,1.]:
		var pt:=base+Vector3(1.27*side,1.71,.14)
		line(pt,pt+Vector3.UP*.61,.018,"39332f")
		lantern(pt,.61)
		for k in 8:
			grow(4,base.x+side*rng.randf_range(1.58,2.36),rng.randf_range(-5.,-3.83),rng.randf_range(.64,1.26),k%2==1)
	# Rescue cable standing out over the tide line.
	var a:Vector3=splitter(Vector3(-12.,-.94,6.65),1.63,.21)
	var b:Vector3=splitter(Vector3(-8.8,-1.12,7.31),1.25,-.34)
	for pt in [Vector3(-11.92,.05,6.74),Vector3(-9.06,.05,7.38),Vector3(9.6,.09,-.72)]:
		for k in 9:
			var r:=rng.randf_range(.19,.48)
			var at:Vector3=pt+Vector3(.53*cos(k*.72),-.07,.28*sin(k*.72))
			part(formations[k%6],paint("494745","cliff"),at,Vector3(r,r*1.7,r),Vector3(.2,k,.2))
	for j in 2:
		var prev:=a-Vector3.UP*(.46+j*.33)
		for i in range(1,21):
			var t:=i*.05
			var next:=a.lerp(b,t)-Vector3.UP*(.46+j*.33+(.45+j*.11)*sin(t*PI))
			line(prev,next,.028,"694327")
			if j==0 and i%4==0:
				var h:=rng.randf_range(.23,.47)
				box(next-Vector3.UP*(h*.48),Vector3(.096,h,.026),"8d3724","",Vector3(-.15,.0,.22))
			prev=next
	for i in 36:
		var a1:=rng.randf_range(0.,TAU)
		var p:=Map.ground(Vector2(-5.51+1.61*cos(a1),2.18+.41*sin(a1)))
		if i<11: box(p+Vector3.UP*.048,Vector3(rng.randf_range(.15,.69),.069,.07),"785033","plank",Vector3(0,a1,.08))
		else: grow(3,p.x,p.z,rng.randf_range(.2,.53),i%2==1)

func populate():
	relief()
	for i in 7: formations.append(chipped_stone(i))
	for c in Map.ROCKS:
		var pos:=Map.ground(Vector2(c.x,c.y))
		if c.z>.81: rock(pos-Vector3.UP*c.z*.88,c.z*.79)
		if c.z>.8:
			grow(1,c.x,c.y,c.z*1.98,c.x<0,-.11)
	grow(0,-4.9,-6.12,3.9,true,.42)
	grow(0,6.8,-6.5,4.15,true,.21)
	grow(0,-10.69,2.2,5.96,false,-.18)
	for v in [Vector3(-10.2,-1.,2.6),Vector3(-9.95,-1.2,2.5),Vector3(-10.66,3.2,1.47),
			Vector3(-.52,.25,1.22),Vector3(-8.91,-4.31,2.48),Vector3(-7.38,-5.86,1.67),
			Vector3(-8.93,-5.78,2.18),Vector3(-.81,-5.88,2.2),Vector3(6.75,-5.73,1.57)]:
		for i in 5:
			grow(3 if i%3 else 4,v.x+rng.randf_range(-.55,.55),v.y+rng.randf_range(-.29,.28),rng.randf_range(.47,1.03)*v.z,i%2==0,maxf(0.,.13-Map.height(Vector2(v.x,v.y))))
	grow(1,-10.85,2.41,1.76)
	grow(5,-5.52,1.94,3.34,false,-.13)
	grow(2,-.52,.12,1.94)
	grow(2,-11.64,3.6,2.51,true,-.26)
	grow(1,1.75,-5.85,1.59)
	grow(1,8.58,-5.,2.3,true)
	# Recess between the two landward buttresses.
	var arch:=Map.ground(Map.POINTS.cave)
	for i in 10:
		var angle:float=i*PI/9.
		var p:=arch+Vector3(cos(angle)*1.43,sin(angle)*1.86-.02,-.95)
		rock(p,.61)
	var dark:=SphereMesh.new()
	part(dark,paint("171b20"),arch+Vector3(0,.45,-1.18),Vector3(2.65,3.1,1.12))
	for point in [Vector3(-12.,5.37,1.2),Vector3(-9.9,6.23,.84),
			Vector3(-2.7,8.6,.43),Vector3(2.8,5.9,.84),Vector3(3.87,6.4,.39),
			Vector3(9.6,4.5,.83),Vector3(11.44,-7.3,1.48),
			Vector3(20.6,2.1,1.5),Vector3(20.,-13.,2.2),Vector3(-14.,-7.,2.5)]:
		for k in 7:
			var ofs:=Vector3(rng.randf_range(-1.,1.),-.51,rng.randf_range(-.7,.7))
			rock(Vector3(point.x,-.26,point.y)+ofs*point.z,point.z*rng.randf_range(.36,.69))
		if point.z>.73:
			var crag:=grow(2 if point.z<2.4 else 1,point.x,point.y,point.z*1.82,point.x>1.,-.38-Map.height(Vector2(point.x,point.y)))
			crag.scale.x=rng.randf_range(.85,1.58)
			crag.rotation.z=rng.randf_range(-.2,.2)
	for k in 235:
		var x:=rng.randf_range(-11.6,9.5)
		var z:=rng.randf_range(-6.7,4.97)
		var pt:=Map.ground(Vector2(x,z))
		if pt.y<.38: continue
		if x>-.84 and x<3.2 and z< -2.78 and z> -5.49: continue
		if (z>-.5 and x> -9.75) or absf(z+3.62-.52*sin(x*.79))<.94 or Vector2(x,z).distance_to(Map.POINTS.cave)<1.75: continue
		if absf(x+3.12)<1.1: continue
		var big:=z< -4.94 or x< -9.5
		grow(3 if k%3==0 else 4,x,z,rng.randf_range(.34,1.34 if big else .68),k%2==0)
	# Beach wrack, flint flakes and shell clusters.
	for k in 265:
		var center:=Vector2(rng.randf_range(-12.,10.),rng.randf_range(-6.,6.71))
		if Map.height(center)<-.25: continue
		var r:=rng.randf_range(.021,.124)
		for i in range(1+k%5):
			var pos:=center+Vector2(rng.randf_range(-.42,.42),rng.randf_range(-.24,.24))
			var p:=Map.ground(pos)
			var mat:=paint(["7c6a57","a88c6b","e7d1a2","484945","686663"][k%5])
			part(formations[i],mat,p,Vector3(r,r*.94,r*.71),Vector3(.05,k,.1))
			r*=.74
	grow(0,27.98,-5.02,3.28,true)
	grow(1,28.51,-5.63,2.85,false,-.32)
	grow(2,31.45,-5.32,1.89,true)
	grow(2,35.94,-4.12,1.52)
	for k in 46:
		var a:=k*2.4
		var p:=Vector2(29.83+2.57*cos(a),-3.37+2.29*sin(a))
		if absf(p.y+3.)<.95: continue
		grow(3 if k%3 else 4,p.x,p.y,.43+.14*sin(k*2.3),k%2==0)
		if k%4==0: rock(Map.ground(p)-Vector3.UP*.16,.38)
	for p in [Vector2(26.8,-6.3),Vector2(28.,-.26),Vector2(32.3,-.79),Vector2(36.32,-1.32),Vector2(33.1,-5.88)]:
		for k in 5:
			rock(Vector3(p.x+.34*sin(k*7.),-.26,p.y+.51*cos(k*8.)),.46+.21*sin(k*2.5))
	fixtures()
	weathered_path()
	finish()

func sync(s,darkness:float,focus:float,walking:bool):
	var tide:float=s.clock().tide_level()
	beach.set_shader_parameter("tide",tide)
	beach.set_shader_parameter("heat",darkness)
	ocean.set_shader_parameter("tide",tide)
	ocean.set_shader_parameter("drift",focus*.003)
	ocean.set_shader_parameter("dusk",darkness)
	ocean.set_shader_parameter("vessel",s.boat)
	ocean.set_shader_parameter("hull",float(s.craft.lashed()))
	ocean.set_shader_parameter("rowing",float(s.aboard and walking))
	dusk(darkness)
	paper.emission_energy_multiplier=.74+darkness*.58
	for key in loose: loose[key].visible = not s.craft.taken(key)
	var tone:=Color("e4d4b1").lerp(Color("475890"),darkness)
	for plant in flora:
		var shade:=.63+.37*smoothstep(-6.,2.,plant.position.z)
		plant.modulate=tone*Color(shade,shade,shade)
