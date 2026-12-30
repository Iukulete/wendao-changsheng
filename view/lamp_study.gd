extends Node3D

# A separate asset study on the lashed raft. Never writes player data.
const FirstLight = preload("res://core/first_light.gd")
const Rig = preload("res://view/rig.gd")
const Bay = preload("res://view/lamp_bay.gd")
const Lantern = preload("res://scenes/old_lamp.tscn")
var rules := FirstLight.new()
var camera := Rig.new()
var stage := Bay.new()
var reflection := ShaderMaterial.new()
var mountains := ShaderMaterial.new()
var lens := ShaderMaterial.new()
var lamp
var dest := ""
var mode := ""
var frame := 0
var yaw := .12
var zoom := .645
var dusk := .04
var drag := false
var lit_events := 0

func _ready() -> void:
	get_viewport().mesh_lod_threshold = 0.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--frames=") or arg.begins_with("--film="):
			mode = arg.get_slice("=",0)
			dest = arg.trim_prefix(mode+"=")
	for item in ["shore","rack","vines","wreck"]:
		rules.gather(item)
	rules.twist_rope()
	rules.twist_rope()
	var bay := Rect2i(-1,0,2,1)
	rules.place(Vector2i.ZERO,bay)
	rules.place(Vector2i.LEFT,bay)
	if not rules.lash():
		push_error("Raft fixture did not bind")
		get_tree().quit(1)
		return
	add_child(stage)
	stage.build(rules.boards())
	lamp = Lantern.instantiate()
	add_child(lamp)
	rules.first_lit.connect(func(): lit_events += 1)
	add_child(camera)
	camera.build()
	for child in get_children():
		if child is MeshInstance3D and child.material_override == camera.ocean:
			child.position.y = -.19
	camera.ocean.set_shader_parameter("deck",Vector4(-.5,0,1.,.5))
	camera.ocean.set_shader_parameter("pier",Vector4(100,100,0,0))
	camera.ocean.set_shader_parameter("bridge",Vector4(100,100,0,0))
	mountains.shader = preload("res://view/lamp_sky.gdshader")
	var panorama := camera.sky.albedo_texture.get_image()
	if panorama.is_compressed(): panorama.decompress()
	panorama.generate_mipmaps()
	mountains.set_shader_parameter("mountains",ImageTexture.create_from_image(panorama))
	camera.backdrop.material_override = mountains
	var glints := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(5,5)
	glints.mesh = plane
	reflection.shader = preload("res://view/lamp_reflection.gdshader")
	reflection.render_priority = 1
	glints.material_override = reflection
	glints.position = Vector3(0,-.186,0)
	glints.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glints)
	camera.sun.directional_shadow_max_distance = 36.
	camera.sun.shadow_bias = .02
	var layer := CanvasLayer.new()
	add_child(layer)
	var glass := ColorRect.new()
	layer.add_child(glass)
	glass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lens.shader = preload("res://view/lamp_focus.gdshader")
	glass.material = lens
	compose()

func set_lit(want: bool) -> void:
	if rules.lit_at(Vector2i.ZERO) == want:
		return
	if want: rules.mount_lamp(Vector2i.ZERO)
	else: rules.remove_lamp()
	lamp.set_lit(rules.lit_at(Vector2i.ZERO))

func _unhandled_input(event: InputEvent) -> void:
	if mode != "": return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E: set_lit(not rules.lit_at(Vector2i.ZERO))
			KEY_T: dusk = 1. if dusk < .5 else 0.
			KEY_1: zoom = .645
			KEY_2: zoom = 3.45
			KEY_3: zoom = 14.2
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT: drag = event.pressed
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP: zoom = maxf(.59,zoom*.86)
		if event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(14.2,zoom/.86)
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var p := camera.project_ray_origin(event.position)
			if ray_hits(p,camera.project_ray_normal(event.position)): set_lit(not rules.lit_at(Vector2i.ZERO))
	if drag and event is InputEventMouseMotion:
		yaw -= event.relative.x*.008

