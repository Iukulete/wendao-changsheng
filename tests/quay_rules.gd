extends SceneTree
const Life=preload("res://core/quay_life.gd")
const Route=Life.Route
var count:=0
var errors:=0

func check(ok:bool,why:String):
	count+=1
	if not ok:
		errors+=1
		printerr("FAIL ",why)

func _init():
	var folk:=Life.new()
	for id in Life.NAMES.size():
		var safe:=true
		var last:=Vector2.ZERO
		var smooth:=true
		for k in range(Life.HOURS[id][0]*4,Life.HOURS[id][1]*4):
			var minute:=k*.25
			var at:=folk.location(id,minute)
			if not Route.port_walk(Route.PIER+at):
				safe=false
				break
			if last!=Vector2.ZERO and last.distance_to(at)>.46: smooth=false
			last=at
		check(safe,"passable route "+Life.NAMES[id])
		check(smooth,"continuous steps "+Life.NAMES[id])
	check(Life.shift(420.)==0 and Life.shift(1166.)==2 and Life.shift(12.)==3,"shifts")
	check(Life.minutes_until_next(1230)==630 and Life.minutes_until_next(420)==300,"overnight")
	check(not Life.present(Life.COOK,1230.) and Life.present(Life.WATCH,1230.),"night patrol")
	check(not Life.present(Life.FISHER,1010.) and Life.present(Life.MENDER,1010.),"fish sold out")
	check(folk.speak(Life.COOK,12,false)!="" and folk.carrying(),"morning meal")
	folk.speak(Life.COOK,63,false)
	check(folk.taken==12,"one bowl")
	folk.update(719)
	check(folk.carrying(),"before close")
	folk.update(720)
	check(folk.taken<0 and not folk.carrying(),"dinner on the quay")
	folk.speak(Life.COOK,750,false)
	check(not folk.carrying(),"no more deliveries tonight")
	folk.speak(Life.COOK,1441,false)
	check(folk.carrying(),"try again tomorrow")
	folk.speak(Life.PORTER,1444,true)
	var saved:=folk.record()
	check(folk.served==1444 and not folk.carrying(),"fish lantern")
	folk.speak(Life.COOK,2881,true)
	folk.speak(Life.PORTER,3001,true)
	check(folk.record()==saved,"reward once")
	var another:=Life.new()
	check(another.restore(JSON.parse_string(JSON.stringify(saved)),3021,true,1),"restore complete")
	check(not Life.new().restore(saved,3021,false,-1),"impossible without landing")
	check(not Life.new().restore(saved,3021,true,1500),"before departure")
	for pair in [[55,50],[-1,20],[0,720],[10,1445],[2.1,4],[2,5000],[1,true],[10,-1]]:
		check(not Life.new().restore({"taken":pair[0],"served":pair[1]},3021,true,0),"bad save "+str(pair))
	print("quay rules ",count," checks, ",errors," failed")
	quit(1 if errors else 0)
