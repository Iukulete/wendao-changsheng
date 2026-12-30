extends RefCounted
## Integer minutes since waking. The session owns a timeline per world.
## Consume one whole minute's due events before deciding whether to interrupt travel.
enum Phase { WEATHER, MIGRATION, SUPPLY, PRODUCTION, DECISIONS, MESSAGES }
const MAX_MINUTE := 9007199254740991 # Exact across JSON number round trips.
const FORMAT := 1

var _minute := 0
var _pending: Array[Dictionary] = []
var _queued := {}


func minute() -> int:
	return _minute


static func _earlier(a: Dictionary, b: Dictionary) -> bool:
	if a.at != b.at:
		return a.at < b.at
	if a.phase != b.phase:
		return a.phase < b.phase
	return a.id < b.id


## Occurrence IDs include the cycle or the order ID. No callback or Node in the queue.
## Consequences due in the same minute use the remaining phases of the current batch.
func schedule(at: int, phase: int, id: String) -> bool:
	if at <= _minute or at > MAX_MINUTE or phase < 0 or phase > Phase.MESSAGES:
		return false
	if id.strip_edges().is_empty() or _queued.has(id):
		return false
	var event := {"at": at, "phase": phase, "id": id}
	_pending.insert(_pending.bsearch_custom(event, _earlier), event)
	_queued[id] = true
	return true


func cancel(id: String) -> bool:
	if not _queued.has(id): return false
	for i in _pending.size():
		if _pending[i].id==id:
			_pending.remove_at(i)
			_queued.erase(id)
			return true
	return false


## Returns at most one timestamp. When no event is due, advance directly to the limit.
func next_batch(limit: int) -> Array[Dictionary]:
	var batch: Array[Dictionary] = []
	if limit <= _minute or limit > MAX_MINUTE:
		return batch
	if _pending.is_empty() or _pending[0].at > limit:
		_minute = limit
		return batch
	_minute = _pending[0].at
	while not _pending.is_empty() and _pending[0].at == _minute:
		var event: Dictionary = _pending.pop_front()
		_queued.erase(event.id)
		batch.append(event)
	return batch


func snapshot() -> Dictionary:
	return {"format": FORMAT, "minute": _minute, "pending": _pending.duplicate(true)}


static func _whole(value: Variant) -> bool:
	return (typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(value)
		and value >= 0 and value <= MAX_MINUTE and int(value) == value)


## Validate a detached candidate. The owning domain checks IDs against its content version.
func restore(data: Dictionary) -> bool:
	if not _whole(data.get("format")) or data.format != FORMAT:
		return false
	if not _whole(data.get("minute")) or not data.get("pending") is Array:
		return false
	var candidate := new()
	candidate._minute = int(data.minute)
	for event in data.pending:
		if not event is Dictionary or not event.get("id") is String:
			return false
		if not _whole(event.get("at")) or not _whole(event.get("phase")):
			return false
		if not candidate.schedule(int(event.at), int(event.phase), event.id):
			return false
	_minute = candidate._minute
	_pending = candidate._pending
	_queued = candidate._queued
	return true
