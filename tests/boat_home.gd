extends SceneTree
const Session=preload("res://core/strand_session.gd")
const Home=Session.Home
const Map=Session.Map
const P=Session.Passage
var total:=0
var bad:=0

func check(ok:bool,note:String):
	total+=1
	if not ok:
		bad+=1
		printerr("FAIL ",note)

func loaded(s):
	return Session.restore(JSON.parse_string(JSON.stringify(s.snapshot())))

func build_trip():
	var s:=Session.new()
	for id in ["shore","wreck","vines","rack"]:
		s.pos=Map.POINTS[id]
		s.interact()
	s.twist()
	s.twist()
	s.pos=Map.POINTS.slip
	s.wait_here()
	for i in 7: s.interact()
	for i in 106: s.move(Vector2.RIGHT,1./60.)
	s.knock()
	s.tick(1.5)
	for i in 116: s.move(Vector2.LEFT,1./60.)
	s.interact()
	s.pos=Vector2(-.34,-3.78)
	s.interact()
	for i in 4: s.reply(0)
	s.wright.leave()
	s.pos=Map.POINTS.slip
	s.interact()
	s.sailcloth()
	for i in 44: s.move(Vector2.UP,1./60.)
	for i in 203: s.move(Vector2.RIGHT,1./60.)
	for i in 29: s.move(Vector2.DOWN,1./60.)
	s.interact()
	return s

func _init():
	var s=build_trip()
	check(s.passage.landed and not s.aboard and not s.home.kit,"arrive empty")
	var data:Dictionary=s.snapshot()
	data.erase("home")
	check(not Session.restore(data).home.kit,"0.5.0")
	for m in [-.28,.28]: check(Map.safe(Home.RACK,m),"access at both tides")
	s.pos=Home.RACK
	s.interact()
	check(s.home.kit and s.nearest()!="flotsam" and not s.deck("anchor"),"one kit, no shore launch")
	s=loaded(s)
	s.pos=P.LAND
	s.interact()
	s.sailcloth()
	s.deck("anchor")
	check(s.still() and not s.wright.raised and s.home.screen=="layout","auto furl")
	s.deck("swap")
	s.deck("cancel")
	check(not s.home.built and not s.home.aft,"no change on cancel")
	s.deck("anchor")
	s.deck("swap")
	s.deck("use")
	check(s.home.built and s.home.aft and s.home.anchored and s.home.wing(s.boat)<0,"built in east")
	var mooring:Vector2=s.pos
	s.move(Vector2.LEFT,1.)
	s.switch_cell()
	s.sailcloth()
	s.interact()
	check(s.pos==mooring and s.aboard and not s.wright.raised,"anchored guards")
	s=loaded(s)
	check(s.home.anchored and s.home.aft and not s.still(),"loaded at anchor")
	s.deck("use")
	check(s.home.screen=="","cannot cook air")
	s.deck("fish")
	s.tick(.6)
	s.deck("fish")
	check(s.home.load_count()==0,"too early")
	s.deck("fish")
	s.tick(s.home.bite+s.home.WINDOW+.05)
	check(s.home.screen=="" and s.home.load_count()==0,"too late")
	s.deck("fish")
	s.tick(s.home.bite+.03)
	check(s.home.hooked() and loaded(s).home.screen=="","real bite")
	s.deck("fish")
	check(s.home.fish==[1,0],"silver")
	s.deck("use")
	check(not s.deck("two") and s.home.fish[0]==1,"no remote guest")
	s.deck("cancel")
	s.deck("anchor")
	for i in 30: s.move(Vector2.UP,1./60.)
	for i in 154: s.move(Vector2.LEFT,1./60.)
	s.deck("anchor")
	check(s.home.fishing_ground(s.boat),"school near marker")
	for i in 2:
		s.deck("fish")
		s.tick(s.home.bite+.65)
		s.deck("fish")
	s.deck("fish")
	check(s.home.screen=="" and s.home.fish==[1,2],"basket full")
	s.deck("use")
	s.deck("swap")
	s.deck("one")
	check(s.home.warmth==60 and s.home.fish==[1,1] and not s.home.invited,"soup choice")
	s.deck("use")
	s.deck("anchor")
	for i in 160: s.move(Vector2.LEFT,1./60.)
	for i in 47: s.move(Vector2.DOWN,1./60.)
	s.deck("anchor")
	check(s.can_land() and s.home.can_host(s.boat,1020) and not s.home.can_host(s.boat,1370),"home supper time")
	s.deck("use")
	s.deck("two")
	check(s.home.screen=="supper" and s.home.invited and s.home.first_guest and s.home.warmth==60 and s.home.load_count()==1,"no stacking")
	var now:int=s.clock().elapsed()
	s.tick(5.)
	check(now==s.clock().elapsed() and not s.deck("two"),"no double serve")
	s.deck("use")
	check(s.home.screen=="lesson","net lesson")
	s.deck("use")
	s=loaded(s)
	data=s.snapshot()
	for key in ["kit","aft","built","invited","anchored"]:
		var item:=data.duplicate(true)
		item.home[key]="true"
		check(Session.restore(item)==null,"wrong type "+key)
	for pair in [[-1,0],[3,1],[.1,1],[false,1],[],null]:
		var item:=data.duplicate(true)
		item.home.fish=pair
		check(Session.restore(item)==null,"bad fish")
	for key in ["kit","built"]:
		var item:=data.duplicate(true)
		item.home[key]=false
		check(Session.restore(item)==null,"unearned "+key)
	data.wright.raised=true
	check(Session.restore(data)==null,"under sail at anchor")
	var other=loaded(s)
	other.deck("rest")
	other.deck("two")
	check(other.clock().minute()==420 and other.home.warmth==0 and other.home.fish==[1,1],"dawn catch")
	other=loaded(other)
	other.tick(2.)
	check(other.home.fish==[1,1],"no duplicate on reload")
	other.deck("rest")
	other.deck("one")
	other.deck("use")
	other.deck("two")
	check(not other.home.first_guest and other.home.invited,"second supper")
	s.deck("anchor")
	s.interact()
	s.pos=Map.POINTS.slip
	s.recover()
	check(not s.craft.lit() and loaded(s).home.invited,"keepsakes survive lamp")
	s.interact()
	s.pos=Map.POINTS.signal
	s.progress(1390-s.clock().minute()+59)
	check(s.home.warmth==0 and s.exposure==0,"outside for one extra hour")
	s.progress(1)
	check(s.exposure==1,"tide resumes")
	s.pos=Map.POINTS.cave
	s.interact()
	check(s.home.fish==[0,1],"stowed net does not fill")
	print("boat_home: ",total," checks, ",bad," failures")
	quit(1 if bad else 0)
