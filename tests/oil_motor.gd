extends SceneTree
const S=preload("res://core/strand_session.gd")
const Map=S.Map
const Motor=S.Motor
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

func fit(s):
	check(s.inspect_rig() and s.work_rig(),"normal ledger operation")

func build(s):
	for id in ["wreck","shore","vines","rack"]:
		s.pos=Map.POINTS[id]
		s.interact()
	s.twist()
	s.twist()
	fit(s)
	s.pos=Map.POINTS.slip
	for i in 6: s.interact()
	check(s.motor_work()==Motor.Work.NONE,"no shaft before wheel")
	fit(s)
	s.interact()
	s.move(Vector2.RIGHT,1.08)
	fit(s)
	for i in 6:
		s.rig.winding=true
		s.tick(1.05)
		s.rig.winding=false
		s.tick(.55)
	s.move(Vector2.LEFT,1.2)
	s.interact()
	fit(s)
	check(s.rig.stage==Rig.Stage.DRIVE,"existing pedal assembly")

func travel(s):
	var full:float=s.motor.fuel
	s.interact()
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
	check(s.wright.owns_sail() and s.motor.fuel==full,"obtain sail entirely by pedal")
	s.pos=Map.POINTS.slip
	s.interact()
	s.sailcloth()
	s.move(Vector2.UP,2.4/Motor.SPEED,true)
	s.move(Vector2.RIGHT,1.,true)
	check(is_equal_approx(s.boat.x-Map.PIER.x,Motor.SPEED),"sail and motor do not stack")
	s.move(Vector2.RIGHT,1.6,true)
	s.move(Vector2.DOWN,1.6/Motor.SPEED,true)
	check(s.east_dock() and s.motor.fuel>0. and s.motor.fuel<Motor.WARNING,"one crossing with reserve")
	check(s.reserve_home()>s.motor.fuel and s.reserve_home()<=Motor.CAPACITY,"estimate signals shortage on other shore")
	print("east berth remaining ",s.motor.fuel)
	s.interact()
	s=reload(s)
	check(s.offshore() and s.motor.installed() and not s.under_power(),"moor and restore in east")
	s.pos=S.Home.RACK
	s.interact()
	s.pos=S.Passage.LAND
	s.interact()
	s.move(Vector2.UP,1.6/Motor.SPEED,true)
	s.move(Vector2.LEFT,1.1,true)
	check(s.motor.fuel==0. and not s.under_power() and s.rig.engaged and s.protected_now(),"dry tank, lamp and pedal stay on")
	s.move(Vector2.LEFT,1.05,true)
	check(s.home.fishing_ground(s.boat),"reach the fish by pedal")
	s.deck("anchor")
	s.deck("use")
	check(s.home.anchored and not s.move(Vector2.LEFT,1.,true),"no motoring while fishing")
	s.deck("fish")
	s.tick(s.home.bite+.1)
	s.deck("fish")
	check(s.home.fish[1]==1 and not s.deck("oil"),"must choose at stove")
	s.deck("use")
	check(s.deck("oil") and s.home.load_count()==0 and s.home.warmth==0,"one fish no soup")
	check(not s.deck("oil") and s.motor.fuel==Motor.BATCH and s.motor.batches==1,"no duplicate")
	s=reload(s)
	check(s!=null and s.home.anchored and s.motor.batches==1 and s.motor.fuel==Motor.BATCH,"refill persists")
	s.home.fish=[1,1]
	s.deck("use")
	check(not s.deck("oil") and s.home.fish==[1,1],"silver carp unsuitable")
	s.deck("swap")
	check(s.deck("one") and s.home.warmth==60 and s.motor.fuel==Motor.BATCH,"soup does not give oil")
	s.deck("use")
	s.home.fish=[0,1]
	s.motor.fuel=Motor.CAPACITY-1.
	s.deck("use")
	check(not s.deck("oil") and s.home.fish[1]==1 and s.motor.fuel==Motor.CAPACITY-1.,"no spill no lost catch")
	s.deck("cancel")
	s.motor.fuel=Motor.BATCH
	s.deck("anchor")
	s.move(Vector2.LEFT,.5,true)
	check(s.under_power() and s.motor.fuel<Motor.BATCH,"restart on fish oil")
	s.move(Vector2.LEFT,1.5)
	s.move(Vector2.DOWN,2.4/Rig.PEDAL)
	s.interact()
	check(not s.aboard and s.can_land() and reload(s)!=null,"home with same shaft")
	net_route(s)

