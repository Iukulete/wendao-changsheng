extends Node3D
const Session=preload("res://core/strand_session.gd")
const Slot=preload("res://store/slot.gd")
var s:=Session.new()
var world:=preload("res://view/strand_view.gd").new()
var file=Slot.new("user://nameless_v1.json")
var walk:=false
var hud:=preload("res://view/strand_hud.gd").new()
var sounds:=preload("res://view/tide_sound.gd").new()
var open:=false
var page:=0
var hide_hud:=false
var mode:=""
var folder:=""
var tour
var closing:=false
var preparing:=true
var winding_by_mouse:=false

func _ready():
	get_tree().auto_accept_quit=false
	for pair in [[KEY_W,"ui_up"],[KEY_A,"ui_left"],[KEY_S,"ui_down"],[KEY_D,"ui_right"]]:
		var key_event:=InputEventKey.new()
		key_event.keycode=pair[0]
		if not InputMap.action_has_event(pair[1],key_event): InputMap.action_add_event(pair[1],key_event)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--island-test="): folder=arg.trim_prefix("--island-test=")
		if arg.begins_with("--mode="): mode=arg.trim_prefix("--mode=")
	add_child(world)
	world.build()
	world.sync(s,0.,false,true)
	var launch:=preload("res://view/launch.gd").new()
	add_child(launch)
	await launch.prepare(world,s)
	add_child(sounds)
	add_child(hud)
	hud.build(self)
	preparing=false
	if not folder.is_empty():
		file=Slot.new(folder.path_join("ci.json"))
		if mode=="clean": hide_hud=true
		if mode=="folio":
			tour=preload("res://tests/folio_tour.gd").new()
		elif mode=="depart":
			tour=preload("res://tests/departure_tour.gd").new()
		elif mode=="skiff":
			tour=preload("res://tests/skiff_tour.gd").new()
		elif mode in ["fuel","fueltrip"]:
			tour=preload("res://tests/oil_motor_tour.gd").new()
		elif mode in ["rigging","ironfilm"]:
			tour=preload("res://tests/salvage_tour.gd").new()
		elif mode in ["breach","whalefilm"]:
			tour=preload("res://tests/whale_tour.gd").new()
		elif mode in ["galley","supper"]:
			tour=preload("res://tests/boat_home_tour.gd").new()
		elif mode in ["pass","voyage"]:
			tour=preload("res://tests/passage_tour.gd").new()
		elif mode in ["embers","hearth"]:
			tour=preload("res://tests/shipwright_tour.gd").new()
		else: tour=preload("res://tests/strand_tour.gd").new()
		add_child(tour)
		tour.call_deferred("run",self)

func _notification(what:int):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT: s.rig.winding=false
	if what==NOTIFICATION_WM_MOUSE_EXIT and winding_by_mouse: s.rig.winding=false
	if what==NOTIFICATION_WM_CLOSE_REQUEST: finish()

func finish():
	if closing: return
	if preparing:
		get_tree().quit()
		return
	closing=true
	set_physics_process(false)
	set_process(false)
	set_process_unhandled_input(false)
	sounds.reset(s)
	sounds.surf.stop()
	# Let the audio mixer release the looping WAV before the tree shuts down.
	await get_tree().create_timer(.22).timeout
	get_tree().quit()

func _physics_process(delta:float):
	if preparing: return
	walk=false
	if s.whale.playing or s.rig.hauling:
		s.tick(delta)
		return
	if open or s.still(): return
	s.tick(delta)
	var v:=Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	walk=s.move(v,delta,Input.is_key_pressed(KEY_SHIFT))

func _process(delta):
	if preparing: return
	world.sync(s,0. if open else delta,walk)
	sounds.dialogue(s,open,hud.line_time)
	sounds.sync(s,delta,open,walk)
	if hud: hud.refresh(delta)

func panel(idx:int):
	if s.still() or s.passage.leap>0. or s.home.screen!="": return
	open=idx>=0
	if open: page=idx
	if hud: hud.change()

func load_save():
	var fresh=Session.restore(file.read())
	var previous:=false
	if fresh==null:
		fresh=Session.restore(Slot.new(file.path+".bak").read())
		previous=true
	if fresh==null:
		s.message="没有可用的无名岛存档"
		return
	s=fresh
	sounds.reset(s)
	world.sync(s,0.,false,true)
	if hud:
		hud.banner=0.
		hud.line_time=0.
	s.message="已从备份恢复" if previous else "已读取无名岛进度"

