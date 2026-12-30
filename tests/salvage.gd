extends SceneTree
const S=preload("res://core/strand_session.gd")
const Map=S.Map
const Rig=S.Rig
var n:=0
var bad:=0

func check(ok:bool,note:String):
	n+=1
	if not ok:
		bad+=1
		printerr("FAIL ",note)

func reload(s):
	return S.restore(JSON.parse_string(JSON.stringify(s.snapshot())))

func use_job(s,work):
	check(s.rig_work()==work and s.inspect_rig() and s.work_rig(),"perform "+str(work))

func round_trip(s):
	var original:Array=s.rig.dates.duplicate()
	s.move(Vector2.RIGHT,2.)
	s.knock()
	s.tick(1.5)
	s.move(Vector2.LEFT,2.)
	s.interact()
	s.wait_here()
	s.pos=Vector2(-.36,-3.78)
	s.interact()
	for i in 4: s.reply(0)
	s.wright.leave()
	check(s.wright.owns_sail(),"a powered raft can earn sail by answering at the post")
	s.pos=Map.POINTS.slip
	s.interact()
	s.sailcloth()
	s.move(Vector2.UP,1.)
	s.move(Vector2.RIGHT,.5)
	check(is_equal_approx(s.boat.x-Map.PIER.x,S.Wright.FAIR_WIND*.5),"fair wind and pedals don't stack")
	s.move(Vector2.RIGHT,3.)
	s.move(Vector2.DOWN,2./Rig.PEDAL)
	check(s.east_dock() and s.rig_work()==Rig.Work.CLUTCH,"arrive under sail")
	s.interact()
	s=reload(s)
	check(s.offshore() and s.rig_work()==Rig.Work.NONE and s.rig.dates==original,"same fittings across coasts")
	s.pos=S.Home.RACK
	s.interact()
	s.pos=S.Passage.LAND
	s.interact()
	check(s.deck("anchor") and not s.inspect_rig(),"no workshop while placing galley")
	s.deck("use")
	s.clutch()
	check(s.home.anchored and s.rig.engaged and not s.move(Vector2.LEFT,.5),"no clutch or propulsion at anchor")
	s.deck("anchor")
	s.move(Vector2.UP,1.)
	s.move(Vector2.LEFT,.5)
	check(is_equal_approx(s.boat.x,S.Passage.BERTH.x-Rig.PEDAL*.5),"mechanical return after furling sail")
	s.move(Vector2.LEFT,4.)
	s.move(Vector2.DOWN,2.8/Rig.PEDAL)
	s.interact()
	s=reload(s)
	check(not s.aboard and s.home.kit and s.rig.dates==original,"home without new equipment events")

