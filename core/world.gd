extends RefCounted
## Deterministic simulation. No frame input, scene paths or persistence I/O here.
const Plan = preload("res://core/port_plan.gd")
const Errand = preload("res://core/errand.gd")
const VERSION := 1
var pos := Vector2(-4.85, 2.0)
var facing := 1
var night := false
var errand: Errand
var distance := 0.0

func _init(story):
	errand = Errand.new(story)

func step(axis: Vector2, dt: float, sprint: bool) -> bool:
	var old := pos
	if axis.length_squared() > 0.0001:
		pos = Plan.slide(pos, axis.limit_length() * clampf(dt, 0, 0.1) * (5.2 if sprint else 3.25))
	if pos.is_equal_approx(old):
		return false
	distance += old.distance_to(pos)
	facing = (1 if axis.x > 0 else 3) if absf(axis.x) > absf(axis.y) else (0 if axis.y > 0 else 2)
	return true

func focus() -> String:
	var id := errand.target()
	if not id.is_empty() and pos.distance_to(Plan.MARKS[id]) <= 1.65:
		return id
	return ""

func interact() -> String:
	var result := errand.visit(focus())
	if not result.is_empty() and errand.complete() and errand.story.NIGHT_ON_COMPLETION:
		night = true
	return result

func snapshot() -> Dictionary:
	return {"quest":errand.story.ID, "version":VERSION, "x":pos.x, "z":pos.y, "face":facing, "stage":errand.stage, "night":night}

func restore(d: Dictionary) -> bool:
	if d.get("quest") != errand.story.ID: return false
	if d.get("version") != VERSION or not d.get("night") is bool:
		return false
	for k in ["x","z","face","stage"]:
		if not typeof(d.get(k)) in [TYPE_INT,TYPE_FLOAT] or not is_finite(d[k]):
			return false
	if int(d.face) != d.face or d.face < 0 or d.face > 3: return false
	if int(d.stage) != d.stage or d.stage < 0 or d.stage > errand.story.STEPS.size(): return false
	var next := Vector2(d.x,d.z)
	if not Plan.valid(next): return false
	pos = next
	facing = int(d.face)
	errand.stage = int(d.stage)
	night = d.night
	distance = 0.0
	return true