func ray_hits(p: Vector3, dir: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(p,p+dir*48.)
	return get_world_3d().direct_space_state.intersect_ray(ray).get("collider") == lamp

func compose() -> void:
	var wide := smoothstep(.7,3.4,zoom)
	var game := smoothstep(3.4,14.2,zoom)
	var focus := Vector3(0,.237,0).lerp(Vector3(-.42,.56,0),wide).lerp(Vector3(-.5,1.53,0),game)
	camera.size = zoom
	camera.position = focus + Vector3(sin(yaw),lerpf(.228,.54,wide),cos(yaw))*24.
	camera.look_at(focus)
	var span := zoom*maxf(1.06,get_viewport().get_visible_rect().size.aspect()*.54)
	camera.backdrop.scale = Vector3.ONE*span
	camera.backdrop.position = Vector3(0,span*.28,-72)
	camera.sky.albedo_color = Color("ffefdc").lerp(Color("323a63"),dusk)
	mountains.set_shader_parameter("tint",camera.sky.albedo_color)
	mountains.set_shader_parameter("macro",1.-wide)
	reflection.set_shader_parameter("strength",lamp.strength*dusk)
	camera.ocean.set_shader_parameter("night",dusk)
	camera.sun.rotation_degrees = Vector3(-43.,-32.,0.)
	camera.sun.light_energy = lerpf(.76,.22,dusk)
	camera.sun.light_color = Color("ffe3bb").lerp(Color("98caff"),dusk)
	camera.environment.ambient_light_energy = lerpf(.63,.29,dusk)
	camera.environment.ambient_light_color = Color("d7e7f2").lerp(Color("91abed"),dusk)
	stage.islands.visible = zoom > 1.6
	stage.tint(dusk,lamp.strength,zoom>1.6)
	lens.set_shader_parameter("center",Vector2(.5,.5))
	lens.set_shader_parameter("macro",1.-wide)
	lens.set_shader_parameter("power",lamp.strength)

func _process(_delta: float) -> void:
	frame += 1
	if frame == 8 and mode != "":
		if not ray_hits(Vector3(0,.21,1),Vector3.FORWARD):
			push_error("Lamp collider missing")
	if mode == "--frames":
		match frame:
			12: shot("day")
			13: yaw = -1.85
			19: shot("side")
			20: yaw = PI
			26: shot("back")
			27:
				yaw = .12
				dusk = 1.
			33: shot("unlit")
			34: set_lit(true)
			65: shot("lit")
			66:
				zoom = 3.45
				yaw = -.32
			72: shot("raft")
			73: zoom = 14.2
			79: shot("play")
			80:
				dusk = .02
				set_lit(false)
			101: shot("play_day")
			102:
				zoom = 3.45
				set_lit(true)
			111: shot("raft_day")
			117: finish()
	elif mode == "--film":
		var t := (frame-1)/30.
		dusk = smoothstep(3.,5.6,t)
		if t >= 5.7: set_lit(true)
		yaw = lerpf(-.76,.24,smoothstep(-1.,7.,t)) - .32*smoothstep(7.,12.,t)
		zoom = .645 + .06*(1.-smoothstep(0.,3.,t))
		if t >= 9.0:
			zoom = lerpf(2.85,3.45,smoothstep(8.6,12.,t))
			yaw = lerpf(-.17,-.32,smoothstep(8.,13.,t))
		zoom *= exp(log(14.2/3.45)*smoothstep(11.8,14.15,t))
		if frame == 446: finish()
	compose()

func shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var path := dest.path_join(label+".png")
	if get_viewport().get_texture().get_image().save_png(path) != OK:
		push_error("Could not save "+path)

func finish() -> void:
	if lit_events == 1 and rules.lit_at(Vector2i.ZERO) and lamp.strength > .5:
		print("LAMP PASS events=",lit_events," mounted=true")
	else:
		push_error("Invalid lamp state")
