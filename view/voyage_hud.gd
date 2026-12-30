extends RefCounted
const Route=preload("res://core/fairway.gd")
const IVORY:=Color("fff1ca")
const JADE:=Color("9cffe3")
const GOLD:=Color("ffc37b")
const INK:=Color("0c1d29c8")

static func guide(h,s):
	if s.in_port():
		var point:=Route.BELL
		var label:="潮钟"
		if s.route.answered:
			point=Route.LAND
			label="回燕舟"
		var world:=Vector3(point.x,2.92 if not s.route.answered else 1.53,point.y)
		var anchor:Vector2=h.game.world.cam.unproject_position(world)-Vector2(h.left,h.top)
		if Rect2(105,183,1230,490).has_point(anchor):
			h.diamond(anchor,6.,GOLD)
			h.txt(anchor+Vector2(0,-17),label,17,IVORY,1,true)
		return
	if not s.aboard or not s.skiff.complete() or s.port_dock(): return
	var air:bool=s.at_sea()
	if not air and s.boat.x<20.9:
		h.txt(Vector2(54,135),"听潮港    ·    绕过铜标，沿回潮台西岸南下",17,JADE,0,true)
		return
	var target:Vector2=s.route.waypoint(s.boat) if air else Vector2(22.6,7.4)
	var dir:Vector2=(target-s.boat).normalized()
	var hue:=GOLD if s.route.west else JADE
	var hub:=Vector2(80,167)
	h.draw_circle(hub,26.,INK)
	h.draw_arc(hub,22.,0.,TAU,42,Color("dbbc806c"),1.5,true)
	var arrow:=hub+dir*18.
	for edge in [-1.,1.]:
		h.bar(arrow,hub-dir*9.+dir.orthogonal()*edge*6.,hue,2.)
	h.diamond(hub,3.,hue)
	var label:String=s.route.sailing_hint(s.boat) if air else "S    沿两根红桩向南出湾"
	h.txt(hub+Vector2(38,7),label,18,IVORY,0,true)
	var flow:=Route.current(s.boat,s.clock().tide_level())
	if absf(flow)>.05: h.txt(hub+Vector2(38,34),"横流向南" if flow>0. else "横流向北",16,GOLD,0,true)

static func notes(s)->String:
	if s.in_port():
		if s.route.answered: return "潮钟已响。回到西边的栈桥可以登船。"
		return "等潮退到铜轨下面，试着叩响码头的钟。"
	if s.at_sea(): return s.route.sailing_hint(s.boat)
	if s.route.answered: return "听潮港的木牌上，下一站叫砚汀。"
	if s.route.moored: return "听潮港有座潮钟。退潮时再去看看。"
	if s.route.first>=0: return "外礁以东有座修船的港口。"
	return "过铜标，沿回潮台西侧红桩往南驶。"
