extends RefCounted
## A single spring. Its harvest renews at 07:00, never at midnight.
const BERTH := Vector2(26.,-3.)
const LAND := Vector2(27.65,-3.)
const WELL := Vector2(29.85,-3.84)
const EDGE := Vector2(32.,-3.)
const LEDGE := Vector2(35.95,-3.)
const SITES := {"dock":LAND,"dew":WELL,"step":EDGE}
const LIMIT := 19.4
const RADIUS := 4.65
const FLIGHT := .74
var landed := false
var awakened := false
var planted := false
var thread := false
var told := false
var harvest := -1
var choosing := false
var looking := false
var leap := 0.
var launch := Vector2.ZERO

static func height(p:Vector2)->float:
	var d:=1.-((p-Vector2(29.83,-3.37))/Vector2(3.22,3.03)).length()
	var cliff:=1.-((p-LEDGE)/Vector2(1.57,1.78)).length()
	var grain:=sin(p.x*4.+p.y)*.042+sin(p.y*6.8-p.x)*.023
	var slab:=smoothstep(-.35,.22,d+grain)*1.32-.78
	var ledge:=smoothstep(-.55,.36,cliff+grain)*2.41-1.23
	return maxf(slab,ledge)+grain*.48

static func walkable(p:Vector2)->bool:
	if p.x>34.: return p.distance_to(LEDGE)<.99 and height(p)>.78
	if p.y< -4.69 or p.distance_to(WELL)<.73: return false
	return height(p)>.37

static func nearest(p:Vector2,read:bool)->String:
	if p.x>34.: return "back" if read else "silk"
	var best:=1.48
	var found:=""
	for site in SITES:
		var d:=p.distance_to(SITES[site])
		if d<best:
			best=d
			found=site
	return found

func ready(cycle:int)->bool:
	return harvest<cycle and not (awakened and planted)

func blooms(cycle:int)->bool:
	return planted and not awakened and harvest<cycle

func take(slot:int,cycle:int)->bool:
	if not choosing or not ready(cycle): return false
	if slot==1 and not awakened: awakened=true
	elif slot==2 and not planted: planted=true
	else: return false
	harvest=cycle
	choosing=false
	return true

func record()->Dictionary:
	return {"landed":landed,"heart":awakened,"lotus":planted,"thread":thread,"told":told,"harvest":harvest}

func restore(data:Variant,cycle:int,has_sail:bool)->bool:
	if not data is Dictionary: return false
	for k in ["landed","heart","lotus","thread","told"]:
		if not data.get(k) is bool: return false
	var value=data.get("harvest")
	if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(value): return false
	if value< -1 or value>cycle or value!=int(value): return false
	if data.landed and not has_sail: return false
	if data.thread and not data.heart or data.told and not data.thread: return false
	var picks:=int(data.heart)+int(data.lotus)
	if picks==0 and value!=-1 or picks>0 and (not data.landed or value<picks-1): return false
	landed=data.landed
	awakened=data.heart
	planted=data.lotus
	thread=data.thread
	told=data.told
	harvest=int(value)
	return true
