extends SceneTree
## An executable design example. The harbor, whale, medicine and letters live only in this test.
const Timeline = preload("res://core/timeline.gd")
const Clock = preload("res://core/island_clock.gd")
const Rules = preload("res://content/first_light.gd")
const P = Timeline.Phase
const DAY := 1440
const WEEK := 7 * DAY
var checks := 0
var failures := 0


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)


func _initialize() -> void:
	test_batches()
	test_restore()
	test_whale()
	test_shore()
	print("timeline: ", checks, " checks, ", failures, " failures")
	quit(int(failures > 0))


func test_batches() -> void:
	var time := Timeline.new()
	check(not time.schedule(0, P.WEATHER, "past"), "no past or current minute")
	check(not time.schedule(1, -1, "bad"), "no invalid phase")
	check(not time.schedule(1, P.SUPPLY, ""), "no empty ID")
	check(time.schedule(60, P.MESSAGES, "notice"), "queue message")
	check(not time.schedule(70, P.MESSAGES, "notice"), "one pending occurrence")
	check(time.schedule(60, P.SUPPLY, "stock:b") and time.schedule(60, P.SUPPLY, "stock:a"), "queue stock")
	check(time.schedule(60, P.WEATHER, "storm"), "queue storm")
	check(time.schedule(80, P.MIGRATION, "leave"), "queue a later event")
	check(time.next_batch(59).is_empty() and time.minute() == 59, "skip quiet period")
	var ids := []
	for event in time.next_batch(100):
		ids.append(event.id)
	check(ids == ["storm", "stock:a", "stock:b", "notice"] and time.minute() == 60, "canonical full minute")
	check(time.next_batch(40).is_empty() and time.minute() == 60, "time never rewinds")
	check(time.next_batch(80).size() == 1 and time.minute() == 80, "inclusive deadline")
	check(time.next_batch(80).is_empty(), "no redelivery")


func test_restore() -> void:
	var time := Timeline.new()
	time.schedule(70, P.PRODUCTION, "meal:01")
	time.next_batch(3)
	var saved := time.snapshot()
	var bad := saved.duplicate(true)
	bad.pending[0].at = 3
	check(not time.restore(bad) and time.snapshot() == saved, "reject due events, keep live state")
	bad = saved.duplicate(true)
	bad.pending.append(bad.pending[0].duplicate())
	check(not time.restore(bad) and time.snapshot() == saved, "reject duplicate occurrences")
	for v in [-1, 0.5, "1", INF, NAN, true, null, Timeline.MAX_MINUTE + 1]:
		bad = saved.duplicate(true)
		bad.minute = v
		check(not time.restore(bad) and time.snapshot() == saved, "invalid minute %s" % str(v))
	bad = saved.duplicate(true)
	bad.format = 99
	check(not time.restore(bad) and time.snapshot() == saved, "reject unknown format")
	saved.pending.clear()
	check(time.next_batch(70).size() == 1, "detached snapshot")


# One unit per morning starting on day 1 at 08:00. Initial stock covers two mornings.
# A rescue changes the whale's migration. Qi arrives one day later and enables production.
func voyage(intervention: String) -> Dictionary:
	var time := Timeline.new()
	for day in range(7, 0, -1):
		var at := (day - 1) * DAY + 60
		# Deliberately enqueue in reverse phase order.
		time.schedule(at, P.DECISIONS, "clinic:%d" % day)
		time.schedule(at, P.PRODUCTION, "medicine:%d" % day)
		time.schedule(at, P.SUPPLY, "tide:%d" % day)
		time.schedule(at, P.MIGRATION, "whale:%d" % day)
	time.schedule(90, P.MESSAGES, "late")
	time.schedule(6 * DAY + 90, P.MESSAGES, "reef")
	if intervention == "cargo":
		time.schedule(DAY + 600, P.SUPPLY, "cargo")
	if intervention == "rescue":
		time.schedule(DAY + 600, P.DECISIONS, "rescue")
	return {"time": time, "medicine": 2, "trapped": true, "returns": -1,
		"near": false, "qi": 0, "asked": false, "missed": 0, "known": [], "history": []}


