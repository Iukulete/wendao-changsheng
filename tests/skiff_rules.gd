extends SceneTree
const Session=preload("res://core/strand_session.gd")
const Map=Session.Map
const K=Map.Skiff
var n:=0
var bad:=0

func check(ok:bool,why:String):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL ",why)

func reload(s):
	return Session.restore(JSON.parse_string(JSON.stringify(s.snapshot())))

func gear(s):
	check(s.inspect_rig() and s.work_rig(),"operate after upgrading")

func refit(s):
	s.pos=Map.POINTS.rack
	gear(s)
	s.pos=Map.POINTS.slip
	gear(s)
	s.interact()
	s.move(Vector2.RIGHT,.45)
	gear(s)
	for i in 6:
		s.rig.winding=true
		s.tick(1.05)
		s.rig.winding=false
		s.tick(.55)
	check(s.rig.stage==s.Rig.Stage.CARGO,"lift from new hull")
	s.move(Vector2.LEFT,1.)
	s.interact()
	gear(s)
	check(s.rig.stage==s.Rig.Stage.DRIVE and reload(s)!=null,"pedals installed on new deck")
	s.interact()
	s.sailcloth()
	s.move(Vector2.DOWN,2.)
	s.move(Vector2.RIGHT,3.)
	s.move(Vector2.UP,3.8/4.4)
	check(s.east_dock() and reload(s)!=null,"south route on pedals")

func cross_bay(s,east:bool):
	s.interact()
	if east: s.sailcloth()
	s.move(Vector2.UP,1.)
	s.move(Vector2.RIGHT if east else Vector2.LEFT,6.)
	var speed:=3.8 if s.skiff.complete() else 3.2
	s.move(Vector2.DOWN,(2. if east else 2.8)/speed)
	check(s.east_dock() if east else s.can_land(),"reach berth")
	s.interact()
	check(not s.aboard and s.offshore()==east and reload(s)!=null,"land, restore")

func _init():
	var s:=Session.new()
	check(not s.yard("open"),"no hull at spawn")
	for id in ["wreck","shore","vines","rack"]:
		s.pos=Map.POINTS[id]
		s.interact()
	s.twist()
	s.twist()
	s.pos=Map.POINTS.slip
	s.wait_here()
	for i in 7: s.interact()
	s.move(Vector2.RIGHT,2.)
	s.knock()
	s.tick(1.4)
	s.move(Vector2.LEFT,2.)
	s.interact()
	s.pos=Vector2(-.36,-3.78)
	s.interact()
	for i in 4: s.reply(0)
	s.wright.leave()
	s.pos=Map.POINTS.slip
	check(s.wright.owns_sail() and not s.yard("open"),"sail alone insufficient")
	cross_bay(s,true)
	check(not s.yard("open"),"no shipyard on far shore")
	cross_bay(s,false)
	var old:=s.snapshot()
	old.erase("skiff")
	check(Session.restore(old).skiff.stage==0,"prior version stays a raft")
	var from_start:=Session.new().snapshot()
	from_start.skiff.salvaged=1
	check(Session.restore(from_start)==null,"no salvage before landing")
	check(s.yard("open") and not s.yard("fit"),"missing material")
	s.yard("exit")
	for i in [2,0,1]:
		s.pos=K.SITES[i]+Vector2(0,1.)
		check(s.yard("open") and not s.yard("open"),"one bundle per site")
	s.pos=Map.POINTS.slip
	var board_count:=s.craft.boards().size()
	check(s.yard("open") and s.yard("fit") and s.still(),"start work")
	var now:int=s.clock().elapsed()
	s.tick(15.)
	check(not s.move(Vector2.LEFT,.5) and s.clock().elapsed()==now,"pause while inspecting")
	check(s.yard("undo") and s.boat==Map.PIER and s.skiff.salvaged==7,"reverse")
	s.yard("fit")
	s.yard("exit")
	s.recover()
	check(s.craft.lit() and s.protected_now(),"fixed lamp and berth protection")
	s.interact()
	check(not s.aboard and s.skiff.open,"no sailing a frame")
	s.yard("fit")
	s.yard("paint")
	s.yard("exit")
	var loaded=reload(s)
	check(loaded!=null and loaded.skiff.fitting() and loaded.skiff.paint==1 and not loaded.still(),"resume after save")
	for patch in [{"stage":1.5},{"salvaged":3},{"stage":4},{"paint":-1},{"stage":true},{"paint":"1"}]:
		var altered:=s.snapshot()
		altered.skiff.merge(patch,true)
		check(Session.restore(altered)==null,"invalid data "+str(patch))
	if loaded==null:
		quit(1)
		return
	s=loaded
	check(s.yard("open") and s.yard("fit") and s.skiff.complete(),"launch")
	check(not s.yard("undo") and not s.yard("fit"),"one-way commissioning")
	s.yard("exit")
	s.recover()
	check(s.craft.lit() and s.craft.boards().size()==board_count and not s.motor.installed(),"original two boards, no engine")
	s.interact()
	s.move(Vector2.RIGHT,.25)
	check(is_equal_approx(s.boat.x-K.WEST.x,.95) and reload(s)!=null,"faster sculling")
	var at_sea:=s.snapshot()
	at_sea.skiff.stage=2.0
	check(Session.restore(at_sea)==null,"reject unfinished ship at sea")
	at_sea=s.snapshot()
	at_sea.boat[0]=Map.MARKER.x
	at_sea.pos[0]=Map.MARKER.x+.09
	check(Session.restore(at_sea)==null,"reject intersection with post")
	s.move(Vector2.RIGHT,1.)
	check(is_equal_approx(s.boat.x,Map.MARKER.x-K.CLEARANCE.x) and s.at_marker() and reload(s)!=null,"bow stops at buoy")
	s.move(Vector2.LEFT,2.)
	s.interact()
	cross_bay(s,true)
	cross_bay(s,false)
	check(s.yard("open") and s.yard("paint") and s.skiff.paint==0,"repaint at pier")
	s.yard("exit")
	refit(s)
	print("skiff rules ",n," checks, ",bad," failed")
	quit(1 if bad else 0)
