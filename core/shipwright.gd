extends RefCounted
## The camp follows island time. Meeting, agreeing and reporting are separate events.
const CAMP := Vector2(1.23,-3.76)
const STOVE := Vector2(.44,-3.32)
const START := 17*60
const END := 22*60+50
const REACH := 2.08
const ROW_SPEED := 3.2
const FAIR_WIND := 4.8
enum Stage { STRANGER, MET, PROMISED, GIFT }
var stage := Stage.STRANGER
var raised := false
var topic := ""

func present(minute:int) -> bool:
	return minute>=START and minute<END

func nearby(pos:Vector2,minute:int) -> bool:
	return present(minute) and pos.distance_to(CAMP)<REACH

func talking() -> bool:
	return not topic.is_empty()

func owns_sail() -> bool:
	return stage==Stage.GIFT

func start():
	topic="supper" if stage==Stage.STRANGER else "ask"
	if stage==Stage.STRANGER: stage=Stage.MET

func leave():
	topic=""

func options(reported:bool) -> Array:
	match topic:
		"supper": return ["tracks","leave"]
		"tracks": return ["ask","leave"]
		"ask":
			if owns_sail(): return ["lesson","memory","leave"]
			if reported: return ["report","rig","leave"]
			return ["promise" if stage==Stage.MET else "remind","rig","leave"]
		"report": return ["gift","leave"]
		"silk": return ["shoes","leave"]
		"shoes": return ["memory","leave"]
		"gift": return ["lesson","leave"]
		"rig","memory": return ["ask","leave"]
		"promise","remind": return ["rig","leave"]
		"lesson": return ["leave"]
	return []

func choose(slot:int,reported:bool) -> bool:
	var choices:=options(reported)
	if slot<0 or slot>=choices.size(): return false
	var next:String=choices[slot]
	if next=="leave":
		leave()
		return true
	if next=="promise": stage=Stage.PROMISED
	if next=="gift":
		if not reported or owns_sail(): return false
		stage=Stage.GIFT
	topic=next
	return true

func toggle(aboard:bool) -> bool:
	if not aboard or not owns_sail(): return false
	raised=not raised
	return true

func record() -> Dictionary:
	return {"stage":int(stage),"raised":raised}

func restore(data:Variant,aboard:bool,reported:bool,elapsed:int) -> bool:
	if not data is Dictionary or not data.get("raised") is bool: return false
	var value=data.get("stage")
	if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(value): return false
	if value<Stage.STRANGER or value>Stage.GIFT or value!=int(value): return false
	if value==Stage.GIFT and not reported: return false
	if data.raised and (value!=Stage.GIFT or not aboard): return false
	if value!=Stage.STRANGER and elapsed<START-7*60: return false
	stage=int(value) as Stage
	raised=data.raised
	leave()
	return true
