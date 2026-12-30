extends RefCounted
## One height field drives the mesh, shoreline, grounding, movement and low pass.
const Rules = preload("res://content/first_light.gd")
const Passage = preload("res://core/passage.gd")
const Skiff = preload("res://core/skiff.gd")
const SPAWN := Vector2(-8.1, 3.7)
const POINTS := {
	"wreck": Vector2(-3.9,3.25), "shore": Vector2(-1.25,2.85),
	"vines": Vector2(-7.9,.1), "rack": Vector2(-6.,-2.35),
	"cave": Vector2(-2.45,-4.5), "signal": Vector2(3.55,-4.75),
	"tideline": Vector2(6.,2.7), "slip": Vector2(9.,-2.2)
}
const PIER := Vector2(10.9,-2.2)
const MARKER := Vector2(17.5,-2.2)
# Half-extents of the raft plus clearance around the marker post.
const POST_GAP := Vector2(1.23,1.85)
const AREA := Rect2i(0,0,1,2)
const CELL := 1.36
const BANK := Vector2(7.5,2.15)
const DUNE := Vector2(.17,.13)
const ROCKS := [Vector3(-10.7,.6,1.2),Vector3(-8.5,-3.85,1.2),Vector3(-5.,-5.6,1.35),
	Vector3(-.15,-6.,1.1),Vector3(-2.5,-6.75,2.),Vector3(6.,-6.3,1.05),
	Vector3(7.4,.05,.57),Vector3(-.8,.1,.9),Vector3(-5.4,1.94,.6)]
static func ellipse(p: Vector2,x: float,z: float,w: float,h: float) -> float:
	return (1.-((p-Vector2(x,z))/Vector2(w,h)).length()) * minf(w,h)

static func shore(p: Vector2) -> float:
	var d := maxf(ellipse(p,-5.75,2.,7.6,4.5),ellipse(p,-4.,-2.3,6.5,5.4))
	d = maxf(d,ellipse(p,2.4,-4.1,7.8,3.))
	d = maxf(d,ellipse(p,7.55,-2.3,3.,4.1))
	d = maxf(d,ellipse(p,7.86,1.55,1.55,2.75))
	return d+.145*sin(p.x*2.+p.y)+.105*sin(p.y*2.8-p.x*.82)+.046*cos(p.y*6.+p.x*3.)

static func height(p: Vector2) -> float:
	if p.x>24.: return Passage.height(p)
	var d := shore(p)
	var dune := smoothstep(-.55,2.9,d)*smoothstep(-1.,4.2,-p.y)
	var h := minf(d*.35+.08,.46)+dune*.82
	h += (.046*sin(p.x*1.45+p.y)+.052*cos(p.y*1.2-p.x*.43))*smoothstep(.3,1.8,d)
	if p.x>=-1. and p.x<=7.8:
		var shelf := absf(p.y-2.7-.12*sin(p.x*1.9))
		h = maxf(h,Rules.EXPOSED_BELOW-maxf(shelf-.52,0.)*.65)
	return maxf(-2.,h)

static func safe(p: Vector2,tide: float) -> bool:
	if p.x>24.: return Passage.walkable(p)
	if p.y < -5.3 and absf(p.x+2.45)<2.4: return false
	for rock in ROCKS:
		if p.distance_squared_to(Vector2(rock.x,rock.y)) < rock.z*rock.z: return false
	var h := height(p)
	if p.x>1.6 and p.x<6.45 and p.y>1.4: return h>=tide
	return h>=maxf(.045,tide-.055)

static func ground(p: Vector2) -> Vector3:
	return Vector3(p.x,height(p),p.y)

# Conservative westbound course using only the four cardinal headings.
# Clear either lip of the post before heading west, then align with the pier.
static func home_distance(start:Vector2,large:=false)->float:
	var pier:=Skiff.WEST if large else PIER
	var gap:=Skiff.CLEARANCE if large else POST_GAP
	var lo:=MARKER-gap
	var hi:=MARKER+gap
	var across:=absf(start.y-pier.y)
	if start.x>lo.x and start.y>lo.y and start.y<hi.y:
		var north:=lo.y-.16
		var south:=hi.y+.16
		across=minf(absf(start.y-north)+absf(pier.y-north),absf(start.y-south)+absf(pier.y-south))
	return absf(start.x-pier.x)+across

static func sail(start:Vector2,step:Vector2,raised:=false,large:=false)->Vector2:
	var next:=start+step
	# Against the outflow only a full sail makes headway. Rowing home always works.
	var limit:=Skiff.EAST.x if large else Passage.BERTH.x
	next.x=clampf(next.x,Skiff.WEST.x if large else PIER.x,limit if raised else maxf(Passage.LIMIT,start.x))
	next.y=clampf(next.y,-5.,.8)
	# Slide down either face. A save made inside the old non-solid post can sail out.
	# Cast the bounds to the same precision as the position before comparing.
	# Otherwise a clamped hull can be on the inside by one rounding step next tick.
	var gap:=Skiff.CLEARANCE if large else POST_GAP
	var lo:=MARKER-gap
	var hi:=MARKER+gap
	if start.y>lo.y and start.y<hi.y:
		if start.x<=lo.x: next.x=minf(next.x,lo.x)
		if start.x>=hi.x: next.x=maxf(next.x,hi.x)
	if next.x>lo.x and next.x<hi.x:
		if start.y<=lo.y: next.y=minf(next.y,lo.y)
		if start.y>=hi.y: next.y=maxf(next.y,hi.y)
	return next
