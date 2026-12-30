extends "res://tests/strand_tour.gd"
const Rig=preload("res://core/salvage.gd")

func machine(work:int,id:String):
	await tap(KEY_I)
	verify(g.s.rig.ledger and g.s.rig_work()==work,"available "+id)
	await wait_s(1.64)
	await shot("iron-"+id)
	await tap(KEY_E)
	await wait_s(.62)

func wind(steps:int):
	hold(KEY_E,true)
	for i in steps: await get_tree().physics_frame
	hold(KEY_E,false)

func left_button(point:Vector2,down:bool):
	var event:=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=down
	# Inject a physical click, including any margin from expanding to 16:9.
	var window:=Vector2(get_window().size)
	var scale_factor:=minf(window.x/1440.,window.y/900.)
	event.position=window*.5+(point-Vector2(720,450))*scale_factor
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func click_folio(point:Vector2):
	for down in [true,false]: left_button(point,down)
	await get_tree().process_frame

func click_casting(piece):
	var at:Vector2=g.world.cam.unproject_position(piece.to_global(piece.dimensions.y*.5*Vector3.UP))
	verify(piece.hit(g.world.cam,at),"casting hit "+piece.item)
	await click_folio(at-Vector2(g.hud.left,g.hud.top))

func run(root):
	g=root
	fast=g.mode=="rigging"
	await first_drive()
	await verify_paddles()

func first_drive():
	await wait_s(.83)
	await go(0,-4.37)
	await use("wreck")
	await wait_s(1.48)
	await go(0,-1.39)
	await use("shore")
	await go(0,-6.1)
	await go(1,.41)
	await go(0,-7.85)
	await use("vines")
	await tap(KEY_R)
	await tap(KEY_R)
	await go(1,-2.32)
	await go(0,-6.04)
	await machine(Rig.Work.TAKE,"bearing")
	verify(not g.s.craft.taken("rack"),"rack remains")
	if fast:
		await use("rack")
		await go(0,9.13)
	else:
		await go(1,-4.11)
		await go(0,-2.55)
		await tap(KEY_T)
		await go(1,2.69)
		await go(0,5.95)
		await use("tideline")
		await go(0,8.42)
		await go(1,-2.24)
		await go(0,9.16)
	for i in 6: await use("slip")
	await wait_s(3.76)
	await machine(Rig.Work.FIT,"fitting")
	verify(g.world.rig.spool.visible and not g.s.passage.awakened,"physical machine before spirit")
	await use("slip")
	await go(0,14.33)
	await wait_s(.72)
	await shot("iron-redline")
	if g.mode=="fuel":
		await click_casting(g.world.rig.cradle)
		verify(g.s.rig.ledger and g.hud.plate==0,"click winch")
		await tap(KEY_ESCAPE)
	await machine(Rig.Work.CAST,"hook")
	verify(g.s.rig.hauling and g.world.rig.boom.visible,"hook cast")
	if fast:
		await tap(KEY_B)
		await tap(KEY_L)
		verify(not g.open and not g.s.whale.playing,"modal lock")
		await tap(KEY_Q)
		await wind(60)
		verify(g.s.rig.slip>0.,"slip")
		await shot("iron-slip")
		if g.mode=="fuel": await click_folio(Vector2(1043,816))
		else: await tap(KEY_ESCAPE)
		verify(not g.s.rig.busy(),"abort")
		await tap(KEY_I)
		await tap(KEY_E)
	if g.mode=="fuel":
		left_button(Vector2(1044,705),true)
		verify(g.s.rig.winding,"press drum")
		hold(KEY_E,true)
		hold(KEY_E,false)
		await tap(KEY_Q)
		verify(g.s.rig.winding and not g.s.rig.fast,"mouse keeps control until release")
		for i in 102: await get_tree().physics_frame
		verify(g.s.rig.tension>=Rig.WARNING and g.s.rig.slip==0.,"warning before overload")
		await shot("dial-warning")
		print("winch span ",g.world.rig.cradle.projected_pixels," px, rotation ",g.world.rig.spool.rotation.z," fov ",g.world.cam.fov)
		verify(g.world.rig.cradle.detailed and absf(g.world.rig.spool.rotation.z)>.01,"winch close view and rotating drum")
		left_button(Vector2(652,524),false)
		verify(not g.s.rig.winding,"release outside button")
	else: await wind(94)
	await shot("iron-lock")
	var h:float=g.s.rig.lift
	await get_tree().create_timer(.79).timeout
	verify(h==g.s.rig.lift and h>.23 and g.s.rig.tension<.1,"release ratchet")
	verify(is_zero_approx(g.world.rig.pawl.rotation.z),"pawl seated")
	await wind(44)
	verify(g.s.rig.lift>Rig.BREAKOUT,"clear")
	if g.mode=="fuel": await click_folio(Vector2(1040,761))
	else: await tap(KEY_Q)
	verify(g.s.rig.fast,"shift")
	await get_tree().create_timer(.69).timeout
	await wind(73)
	await shot("iron-hoist")
	verify(g.s.rig.hauling and g.world.rig.crate.visible,"box rising")
	var pt:Vector2=g.world.cam.unproject_position(g.world.rig.crate.position)
	print("cargo ",pt," lift ",g.s.rig.lift)
	verify(pt.x>680. and pt.x<1200. and pt.y<635. and pt.y>250.,"box above controls")
	await get_tree().create_timer(.95).timeout
	await wind(42)
	verify(g.s.rig.stage==Rig.Stage.CARGO and not g.s.rig.busy(),"cargo aboard")
	await wait_s(1.16)
	await shot("iron-cargo")
	await tap(KEY_F5)
	await tap(KEY_F9)
	verify(g.s.rig.stage==Rig.Stage.CARGO,"cargo through disk")
	await go(0,10.94)
	await machine(Rig.Work.MOUNT,"mount")
	verify(g.s.rig.engaged and g.world.rig.wheel.visible,"pedal engaged")

func verify_paddles():
	await tap(KEY_Z)
	verify(not g.s.rig.engaged,"oars")
	await tap(KEY_Z)
	var start:float=g.world.rig.wheel.rotation.z
	await zoom_in(9)
	await go(0,15.43)
	verify(absf(g.world.rig.wheel.rotation.z-start)>.4,"wheel follows hull")
	await wait_s(.6)
	await shot("iron-paddles")
	await go(0,10.92)
	await use("slip")
	await tap(KEY_F5)
	await tap(KEY_F9)
	verify(g.s.rig.engaged and not g.s.aboard and g.s.craft.lit() and g.s.rig.dates.size()==4,"berthed after reload")
	verify(g.s.craft.taken("rack")==fast and g.s.craft.taken("tideline")!=fast,"both routes")
	print("first fitting log ",g.s.rig.dates)
	await tap(KEY_I)
	await wait_s(2.)
	await shot("iron-log")
	await tap(KEY_ESCAPE)
	print("salvage tour PASS ",g.mode)
	await g.finish()
