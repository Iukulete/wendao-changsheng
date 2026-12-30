extends SceneTree
## Pure calendar tests. Exercise multiple deadlines at the same minute and a long skip.
const Clock=preload("res://core/island_clock.gd")
const Net=preload("res://core/pier_net.gd")
const Home=preload("res://core/boat_home.gd")
const Timeline=Net.Timeline
var clock:=Clock.new()
var net:=Net.new()
var log:=[]
var bloom:=false
var n:=0
var bad:=0

func check(ok:bool,note:String):
	n+=1
	if ok: return
	bad+=1
	printerr("FAIL ",note)

func receive(id:String,at:int):
	log.append([id,at])
	check(clock.elapsed()==at,"exact deadline")
	match id:
		"bloom": bloom=true
		Net.EVENT:
			check(net.close(at,bloom),"one production result")
			check(clock.timeline.schedule(at+20,Timeline.Phase.MESSAGES,"notice"),"follow-up before end of skip")
		"leave": bloom=false

func _init():
	var q=clock.timeline
	clock.occurred.connect(receive)
	check(not q.cancel("absent"),"nothing to cancel")
	check(net.lower(q) and not net.lower(q),"single trap")
	var h=Home.new()
	h.invited=true
	h.anchored=true
	check(net.lift(q,h) and q.snapshot().pending.is_empty(),"no abandoned order")
	clock.advance(150)
	check(net.lower(q) and net.due()==180,"09:30 accepted")
	check(not net.close(179,true),"no early fish")
	check(q.schedule(180,Timeline.Phase.DECISIONS,"leave") and q.schedule(180,Timeline.Phase.MIGRATION,"bloom"),"same minute events")
	clock.advance(4320)
	check(log==[["bloom",180],[Net.EVENT,180],["leave",180],["notice",200]],"world order")
	check(clock.elapsed()==4470 and net.fish==1 and not bloom,"fish locked before later change")
	check(not net.close(180,false),"no duplicate")
	h.dawn(not net.out())
	check(h.load_count()==0,"no second trap")
	check(net.lift(q,h) and h.fish==[0,1] and not net.lift(q,h),"single transfer")
	clock.advance(1)
	check(net.lower(q) and net.due()==5940,"09:31 misses today's tide")
	check(net.lift(q,h),"withdraw")
	clock.advance(Timeline.MAX_MINUTE)
	check(clock.elapsed()==4471,"unrepresentable time rejected")
	print("pier_net: ",n," checks, ",bad," failures")
	quit(1 if bad else 0)
