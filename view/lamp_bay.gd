extends Node3D

const Timber = preload("res://view/timber.gd")
const Islands = preload("res://view/islands.gd")
const Traveler = preload("res://view/traveler.gd")
const Grain = preload("res://view/lamp_wood.gdshader")
const WOOD := ["80604d","906749","977052","78553d","926f53","765a4c"]
var deck := Timber.new()
var islands := Islands.new()
var traveler := Traveler.new()

func build(boards: Array[Vector2i]) -> void:
	add_child(deck)
	add_child(islands)
	add_child(traveler)
	traveler.build(deck)
	traveler.sprite.frame = 4
	traveler.sprite.position.y = .655
	traveler.position = Vector3(-.98,0.,-.05)
	traveler.contact.position = traveler.position + Vector3.UP*.007
	for cell in boards:
		panel(Vector3(cell.x,0.,cell.y))
	for z in [-.37,.37]:
		deck.round_part(Vector3(-.5,-.147,z),.098,2.16,"624637",1.,14,Vector3(0,0,PI/2),"plank")
	for x in [-.346,.338,-1.32]:
		for strand in 3:
			cord(x+strand*.023)
	var contact := deck.shadow(Vector3.ZERO,.43,.40)
	contact.position.y = .002
	var umbra := deck.shadow(Vector3.ZERO,.255,.255)
	umbra.position.y = .003
	deck.finish()
	for i in 7:
		islands.formations.append(islands.chipped_stone(i))
	for cluster in [Vector4(-7.,-1.75,-6.,2.1), Vector4(7.,-1.5,-8.,2.35),
			Vector4(-3.,-1.,-10.,.87), Vector4(4.,-1.1,2.,.93),
			Vector4(-4.,-1.,2.8,1.2), Vector4(2.,-.67,-1.55,.42)]:
		var base := Vector3(cluster.x,cluster.y,cluster.z)
		for j in 14:
			var offset := Vector3(islands.rng.randf_range(-1.1,1.1),0,islands.rng.randf_range(-.7,.7))
			islands.rock(base+offset*cluster.w,cluster.w*islands.rng.randf_range(.55,1.2))
	islands.prop(1,Vector3(-7.7,.38,-6),4.8)
	islands.prop(1,Vector3(7.3,.92,-7.5),5.6)
	islands.prop(0,Vector3(-5.5,.32,-6.5),3.6)
	islands.finish()

func panel(at: Vector3) -> void:
	for j in 6:
		var p := at+Vector3(0,-.045,(j-2.5)/6.)
		var mat := ShaderMaterial.new()
		mat.shader = Grain
		mat.set_shader_parameter("tint",Color(WOOD[j]))
		deck.part(deck.cube,mat,p,Vector3(.987,.09,.162))
		for edge in [-.442,.442]:
			var nail := p+Vector3(edge,.045,.014)
			deck.round_part(nail,.012,.004,"423835",.94,8)
			deck.round_part(nail+Vector3.UP*.002,.007,.003,"928268",.83,6)
	deck.box(at+Vector3(0,-.095,0),Vector3(.96,.03,.96),"3e2b28","plank")

func cord(x: float) -> void:
	# Three twisted strands over the boards and around both crossbeams.
	var dyes := ["9d744b","c39962","b58d5b"]
	for lane in 3:
		var prev := Vector3.ZERO
		for j in 141:
			var a := float(lane)*TAU/3.+j*.69
			var p := Vector3(x+cos(a)*.005,.009+sin(a)*.005,(j-70)*.00725)
			if j: deck.line(prev,p,.0056,dyes[lane])
			prev = p
	for sign_z in [-1.,1.]:
		deck.line(Vector3(x,.01,.507*sign_z),Vector3(x,-.142,.507*sign_z),.010,"ae885c")
		deck.line(Vector3(x,-.142,.507*sign_z),Vector3(x,-.24,.402*sign_z),.010,"ae885c")

func tint(dusk: float, glow: float, show_actor: bool) -> void:
	islands.dusk(dusk)
	traveler.visible = show_actor
	traveler.contact.visible = show_actor
	traveler.sprite.modulate = Color.WHITE.lerp(Color("9095c0"),dusk).lerp(Color("ffdbb8"),glow*.58)
