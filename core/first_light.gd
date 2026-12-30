extends RefCounted

# 第一盏灯的取材与装配规则。输入层负责选中可触及的物件，地形提供下水区。
const Rules = preload("res://content/first_light.gd")
const Clock = preload("res://core/island_clock.gd")

signal first_lit

var clock := Clock.new()
var _taken := {}
var _bag := {}
var _boards: Array[Vector2i] = []
var _lashed := false
var _lit := false
var _lamp_cell := Vector2i.ZERO
var _ever_lit := false

func count(item: String) -> int:
	return _bag.get(item, 0)

func taken(source: String) -> bool:
	return _taken.has(source)

func gather(source: String) -> bool:
	if taken(source) or not Rules.SOURCES.has(source):
		return false
	if source == "tideline" and clock.tide_level() > Rules.EXPOSED_BELOW:
		return false
	_taken[source] = true
	_credit(Rules.SOURCES[source])
	return true

# 沿用先核对全部材料再扣款的顺序，避免被中间状态触发重复结算。
func _has(cost: Dictionary) -> bool:
	for item in cost:
		if count(item) < cost[item]:
			return false
	return true

func _pay(cost: Dictionary) -> bool:
	if not _has(cost):
		return false
	for item in cost:
		_bag[item] -= cost[item]
	return true

func _credit(items: Dictionary) -> void:
	for item in items:
		_bag[item] = count(item) + items[item]

func twist_rope() -> bool:
	if not _pay(Rules.ROPE):
		return false
	_bag["rope"] = count("rope") + 1
	return true

func boards() -> Array[Vector2i]:
	return _boards.duplicate()

func lashed() -> bool:
	return _lashed

func lit() -> bool:
	return _lit

# Store the actions that conserve materials. Rebuilding checks the recipes instead
# of trusting redundant item counts, including the unique lantern.
func record() -> Dictionary:
	var cells := []
	for cell in _boards:
		cells.append([cell.x,cell.y])
	return {"taken":_taken.keys(), "cells":cells, "lashed":_lashed, "lit":_lit,
		"mount":[_lamp_cell.x,_lamp_cell.y], "ever":_ever_lit,
		"twists":count("rope")+int(_lashed)+int(_lit)}

static func valid_cell(pair: Variant, area: Rect2i) -> bool:
	if not pair is Array or pair.size()!=2: return false
	for n in pair:
		if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(n) or absf(n)>100 or n!=int(n):
			return false
	return area.has_point(Vector2i(int(pair[0]),int(pair[1])))

static func rebuild(data: Dictionary, area: Rect2i, elapsed: int):
	if not data.get("taken") is Array or not data.get("cells") is Array: return null
	if not valid_cell(data.get("mount"),area): return null
	for field in ["lashed","lit","ever"]:
		if not data.get(field) is bool: return null
	if typeof(data.get("twists")) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(data.twists):
		return null
	if data.twists<0 or data.twists>2 or int(data.twists)!=data.twists:
		return null
	var candidate := new()
	candidate.clock.advance(elapsed)
	for src in data.taken:
		if not src is String or candidate.taken(src) or not Rules.SOURCES.has(src): return null
		# Today's water height does not undo yesterday's gathering.
		if src=="tideline" and elapsed < Clock.MINUTES_PER_DAY:
			var check := Clock.new()
			while check.elapsed()<elapsed and check.tide_level()>Rules.EXPOSED_BELOW:
				check.advance(1)
			if check.tide_level()>Rules.EXPOSED_BELOW: return null
		candidate._taken[src] = true
		candidate._credit(Rules.SOURCES[src])
	for i in int(data.twists):
		if not candidate.twist_rope(): return null
	for pair in data.cells:
		if not valid_cell(pair,area) or not candidate.place(Vector2i(int(pair[0]),int(pair[1])),area):
			return null
	if data.lashed and not candidate.lash(): return null
	candidate._ever_lit = data.ever
	candidate._lamp_cell = Vector2i(int(data.mount[0]),int(data.mount[1]))
	var wood_sources:=int(candidate.taken("shore"))+int(candidate.taken("rack"))+int(candidate.taken("tideline"))
	if data.ever and (not candidate.taken("wreck") or data.twists!=2 or wood_sources<2):
		return null
	if data.lit and (not data.ever or not candidate.mount_lamp(candidate._lamp_cell)): return null
	return candidate

# 首筏只需两块板。下水区使用与预览相同的格坐标。
func can_place(cell: Vector2i, shallows: Rect2i) -> bool:
	if _boards.size() >= 2 or not shallows.has_point(cell) or not _has(Rules.BOARD):
		return false
	if _boards.is_empty():
		return true
	var offset := (cell - _boards[0]).abs()
	return offset.x + offset.y == 1

func place(cell: Vector2i, shallows: Rect2i) -> bool:
	if not can_place(cell, shallows) or not _pay(Rules.BOARD):
		return false
	_boards.append(cell)
	return true

func recover(cell: Vector2i) -> bool:
	if _lashed or not _boards.has(cell):
		return false
	_boards.erase(cell)
	_credit(Rules.BOARD)
	return true

func lash() -> bool:
	if _lashed or _boards.size() != 2 or not _pay(Rules.LASH):
		return false
	_lashed = true
	return true

func unlash() -> bool:
	if not _lashed or _lit:
		return false
	_lashed = false
	_credit(Rules.LASH)
	return true

func supports(cell: Vector2i) -> bool:
	return _lashed and _boards.has(cell)

func lit_at(cell: Vector2i) -> bool:
	return _lit and cell == _lamp_cell

func mount_lamp(cell: Vector2i) -> bool:
	if _lit or not supports(cell) or not _pay(Rules.LAMP):
		return false
	_lit = true
	_lamp_cell = cell
	if not _ever_lit:
		_ever_lit = true
		first_lit.emit()
	return true

func remove_lamp() -> bool:
	if not _lit:
		return false
	_lit = false
	_credit(Rules.LAMP)
	return true

# 由 GuizhouDoubao ShipModel 的格坐标正逆变换改编。以第一块浮板为枢轴。
# 原点与角度由调用方提供，船移动时灯和站立点共用同一变换。
func cell_world(cell: Vector2i, origin: Vector3, yaw: float) -> Vector3:
	assert(not _boards.is_empty())
	var offset := cell - _boards[0]
	var local := Vector3(offset.x, 0.0, offset.y)
	return origin + local.rotated(Vector3.UP, yaw)

func world_to_cell(world: Vector3, origin: Vector3, yaw: float) -> Vector2i:
	assert(not _boards.is_empty())
	var rel := (world - origin).rotated(Vector3.UP, -yaw)
	return _boards[0] + Vector2i(roundi(rel.x), roundi(rel.z))
