extends Node
## Drive normal player controls. All saves live in the isolated capture folder.
var g
var fast:=false
var clean:=false
var stop:=false
func verify(ok:bool,why:String):
	if not ok and not stop:
		stop=true
		printerr("FAIL ",why," at ",g.s.pos," nearest ",g.s.nearest()," ",g.s.prompt())
		get_tree().quit(1)

func tap(key:Key):
	for state in [true,false]:
		var e:=InputEventKey.new()
		e.keycode=key
		e.pressed=state
		Input.parse_input_event(e)
		Input.flush_buffered_events()
	await get_tree().process_frame

func wait_s(time:float):
	await get_tree().create_timer(minf(time,.12) if fast else time).timeout

func wait_bite():
	# Fish can take up to 3.25 seconds. A physics tick and a rendered frame
	# have different durations in the fixed-rate tour.
	var timer:=get_tree().create_timer(5.)
	while g.s.home.screen=="line" and not g.s.home.hooked() and timer.time_left>0.:
		await get_tree().process_frame
	verify(g.s.home.hooked(),"float submerged, scheduled at "+str(g.s.home.bite))
	print("observed bite ",g.s.home.bite," after ",g.s.home.age)

func zoom_in(steps:int):
	for i in steps:
		for state in [true,false]:
			var e:=InputEventMouseButton.new()
			e.button_index=MOUSE_BUTTON_WHEEL_UP
			e.pressed=state
			e.position=Vector2(720,450)
			Input.parse_input_event(e)
		Input.flush_buffered_events()
		await get_tree().process_frame
	verify(g.world.zoom<8.,"wheel zoom")

func shot(id:String):
	await RenderingServer.frame_post_draw
	var img:=get_viewport().get_texture().get_image()
	var name_id:=("free-" if clean else "")+id
	verify(img.save_jpg(g.folder.path_join(name_id+".jpg"),.975)==OK,"capture")
	print("scene ",name_id," ",g.s.pos,"  ",g.s.clock().minute()," ",g.s.nearest())

func go(axis:int,goal:float):
	var dir:=signf(goal-g.s.pos[axis])
	if absf(g.s.pos[axis]-goal)<.08: return
	var act:String=[["ui_left","ui_right"],["ui_up","ui_down"]][axis][int(dir>0.)]
	Input.action_press(act)
	var last:Vector2=g.s.pos
	for i in 380:
		await get_tree().physics_frame
		if dir*(goal-g.s.pos[axis])<=.046: break
		if i%12==11:
			if last.is_equal_approx(g.s.pos): break
			last=g.s.pos
	Input.action_release(act)
	verify(absf(g.s.pos[axis]-goal)<.185,"walk "+act+" "+str(goal))

func use(id:String):
	verify(g.s.nearest()==id,"reach "+id)
	await tap(KEY_E)
	await wait_s(.43)

func hold(key:Key,on:bool):
	var e:=InputEventKey.new()
	e.keycode=key
	e.pressed=on
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func cross_keys(x:int,z:int,steps:int):
	var start:Vector2=g.s.pos
	hold(x,true)
	hold(z,true)
	for i in steps: await get_tree().physics_frame
	hold(x,false)
	hold(z,false)
	var moved:Vector2=g.s.pos-start
	verify(absf(moved.x)>.4 and absf(moved.y)>.4,"diagonal WASD")
	print("keys diagonal ",moved)

