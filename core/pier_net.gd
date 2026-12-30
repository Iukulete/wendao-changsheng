extends RefCounted
## One woven trap, shared with the automatic catch on the side deck.
const Timeline=preload("res://core/timeline.gd")
const Tide=preload("res://core/whale_tide.gd")
const DAY=1440
const SOAK=30
const EVENT="pier_net/close"
var placed:=-1
var fish:=-1

func out()->bool:
	return placed>=0

func ready()->bool:
	return fish>=0

static func closing(start:int)->int:
	# The day starts at 07:00. Leave half an hour for the basket to settle.
	var earliest:=start+SOAK
	return earliest+posmod(Tide.STRAND-earliest,DAY)

func due()->int:
	return closing(placed) if out() else -1

func lower(timeline)->bool:
	if out(): return false
	var now:int=timeline.minute()
	if not timeline.schedule(closing(now),Timeline.Phase.PRODUCTION,EVENT): return false
	placed=now
	return true

func close(at:int,bloom:bool)->bool:
	if not out() or ready() or at!=due(): return false
	fish=int(bloom)
	return true

func lift(timeline,home)->bool:
	if not out(): return false
	if ready():
		if home.load_count()>=home.CAPACITY: return false
		home.fish[fish]+=1
	elif not timeline.cancel(EVENT): return false
	fish=-1
	placed=-1
	return true

func record()->Dictionary:
	return {"placed":placed,"fish":fish}

func restore(data:Variant,timeline,winch:int,learned:bool,whale)->bool:
	if not data is Dictionary: return false
	var now:int=timeline.minute()
	for key in ["placed","fish"]:
		var value=data.get(key)
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(value) or value!=int(value) or value< -1 or value>now: return false
	var start:=int(data.placed)
	var kind:=int(data.fish)
	if start==-1: return kind==-1
	if not learned or winch<0 or start<winch or kind>1: return false
	var end:=closing(start)
	if end>now:
		if kind!=-1 or not timeline.schedule(end,Timeline.Phase.PRODUCTION,EVENT): return false
	elif kind<0: return false
	elif kind==1 and (whale.first<0 or whale.first>end or whale.phase(end)!=Tide.STRAND): return false
	placed=start
	fish=kind
	return true