func net_route(s):
	var old:Dictionary=s.snapshot()
	old.erase("net")
	check(not S.restore(old).net.out(),"legacy save")
	s.interact()
	s.deck("anchor")
	check(not s.deck("net"),"need the lesson")
	check(s.deck("use") and s.deck("two") and s.deck("use") and s.deck("use"),"invite Shao")
	check(s.home.invited and s.can_net() and s.deck("net"),"lower at home")
	var end:int=s.net.due()
	check(end==1620 and s.clock().timeline.snapshot().pending.size()==1,"one order next 10")
	var other=reload(s)
	check(other.deck("net") and not other.net.out() and other.clock().timeline.snapshot().pending.is_empty(),"cancel waiting trap")
	check(other.deck("net") and other.net.due()==end,"rearm same deadline")
	other.deck("rest")
	other.deck("wait_net")
	check(other.whale.playing and not other.net.ready() and other.home.load_count()==0,"first whale interrupts wait, no silver carp")
	other.end_watch()
	var gathered=reload(other)
	gathered.deck("anchor")
	gathered.move(Vector2.RIGHT,1.)
	var patch:Vector2=gathered.whale.patch(gathered.clock().elapsed())
	gathered.move(Vector2.LEFT,(gathered.boat.x-patch.x)/Rig.PEDAL)
	gathered.watch_tide()
	check(gathered.whale.charge==45 and not gathered.deck("net"),"harvest away from landing")
	gathered.progress(180)
	check(gathered.net.fish==0,"remove kelp early, silver only")
	other.deck("rest")
	other.deck("wait_net")
	check(other.net.fish==1 and other.clock().elapsed()==end,"wait at pier")
	s.deck("anchor")
	s.move(Vector2.RIGHT,1.)
	s=reload(s)
	s.progress(1440-s.clock().elapsed())
	s.end_watch()
	s.progress(179)
	check(not s.net.ready() and not s.can_land(),"wait while away")
	s=reload(s)
	s.progress(1)
	check(s.net.fish==1 and s.clock().timeline.snapshot().pending.is_empty(),"event fires away even after reload")
	s.progress(3*1440)
	s=reload(s)
	check(s.net.fish==1 and s.home.load_count()==0,"no unattended accumulation")
	s.move(Vector2.LEFT,1.5)
	s.deck("anchor")
	s.home.fish=[3,0]
	check(s.deck("net") and s.net.ready() and s.home.load_count()==3,"full basket does not lose catch")
	s.home.fish=[2,0]
	check(s.deck("net") and not s.net.out() and s.home.fish==[2,1],"haul once")
	s=reload(s)
	check(not s.net.ready() and s.home.fish==[2,1],"reloading after haul")
	check(s.net.closing(150)==180 and s.net.closing(151)==1620,"last minute for soaking")
	for invalid in [null,{},{"placed":0,"fish":1},{"placed":end,"fish":-1},{"placed":end,"fish":1},{"placed":end,"fish":2},{"placed":end+.1,"fish":0},{"placed":-1,"fish":0}]:
		var data:Dictionary=s.snapshot()
		data.net=invalid
		check(S.restore(data)==null,"invalid net "+str(invalid))

func cadence(pristine:Dictionary):
	for hz in [30,60,120]:
		var s=S.restore(pristine)
		s.interact()
		for frame in hz: s.move(Vector2(1,-1),.5/hz,true)
		check(absf(s.motor.fuel-10.4)<.0002,"diagonal consumption at "+str(hz))
		var before:float=s.motor.fuel
		s.inspect_rig()
		s.move(Vector2.LEFT,1.,true)
		check(s.motor.fuel==before and not s.under_power(),"ledger suspends motor")
		s.rig.stow()
		s.motor.fuel=.8
		var x:float=s.boat.x
		for frame in hz: s.move(Vector2.RIGHT,.75/hz,true)
		check(s.motor.fuel==0. and absf(s.boat.x-x-3.8)<.0003,"dry transition at "+str(hz))
	# Verify all four faces repeatedly, not only the first collision tick.
	var center:=Map.MARKER
	for side in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
		var edge:Vector2=center+side*Map.POST_GAP
		var at:Vector2=edge+side*.2
		for i in 20: at=Map.sail(at,-side*.11,true)
		check(at.is_equal_approx(edge),"marker face "+str(side))