func run_until(s: Dictionary, limit: int, stop_at_letter := false) -> void:
	var time: Timeline = s.time
	while time.minute() < limit:
		var interrupt := false
		for event in time.next_batch(limit):
			var at := time.minute()
			s.history.append(event.id)
			match event.id.get_slice(":", 0):
				"whale":
					s.near = not s.trapped and at >= s.returns
				"tide":
					if s.near:
						s.qi += 1
				"medicine":
					if s.qi > 0:
						s.qi -= 1
						s.medicine += 1
				"clinic":
					if s.medicine > 0:
						s.medicine -= 1
					else:
						s.missed += 1
						if not s.asked:
							s.asked = true
							check(time.schedule(at + 120, P.MESSAGES, "help"), "send one request")
				"cargo":
					s.medicine += 2
				"rescue":
					s.trapped = false
					s.returns = at + DAY
				"late":
					s.known.append("overdue")
				"help":
					s.known.append("help")
					interrupt = true
				"reef":
					s.known.append("chain" if s.trapped else "cut_chain")
		if stop_at_letter and interrupt:
			return


func pack(s: Dictionary) -> Dictionary:
	var copy := s.duplicate(true)
	copy.time = s.time.snapshot()
	return copy


# This fixture defines its own data contract. Timeline only decodes its own fields.
func decode_voyage(data: Dictionary) -> Dictionary:
	if not data.get("time") is Dictionary:
		return {}
	var out := data.duplicate(true)
	for key in ["medicine", "missed", "qi", "returns"]:
		var value: Variant = out.get(key)
		var minimum := -1 if key == "returns" else 0
		if not typeof(value) in [TYPE_INT, TYPE_FLOAT] or not is_finite(value):
			return {}
		if value < minimum or value > Timeline.MAX_MINUTE or int(value) != value:
			return {}
		out[key] = int(value)
	for key in ["asked", "near", "trapped"]:
		if not out.get(key) is bool:
			return {}
	for key in ["history", "known"]:
		if not out.get(key) is Array:
			return {}
		for entry in out[key]:
			if not entry is String:
				return {}
	var time := Timeline.new()
	if not time.restore(out.time):
		return {}
	out.time = time
	return out


func test_whale() -> void:
	var watch := voyage("")
	run_until(watch, 89)
	check(watch.known.is_empty() and watch.trapped, "unseen fact is not player knowledge")
	run_until(watch, 2 * DAY + 60)
	check(watch.asked and watch.known == ["overdue"], "request in transit")
	var parsed: Dictionary = JSON.parse_string(JSON.stringify(pack(watch)))
	var saved := decode_voyage(parsed)
	check(not saved.is_empty(), "restore timeline while letter in transit")
	if saved.is_empty():
		return
	check(pack(saved) == pack(watch), "exact state after JSON round trip")
	for invalid in [0.5, -1, "0", INF, true, null]:
		var broken := parsed.duplicate(true)
		broken.medicine = invalid
		check(decode_voyage(broken).is_empty(), "reject invalid stock %s" % str(invalid))
	run_until(saved, WEEK, true)
	check(saved.time.minute() == 2 * DAY + 180, "interrupt on day 3 at 10:00")
	run_until(saved, WEEK)
	run_until(watch, WEEK)
	check(pack(saved) == pack(watch), "resume yields identical facts, history and queue")
	check(watch.known == ["overdue", "help", "chain"] and watch.missed == 5, "one request, five shortages")
	for choice in ["", "cargo", "rescue"]:
		var direct := voyage(choice)
		var stepped := voyage(choice)
		run_until(direct, WEEK)
		for minute in range(1, WEEK + 1):
			run_until(stepped, minute)
		check(pack(direct) == pack(stepped), "skip vs minute steps for " + choice)
		if choice == "cargo":
			check(direct.missed == 3 and direct.trapped, "supplies buy two days without freeing whale")
		elif choice == "rescue":
			check(direct.missed == 1 and not direct.trapped and direct.known.back() == "cut_chain", "migration recovers after travel delay")
		else:
			check(pack(direct) == pack(watch), "segmented vs direct")
		print("week / ", choice if choice else "watch", " / unmet ", direct.missed, " / ", direct.known)


func test_shore() -> void:
	var clock := Clock.new()
	var last := 0
	# Elapsed minutes since 07:00. A walkable shoal is still dangerous at 23:10.
	for row in [[545, false, false], [546, true, false], [970, true, true],
			[1062, true, true], [1063, false, true], [1200, false, false]]:
		clock.advance(row[0] - last)
		last = row[0]
		check((clock.tide_level() <= Rules.EXPOSED_BELOW) == row[1] and clock.silent_tide_active() == row[2],
			"shoal and silent tide at elapsed %d" % last)
