extends SceneTree
const S=preload("res://core/strand_session.gd")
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

func raft():
	var s:=S.new()
	for id in ["wreck","shore","rack","vines"]:
		s.pos=Map.POINTS[id]
		s.interact()
	s.twist()
	s.twist()
	s.pos=Map.POINTS.slip
	for i in 7: s.interact()
	return s

func _init():
	var s:=S.new()
	s.watch_tide()
	check(not s.whale.playing and s.clock().elapsed()==0,"no gift at spawn")
	var fake:=s.snapshot()
	fake.elapsed=1440
	fake.whale.first=1440
	check(S.restore(fake)==null,"event requires a real lamp")
	s=raft()
	var old:=s.snapshot()
	old.erase("whale")
	check(S.restore(old).whale.first<0,"legacy")
	check(s.aboard and not s.wright.owns_sail() and not s.home.kit,"a starter raft is enough")
	s.tick(.91)
	s.watch_tide()
	check(s.whale.first==1440 and s.whale.playing,"first dawn at anchor")
	check(not s.whale.available(1440),"no gathering under whale")
	s.interact()
	s.progress(42)
	check(not s.move(Vector2.RIGHT,1.) and s.boat==Map.PIER and s.aboard and s.clock().elapsed()==1440,"no chasing")
	s.tick(21.94)
	check(s.whale.playing and s.clock().elapsed()==1440,"cinematic not world time")
	s.tick(.1)
	s.tick(.63)
	check(s.clock().minute()==420,"night fraction discarded on dawn jump")
	check(not s.whale.playing and s.whale.available(1440) and s.exposure==0,"aftermath")
	var beached=reload(s)
	s.watch_tide()
	check(s.whale.charge==0 and s.clock().elapsed()==1440,"too far, no time skip")
	for m in [0,1,39,90,155,179]:
		var p:=s.whale.patch(1440+m)
		check(p.x>Map.PIER.x and p.x<Map.MARKER.x-Map.POST_GAP.x and p.y>=-5. and p.y<.8,"inside bay")
	for i in 85: s.move(Vector2.RIGHT,1./60.)
	s.watch_tide()
	check(s.whale.charge==45 and not s.whale.available(1440) and not s.visited,"collect without sailing to marker")
	s.whale.charge=21
	s.watch_tide()
	check(s.whale.charge==21 and reload(s).whale.charge==21,"no double dipping")
	s.progress(180)
	check(not s.whale.nursery(1620) and not s.lamp_shoal(),"picked means no school")
	for i in 89: s.move(Vector2.LEFT,1./60.)
	s.interact()
	s.pos=Map.POINTS.cave
	s.progress(13*60)
	check(s.whale.charge==21,"not spent in shelter")
	s.pos=Map.POINTS.signal
	s.progress(21)
	check(s.whale.charge==0 and s.exposure==0,"use before erosion")
	s.progress(1)
	check(s.exposure==1,"resume danger")
	beached.progress(179)
	check(not beached.lamp_shoal(),"before beach")
	beached.progress(1)
	check(beached.lamp_shoal() and reload(beached).lamp_shoal(),"10:00 fish move in")
	var cast:=S.Home.new()
	cast.anchored=true
	cast.cast(beached.boat,beached.lamp_shoal())
	cast.animate(cast.bite+.03)
	cast.haul()
	check(cast.fish==[0,1],"school alters fishing")
	beached.watch_tide()
	check(beached.whale.charge==0,"must pick beach kelp on foot")
	beached.interact()
	beached.watch_tide()
	check(beached.whale.charge==20 and not beached.lamp_shoal(),"shore alternative")
	beached.pos=Map.POINTS.cave
	beached.interact()
	check(beached.whale.charge==0 and not beached.whale.available(beached.clock().elapsed()),"dissipates")
	beached.progress(2879)
	check(not beached.whale.available(beached.clock().elapsed()),"not early")
	beached.progress(1)
	check(beached.whale.available(beached.clock().elapsed()) and not beached.whale.playing,"another bloom ashore after three dawns")
	check(reload(beached).whale.available(5760),"migration schedule survives a save")
	var natural=raft()
	natural.progress(1440)
	check(natural.whale.playing,"natural trigger")
	natural.whale.steady=true
	natural.end_watch()
	check(reload(natural).whale.steady and natural.whale.available(1440),"skip has same outcome")
	for pair in [["first",0],["first",1439],["first",2880],["taken",1439],["taken",1441],
		["charge",1],["charge",46],["charge",1.1],["charge","0"],["steady",0],["taken",null]]:
		var obj:Dictionary=natural.snapshot()
		obj.whale[pair[0]]=pair[1]
		check(S.restore(obj)==null,"reject "+str(pair))
	print("whale_tide: ",n," checks, ",bad," failures")
	quit(1 if bad else 0)
