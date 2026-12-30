extends Node3D
## Both meshes share a local mounting plane. Only the lightweight mesh appears in the sea.
const MAIN:=8
const SEA:=16
var light:MeshInstance3D
var close:MeshInstance3D
var dimensions:=Vector3.ONE
var detailed:=false
var enter_pixels:=96.
var detail_faces:=0
var projected_pixels:=0.
var light_faces:=0
var footprint:=AABB()
var item:=""

func mount(id:String,size:Vector3,threshold:float,turn:=0.):
	item=id
	dimensions=size
	footprint=AABB(Vector3(-size.x*.5,0,-size.z*.5),size)
	enter_pixels=threshold
	light=fit(id+"_light",turn)
	var enamel:=ShaderMaterial.new()
	enamel.shader=preload("res://view/marine_paint.gdshader")
	light.material_override=enamel
	light_faces=faces(light)
	light.layers=MAIN|SEA
	if not "--light-rig" in OS.get_cmdline_user_args():
		close=fit(id,turn)
		detail_faces=faces(close)
		close.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		close.layers=MAIN
		close.visible=false
	print("GEAR ",id," close=",detail_faces," light=",light_faces," size=",dimensions)

func faces(m:MeshInstance3D)->int:
	return m.mesh.surface_get_array_index_len(0)/3

func fit(id:String,turn:float)->MeshInstance3D:
	var asset:=load("res://art/marine/%s.glb"%id) as PackedScene
	var scene:=asset.instantiate() as Node3D
	add_child(scene)
	var nodes:=scene.find_children("*","MeshInstance3D",true,false)
	assert(nodes.size()==1)
	var m:=nodes[0] as MeshInstance3D
	var pivot:=Basis(Vector3.UP,turn)
	var transform_local:=global_transform.affine_inverse()*m.global_transform
	transform_local=Transform3D(pivot,Vector3.ZERO)*transform_local
	var bounds:AABB=transform_local*m.get_aabb()
	var s:=dimensions/bounds.size
	var offset:=Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
	scene.transform=Transform3D(Basis.from_scale(s),-offset*s)*Transform3D(pivot,Vector3.ZERO)*scene.transform
	return m

func update_detail(cam:Camera3D,focal_pixels:float,lite:bool):
	if close==null: return
	var want:=false
	if not lite and is_visible_in_tree():
		var center:=to_global(Vector3.UP*(dimensions.y*.5))
		var depth:float=(cam.global_position-center).dot(cam.global_basis.z)
		projected_pixels=focal_pixels*maxf(dimensions.x,dimensions.y)/maxf(depth,.1)
		want=depth>0. and projected_pixels>enter_pixels*(.86 if detailed else 1.)
	if want==detailed: return
	detailed=want
	close.visible=want
	light.layers=SEA if want else MAIN|SEA

func hit(cam:Camera3D,point:Vector2)->bool:
	if not is_visible_in_tree(): return false
	var a:=cam.project_ray_origin(point)
	var b:=a+cam.project_ray_normal(point)*cam.far
	return footprint.intersects_segment(to_local(a),to_local(b))!=null