func run(root):
	g=root
	clean=g.mode=="clean"
	fast=g.mode=="coast"
	await wait_s(.98)
	verify(not g.s.aboard and g.s.craft.boards().is_empty(),"start")
	await shot("dawn")
	if not clean:
		await go(1,4.05)
		await wait_s(.08)
		verify(g.world.girl.texture==g.hud.Robes.FRONT,"front on sand")
		await shot("front-normal")
		await zoom_in(10)
		await get_tree().create_timer(.85).timeout
		await shot("front-close")
		await wait_s(1.34)
		await tap(KEY_HOME)
		await go(1,3.7)
	await wait_s(.67)
	await go(0,-4.37)
	await wait_s(.48)
	await shot("lamp")
	if fast:
		await tap(KEY_F5)
		await tap(KEY_C)
		await tap(KEY_ENTER)
		await tap(KEY_ESCAPE)
		await tap(KEY_E)
		await get_tree().create_timer(.38).timeout
		verify(g.world.girl.texture==g.hud.Robes.REACH and g.world.girl.region_rect.position.y>400.,"night robe bends")
		await shot("reach-night")
		await tap(KEY_F9)
		verify(g.s.robe=="return_tide" and not g.s.craft.taken("wreck"),"restore before pickup")
	if not clean:
		await zoom_in(10)
		await wait_s(.91)
		await shot("lamp-close")
		await wait_s(.42)
	verify(g.s.nearest()=="wreck","reach lantern")
	await tap(KEY_E)
	await get_tree().create_timer(.38).timeout
	verify(g.s.craft.taken("wreck"),"picked up")
	verify(g.world.girl.texture==g.hud.Robes.REACH,"pickup pose")
	await shot("reach")
	await get_tree().create_timer(.78).timeout
	await shot("listen")
	verify(g.world.girl.texture==g.hud.Robes.HUSH,"lamp at chin")
	await get_tree().create_timer(.56).timeout
	await shot("still")
	verify(g.sounds.spoken=="lamp","lamp speech follows caption")
	verify(g.world.girl.region_rect.position.x==1448,"listening with eyes closed")
	await get_tree().create_timer(1.16).timeout
	await shot("voice")
	if not clean:
		verify(g.hud.card.visible and g.hud.card.texture==g.hud.Robes.LISTENING,"listen")
		await wait_s(1.94)
		await tap(KEY_F)
		verify(g.s.echo==g.s.Echo.HAND,"read engraving")
		await wait_s(1.16)
		await tap(KEY_HOME)
	await go(0,-1.39)
	await use("shore")
	await go(0,-6.02)
	await cross_keys(KEY_A,KEY_W,45)
	await go(1,.47)
	await use("vines")
	if not clean:
		await tap(KEY_B)
		verify(g.open,"inventory")
		verify(g.hud.title_face.base_font!=g.hud.FONT.base_font,"dedicated display face")
		for face in [g.hud.title_face,g.hud.journal_face,g.hud.FONT]:
			for c in "归舟叩仙门寂潮机务绞盘灯鳞鱼":
				verify(face.has_char(c.unicode_at(0)),"missing glyph "+c)
		verify(g.hud.journal_face.get_string_size("铜月下还有一口老井。每天清晨七时，结露一滴。",HORIZONTAL_ALIGNMENT_LEFT,-1,19).x<=453,"long journal line within rule")
		await wait_s(.54)
		await shot("pack")
		if not fast:
			await wait_s(2.71)
			await shot("blink")
			await wait_s(.39)
		await tap(KEY_ENTER)
		await wait_s(.76)
		await tap(KEY_ENTER)
		await wait_s(.85)
		await tap(KEY_C)
		await wait_s(.24)
		await shot("status")
		verify(g.hud.miniature.texture==g.hud.Robes.FRONT,"front uses lowered gaze")
		verify(g.s.robe=="return_tide" and g.hud.card.texture==g.hud.Robes.STYLES.return_tide.portrait,"default portrait")
		await wait_s(1.02)
		var cell:int=g.s.selected
		await tap(KEY_Z)
		await wait_s(1.23)
		verify(g.hud.detail and g.hud.miniature.texture==g.hud.Robes.FRONT,"inspect front")
		await shot("detail")
		await wait_s(1.16)
		for view in ["side","back","right","front"]:
			await tap(KEY_Q)
			await wait_s(.88)
			await shot("robe-"+view)
			if view=="right": await wait_s(.88)
		await tap(KEY_Z)
		verify(not g.hud.detail,"close detail")
		verify(g.hud.pose==1 and g.s.selected==cell,"wardrobe rotation")
		await tap(KEY_ENTER)
		await wait_s(.35)
		verify(g.s.robe=="night_watch" and g.world.girl.texture==g.hud.Robes.STYLES.night_watch.sheet,"changed sprite")
		verify(g.hud.card.texture==g.hud.Robes.STYLES.night_watch.portrait,"changed portrait")
		verify(g.hud.miniature.visible and g.hud.miniature.texture==g.world.girl.texture,"shared atlas")
		await shot("watch-smile")
		await wait_s(.94)
		await shot("watch")
		await wait_s(.87)
		await tap(KEY_K)
		await wait_s(.30)
		await shot("smile")
		await wait_s(.99)
		await tap(KEY_ENTER)
		await wait_s(1.44)
		verify(g.s.skill==1,"switch skills")
		await tap(KEY_ESCAPE)
	else:
		await tap(KEY_R)
		await tap(KEY_R)
	verify(g.s.craft.count("rope")==2,"rope")
	await go(1,-.6)
	await cross_keys(KEY_D,KEY_W,30 if g.s.skill==1 else 38)
	await go(1,-2.33)
	await go(0,-6.23)
	if fast or clean: await use("rack")
	await cross_keys(KEY_D,KEY_W,29 if g.s.skill==1 else 37)
	await go(1,-4.11)
	await go(0,-2.53)
	await wait_s(.45)
	await shot("cave")
	if fast:
		await tap(KEY_F5)
		await tap(KEY_C)
		await tap(KEY_ENTER)
		await tap(KEY_ESCAPE)
		verify(g.s.robe=="return_tide","unequip")
		await use("cave")
		verify(g.s.clock().day()==2,"sleep")
		await tap(KEY_F9)
		verify(g.s.clock().day()==1,"undo sleep")
		verify(g.s.robe=="night_watch" and g.world.girl.texture==g.hud.Robes.STYLES.night_watch.sheet,"reload wardrobe")
	if not clean:
		await tap(KEY_C)
		await wait_s(.43)
		await tap(KEY_ENTER)
		await wait_s(.31)
		await shot("return-smile")
		await wait_s(1.21)
		await tap(KEY_ESCAPE)
		verify(g.s.robe=="return_tide" and g.world.girl.texture in [g.hud.Robes.HUSH,g.hud.Robes.FRONT,g.hud.Robes.BACK],"restore white robes")
	if not fast and not clean:
		await tap(KEY_T)
		await wait_s(1.)
		await zoom_in(9)
		await go(1,1.8)
		await wait_s(.44)
		await shot("shore-front")
		await wait_s(.47)
		await tap(KEY_HOME)
		await cross_keys(KEY_D,KEY_S,16)
		await go(1,2.68)
		await go(0,2.35)
		await wait_s(.57)
		await shot("low")
		await go(0,5.95)
		await use("tideline")
		await go(0,8.42)
		await go(1,-2.24)
	else:
		await go(0,3.56)
		await use("signal")
		verify(g.s.seen,"signal")
		await go(0,6.62)
		await cross_keys(KEY_D,KEY_S,32 if g.s.skill==1 else 43)
		await go(0,8.4)
		await go(1,-2.22)
	await go(0,9.21)
	await wait_s(.59)
	await shot("launch")
	verify(g.s.craft.count("wood")==4,"wood")
	await use("slip")
	verify(g.s.preview,"preview")
	await tap(KEY_ESCAPE)
	verify(not g.s.preview and g.s.craft.count("wood")==4,"cancel")
	await use("slip")
	await use("slip")
	await shot("board")
	if fast:
		await tap(KEY_F5)
		await tap(KEY_X)
		await tap(KEY_F9)
		verify(g.s.craft.boards().size()==1,"reload one")
	await use("slip")
	await use("slip")
	await use("slip")
	verify(g.s.craft.lashed(),"lash")
	while g.s.clock().minute()<1205:
		await tap(KEY_T)
		await wait_s(.52)
	await wait_s(1.12)
	await shot("evening")
	await tap(KEY_Q)
	await use("slip")
	verify(g.s.craft.lit(),"lit")
	await wait_s(.93)
	await shot("title")
	await wait_s(2.39)
	if not clean:
		await tap(KEY_T)
		await wait_s(.66)
		verify(g.s.clock().silent_tide_active() and g.s.protected_now(),"lit shelter")
	await use("slip")
	verify(g.s.aboard,"sailing")
	await tap(KEY_F)
	verify(g.s.echo==g.s.Echo.OUT,"light leads east")
	await get_tree().create_timer(1.46).timeout
	await shot("guide")
	await go(0,14.06)
	if fast:
		await tap(KEY_F5)
		await go(0,15.36)
		await tap(KEY_F9)
		verify(g.s.aboard and absf(g.s.boat.x-14.)<.17 and not g.s.first_title,"boat save")
	await wait_s(.66)
	await shot("water")
	await go(0,16.06)
	await wait_s(.86)
	verify(g.s.at_marker() and not g.s.answered,"listen near buoy")
	await tap(KEY_F)
	await get_tree().create_timer(1.4).timeout
	verify(g.s.answered,"reply")
	await shot("reply")
	await wait_s(.78)
	await shot("trail")
	await go(0,10.97)
	await use("slip")
	await wait_s(1.1)
	verify(g.s.returned,"return home")
	await shot("back")
	if not clean:
		if fast:
			await tap(KEY_F5)
			await tap(KEY_F9)
			verify(g.s.answered and g.s.echo==g.s.Echo.QUIET,"recall")
		await tap(KEY_J)
		await wait_s(.86)
		verify(g.open and g.page==3 and g.hud.card.texture==g.hud.Robes.LISTENING,"logbook")
		await shot("journal")
		await wait_s(3.1)
		await tap(KEY_ESCAPE)
		verify(not g.open,"resume after journal")
		await wait_s(.7)
	print("strand tour PASS ",g.mode)
	await g.finish()
