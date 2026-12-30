extends "res://view/pieces.gd"
## A paper carp lashed to the stern post, permanently part of the skiff.
var fish:=preload("res://view/pieces.gd").new()
var glow:=OmniLight3D.new()
var paper_skin:=StandardMaterial3D.new()

func _ready():
	add_child(fish)
	position=Vector3(-1.86,.23,.38)
	line(Vector3.ZERO,Vector3.UP*1.46,.025,"70432a")
	line(Vector3.UP*1.39,Vector3(-.59,1.36,0),.029,"bd8247")
	fish.position=Vector3(-.29,1.36,0)
	fish.line(Vector3.ZERO,Vector3.DOWN*.24,.013,"8e4322")
	var sphere:=SphereMesh.new()
	sphere.radial_segments=16
	sphere.rings=8
	paper_skin.albedo_color=Color("e05020")
	paper_skin.emission_enabled=true
	paper_skin.emission=Color("ff7429")
	fish.part(sphere,paper_skin,Vector3.DOWN*.36,Vector3(.49,.292,.215))
	for i in [-1.,1.]:
		fish.part(sphere,paper_skin,Vector3(-.25,-.36+i*.046,0),Vector3(.198,.11,.059),Vector3(0.,0.,-i*.48))
		fish.part(sphere,fish.paint("ffdd87"),Vector3(.10,-.349,.099*i),Vector3.ONE*.085)
		fish.part(sphere,fish.paint("282825"),Vector3(.11,-.349,.133*i),Vector3.ONE*.045)
		fish.line(Vector3(.022,-.46,0),Vector3(.04*i,-.69,0),.014,"db3921")
	fish.line(Vector3(0,-.56,0),Vector3(0,-.60,0),.044,"e4b348")
	fish.add_child(glow)
	glow.position=Vector3.DOWN*.37
	glow.light_color=Color("ff9434")
	glow.omni_range=2.48
	fish.finish()
	finish()

func sync(lit:bool,dark:float,t:float):
	visible=lit
	if lit:
		fish.rotation.z=.108*sin(t*2.35)+.053*sin(t*4.21)
		paper_skin.emission_energy_multiplier=.13+dark*.93
		glow.light_energy=dark*(.87+.08*sin(t*4.6))
