extends SceneTree
## Keep only aggregate numbers. White pixels do not enter the foreground average.
const Part=preload("res://view/marine_part.gd")
var cam:=Camera3D.new()
var failures:=0

func _initialize():
	go.call_deferred()

func read_color()->Array:
	for i in 4: await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	var total:=Vector3.ZERO
	var n:=0
	for y in range(2,image.get_height(),3):
		for x in range(2,image.get_width(),3):
			var c:=image.get_pixel(x,y)
			if c.b>.93 and c.r>.93 and c.g>.93: continue
			n+=1
			total+=Vector3(c.r,c.g,c.b)
	return [n,total/maxi(1,n)]

func go():
	root.add_child(cam)
	cam.current=true
	cam.cull_mask=1|8
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=1.55
	cam.position=Vector3(-.345,2.345,3.435)
	cam.look_at(Vector3.UP*.5)
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color.WHITE
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color("cadbf7")
	cam.environment.ambient_light_energy=.65
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-39,-26,0)
	sun.light_cull_mask=1|8
	sun.light_energy=.92
	root.add_child(sun)
	for key in ["oil_engine","tide_beacon","hand_winch"]:
		var part:=Part.new()
		root.add_child(part)
		part.mount(key,Vector3.ONE,100.,PI*.5 if key=="oil_engine" else 0.)
		part.update_detail(cam,10000.,false)
		var near:=await read_color()
		part.update_detail(cam,10.,false)
		var far:=await read_color()
		var ratio:=float(far[0])/maxi(near[0],1)
		var shift:float=(near[1]-far[1]).length()
		print("MATCH ",key," ",near," ",far," fill ratio ",ratio," RGB shift ",shift)
		if near[0]<400 or ratio<.84 or ratio>1.16 or shift>.155 or near[1].length()<.19 or far[1].length()<.19: failures+=1
		part.free()
	print("match failures ",failures)
	quit(1 if failures else 0)
