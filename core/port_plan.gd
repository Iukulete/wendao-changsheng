extends RefCounted
## Logical coordinates are metres in XZ. Surface data is shared with the mesh builder.
const DECK := Rect2(-12.0, 0.0, 8.0, 5.0)
const BRIDGE := Rect2(-4.0, 1.0, 3.0, 2.0)
const PIER := Rect2(-1.0, -2.0, 12.0, 5.5)
const STEPS := Rect2(1.0, -4.5, 3.5, 2.5)
const TERRACE := Rect2(-1.0, -8.5, 12.0, 4.0)
const YARD_HEIGHT := 1.35
const RISERS := 9
const MARKS := {
	"fish": Vector2(7.4, -0.45),
	"tea": Vector2(1.9, -7.2),
	"lamp": Vector2(-7.7, 1.1),
}
const SOLID := [
	Rect2(5.8, -2.0, 3.2, 1.65), Rect2(-1, -8.5, 5.25, 1.36),
	Rect2(6.5, -8.5, 2.9, 1.8), Rect2(-12, 0, 3.3, 3.2),
	Rect2(-8, 0.75, 0.6, 0.65), Rect2(-6.1, 0.15, 1.05, 0.64),
	Rect2(9.3, -2, 1.7, 1.4)
]
const RADIUS := 0.24

static func ground(p: Vector2) -> float:
	return clampf((-p.y - 2.0) / STEPS.size.y, 0.0, 1.0) * YARD_HEIGHT

static func _floor_at(p: Vector2) -> bool:
	return PIER.has_point(p) or DECK.has_point(p) or BRIDGE.has_point(p) or STEPS.has_point(p) or TERRACE.has_point(p)

static func valid(p: Vector2) -> bool:
	for block in SOLID:
		if block.grow(RADIUS).has_point(p):
			return false
	for dir in [Vector2(-1,-1), Vector2(1,-1), Vector2(-1,1), Vector2(1,1)]:
		if not _floor_at(p + dir * RADIUS):
			return false
	return true

static func slide(p: Vector2, delta: Vector2) -> Vector2:
	var count := maxi(1, ceili(delta.length() / 0.1))
	var step := delta / count
	for i in count:
		if valid(p + Vector2(step.x,0)):
			p.x += step.x
		if valid(p + Vector2(0,step.y)):
			p.y += step.y
	return p