func _init():
	var s:=S.new()
	check(s.rig.stage==Rig.Stage.BURIED and s.rig_work()==Rig.Work.NONE,"empty start")
	check(s.inspect_rig() and not s.work_rig() and not s.move(Vector2.UP,.5),"read only at a distance")
	s.rig.stow()
	var fake:=s.snapshot()
	fake.rig.stage=Rig.Stage.WINCH
	fake.rig.dates=[0,0]
	check(S.restore(fake)==null,"no fitting without lamp history")
	s.pos=Map.POINTS.rack
	use_job(s,Rig.Work.TAKE)
	check(not s.craft.taken("rack") and s.rig_work()==Rig.Work.NONE,"no damage and no duplicate")
	s.progress(6)
	s=reload(s)
	check(s.rig.stage==Rig.Stage.BEARING,"carry across saves")
	for id in ["rack","wreck","shore","vines"]:
		s.pos=Map.POINTS[id]
		s.interact()
	s.twist()
	s.twist()
	s.pos=Map.POINTS.slip
	for i in 5: s.interact()
	check(s.rig_work()==Rig.Work.NONE,"starter raft must be safe")
	s.interact()
	var old:=s.snapshot()
	old.erase("rig")
	var legacy=S.restore(old)
	check(legacy!=null and legacy.rig.stage==Rig.Stage.BURIED,"0.7 migration")
	legacy.pos=Map.POINTS.rack
	use_job(legacy,Rig.Work.TAKE)
	check(legacy.craft.taken("rack"),"dismantled rack remains dismantled")
	use_job(s,Rig.Work.FIT)
	check(s.craft.record()==old.craft and not s.passage.awakened,"work without spending lamp, rope or spirit")
	s.interact()
	check(not s.wright.owns_sail() and s.rig_work()==Rig.Work.NONE,"no cast at home")
	s.move(Vector2.RIGHT,1.08)
	use_job(s,Rig.Work.CAST)
	var start:Vector2=s.boat
	s.watch_tide()
	s.interact()
	s.wait_here()
	s.tick(2.)
	check(not s.whale.playing and not s.move(Vector2.LEFT,1.) and s.boat==start and s.clock().elapsed()==6,"moored and no time jump")
	check(s.rig.shift() and s.rig.jammed(),"wrong gear stuck in silt")
	s.rig.winding=true
	s.tick(.96)
	check(s.rig.slip>0. and s.rig.lift==0. and not s.rig.winding,"overload trips pawl")
	s.tick(1.)
	check(s.rig.shift(),"can retry after slip")
	s.rig.winding=true
	s.tick(1.6)
	check(not s.rig.shift() and s.rig.lift>.2,"no shifting under load")
	s.rig.winding=false
	var held:float=s.rig.lift
	s.tick(2.)
	check(s.rig.tension==0. and s.rig.lift==held,"pawl holds load")
	s.rig.winding=true
	s.tick(2.3)
	check(s.rig.slip>0. and s.rig.lift>=Rig.BREAKOUT and s.rig.lift<held+.3,"limited rollback")
	check(not reload(s).rig.busy() and reload(s).rig.stage==Rig.Stage.WINCH,"no saved rope or free loot")
	s.rig.stow()
	check(s.rig.lift==0. and s.rig_work()==Rig.Work.CAST,"abandon and retry")
	use_job(s,Rig.Work.CAST)
	for i in 2:
		s.rig.winding=true
		s.tick(1.08)
		s.rig.winding=false
		s.tick(1.)
	check(s.rig.shift() and not s.rig.jammed(),"box clear of silt")
	for i in 2:
		s.rig.winding=true
		s.tick(1.04)
		s.rig.winding=false
		s.tick(.75)
	check(s.rig.stage==Rig.Stage.CARGO and not s.rig.busy() and not s.rig.engaged,"recovered cargo")
	s=reload(s)
	check(s.rig_work()==Rig.Work.NONE,"no second crate or fitting at sea")
	s.progress(5)
	s.move(Vector2.LEFT,1.2)
	s.interact()
	use_job(s,Rig.Work.MOUNT)
	check(s.rig.engaged,"drive commissioned")
	s.recover()
	s.recover()
	s=reload(s)
	check(not s.craft.lit() and not s.craft.lashed() and s.rig.stage==Rig.Stage.DRIVE,"kit retained after stripping hull")
	for i in 3: s.interact()
	check(s.aboard and s.rig.engaged,"refit and board")
	s.move(Vector2.RIGHT,.5)
	check(is_equal_approx(s.boat.x-Map.PIER.x,2.2),"pedal speed")
	s.clutch()
	s.move(Vector2.LEFT,.5)
	check(is_equal_approx(s.boat.x-Map.PIER.x,.6) and not reload(s).rig.engaged,"declutch to normal oars")
	s.clutch()
	check(reload(s).rig.dates==[0,6,6,11],"journey persisted without duplicate work after rebuild and clutch")
	round_trip(reload(s))
	for dates in [[0,6,6,12],[0,6,5,11],[0,6,6],[0,6,"6",11],[0,6.4,7,11],[-1,6,6,11]]:
		fake=s.snapshot()
		fake.rig.dates=dates
		check(S.restore(fake)==null,"reject invalid history "+str(dates))
	s.move(Vector2.UP,1.)
	s.move(Vector2.RIGHT,5.)
	check(is_equal_approx(s.boat.x,S.Passage.LIMIT),"no bypassing the outer current")
	s.watch_tide()
	check(s.whale.playing and not s.inspect_rig(),"no tinkering while watching whale")
	for v in [null,[],{},{"stage":1.5,"engaged":false},{"stage":42,"engaged":false},{"stage":3,"engaged":true},{"stage":0,"engaged":1},{"stage":-1,"engaged":false}]:
		fake=old.duplicate(true)
		fake.rig=v
		check(S.restore(fake)==null,"malformed rig "+str(v))
	print("salvage checks ",n," failures ",bad)
	quit(1 if bad else 0)