func _init():
	var s:=S.new()
	check(s.motor.fuel==0. and not s.motor.installed(),"empty beach")
	check(s.reserve_home()==0.,"no reserve at landing")
	var north:=Vector2(21.,-4.5)
	var south:=Vector2(21.,0.1)
	check(is_equal_approx(Map.home_distance(north),12.4) and is_equal_approx(Map.home_distance(south),12.4),"west clear in either lane")
	check(Map.home_distance(Vector2(21.,-2.2))>14.,"detour when blocked")
	check(is_equal_approx(Map.home_distance(Vector2(15.9,-2.2)),5.),"no detour inside bay")
	s.pos=Map.POINTS.signal
	check(s.motor_work()==Motor.Work.NONE,"inspect the station first")
	s.interact()
	check(s.seen and s.message.contains("仙门") and s.motor_work()==Motor.Work.SALVAGE,"preserve gate clue")
	check(not s.work_rig(),"need open ledger")
	fit(s)
	s=reload(s)
	check(s.motor.found==0 and s.motor.fuel==Motor.CAPACITY and not s.motor.installed(),"one sealed reserve")
	check(s.inspect_rig() and not s.work_rig(),"no second motor")
	s.rig.stow()
	s.progress(3)
	build(s)
	check(s.motor_work()==Motor.Work.CONNECT,"matching transmission")
	fit(s)
	check(s.motor.fitted>=3 and s.rig.dates.size()==4,"new machine retains four old dates")
	var legacy:=s.snapshot()
	legacy.erase("motor")
	var old=S.restore(legacy)
	check(old.motor.found<0 and old.rig.stage==Rig.Stage.DRIVE,"old fit without free stock")
	old.pos=Map.POINTS.signal
	fit(old)
	old.pos=Map.POINTS.slip
	old.interact()
	old.clutch()
	check(not old.rig.engaged and not old.motor.installed(),"Z only toggles clutch at pier")
	fit(old)
	check(old.motor.installed() and old.rig.engaged,"afloat retrofit")
	travel(reload(s))
	var pristine:=s.snapshot()
	cadence(pristine)
	s.interact()
	s.move(Vector2.ZERO,300.,true)
	check(not s.under_power() and s.motor.fuel==Motor.CAPACITY,"no idle consumption")
	s.clutch()
	s.move(Vector2.RIGHT,.25,true)
	check(s.motor.fuel==Motor.CAPACITY and is_equal_approx(s.boat.x,Map.PIER.x+.8),"disconnected motor")
	s.clutch()
	s.move(Vector2.RIGHT,.5,true)
	check(s.under_power() and is_equal_approx(s.motor.fuel,10.4),"actual displacement")
	s=reload(s)
	check(not s.under_power() and is_equal_approx(s.motor.fuel,10.4),"save omits throttle")
	s.move(Vector2.RIGHT,1.,true)
	var left:float=s.motor.fuel
	check(is_equal_approx(s.boat.x,Map.MARKER.x-Map.POST_GAP.x),"post blocks travel")
	s.move(Vector2.RIGHT,.75,true)
	check(s.motor.fuel==left and not s.under_power(),"no oil against post")
	s.move(Vector2.UP,.5,true)
	s.move(Vector2.RIGHT,2.,true)
	check(is_equal_approx(s.boat.x,S.Passage.LIMIT),"engine cannot clear current alone")
	left=s.motor.fuel
	s.move(Vector2.RIGHT,1.,true)
	check(left==s.motor.fuel,"immobile against current")
	s.watch_tide()
	check(s.whale.playing and not s.move(Vector2.LEFT,1.,true) and left==s.motor.fuel,"whale lock")
	s=S.restore(pristine)
	s.interact()
	s.motor.fuel=.8
	s.move(Vector2.RIGHT,.75,true)
	check(is_equal_approx(s.boat.x-Map.PIER.x,1.6+.5*Rig.PEDAL) and s.motor.fuel==0.,"mid-frame transition")
	s.move(Vector2.LEFT,1.,true)
	s.interact()
	s.recover()
	s.recover()
	s=reload(s)
	for i in 2: s.interact()
	check(s.craft.lit() and s.motor.installed() and s.motor.fuel==0.,"strip and refit without fuel reset")
	s.pos=Map.POINTS.signal
	s.progress(1440)
	check(s.motor_work()==Motor.Work.NONE and s.motor.fuel==0.,"no daily station restock")
	for pair in [["found",4],["found",-1],["fitted",1],["fitted",.5],["batches",1],["batches",-1],["fuel",12.1],["fuel",-.1],["fuel","1"],["fuel",INF]]:
		var fake:=pristine.duplicate(true)
		fake.motor[pair[0]]=pair[1]
		check(S.restore(fake)==null,"bad machine record "+str(pair))
	for key in ["rig","motor"]:
		var fake:=pristine.duplicate(true)
		fake[key]=null
		check(S.restore(fake)==null,"reject malformed "+key)
	pristine.seen=false
	check(S.restore(pristine)==null,"impossible station provenance")
	print("oil_motor: ",n," checks, ",bad," failures")
	quit(1 if bad else 0)
