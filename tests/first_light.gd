extends SceneTree

const Island = preload("res://core/first_light.gd")
const Clock = preload("res://core/island_clock.gd")
const BAY := Rect2i(-3, 4, 5, 3)
const A := Vector2i(-2, 5)
const B := Vector2i(-1, 5)
const C := Vector2i(-1, 6)
var checks := 0
var failures := 0
var titles := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", message)

func _initialize() -> void:
	for route in ["rack", "tideline"]:
		route_test(route)
	test_shortage()
	test_time()
	print("first light: ", checks, " checks, ", failures, " failures")
	quit(int(failures > 0))

func route_test(route: String) -> void:
	var s := Island.new()
	titles = 0
	s.first_lit.connect(func(): titles += 1)
	check(s.boards().is_empty() and not s.lash() and not s.mount_lamp(A), "empty start")
	check(not s.gather("tideline") and not s.gather("unknown"), "high water")
	check(s.gather("shore") and not s.gather("shore") and s.count("wood") == 2, "one pickup")
	check(s.gather("vines") and s.gather("wreck") and not s.gather("wreck"), "unique lamp")
	check(s.twist_rope() and s.twist_rope() and not s.twist_rope(), "two ropes")
	check(not s.place(Vector2i.ZERO, BAY) and s.can_place(A, BAY), "shallow preview")
	check(s.boards().is_empty() and s.count("wood") == 2, "preview consumes nothing")
	check(s.place(A, BAY) and not s.place(B, BAY) and not s.lash(), "one board")
	if route == "tideline":
		s.clock.advance(10 * 60)
	check(s.gather(route) and s.taken("rack") == (route == "rack"), "choice " + route)
	check(not s.place(A, BAY) and not s.place(C, BAY), "no overlap or diagonal")
	check(not s.place(A + Vector2i(2, 0), BAY) and s.count("wood") == 2, "no gap")
	check(s.place(B, BAY) and not s.supports(A), "unbound")
	check(not s.mount_lamp(A) and s.count("rope") == 2 and titles == 0, "no support")
	check(s.lash() and not s.lash() and s.supports(B), "bind once")
	check(not s.mount_lamp(C) and titles == 0 and s.count("old_lamp") == 1, "no floating lamp")
	check(s.mount_lamp(B) and s.lit_at(B) and titles == 1, "first light")
	check(not s.unlash() and not s.recover(A) and not s.mount_lamp(A), "support locked")
	check(s.count("wood") == 0 and s.count("rope") == 0 and s.count("old_lamp") == 0, "balanced")
	var origin := Vector3(3.5, 0.12, -6.0)
	for angle in [0.0, 0.7, PI / 2, -PI]:
		check(s.cell_world(A, origin, angle).is_equal_approx(origin), "pivot")
		var lamp := s.cell_world(B, origin, angle)
		check(is_equal_approx(origin.distance_to(lamp), 1.0) and s.lit_at(s.world_to_cell(lamp, origin, angle)), "deck transform")
	check(s.remove_lamp() and not s.remove_lamp() and not s.lit_at(B), "remove once")
	check(s.mount_lamp(A) and titles == 1 and s.lit_at(A), "no title on relight")
	check(s.remove_lamp() and s.unlash() and not s.unlash(), "refund binding")
	check(s.recover(A) and not s.recover(A) and s.recover(B), "refund each board once")
	check(s.count("wood") == 4 and s.count("rope") == 2 and s.count("old_lamp") == 1, "no duplication")
	check(s.place(B, BAY) and s.place(A, BAY) and s.lash() and s.mount_lamp(B) and titles == 1, "rebuild")

func test_shortage() -> void:
	var s := Island.new()
	for source in ["shore", "rack", "vines", "wreck"]:
		s.gather(source)
	s.twist_rope()
	check(s.place(A, BAY) and s.place(B, BAY) and s.lash(), "shortage setup")
	check(not s.mount_lamp(A) and s.count("old_lamp") == 1 and not s.lit_at(A), "missing rope preserves lamp")
	check(s.twist_rope() and s.mount_lamp(A), "retry after crafting")

func test_time() -> void:
	var clock := Clock.new()
	check(clock.day() == 1 and clock.minute() == 420, "wake")
	clock.advance(969)
	check(not clock.silent_tide_active(), "before first tide")
	clock.advance(1)
	check(clock.silent_tide_active(), "first tide")
	clock.advance(229)
	check(clock.day() == 2 and clock.silent_tide_active(), "midnight crossing")
	clock.advance(1)
	check(not clock.silent_tide_active(), "03:00")
	clock.advance(1200)
	check(clock.silent_tide_active(), "second tide")
	clock.advance(269)
	check(clock.silent_tide_active(), "second morning")
	clock.advance(1)
	check(not clock.silent_tide_active(), "03:30")
	var skip := Clock.new()
	var step := Clock.new()
	skip.advance(24 * 60 + 600)
	for i in 24 * 60 + 600:
		step.advance(1)
	check(step.day() == skip.day() and step.minute() == skip.minute() and is_equal_approx(step.tide_level(), skip.tide_level()), "skip equivalence")
