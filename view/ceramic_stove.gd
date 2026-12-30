extends Node3D
## One shared model on the abandoned rack and the deployed deck.
## Hit volume is evaluated in stove space so a mirrored or folding wing remains pickable.
const MODEL=preload("res://art/galley_stove/stove.glb")
const HEIGHT:=.566
const WIDTH:=.712
const HIT:=AABB(Vector3(-.27,.0,-.27),Vector3(.54,HEIGHT,.54))
var fitted:=AABB()
var triangles:=0
var textured:=false

func _ready():
	var pivot:=Node3D.new()
	add_child(pivot)
	var body:=MODEL.instantiate() as Node3D
	pivot.add_child(body)
	var bounds:=AABB()
	for m:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		var local:Transform3D=global_transform.affine_inverse()*m.global_transform
		var box:AABB=local*m.get_aabb()
		bounds=box if not bounds.has_volume() else bounds.merge(box)
		for i in m.mesh.get_surface_count():
			var mat:=m.get_active_material(i) as BaseMaterial3D
			textured=textured or (mat!=null and mat.albedo_texture!=null)
			if m.mesh is ArrayMesh:
				triangles+=m.mesh.surface_get_array_index_len(i)/3
			else:
				triangles+=m.mesh.surface_get_arrays(i)[Mesh.ARRAY_INDEX].size()/3
	if not bounds.has_volume() or not textured:
		push_error("Invalid stove geometry or material")
		return
	# Both ears run parallel to the long edge of the deck.
	if bounds.size.x<bounds.size.z: pivot.rotation.y=PI*.5
	var factor:=minf(HEIGHT/bounds.size.y,WIDTH/maxf(bounds.size.x,bounds.size.z))
	pivot.scale=Vector3.ONE*factor
	var foot:=Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
	pivot.position=-(pivot.basis*foot)
	fitted=pivot.transform*bounds

func hit(cam:Camera3D,point:Vector2)->bool:
	if not is_visible_in_tree(): return false
	var start:=cam.project_ray_origin(point)
	var end:=start+cam.project_ray_normal(point)*cam.far
	return HIT.intersects_segment(to_local(start),to_local(end))!=null
