extends SceneTree
# A temporary box and response tween verify the imported mesh in isolation.

func _initialize() -> void:
	call_deferred("probe")

func probe() -> void:
	var scene := load("res://prop.glb") as PackedScene
	if scene == null:
		quit(1)
		return
	var target := StaticBody3D.new()
	root.add_child(target)
	var model := scene.instantiate() as Node3D
	target.add_child(model)
	var bounds := AABB()
	var surfaces := 0
	var mapped := 0
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var box := mesh.global_transform * mesh.get_aabb()
		bounds = box if surfaces == 0 else bounds.merge(box)
		for i in mesh.mesh.get_surface_count():
			var material := mesh.get_active_material(i) as BaseMaterial3D
			if material != null and material.albedo_texture != null:
				mapped += 1
			surfaces += 1
	if surfaces == 0 or not bounds.is_finite() or not bounds.has_volume():
		printerr("No valid 3D prop bounds")
		quit(1)
		return
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = bounds.size
	collision.shape = shape
	collision.position = bounds.get_center()
	target.add_child(collision)
	await physics_frame
	await physics_frame
	var start := bounds.get_center() + Vector3.UP * (bounds.size.y + 0.5)
	var ray := PhysicsRayQueryParameters3D.create(start, bounds.get_center())
	var hit := target.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.get("collider") != target:
		printerr("Collision miss")
		quit(1)
		return
	var before := model.position
	var tween := model.create_tween()
	tween.tween_property(model, "position", before + Vector3.UP * 0.03, 0.08)
	await tween.finished
	if not model.position.is_equal_approx(before + Vector3.UP * 0.03):
		quit(1)
		return
	print("PROP PASS surfaces=", surfaces, " textured=", mapped, " size=", bounds.size, " ray=hit tween=ok")
	quit(0)
