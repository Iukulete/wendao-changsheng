extends RefCounted
## Coordinates are continuous from the copper marker to the port. Rectangles
## describe navigable *centres*, with room already allowed for the skiff.
const Plan=preload("res://core/port_plan.gd")
const Skiff=preload("res://core/skiff.gd")
const Rules=preload("res://content/first_light.gd")
const MOUTH:=21.
const EDGE:=.8
const MIN_Z:=5.25
const MAX_Z:=13.75
const INNER:=Rect2(29.,6.,5.5,2.8)
const OUTER:=Rect2(41.,10.2,5.5,2.8)
const PIER:=Vector2(62.,7.)
const BERTH:=Vector2(55.,9.)
const LAND:=PIER+Vector2(-3.34,2.)
const BELL:=PIER+Vector2(2.7,2.87)
const MARKET:=PIER+Vector2(7.36,.35)
const TEA:=PIER+Vector2(2.18,-6.44)
const HEIGHT:=.49
const ROUTE:=[Vector2(22.6,0.),Vector2(22.6,7.4),Vector2(28.,7.4),Vector2(35.4,7.4),
	Vector2(39.6,11.6),Vector2(47.6,11.6),BERTH]
var first:=-1
var moored:=false
var answered:=false
var west:=false

static func at_sea(p:Vector2)->bool:
	return p.y>EDGE+.0001

static func dock(p:Vector2)->bool:
	return p.distance_to(BERTH)<1.42

static func port_walk(p:Vector2)->bool:
	var q:=p-PIER
	return q.x>=-3.74 and Plan.valid(q) and p.distance_to(BELL)>.49

## A quay apprentice shuttles between the spare spars and the workshop.
## The same time function drives the sprite, prompts and fast-forward.
static func keeper(minute:float)->Vector2:
	var phase:=fposmod(minute,36.)
	var reach:=smoothstep(8.,13.,phase)-smoothstep(25.,30.,phase)
	return PIER+Vector2(5.15+2.44*reach,.21+.17*sin(PI*reach))

static func port_site(p:Vector2,minute:float)->String:
	if p.distance_to(LAND)<1.19: return "port_dock"
	if p.distance_to(BELL)<1.49: return "bell"
	if minute>=360. and minute<1200. and p.distance_to(keeper(minute))<1.27: return "apprentice"
	if p.distance_to(MARKET)<1.57: return "market"
	if p.distance_to(TEA)<1.59: return "tea"
	return ""

static func inside(p:Vector2)->bool:
	if p.x<MOUTH or p.x>BERTH.x or p.y<EDGE or p.y>MAX_Z: return false
	if p.y<MIN_Z: return p.x<=Skiff.EAST.x
	for gate:Rect2 in [INNER,OUTER]:
		if p.x>gate.position.x and p.x<gate.end.x:
			return p.y>=gate.position.y and p.y<=gate.end.y
	return true

static func current(p:Vector2,tide:float)->float:
	var strength:=smoothstep(34.5,36.,p.x)*(1.-smoothstep(39.5,41.,p.x))
	return strength*clampf(tide/Rules.TIDE_AMPLITUDE,-1.,1.)*.36

static func advance(p:Vector2,step:Vector2,tide:float)->Vector2:
	# Cast against both faces even when an entire reef fits in one step.
	var x:=clampf(p.x+step.x,MOUTH,BERTH.x if p.y>=MIN_Z else Skiff.EAST.x)
	for gate:Rect2 in [INNER,OUTER]:
		if p.y>=gate.position.y and p.y<=gate.end.y: continue
		if p.x<=gate.position.x: x=minf(x,gate.position.x)
		if p.x>=gate.end.x: x=maxf(x,gate.end.x)
	var z:=clampf(p.y+step.y+current(p,tide)*absf(x-p.x),EDGE if x<=Skiff.EAST.x else MIN_Z,MAX_Z)
	for gate:Rect2 in [INNER,OUTER]:
		if x>gate.position.x and x<gate.end.x:
			z=clampf(z,gate.position.y,gate.end.y)
	return Vector2(x,z)

func travel(origin:Vector2,now:Vector2,elapsed:int)->String:
	if at_sea(now) and not at_sea(origin):
		west=false
		return "出湾了。看北面那对青灯，帆尖对准灯缝。"
	if not at_sea(now):
		west=false
		return "又见到无名岛的铜标了。" if at_sea(origin) else ""
	if maxf(now.x,origin.x)>Skiff.EAST.x and absf(now.x-origin.x)>.0001: west=now.x<origin.x
	if first<0 and now.x>OUTER.end.x:
		first=elapsed
		return "过了外礁。雾里有锤子敲铁的声音。"
	if origin.x<=INNER.end.x and now.x>INNER.end.x:
		return "横流！往南压舵，找第二对灯。"
	if origin.x>=OUTER.position.x and now.x<OUTER.position.x:
		return "往北收，找内礁的灯。"
	return ""

func waypoint(p:Vector2)->Vector2:
	if west:
		if p.x>40.: return ROUTE[4] if absf(p.y-11.6)<1.35 else Vector2(p.x,11.6)
		if p.x>35.: return ROUTE[3]
		if p.x>28.: return ROUTE[2] if absf(p.y-7.4)<1.35 else Vector2(p.x,7.4)
		if p.x>Skiff.EAST.x: return ROUTE[1]
		return ROUTE[0]
	if p.y<MIN_Z: return Vector2(p.x,7.4)
	if p.x<28.: return ROUTE[2]
	if p.x<35.: return ROUTE[3] if absf(p.y-7.4)<1.35 else Vector2(p.x,7.4)
	if p.x<40.: return ROUTE[4]
	if p.x<47.: return ROUTE[5] if absf(p.y-11.6)<1.35 else Vector2(p.x,11.6)
	return BERTH

func sailing_hint(p:Vector2)->String:
	if west:
		if p.x>=41.: return "西返    ·    对准南侧外礁灯"
		if p.x>=34.5: return "向北收舵    ·    转入内礁灯之间"
		if p.x>24.25: return "穿过内礁向西划    ·    寻找两根红桩"
		return "W    沿红桩往北回浅湾"
	if p.y<MIN_Z: return "S    沿红桩向南    ·    出湾后转东"
	if p.x<34.5: return "先过北侧青灯    ·    从双灯之间向东穿过"
	if p.x<46.5: return "转往南侧双灯    ·    向东过外礁"
	return "听潮港    ·    往东靠近木栈桥"

static func home_distance(p:Vector2)->float:
	var total:=0.
	for i in range(ROUTE.size()-2,0,-1):
		var stop:Vector2=ROUTE[i]
		if stop.x>=p.x: continue
		var d:Vector2=(p-stop).abs()
		total+=d.x+d.y
		p=stop
	return total+absf(p.y-EDGE)

func record()->Dictionary:
	return {"first":first,"moored":moored,"answered":answered,"west":west}

func restore(data:Variant,elapsed:int,complete:bool,boat:Vector2)->bool:
	if not data is Dictionary: return false
	for key in ["moored","answered","west"]:
		if not data.get(key) is bool: return false
	var at=data.get("first")
	if not (at is float or at is int) or not is_finite(at) or at!=floorf(at) or at< -1 or at>elapsed: return false
	if (at>=0 or at_sea(boat)) and not complete: return false
	if at<0 and (data.moored or boat.x>OUTER.end.x): return false
	if data.answered and not data.moored: return false
	if data.west and not at_sea(boat): return false
	if at_sea(boat) and not inside(boat): return false
	first=int(at)
	moored=data.moored
	answered=data.answered
	west=data.west
	return true
