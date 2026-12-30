extends SceneTree
const Session=preload("res://core/strand_session.gd")
const Map=Session.Map
const P=Session.Passage
var n:=0
var bad:=0

func check(ok:bool,why:String):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL ",why)

func reload(s):
	return Session.restore(JSON.parse_string(JSON.stringify(s.snapshot())))

func launch():
	var s:=Session.new()
	for id in ["wreck","shore","vines","rack"]:
		s.pos=Map.POINTS[id]
		s.interact()
	s.twist()
	s.twist()
	s.pos=Map.POINTS.slip
	s.wait_here()
	for i in 7: s.interact()
	for i in 106: s.move(Vector2.RIGHT,1./60.)
	s.knock()
	s.tick(1.4)
	for i in 116: s.move(Vector2.LEFT,1./60.)
	s.interact()
	s.pos=Vector2(-.36,-3.78)
	s.interact()
	for i in 4: s.reply(0)
	s.wright.leave()
	s.pos=Map.POINTS.slip
	s.interact()
	return s

func _init():
	var s=launch()
	var old:Dictionary=s.snapshot()
	old.erase("passage")
	check(Session.restore(old)!=null,"0.4.0 save")
	check(s.aboard and s.wright.owns_sail() and not s.passage.landed,"no free landfall")
	for point in [Map.POINTS.shore,Map.BANK,P.LAND,P.EDGE,P.LEDGE]:
		check(Map.safe(point,.28) and Map.safe(point,-.28),"permanent landing "+str(point))
	check(not Map.safe(Vector2(34.,-3.),-.28),"gap remains")
	check(not Map.safe(P.WELL,-.28),"solid well")
	for bank in [Map.BANK,Map.POINTS.shore]:
		for tide in [-.28,.28]:
			check(Map.safe(bank,tide),"jump never lands underwater")
	for i in 48: s.move(Vector2.UP,1./60.)
	for i in 220: s.move(Vector2.RIGHT,1./60.)
	check(is_equal_approx(s.boat.x,P.LIMIT),"current")
	s.sailcloth()
	for i in 30: s.move(Vector2.RIGHT,1./60.)
	var offshore_x:float=s.boat.x
	s.sailcloth()
	s.move(Vector2.RIGHT,.3)
	check(is_equal_approx(s.boat.x,offshore_x) and reload(s)!=null,"furl at sea")
	s.move(Vector2.LEFT,.2)
	check(s.boat.x<offshore_x,"row back")
	s.sailcloth()
	for i in 105: s.move(Vector2.RIGHT,1./60.)
	for i in 34: s.move(Vector2.DOWN,1./60.)
	check(s.east_dock() and not s.can_land(),"second dock")
	s.interact()
	check(not s.aboard and not s.wright.raised and s.nearest()=="dock","moor")
	s=reload(s)
	check(s!=null and s.boat==P.BERTH and s.passage.landed,"anchored on reload")
	var wrong:Dictionary=s.snapshot()
	wrong.boat=[Map.PIER.x,Map.PIER.y]
	check(Session.restore(wrong)==null,"orphaned player")
	wrong=s.snapshot()
	wrong.pos=[P.LEDGE.x,P.LEDGE.y]
	check(Session.restore(wrong)==null,"jump locked")
	wrong=s.snapshot()
	wrong.wright.stage=1
	check(Session.restore(wrong)==null,"no sail")
	for key in ["heart","thread","told","lotus","harvest","landed"]:
		wrong=s.snapshot()
		wrong.passage[key]=null
		check(Session.restore(wrong)==null,"invalid "+key)
	s.pos=P.EDGE
	s.interact()
	check(s.pos==P.EDGE,"no jump yet")
	s.pos=P.WELL+Vector2.DOWN
	check(not s.protected_now(),"lamp falls short of well")
	var before:int=s.clock().elapsed()
	s.wait_here()
	check(s.clock().elapsed()==before and s.message.contains("渡头"),"refuse exposed sleep")
	var lost=reload(s)
	lost.progress(450)
	check(lost.pos==P.LAND and lost.boat==P.BERTH and reload(lost)!=null,"silent tide returns to own raft")
	s.interact()
	var when:int=s.clock().elapsed()
	s.tick(6.)
	check(s.passage.choosing and not s.move(Vector2.DOWN,.2) and s.clock().elapsed()==when,"pause")
	check(not s.take_dew(9) and s.passage.choosing,"invalid choice")
	var other=reload(s)
	check(not other.passage.choosing and not other.take_dew(2),"no pending exchange in save")
	check(s.take_dew(1) and s.passage.awakened and not s.passage.planted,"take breath")
	check(not s.take_dew(2),"one charge")
	s.interact()
	check(not s.passage.choosing,"no refresh")
	s.pos=P.EDGE
	s.interact()
	check(s.pos==P.LEDGE and s.passage.leap>0. and not s.move(Vector2.UP,.3),"leap")
	s.tick(1.)
	s.interact()
	s=reload(s)
	check(s.passage.thread and s.nearest()=="back","read silk once")
	s.interact()
	s.tick(1.)
	check(s.pos==P.EDGE,"return")
	s.pos=P.LAND
	s.wait_here()
	check(s.clock().minute()==420 and s.passage.ready(s.cycle()),"next dawn")
	s.pos=P.WELL+Vector2.DOWN
	s.interact()
	check(not s.take_dew(1) and s.take_dew(2),"grow on day two")
	check(reload(s)!=null and not s.passage.ready(999),"both benefits persist")
	other.interact()
	check(other.take_dew(2) and other.protected_now(),"grow first, shield well")
	other.progress(430)
	check(other.cycle()==0 and not other.passage.ready(other.cycle()) and other.exposure==0,"midnight is not dawn")
	other.wait_here()
	check(other.passage.blooms(other.cycle()) and not other.draw_dew(),"must board to drink")
	other.pos=P.LAND
	other.interact()
	check(other.draw_dew() and not other.draw_dew() and reload(other)!=null,"dew on deck")
	wrong=other.snapshot()
	wrong.passage.harvest=0
	check(Session.restore(wrong)==null,"no two gifts same dawn")
	wrong.passage.harvest=2
	check(Session.restore(wrong)==null,"no future charges")
	s.pos=P.LAND
	s.interact()
	for i in 30: s.move(Vector2.UP,1./60.)
	for i in 305: s.move(Vector2.LEFT,1./60.)
	for i in 45: s.move(Vector2.DOWN,1./60.)
	s.interact()
	check(not s.aboard and s.boat==Map.PIER,"home")
	s.recover()
	check(not s.protected_now() and reload(s)!=null,"no protection without lamp")
	s.interact()
	s.pos=Map.BANK
	s.cross(s.shortcut())
	s.tick(1.)
	check(s.pos==Map.POINTS.shore and s.shortcut()==Map.BANK,"original island shortcut")
	s.pos=Vector2(-.36,-3.78)
	s.wait_here()
	s.interact()
	check(s.wright.topic=="silk" and not s.passage.told,"show letter")
	s.reply(1)
	check(not s.passage.told,"can keep it")
	s.interact()
	s.reply(0)
	check(s.wright.topic=="shoes" and reload(s).passage.told,"father remembers")
	s.wright.leave()
	s.interact()
	check(s.wright.topic=="ask","no repeat")
	print("passage: ",n," checks, ",bad," failures")
	quit(1 if bad else 0)
