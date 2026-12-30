extends SceneTree
const Session = preload("res://core/strand_session.gd")
const Map = Session.Map
var checks := 0
var errors := 0
func check(ok: bool,label: String):
	checks+=1
	if not ok:
		errors+=1
		printerr("FAIL ",label)
func roundtrip(s):
	return Session.restore(JSON.parse_string(JSON.stringify(s.snapshot())))
func _init():
	var stop:=Map.sail(Map.PIER,Vector2(8,0))
	check(is_equal_approx(stop.x,Map.MARKER.x-Map.POST_GAP.x),"hull clears the post")
	check(Map.sail(stop,Vector2(.2,.2)).y>stop.y,"slide at post")
	check(Map.sail(Map.MARKER,Vector2.LEFT).x<Map.MARKER.x,"older boats can leave")
	check(Map.sail(Vector2(16.,-4.5),Vector2(2.,0.)).x>Map.MARKER.x,"pass behind beacon")
	for late in [false,true]:
		var s=Session.new()
		check(s.craft.boards().is_empty() and not s.aboard,"empty start")
		check(not s.knock() and s.echo==Session.Echo.QUIET,"no free lantern")
		for id in Map.POINTS:
			if id!="tideline": check(Map.safe(Map.POINTS[id],.28),"walk "+id)
		for id in ["wreck","shore","vines"]:
			s.pos=Map.POINTS[id]
			s.interact()
			check(s.craft.taken(id),id)
		check(s.knock() and s.echo==Session.Echo.HAND and not s.protected_now(),"cold lantern")
		check(not s.knock() and not s.answered,"no repeated knock")
		s.tick(5.)
		check(s.echo==Session.Echo.QUIET,"silence")
		s.twist()
		s.twist()
		if late:
			s.pos=Map.POINTS.cave
			s.wait_here()
			check(s.exposed(),"low")
			for i in range(-10,76):
				check(Map.safe(Vector2(i*.1,2.7),s.clock().tide_level()),"path %d"%i)
			s.pos=Map.POINTS.tideline
		else: s.pos=Map.POINTS.rack
		s.interact()
		s.pos=Map.POINTS.slip
		s.interact()
		check(s.preview and s.craft.count("wood")==4,"preview")
		s.interact()
		var copy=roundtrip(s)
		check(copy!=null and copy.craft.boards().size()==1,"one board")
		if copy==null: continue
		s=copy
		for i in 4: s.interact()
		check(s.craft.lit() and s.first_title,"light")
		s.pos=Map.POINTS.shore
		check(not s.knock(),"lantern out of reach")
		s.pos=Map.POINTS.slip
		check(s.knock() and s.echo==Session.Echo.OUT,"call at slip")
		s.tick(1.)
		check(not s.answered,"no reply from shore")
		s.interact()
		check(s.aboard,"board")
		for i in 110: s.move(Vector2.RIGHT,1./60.)
		copy=roundtrip(s)
		check(copy!=null and copy.visited and not copy.first_title,"marker")
		if copy==null: continue
		s=copy
		check(s.at_marker() and not s.answered,"arrival is not a reply")
		if late:
			check(s.knock() and s.echo==Session.Echo.REPLY,"ask at marker")
			s.tick(.70)
			check(not s.answered and not s.knock(),"wait for response")
			s.tick(.17)
			check(s.answered and s.craft.lit(),"heard response")
			s=roundtrip(s)
			check(s.answered and s.echo==Session.Echo.QUIET,"remember without replay")
			for i in 53: s.move(Vector2.LEFT,1./60.)
			check(s.knock() and s.echo==Session.Echo.HOME,"follow lights back")
		for i in 120: s.move(Vector2.LEFT,1./60.)
		s.interact()
		check(s.returned and not s.aboard and s.craft.taken("rack")!=late,"return")
		check(s.answered==late,"optional discovery")
		var prior=s.snapshot()
		prior.erase("answered")
		check(not Session.restore(prior).answered,"old voyage save")
		prior.answered=1
		check(Session.restore(prior)==null,"bad discovery type")
		for field in ["craft","version","pos","selected","aboard","boat"]:
			var bad=s.snapshot()
			bad.erase(field)
			check(Session.restore(bad)==null,"missing "+field)
		var corrupt=s.snapshot()
		corrupt.craft.cells.pop_back()
		check(Session.restore(corrupt)==null,"unsupported lamp")
		corrupt=s.snapshot()
		corrupt.pos=[16,0]
		check(Session.restore(corrupt)==null,"swimmer")
	var t=Session.new()
	var forged=t.snapshot()
	forged.answered=true
	check(Session.restore(forged)==null,"impossible answer")
	forged.visited=true
	check(Session.restore(forged)==null,"no lantern history")
	var legacy=t.snapshot()
	legacy.erase("robe")
	check(Session.restore(legacy).robe=="return_tide","v1 before wardrobe")
	legacy.robe="missing"
	check(Session.restore(legacy)==null,"reject unknown robe")
	t.robe="night_watch"
	check(roundtrip(t).robe=="night_watch","wardrobe roundtrip")
	t.pos=Map.POINTS.cave
	t.interact()
	check(t.clock().day()==2 and t.clock().minute()==420,"shelter")
	t.progress(600)
	check(t.exposed(),"next day")
	t.pos=Vector2(3.,2.7)
	t.progress(440)
	check(Map.safe(t.pos,t.clock().tide_level()),"retreat")
	print("strand: ",checks," checks, ",errors," failures")
	quit(1 if errors else 0)
