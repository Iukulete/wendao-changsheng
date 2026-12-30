extends RefCounted
const Life=preload("res://core/quay_life.gd")
const GOLD:=Color("f6cd8e")
const SEA:=Color("b8f8dd")
const PAPER:=Color("fff5d4")
const INK:=Color("0e2029e6")

static func draw(h,s):
	var now:int=s.clock().minute()
	var m:float=now+s.seconds
	var local:Vector2=s.pos-Life.Route.PIER
	var focus:int=s.local_person()
	var text:String=Life.SLOTS[Life.shift(m)]+"      Y   等到下一时段"
	h.txt(Vector2(54,146),text,17,GOLD,0,true)
	if s.life.carrying():
		h.txt(Vector2(54,177),"鱼汤    ·    十九时前交给扛箱子的石满仓",17,SEA,0,true)
	var cast=h.game.world.passage_view.neighbors
	var call:=-1
	var round_id:=floori(s.clock().elapsed()/7.)
	if s.clock().elapsed()%7<4 and h.remaining<=0.:
		for i in Life.NAMES.size():
			var k:=(i+round_id)%Life.NAMES.size()
			if k==focus or not Life.present(k,m): continue
			if local.distance_to(s.life.location(k,m))<5.5:
				call=k
				break
	for id in Life.NAMES.size():
		if not Life.present(id,m): continue
		var delivery:bool=s.life.carrying() and id==Life.PORTER
		if id!=focus and id!=call and not delivery: continue
		var anchor:Vector2=h.game.world.cam.unproject_position(cast.people[id].global_position+Vector3.UP*1.26)-Vector2(h.left,h.top)
		if not Rect2(64,190,1310,454).has_point(anchor): continue
		if id==focus or delivery:
			h.diamond(anchor,4.7,GOLD)
			h.txt(anchor-Vector2(0,13),Life.NAMES[id]+"  ·  "+Life.JOBS[id],17,PAPER,1,true)
		elif id==call:
			var phrase:String=Life.CALLS[id][round_id%3]
			var w:float=h.FONT.get_string_size(phrase,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+30.
			var x:=clampf(anchor.x,40.+w*.5,1400.-w*.5)
			h.panel(Vector2(x-w*.5,anchor.y-38),Vector2(w,38),INK)
			h.txt(Vector2(x,anchor.y-12),phrase,17,PAPER,1)
			h.diamond(anchor,3.7,GOLD)
	if focus>=0:
		h.panel(Vector2(502,695),Vector2(436,46),INK)
		h.txt(Vector2(720,725),"R    "+s.life.action(focus,now),19,SEA,1)
