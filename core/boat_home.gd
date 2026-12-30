extends RefCounted
## Fold-out fishing platform. Stowing preserves the layout, provisions and keepsakes.
const Map=preload("res://core/strand.gd")
const Wright=preload("res://core/shipwright.gd")
const RACK:=Vector2(29.86,-1.18)
const CAPACITY:=3
const FISH:=["银鲫","灯鳞鱼"]
const WARMTH:=[30,60]
const WINDOW:=1.18
var kit:=false
var built:=false
var anchored:=false
var aft:=false
var invited:=false
var warmth:=0
var fish:=[0,0]
# These states are deliberately not persisted. Loading at anchor always returns to the deck.
var screen:=""
var proposed:=false
var dish:=0
var age:=0.
var bite:=0.
var special:=false
var first_guest:=false
var rng:=RandomNumberGenerator.new()

func load_count()->int:
	return fish[0]+fish[1]

func frozen()->bool:
	return screen!="" and screen!="line"

func wing(boat:Vector2)->float:
	# Deploy away from the post or the nearest landing. Nothing projects while rowing.
	if boat.x<=Map.PIER.x+2.7: return 1.
	if boat.x>=Map.Passage.BERTH.x-2.7: return -1.
	return -1. if boat.x<Map.MARKER.x else 1.

func fishing_ground(boat:Vector2)->bool:
	return boat.distance_to(Map.MARKER)<=3.65

func preview():
	proposed=aft
	screen="layout"

func accept():
	if screen!="layout": return
	built=true
	anchored=true
	aft=proposed
	screen=""

func cancel():
	screen=""

func cast(boat:Vector2,bloom:=false)->bool:
	if not anchored or screen!="" or load_count()>=CAPACITY: return false
	age=0.
	bite=rng.randf_range(1.65,3.25)
	special=fishing_ground(boat) or bloom
	screen="line"
	return true

func hooked()->bool:
	return screen=="line" and age>=bite and age<bite+WINDOW

func animate(dt:float)->String:
	if screen!="line": return ""
	age+=dt
	if age<bite+WINDOW: return ""
	cancel()
	return "鱼拖着水花跑了。下次见漂没入水中就收线。"

func haul()->String:
	if screen!="line": return ""
	var landed:=hooked()
	cancel()
	if not landed: return "浮漂只是晃了晃。再等等它没入水中。"
	var kind:=int(special)
	fish[kind]+=1
	return "钓到一尾"+FISH[kind]+"    ·    鱼篓  %d / %d"%[load_count(),CAPACITY]

func menu()->bool:
	if not anchored or screen!="" or load_count()==0: return false
	dish=0 if fish[0]>0 else 1
	screen="cook"
	return true

func can_host(boat:Vector2,minute:int,berth:=Map.PIER)->bool:
	return anchored and boat.distance_to(berth)<1.45 and minute>=Wright.START and minute<Wright.END

func serve(guest:bool,boat:Vector2,minute:int,berth:=Map.PIER)->bool:
	if screen!="cook" or fish[dish]<1 or (guest and not can_host(boat,minute,berth)): return false
	fish[dish]-=1
	warmth=maxi(warmth,WARMTH[dish])
	first_guest=guest and not invited
	if guest: invited=true
	screen="supper" if guest else "alone"
	return true

func dawn(on_deck:=true)->String:
	warmth=0
	if not on_deck or not invited or not anchored: return ""
	if load_count()>=CAPACITY: return "鱼篓满了。笼里的小鱼放回了海里。"
	fish[0]+=1
	return "天亮了。邵伯教你编的鱼笼里，多了一尾银鲫。"

func record()->Dictionary:
	return {"kit":kit,"built":built,"anchored":anchored,"aft":aft,"invited":invited,
		"fish":fish.duplicate(),"warmth":warmth}

func restore(data:Variant,landed:bool,aboard:bool,raised:bool)->bool:
	if not data is Dictionary or not data.get("fish") is Array or data.fish.size()!=2: return false
	for key in ["kit","built","anchored","aft","invited"]:
		if not data.get(key) is bool: return false
	for value in [data.fish[0],data.fish[1],data.get("warmth")]:
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(value): return false
		if value<0 or value>60 or int(value)!=value: return false
	if data.fish[0]+data.fish[1]>CAPACITY: return false
	if data.kit and not landed: return false
	if data.built and not data.kit: return false
	if not data.built and (data.anchored or data.aft or data.invited or data.warmth>0 or data.fish[0]+data.fish[1]>0): return false
	if data.anchored and (not aboard or raised): return false
	kit=data.kit
	built=data.built
	anchored=data.anchored
	aft=data.aft
	invited=data.invited
	warmth=int(data.warmth)
	fish=[int(data.fish[0]),int(data.fish[1])]
	return true
