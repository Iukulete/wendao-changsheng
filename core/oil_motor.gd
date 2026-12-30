extends RefCounted
## A removable backup engine from the island's retired weather station.
## Fuel is measured in gauge divisions. Only actual powered travel consumes oil.
enum Work { NONE, SALVAGE, CONNECT }
const CAPACITY:=12.
const BATCH:=3.
const DISTANCE_PER_MARK:=2.
const SPEED:=6.4
const WARNING:=3.
const PLATE:="东六泊巡标所    ·    乙三号杂油机"
var found:=-1
var fitted:=-1
var fuel:=0.
var batches:=0
var running:=false

func installed()->bool:
	return fitted>=0

func available(station:bool,dock:bool,drive:bool)->Work:
	if found<0 and station: return Work.SALVAGE
	if found>=0 and not installed() and dock and drive: return Work.CONNECT
	return Work.NONE

func apply(job:Work,now:int)->bool:
	if job==Work.SALVAGE and found<0:
		found=now
		fuel=CAPACITY
		return true
	if job==Work.CONNECT and found>=0 and not installed():
		fitted=now
		return true
	return false

func space()->bool:
	return installed() and CAPACITY-fuel>=BATCH-.00001

func refill()->bool:
	if not space(): return false
	fuel=minf(CAPACITY,fuel+BATCH)
	batches+=1
	return true

func reach()->float:
	return fuel*DISTANCE_PER_MARK

func burn(distance:float):
	running=distance>0. and installed() and fuel>0.
	if not running: return
	fuel=maxf(0.,fuel-distance/DISTANCE_PER_MARK)
	if fuel<.00001:
		fuel=0.
		running=false

func record()->Dictionary:
	return {"found":found,"fitted":fitted,"fuel":fuel,"batches":batches}

func restore(data,elapsed:int,seen:bool,drive_date:int,stove:bool)->bool:
	if not data is Dictionary: return false
	for key in ["found","fitted","fuel","batches"]:
		var v=data.get(key)
		if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(v): return false
		if key=="fuel":
			if v<0. or v>CAPACITY: return false
		elif key=="batches":
			if v<0 or v>100000000 or int(v)!=v: return false
		elif v< -1 or v>elapsed or int(v)!=v: return false
	if data.found<0:
		if data.fitted>=0 or data.fuel!=0.: return false
	elif not seen: return false
	elif data.fitted<0:
		if data.fuel!=CAPACITY: return false
	elif drive_date<0 or data.fitted<maxi(drive_date,int(data.found)): return false
	if data.batches>0 and (data.fitted<0 or not stove): return false
	found=int(data.found)
	fitted=int(data.fitted)
	fuel=float(data.fuel)
	batches=int(data.batches)
	running=false
	return true
