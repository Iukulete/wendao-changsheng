extends Node3D
const Life=preload("res://core/quay_life.gd")
const Parts=preload("res://view/pieces.gd")
const Costume=preload("res://view/quay_costume.gd")
const Plan=Life.Route.Plan
const RED:="b73e26"
const TEAK:="74412a"
const CANE:="cb8d4e"
var people:Array[Sprite3D]=[]
var shadows:Array[MeshInstance3D]=[]
var props:=Parts.new()
var catch_trays:=Parts.new()
var dinner:=Parts.new()
var awning:=Parts.new()
var soup:=MeshInstance3D.new()
var tea:=MeshInstance3D.new()
var kettle:=OmniLight3D.new()
var lamp:=OmniLight3D.new()
var pot:=ShaderMaterial.new()
var sphere:=SphereMesh.new()

func _ready():
	for batch in [props,catch_trays,dinner,awning]: add_child(batch)
	sphere.radial_segments=10
	sphere.rings=5
	for id in Life.NAMES.size():
		var sprite:=Sprite3D.new()
		sprite.texture=Costume.new().build(id)
		sprite.hframes=3
		sprite.vframes=2
		sprite.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
		sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sprite.pixel_size=.035 if id!=Life.PORTER else .037
		sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(sprite)
		people.append(sprite)
		shadows.append(props.shadow(Vector3.ZERO,.87,.43))
	add_child(lamp)
	lamp.light_color=Color("ffb253")
	lamp.omni_range=2.72
	kitchen()
	fishery()
	for batch in [props,catch_trays,dinner,awning]: batch.finish()

func mist(item:MeshInstance3D,at:Vector3,scale_factor:float):
	item.mesh=QuadMesh.new()
	item.mesh.size=Vector2(1.91,2.39)*scale_factor
	item.material_override=pot
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	item.position=at+Vector3.UP*scale_factor*.83
	add_child(item)

func table(at:Vector3,width:float):
	props.box(at+Vector3.UP*.52,Vector3(width,.12,.53),TEAK,"plank")
	for side in [-1.,1.]:
		props.box(at+Vector3(.41*width*side,.25,0),Vector3(.065,.5,.47),TEAK,"plank")

func kitchen():
	var stove:=Vector3(9.92,0,2.48)
	table(Vector3(8.82,0.,2.98),1.49)
	table(Vector3(4.92,Plan.YARD_HEIGHT,-5.42),1.69)
	for j in 5:
		var at:=Vector3(8.28+.26*j,.63,2.99)
		dinner.round_part(at,.071,.118,"599c93",1.57)
		dinner.round_part(at+Vector3.UP*.06,.112,.025,"f4e0b6")
		dinner.round_part(at+Vector3.UP*.077,.085,.016,"d98336")
		dinner.line(at+Vector3(-.13,.092,.045),at+Vector3(.13,.096,-.042),.012,TEAK)
		props.round_part(Vector3(4.27+j*.22,Plan.YARD_HEIGHT+.65,-5.44),.066,.126,"99bcb2",1.28)
	# An awning opens over the stockpot only during service.
	for x in [8.02,10.56]:
		props.line(Vector3(x,0.,2.94),Vector3(x,2.42,2.94),.047,TEAK)
		props.line(Vector3(x,1.8,2.94),Vector3(x,2.46,2.19),.036,CANE)
	for j in 17:
		var p:=Vector3(7.94+j*.168,2.41+sin(j*PI/16.)*.094,2.5)
		var dye:=RED if j%4 else "fff0ba"
		awning.box(p,Vector3(.172,.044,1.32),dye,"",Vector3(.14,0.,0.))
		awning.box(p+Vector3(0.,-.18,.65),Vector3(.163,.2+.047*sin(j),.03),dye)
	props.lantern(Vector3(10.51,1.84,3.08),.81)
	props.round_part(stove+Vector3.UP*.25,.339,.51,"733224",.87)
	props.round_part(stove+Vector3.UP*.62,.274,.309,"393438",1.37)
	props.round_part(stove+Vector3.UP*.789,.361,.028,CANE)
	props.round_part(stove+Vector3.UP*.839,.39,.086,"483629",.64)
	props.round_part(stove+Vector3.UP*.917,.086,.106,TEAK)
	pot.shader=preload("res://view/hearth.gdshader")
	mist(soup,stove+Vector3.UP*.53,1.01)
	mist(tea,Vector3(5.47,Plan.YARD_HEIGHT+.56,-5.42),.55)
	kettle.position=stove+Vector3(0,.65,.35)
	kettle.light_color=Color("ff9950")
	kettle.omni_range=2.92
	add_child(kettle)

func fishery():
	for j in 2:
		var p:=Vector3(.24+.83*j,.1,-1.52)
		catch_trays.round_part(p,.386,.21,TEAK,1.06,14)
		catch_trays.round_part(p+Vector3.UP*.11,.41,.057,CANE,1.,14)
		for k in 4:
			var f:=p+Vector3(k*.145-.217,.16,.026*cos(k))
			catch_trays.part(sphere,catch_trays.paint("a5cfcb" if k%2 else "7a96af"),f,Vector3(.129,.106,.45),Vector3(.15,k*.068,0.))
			catch_trays.box(f+Vector3(0,.031,.181),Vector3(.124,.038,.098),"eab875")
	for i in 6:
		var top:=Vector3(7.1+i*.48,Plan.YARD_HEIGHT+1.39,-6.34)
		props.line(top,top+Vector3(.39,0,0),.018,CANE)
		props.box(top-Vector3.UP*(.27+.03*i),Vector3(.48,.54+.054*i,.03),"dfb87a" if i!=4 else RED)
	for x in [6.98,9.97]:
		props.line(Vector3(x,Plan.YARD_HEIGHT,-6.34),Vector3(x,Plan.YARD_HEIGHT+1.61,-6.34),.053,TEAK)

func sync(s,m:float,dark:float,t:float):
	var sun:=Color("fff2de").lerp(Color("b4bfe4"),dark)
	for id in people.size():
		var actor:=people[id]
		var present:=Life.present(id,m)
		actor.visible=present
		shadows[id].visible=present
		if not present: continue
		var at:Vector2=s.life.location(id,m)
		var dir:Vector2=s.life.location(id,m+.048)-at
		var moving:=dir.length_squared()>.000003
		var h:=Plan.ground(at)
		actor.position=Vector3(at.x,h+actor.pixel_size*23.+.012*sin(t*2.+id),at.y)
		shadows[id].position=Vector3(at.x,h+.021,at.y)
		if moving: actor.flip_h=dir.x>0.
		else: actor.flip_h=s.pos.x>at.x+Life.Route.PIER.x
		actor.frame=(3 if moving and dir.y< -absf(dir.x) else 0)+([0,1,0,2][floori(m*6.+id)%4] if moving else 0)
		actor.modulate=sun
	# A travelling pool of lantern light, lit hearth and kettle.
	lamp.position=people[Life.WATCH].position+Vector3(.46 if people[Life.WATCH].flip_h else -.46,-.36,.18)
	lamp.light_energy=dark*1.38
	catch_trays.visible=people[Life.FISHER].visible
	awning.visible=people[Life.COOK].visible
	dinner.visible=awning.visible
	soup.visible=awning.visible
	tea.visible=people[Life.TEA].visible
	pot.set_shader_parameter("strength",.86+.10*sin(t))
	pot.set_shader_parameter("dusk",dark*.37)
	kettle.light_energy=(.39+.96*dark+.14*sin(7.*t)) if soup.visible else 0.
	props.dusk(dark)
