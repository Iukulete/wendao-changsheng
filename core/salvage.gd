extends RefCounted
## One surviving assembly. The bearing moves from the rack to the winch.
## Only secured fittings and cargo persist. The hook can always be cast again.
enum Stage { BURIED, BEARING, WINCH, CARGO, DRIVE }
enum Work { NONE, TAKE, FIT, CAST, MOUNT, CLUTCH }
const PLATE := "东海联合重工   ·   末元纪六八七年   ·   甲七号"
const MOORING := Vector2(14.35,-2.2)
const REACH := 1.42
const BREAKOUT := .33
const WARNING := .74
const PEDAL := 4.4
var dates:Array[int]=[]
var stage:Stage:
	get: return dates.size() as Stage
var engaged := false
var ledger := false
var hauling := false
var winding := false
var fast := false
var lift := 0.
var tension := 0.
var slip := 0.

func busy()->bool:
	return ledger or hauling

func available(at_rack:bool,at_slip:bool,afloat:bool,boat:Vector2)->Work:
	match stage:
		Stage.BURIED:
			if at_rack: return Work.TAKE
		Stage.BEARING:
			if at_slip: return Work.FIT
		Stage.WINCH:
			if afloat and boat.distance_to(MOORING)<=REACH: return Work.CAST
		Stage.CARGO:
			if at_slip: return Work.MOUNT
		Stage.DRIVE:
			if afloat: return Work.CLUTCH
	return Work.NONE

func apply(job:Work,elapsed:int)->bool:
	if not ledger or hauling: return false
	match job:
		Work.TAKE:
			if stage!=Stage.BURIED: return false
			dates.append(elapsed)
		Work.FIT:
			if stage!=Stage.BEARING: return false
			dates.append(elapsed)
		Work.CAST:
			if stage!=Stage.WINCH: return false
			hauling=true
		Work.MOUNT:
			if stage!=Stage.CARGO: return false
			dates.append(elapsed)
			engaged=true
		Work.CLUTCH:
			if stage!=Stage.DRIVE: return false
			engaged=not engaged
		_: return false
	ledger=false
	return true

func stow():
	ledger=false
	hauling=false
	winding=false
	fast=false
	lift=0.
	tension=0.
	slip=0.

func shift()->bool:
	if not hauling or winding or slip>0.: return false
	fast=not fast
	return true

func jammed()->bool:
	return fast and lift<BREAKOUT

func advance(delta:float,elapsed:int)->bool:
	if not hauling: return false
	# Short substeps keep the catch and overload consistent across frame rates.
	while delta>0.:
		var dt:=minf(delta,1./120.)
		delta-=dt
		if slip>0. or not winding:
			slip=maxf(0.,slip-dt)
			tension=maxf(0.,tension-dt*1.14)
			continue
		tension+=dt*(1.08 if jammed() else (.62 if fast else .44))
		if tension>=1.:
			lift=maxf(BREAKOUT if lift>=BREAKOUT else 0.,lift-.13)
			tension=1.
			slip=.78
			winding=false
			continue
		if not jammed(): lift+=dt*(.36 if fast else .17)
		if lift>=1.:
			stow()
			dates.append(elapsed)
			return true
	return false

func record()->Dictionary:
	return {"stage":stage,"dates":dates.duplicate(),"engaged":engaged}

func restore(data,ever:bool,elapsed:int)->bool:
	if not data is Dictionary or not data.get("engaged") is bool: return false
	var n=data.get("stage")
	if typeof(n) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(n) or n<0 or n>Stage.DRIVE or int(n)!=n: return false
	if (n>=Stage.WINCH and not ever) or (data.engaged and n!=Stage.DRIVE): return false
	if not data.get("dates") is Array or data.dates.size()!=n: return false
	var marks:Array[int]=[]
	for stamp in data.dates:
		if typeof(stamp) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(stamp) or stamp<0 or stamp>elapsed or int(stamp)!=stamp: return false
		if not marks.is_empty() and stamp<marks.back(): return false
		marks.append(int(stamp))
	stow()
	dates=marks
	engaged=data.engaged
	return true
