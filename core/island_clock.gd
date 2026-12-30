extends RefCounted

# 改编自 GuizhouDoubao 的 TimeClock。按游戏分钟推进，跳时和逐分钟共用同一时基。
const Rules = preload("res://content/first_light.gd")
const MINUTES_PER_DAY := 1440
var timeline := preload("res://core/timeline.gd").new()
signal occurred(id:String,at:int)

func elapsed() -> int:
	return timeline.minute()

func advance(minutes: int) -> void:
	if minutes<=0 or minutes>timeline.MAX_MINUTE-elapsed(): return
	var limit:=elapsed()+minutes
	while elapsed()<limit:
		for event in timeline.next_batch(limit):
			occurred.emit(event.id,event.at)

func day() -> int:
	@warning_ignore("integer_division")
	return 1 + (Rules.WAKE + elapsed()) / MINUTES_PER_DAY

func minute() -> int:
	return (Rules.WAKE + elapsed()) % MINUTES_PER_DAY

func tide_level() -> float:
	return Rules.TIDE_AMPLITUDE * sin(TAU * (minute() / float(MINUTES_PER_DAY) - Rules.TIDE_OFFSET))

func silent_tide_active() -> bool:
	if day() == 1:
		return minute() >= Rules.FIRST_START
	var end := Rules.FIRST_END if day() == 2 else Rules.NIGHT_END
	return minute() >= Rules.NIGHT_START or minute() < end