func decide(slot:int):
	if s.take_dew(slot):
		sounds.strike()
		hud.remaining=0.

func deck_action(action:String):
	var line:bool=s.home.screen=="line"
	var before:=s.home.load_count()
	var lifted:bool=action=="net" and s.net.out()
	var catch_kind:=s.net.fish
	if not s.deck(action): return
	hud.remaining=0.
	if action=="net":
		if lifted and not s.net.out(): world.home.lift_net(catch_kind)
		if lifted!=s.net.out(): sounds.wash.play()
	elif action=="fish":
		sounds.wash.play()
		if line and s.home.load_count()>before:
			world.home.haul(s.home.special)
	elif action in ["swap","anchor","use","one","two","oil"]: sounds.wood.play()

func inspect_machine(point:Vector2)->bool:
	if open or s.still() or s.home.anchored or s.preview or s.passage.leap>0.: return false
	var rig=world.rig
	if not s.aboard and s.nearest()=="signal" and (rig.station.hit(world.cam,point) or rig.casing.hit(world.cam,point)):
		if not s.seen: s.interact()
		else: open_ledger()
		return true
	if not (s.aboard or s.nearest()=="slip"): return false
	if rig.cradle.hit(world.cam,point):
		open_ledger()
		hud.plate=0
		return true
	if s.motor.installed() and rig.casing.hit(world.cam,point):
		open_ledger()
		hud.plate=1
		return true
	return false

func open_ledger():
	if open or not s.inspect_rig(): return
	hud.line_time=0.
	hud.remaining=0.
	hud.banner=0.
	hud.plate_time=0.
	hud.plate=hud.Machine.preferred(s)

func ledger_action():
	if not s.rig.ledger: return
	if not hud.Machine.actionable(hud,s):
		s.rig.stow()
		return
	if s.work_rig():
		if s.rig.hauling: sounds.wash.play()
		else: sounds.wood.play()

func wind(down:bool,mouse:bool):
	if not s.rig.hauling: return
	if down:
		if s.rig.slip>0. or s.rig.winding: return
		winding_by_mouse=mouse
		s.rig.winding=true
	elif mouse==winding_by_mouse: s.rig.winding=false

func shift_gear():
	if s.rig.shift(): sounds.wood.play()

func yard_action(action:String):
	if not s.yard(action): return
	hud.line_time=0.
	if action=="fit" and s.skiff.complete(): sounds.wash.play()
	else: sounds.wood.play()

