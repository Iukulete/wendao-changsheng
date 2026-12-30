extends SceneTree
## Import checks independent of the tour. No save slot, viewport readback or network calls.
const Part=preload("res://view/marine_part.gd")
var bad:=0

func check(ok:bool,label:String):
	if ok: return
	printerr("FAIL ",label)
	bad+=1

func _initialize():
	go.call_deferred()

func go():
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.position=Vector3(0,0,10)
	cam.current=true
	var single:=OS.get_cmdline_user_args().has("--light-rig")
	var list:=["tide_beacon","oil_engine","hand_winch"]
	for id in list:
		var prop:=Part.new()
		root.add_child(prop)
		prop.mount(id,Vector3.ONE,100.,PI*.5 if id=="oil_engine" else 0.)
		var mesh:=prop.light.mesh
		var surface:=mesh.surface_get_arrays(0)
		check(prop.light_faces>0 and prop.light_faces<=8500,"light triangle budget")
		check(surface[Mesh.ARRAY_COLOR]!=null and surface[Mesh.ARRAY_COLOR].size()>100,"baked colors")
		var chroma:=0.
		for color in surface[Mesh.ARRAY_COLOR]: chroma+=absf(color.r-color.g)+absf(color.g-color.b)
		check(chroma>surface[Mesh.ARRAY_COLOR].size()*.035,"distinct color samples")
		var mat:=prop.light.get_active_material(0) as ShaderMaterial
		check(mat!=null and mat.shader==preload("res://view/marine_paint.gdshader"),"light material")
		var bounds:AABB=prop.light.global_transform*prop.light.get_aabb()
		check(bounds.size.is_equal_approx(Vector3.ONE) and absf(bounds.position.y)<.001,"light on foot")
		prop.update_detail(cam,1050.,false)
		if single:
			check(prop.close==null and not prop.detailed,"skip heavyweight model")
		else:
			check(prop.detail_faces>prop.light_faces and prop.detail_faces<=105000,"near budget")
			var pbr:=prop.close.get_active_material(0) as BaseMaterial3D
			check(pbr!=null and pbr.albedo_texture!=null and pbr.roughness_texture!=null and pbr.metallic_texture!=null,"metal and roughness")
			if pbr!=null and pbr.albedo_texture!=null:
				print(id," albedo ",pbr.albedo_texture.get_size()," color proxy ",prop.light_faces)
				check(pbr.albedo_texture.get_width()<=1024,"texture budget")
			var high:AABB=prop.close.global_transform*prop.close.get_aabb()
			check(bounds.position.distance_to(high.position)<.001 and bounds.size.distance_to(high.size)<.001,"LOD registration")
			check(prop.detailed and prop.close.visible and prop.light.layers==16,"main and reflection separated")
			prop.update_detail(cam,900.,false)
			check(prop.detailed,"no flicker in threshold band")
			prop.update_detail(cam,700.,false)
			check(not prop.detailed and not prop.close.visible,"far")
			prop.update_detail(cam,880.,false)
			check(not prop.detailed,"remain far within band")
			prop.update_detail(cam,2300.,true)
			check(not prop.detailed,"forced light")
		prop.free()
	cam.free()
	print("marine parts ",list.size()," failures ",bad)
	quit(1 if bad else 0)
