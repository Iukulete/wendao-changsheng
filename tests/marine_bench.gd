extends SceneTree
## Repeatable camera sweeps, real presentation intervals, no screenshot readbacks or movie capture.
const Session=preload("res://core/strand_session.gd")
const Map=Session.Map
const Rig=Session.Rig
const SAMPLE:=240
const STEP:=1./60.
var game
var out:=false

func _initialize():
	begin.call_deferred()

func require(ok:bool,label:String):
	if not ok:
		printerr("FAIL benchmark ",label)
		out=true
		quit(1)

func install(s):
	require(s.inspect_rig() and s.work_rig(),"install")

func setup(s,id:String):
	if id=="station":
		s.pos=Map.POINTS.signal+Vector2(.1,.56)
		s.interact()
		require(s.seen,"station")
		return
	for key in ["wreck","shore","vines","rack"]:
		s.pos=Map.POINTS[key]
		s.interact()
	s.twist()
	s.twist()
	install(s)
	s.pos=Map.POINTS.slip
	for i in 6: s.interact()
	install(s)
	s.interact()
	s.move(Vector2.RIGHT,1.08)
	install(s)
	require(s.rig.hauling,"winch")
	if id=="winch": return
	for i in 6:
		s.rig.winding=true
		s.tick(1.05)
		s.rig.winding=false
		s.tick(.55)
	s.move(Vector2.LEFT,1.2)
	s.interact()
	install(s)
	s.pos=Map.POINTS.signal
	s.interact()
	install(s)
	s.pos=Map.POINTS.slip
	install(s)
	s.interact()
	s.move(Vector2.RIGHT,.15,true)
	require(s.under_power(),"oil engine")

func frame(s,id:String,i:int):
	var f:=maxf(0.,float(i)/SAMPLE)
	match id:
		"station":
			game.world.zoom=5.8+8.5*pow(sin(PI*f),2.)
		"winch":
			s.rig.winding=fmod(f*4.,1.)<.71
			s.rig.lift=.17+.73*f
			s.rig.tension=.35+.32*sin(TAU*f*4.)
		"engine":
			game.world.zoom=8.2+2.4*cos(TAU*f)
			if i>=0:
				# Controlled short passes, same view and lighting on both builds.
				s.boat=Map.PIER+Vector2(1.3+4.65*(.5-.5*cos(f*TAU)),0.)
				s.pos=s.boat
				s.heading=Vector2.RIGHT if f<.5 else Vector2.LEFT
				s.motor.running=true
	game.walk=id=="engine"
	game._process(STEP)

func measure(id:String):
	var s:=Session.new()
	game.s=s
	setup(s,id)
	if out: return
	s.message=""
	s.first_title=false
	game.world.zoom=5.8
	game.world.sync(s,0.,false,true)
	game.hud.banner=0.
	game.hud.remaining=0.
	game.hud.line_time=0.
	var intervals:=PackedFloat64Array()
	var submits:=0
	var tris:=0
	var slow:=0
	var late:=0
	var prev:=0
	var peak:=0
	var tex:=0
	var gpu:float=0.
	for i in range(-90,SAMPLE):
		frame(s,id,i)
		await RenderingServer.frame_post_draw
		var us:=Time.get_ticks_usec()
		if i>=0:
			var ms:=(us-prev)/1000.
			intervals.append(ms)
			if ms>1000./60.: late+=1
			if ms>33.33:
				slow+=1
				print("LONG FRAME ",id," sample ",i," duration ",ms," motor detail ",game.world.rig.casing.detailed," span ",game.world.rig.casing.projected_pixels)
			submits+=int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			tris+=int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			peak=maxi(peak,int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)))
			tex=maxi(tex,int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)))
			gpu+=RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
		prev=us
	intervals.sort()
	var total:=0.
	for ms in intervals: total+=ms
	var report:={"scene":id,"n":SAMPLE,"mean":total/SAMPLE,"median":intervals[SAMPLE/2],"p95":intervals[ceili(.95*SAMPLE)-1],"p99":intervals[ceili(.99*SAMPLE)-1],"worst":intervals[-1],"over16":late,"over33":slow,"tri":tris/SAMPLE,"draw":submits/SAMPLE,"gpu":gpu/SAMPLE,"MiB":peak/1048576.,"textures":tex/1048576.}
	print("PROFILE ",JSON.stringify(report))

func begin():
	Engine.max_fps=0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	game=load("res://scenes/strand.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	while game.preparing: await process_frame
	print("BENCH ",root.size," process ",OS.get_process_id()," args ",OS.get_cmdline_user_args())
	for id in ["station","winch","engine"]:
		await measure(id)
		if out: return
	print("marine bench PASS")
	await game.finish()
