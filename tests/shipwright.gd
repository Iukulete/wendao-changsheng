extends SceneTree
const Session=preload("res://core/strand_session.gd")
const W=Session.Wright
const Map=Session.Map
const Lines=preload("res://content/shipwright.gd")
var count:=0
var failures:=0

func check(ok:bool,label:String):
	count+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)

func restore(s):
	return Session.restore(JSON.parse_string(JSON.stringify(s.snapshot())))

func _init():
	var s:=Session.new()
	check(not s.wright.present(420) and not s.wright.present(1019),"dawn alone")
	check(s.wright.present(1020) and s.wright.present(1369) and not s.wright.present(1370),"supper interval")
	check(restore(s)!=null and not s.reply(0),"no long-distance exchanges")
	var old:=s.snapshot()
	old.erase("wright")
	check(Session.restore(old).wright.stage==W.Stage.STRANGER,"legacy")
	for bad in [null,{},{"stage":true,"raised":false},{"stage":0,"raised":1},{"stage":1,"raised":false},
				{"stage":0.4,"raised":false},{"stage":3,"raised":true},{"stage":4,"raised":false}]:
		old.wright=bad
		check(Session.restore(old)==null,"bad progress "+str(bad))
	for early in [false,true]:
		s=Session.new()
		s.pos=Vector2(-.30,-3.78)
		check(s.nearest()=="bench","cold fire")
		s.interact()
		check(not s.wright.talking(),"empty camp")
		for id in ["wreck","shore","vines"]:
			s.pos=Map.POINTS[id]
			s.interact()
		s.twist()
		s.twist()
		s.pos=Map.POINTS.cave
		s.wait_here()
		check(s.clock().minute()==1020,"arrive at dusk")
		s.pos=Map.POINTS.rack if early else Map.POINTS.tideline
		s.interact()
		if early:
			s.pos=Vector2(-.30,-3.78)
			s.interact()
			check(s.wright.talking() and s.wright.topic=="supper","first meeting")
			s.tick(50.)
			check(s.clock().minute()==1020 and not s.move(Vector2.ONE,1.),"talk pauses")
			check(not s.reply(-1) and not s.reply(3),"invalid response")
			s.reply(0)
			check(Lines.words(s)[0].contains("晒架"),"saw missing rack")
			s.reply(0)
			s.reply(0)
			check(s.wright.stage==W.Stage.PROMISED and not s.wright.owns_sail(),"promise")
			s.wright.leave()
			s=restore(s)
			check(s!=null and not s.wright.talking() and s.wright.stage==W.Stage.PROMISED,"reload promise")
		s.pos=Map.POINTS.slip
		for i in 7: s.interact()
		check(s.aboard and s.craft.lit(),"still build from scratch")
		s.sailcloth()
		check(not s.wright.raised,"no gift in advance")
		for i in 105: s.move(Vector2.RIGHT,1./60.)
		check(s.knock(),"call")
		s.tick(1.4)
		for i in 116: s.move(Vector2.LEFT,1./60.)
		s.interact()
		check(s.returned and s.answered,"return with proof")
		s.pos=Vector2(-.30,-3.78)
		s.interact()
		if not early:
			s.reply(0)
			check(Lines.words(s)[0].contains("脚印"),"rack preserved")
			s.reply(0)
		check(s.wright.topic=="ask","report now")
		s.reply(0)
		check(s.wright.topic=="report" and not s.wright.owns_sail(),"explicit acceptance")
		s.wright.leave()
		s.interact()
		s.reply(0)
		s.reply(0)
		check(s.wright.owns_sail(),"gift")
		s.wright.leave()
		s.interact()
		check(not s.wright.options(true).has("report"),"no duplicate")
		s.wright.leave()
		s=restore(s)
		check(s!=null and s.wright.owns_sail(),"saved sail")
		var fake:Dictionary=s.snapshot()
		fake.answered=false
		check(Session.restore(fake)==null,"reject unearned sail")
		fake=s.snapshot()
		fake.wright.raised=true
		check(Session.restore(fake)==null,"no sail raised ashore")
		s.pos=Map.POINTS.slip
		s.interact()
		s.sailcloth()
		s=restore(s)
		check(s.wright.raised,"under sail on reload")
		s.move(Vector2.RIGHT,.5)
		check(is_equal_approx(s.boat.x,Map.PIER.x+2.4),"with wind")
		s.move(Vector2.LEFT,.5)
		check(is_equal_approx(s.boat.x,Map.PIER.x+.8),"against wind")
		s.interact()
		check(not s.aboard and not s.wright.raised,"auto furl")
		s.pos=Map.POINTS.cave
		s.progress(360)
		check(not s.wright.present(s.clock().minute()),"stove closed")
		s.progress(1080)
		check(s.wright.present(s.clock().minute()) and s.wright.owns_sail(),"next evening")
	print("shipwright: ",count," checks, ",failures," failures")
	quit(1 if failures else 0)
