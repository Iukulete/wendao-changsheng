extends RefCounted
## The retrofit is a permanent hull around the original two boards. Salvaged
## fittings belong to this hull only, never to the fungible crafting inventory.
const Wright=preload("res://core/shipwright.gd")
const WEST:=Vector2(12.68,-2.2)
const EAST:=Vector2(24.25,-3.)
const CLEARANCE:=Vector2(3.02,1.73)
const SITES:=[Vector2(-3.9,3.25),Wright.CAMP,Vector2(3.55,-4.75)]
const PLACE:=["南滩沉船","北坡船棚","退役浮标"]
const STOCK:=["旧龙骨","阴干杉板","青铜舵箍"]
const STEP:=["接龙骨","合舷板","安舵下水"]
const PAINT:=["石青","朱砂"]
const ALL:=7
var salvaged:=0
var stage:=0
var paint:=0
var open:=false

func has(i:int)->bool:
	return bool(salvaged & (1<<i))

func complete()->bool:
	return stage==3

func fitting()->bool:
	return stage==1 or stage==2

func next_site()->String:
	for i in 3:
		if not has(i): return PLACE[i]+"取"+STOCK[i]
	return "到下水口改船"

func nearby(p:Vector2)->int:
	for i in 3:
		if not has(i) and p.distance_to(SITES[i])<2.05: return i
	return -1

func record()->Dictionary:
	return {"salvaged":salvaged,"stage":stage,"paint":paint}

func restore(data:Variant,landed:bool,lit:bool,ashore:bool)->bool:
	if not data is Dictionary: return false
	for key in ["salvaged","stage","paint"]:
		var value=data.get(key)
		if not (value is int or value is float) or not is_finite(value) or value!=floorf(value): return false
		if value<0 or value>ALL or (value>0 and not landed): return false
	if data.stage>3 or data.paint>1: return false
	if data.stage>0 and (data.salvaged!=ALL or not lit): return false
	if data.stage>0 and data.stage<3 and not ashore: return false
	salvaged=int(data.salvaged)
	stage=int(data.stage)
	paint=int(data.paint)
	return true
