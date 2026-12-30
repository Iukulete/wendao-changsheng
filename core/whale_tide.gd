extends RefCounted
## Local passage. Only the first dawn on the raft frames the animal.
## Subsequent blooms derive from island time, even on days spent ashore.
const PERIOD:=3*1440
const STRAND:=180
const DURATION:=22.
var first:=-1
var taken:=-1
var charge:=0
var playing:=false
var age:=0.
var steady:=false

func day_start(elapsed:int,afloat:bool)->bool:
	charge=0
	if first<0 and afloat:
		first=elapsed
		playing=true
		age=0.
		return true
	return false

func advance(dt:float):
	if not playing: return
	age=minf(DURATION,age+dt)
	if age>=DURATION: playing=false

func latest(elapsed:int)->int:
	if first<0: return -1
	return elapsed-(elapsed-first)%PERIOD

func phase(elapsed:int)->int:
	if first<0: return -1
	return elapsed-latest(elapsed)

func available(elapsed:int)->bool:
	return not playing and first>=0 and phase(elapsed)<1440 and latest(elapsed)!=taken

func nursery(elapsed:int)->bool:
	return available(elapsed) and phase(elapsed)>=STRAND

func patch(elapsed:int)->Vector2:
	var k:=clampf(phase(elapsed)/float(STRAND),0.,1.)
	return Vector2(15.46-3.82*k,-2.16+.61*sin(k*TAU))

func gather(elapsed:int,boat:Vector2,rowing:bool,shore:bool)->bool:
	if not available(elapsed): return false
	if nursery(elapsed):
		if not shore: return false
		charge=20
	else:
		if not rowing or boat.distance_to(patch(elapsed))>1.18: return false
		charge=45
	taken=latest(elapsed)
	return true

func record()->Dictionary:
	return {"first":first,"taken":taken,"charge":charge,"steady":steady}

func restore(d:Variant,elapsed:int,lit_before:bool)->bool:
	if not d is Dictionary or not d.get("steady") is bool: return false
	for k in ["first","taken","charge"]:
		var v=d.get(k)
		if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(v) or v!=int(v) or v< -1 or v>elapsed: return false
	if d.charge<0 or d.charge>45: return false
	if d.first!=-1 and (not lit_before or d.first<1440 or int(d.first)%1440!=0): return false
	if d.taken!=-1 and (d.first<0 or d.taken<d.first or int(d.taken-d.first)%PERIOD!=0): return false
	if d.charge>0 and (d.taken<0 or elapsed-d.taken>=1440): return false
	first=int(d.first)
	taken=int(d.taken)
	charge=int(d.charge)
	steady=d.steady
	return true
