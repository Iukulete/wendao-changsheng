extends SceneTree
const S=preload("res://core/strand_session.gd")
const R=S.Route
const Map=S.Map
var n:=0
var bad:=0

func check(ok:bool,note:String):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL ",note)

func reload(s):
	return S.restore(JSON.parse_string(JSON.stringify(s.snapshot())))

func start(use_rack:bool):
	var s:=S.new()
	s.pos=Map.POINTS.slip
	s.wait_here()
	for id in ["wreck","shore","vines","rack" if use_rack else "tideline"]:
		s.pos=Map.POINTS[id]
		s.interact()
	s.twist()
	s.twist()
	s.pos=Map.POINTS.slip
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
	s.interact()
	s.sailcloth()
	s.move(Vector2.UP,1.)
	s.move(Vector2.RIGHT,6.)
	s.move(Vector2.DOWN,4.)
	check(not s.at_sea() and s.route.first<0,"raft cannot enter open water")
	s.move(Vector2.UP,3.8/3.2)
	s.interact()
	check(s.offshore(),"reached return tide platform")
	s.interact()
	s.move(Vector2.UP,1.)
	s.move(Vector2.LEFT,6.)
	s.move(Vector2.DOWN,2.8/3.2)
	s.interact()
	for spot in Map.Skiff.SITES:
		s.pos=spot
		s.yard("open")
	s.pos=Map.POINTS.slip
	s.yard("open")
	for i in 3: s.yard("fit")
	s.yard("exit")
	check(s.skiff.complete() and s.route.first<0 and reload(s)!=null,"build without crossing")
	return s

func along(s,axis:int,target:float):
	var d:float=signf(target-s.boat[axis])
	var dir:=Vector2.RIGHT if axis==0 else Vector2.DOWN
	for i in 730:
		if (target-s.boat[axis])*d<.041: break
		if not s.move(dir*d,1./60.): break
	check(absf(target-s.boat[axis])<.12,"steer "+str(target)+" from "+str(s.boat))

func voyage(use_rack:bool):
	var s=start(use_rack)
	var old:Dictionary=s.snapshot()
	old.erase("route")
	check(S.restore(old)!=null,"upgrade 0.9.6")
	s.interact()
	s.sailcloth()
	along(s,1,.3)
	along(s,0,22.44)
	s.sailcloth()
	along(s,1,4.)
	check(reload(s)!=null and s.at_sea() and s.route.first<0,"mouth save")
	along(s,1,.7)
	check(not s.at_sea() and s.route.first<0,"turn back")
	along(s,1,11.)
	s.move(Vector2.RIGHT,8.)
	check(s.boat.x==R.INNER.position.x and s.route.first<0,"no tunneling through inner rocks")
	along(s,1,7.4)
	along(s,0,37.)
	check(s.knock() and s.echo==S.Echo.SOUNDING,"pilot light")
	along(s,1,6.2)
	s.move(Vector2.RIGHT,8.)
	check(s.boat.x==R.OUTER.position.x and s.route.first<0,"outer rocks")
	var bad_save:Dictionary=s.snapshot()
	bad_save.boat[0]=44.
	bad_save.pos[0]=44.09
	check(S.restore(bad_save)==null,"cannot load inside rocks")
	along(s,1,11.6)
	along(s,0,48.)
	var stamp:int=s.route.first
	check(stamp>=0 and not s.route.moored and reload(s)!=null,"leave before docking")
	bad_save=s.snapshot()
	bad_save.route.first=-1
	check(S.restore(bad_save)==null,"forged seaward position")
	s.progress(1440)
	check(not s.whale.playing and s.route.first==stamp,"no island cutscene offshore")
	along(s,1,9.)
	along(s,0,55.)
	check(s.port_dock() and s.reserve_home()>0.,"reach port under oar")
	s.interact()
	check(s.in_port() and s.nearest()=="port_dock" and s.protected_now() and not s.yard_available(),"disembark")
	check(reload(s)!=null,"pier save")
	var landing:Vector2=s.pos
	var previous:=s.snapshot()
	previous.erase("quay")
	check(S.restore(previous)!=null,"0.9.7 port save")
	for jump in 4:
		if s.clock().minute()==420: break
		s.wait_market()
	s.pos=R.PIER+s.Life.SOUP
	check(s.speak_local() and s.life.carrying() and reload(s)!=null,"carry from stall")
	s.pos=R.PIER+s.life.location(s.Life.PORTER,s.clock().minute())
	check(s.speak_local() and s.life.served>=0 and reload(s)!=null,"served the porter")
	s.pos=landing
	for minute in [360,370,378,387,395]:
		var worker:=R.keeper(minute)
		check(R.port_walk(worker) and R.port_site(worker,minute)=="apprentice","workshop schedule")
	check(R.port_site(R.MARKET,0.)=="market","workshop notice")
	s.pos=R.BELL+Vector2.UP
	if s.exposed(): s.wait_here()
	check(not s.knock() and not s.route.answered,"buried lead")
	s.wait_here()
	check(s.exposed() and s.knock() and s.route.answered,"signal after ebb")
	s.tick(2.)
	check(reload(s)!=null and not s.offshore(),"remember answering light")
	bad_save=s.snapshot()
	bad_save.route.moored=false
	check(S.restore(bad_save)==null,"port requires mooring")
	s.pos=R.LAND
	s.interact()
	check(s.route.west and s.aboard,"cast off")
	along(s,1,11.55)
	along(s,0,38.)
	along(s,1,7.4)
	along(s,0,22.5)
	along(s,1,.35)
	along(s,0,12.78)
	along(s,1,-2.21)
	s.interact()
	check(s.route.first==stamp and s.route.answered and not s.aboard and reload(s)!=null,"round trip no fuel")
	check(reload(s).life.served==s.life.served,"lantern returns home")
	check(s.craft.taken("rack")==use_rack and not s.motor.installed(),"original island state")

func _init():
	for use_rack in [false,true]: voyage(use_rack)
	for tide in [-.28,0.,.28]:
		var p:=Vector2(37.,9.)
		var q:=R.advance(p,Vector2.RIGHT,tide)
		check(signf(q.y-p.y)==signf(tide),"reversing current")
		for z in [5.25,7.,10.,12.,13.75]:
			var edge:=R.advance(Vector2(22.,z),Vector2(100.,0.),tide)
			check(edge.x<=41. and R.inside(edge),"cannot skip staggered channels")
	print("departure rules ",n," checks, ",bad," failed")
	quit(1 if bad else 0)