func _unhandled_input(e):
	if preparing: return
	if s.skiff.open:
		if e is InputEventKey and e.pressed and not e.echo:
			match e.keycode:
				KEY_Q: yard_action("paint")
				KEY_X: yard_action("undo")
				KEY_U,KEY_ESCAPE: yard_action("exit")
				KEY_E,KEY_SPACE,KEY_ENTER: yard_action("exit" if s.skiff.complete() else "fit")
		return
	if s.rig.busy():
		if e is InputEventKey and not e.echo:
			if e.pressed and e.keycode in [KEY_ESCAPE,KEY_I]:
				s.rig.stow()
			elif s.rig.hauling:
				if e.keycode==KEY_E: wind(e.pressed,false)
				if e.keycode==KEY_Q and e.pressed: shift_gear()
			elif e.pressed and e.keycode in [KEY_Q,KEY_LEFT,KEY_RIGHT]:
				hud.Machine.turn(hud)
			elif e.pressed and e.keycode in [KEY_E,KEY_ENTER]:
				ledger_action()
		return
	if s.whale.playing:
		if e is InputEventKey and e.pressed and not e.echo:
			if e.keycode==KEY_ESCAPE: s.end_watch()
			if e.keycode==KEY_M: s.whale.steady=not s.whale.steady
		return
	if s.passage.leap>0.: return
	if not open and (s.home.screen!="" or s.home.anchored):
		if e is InputEventKey and e.pressed and not e.echo:
			var actions:={KEY_G:"anchor",KEY_N:"net",KEY_Q:"swap",KEY_F:"fish",KEY_T:"rest",KEY_E:"use",KEY_ENTER:"use",KEY_SPACE:"use",KEY_1:"one",KEY_2:"two",KEY_3:"wait_net" if s.home.screen=="rest" else "oil",KEY_ESCAPE:"cancel"}
			if actions.has(e.keycode):
				deck_action(actions[e.keycode])
				return
		if s.home.screen!="": return
	if s.passage.looking:
		if e is InputEventKey and e.pressed and not e.echo: s.passage.looking=false
		return
	if s.passage.choosing:
		if e is InputEventKey and e.pressed and not e.echo:
			match e.keycode:
				KEY_1,KEY_2: decide(e.keycode-KEY_1+1)
				KEY_ESCAPE: s.passage.choosing=false
		return
	if s.wright.talking():
		if e is InputEventKey and e.pressed and not e.echo:
			match e.keycode:
				KEY_ESCAPE: s.wright.leave()
				KEY_W,KEY_UP: hud.pick(-1)
				KEY_S,KEY_DOWN: hud.pick(1)
				KEY_1,KEY_2,KEY_3: hud.answer(e.keycode-KEY_1)
				KEY_ENTER,KEY_E,KEY_SPACE: hud.answer(hud.choice)
		return
	if e is InputEventMouseButton and e.pressed and not open:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: world.zoom=maxf(5.8,world.zoom-.8)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: world.zoom=minf(18.,world.zoom+.8)
	if not e is InputEventKey or not e.pressed or e.echo: return
	var key=e.keycode
	if key in [KEY_B,KEY_C,KEY_K,KEY_J,KEY_TAB]:
		var idx:int={KEY_B:0,KEY_C:1,KEY_K:2,KEY_J:3,KEY_TAB:0}[key]
		panel(-1 if open and page==idx else idx)
		return
	if open:
		match key:
			KEY_ESCAPE: panel(-1)
			KEY_1,KEY_2,KEY_3,KEY_4: panel(key-KEY_1)
			KEY_LEFT,KEY_RIGHT: panel((page+(1 if key==KEY_RIGHT else 3))%4)
			KEY_Q:
				if page==1: hud.turn()
			KEY_Z:
				if page==1: hud.detail=not hud.detail
			KEY_ENTER,KEY_SPACE,KEY_E: hud.action()
		return
	if key in [KEY_E,KEY_SPACE,KEY_F,KEY_ESCAPE,KEY_T]: hud.line_time=0.
	if key==KEY_SPACE and s.shortcut()!=Vector2.ZERO:
		s.cross(s.shortcut())
		sounds.strike()
		return
	match key:
		KEY_F7:
			world.quality(not world.light_rig)
			s.message="轻量模式启动，重启后可恢复自动细节" if world.low_memory else ("机件轻量模式    F7 恢复自动" if world.light_rig else "机件自动细节    F7 切换轻量")
		KEY_E,KEY_SPACE:
			var site:=s.nearest()
			var boards:=s.craft.boards().size()
			var tied:=s.craft.lashed()
			var lit:=s.craft.lit()
			s.interact()
			if s.passage.leap>0.: sounds.strike()
			if site=="port_dock" or s.in_port(): sounds.wood.play()
			if s.wright.talking():
				hud.choice=0
				hud.remaining=0.
				hud.banner=0.
			if site=="wreck" and s.craft.taken("wreck"):
				hud.line_time=5.35
				sounds.pickup_age=0.
			elif not lit and s.craft.lit(): sounds.strike()
			elif boards!=s.craft.boards().size() or tied!=s.craft.lashed(): sounds.wood.play()
		KEY_F:
			if s.knock(): sounds.strike()
		KEY_U: yard_action("open")
		KEY_V: s.sailcloth()
		KEY_I: open_ledger()
		KEY_Z: s.clutch()
		KEY_L: s.watch_tide()
		KEY_G:
			if s.aboard and s.home.kit:
				deck_action("anchor")
			elif not s.aboard and not s.preview and s.nearest()=="slip":
				s.passage.looking=true
		KEY_Y: s.wait_market()
		KEY_R:
			if s.in_port():
				if s.speak_local(): sounds.wood.play()
			elif s.draw_dew(): sounds.strike()
			elif not s.aboard: s.twist()
		KEY_Q: s.switch_cell()
		KEY_X: s.recover()
		KEY_ESCAPE: s.preview=false
		KEY_T: s.wait_here()
		KEY_H: hide_hud=not hide_hud
		KEY_HOME: world.zoom=14.3
		KEY_F5: s.message="航程已保存" if file.write(s.snapshot()) else "保存失败"
		KEY_F9: load_save()
