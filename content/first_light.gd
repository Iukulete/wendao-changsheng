extends RefCounted

# 首筏试作的物资账。岸上取物点各结算一次。
const SOURCES := {
	"shore": {"wood": 2},
	"rack": {"wood": 2},
	"tideline": {"wood": 2},
	"vines": {"vine": 4},
	"wreck": {"old_lamp": 1}
}
const ROPE := {"vine": 2}
const BOARD := {"wood": 2}
const LASH := {"rope": 1}
const LAMP := {"old_lamp": 1, "rope": 1}
const EXPOSED_BELOW := -0.12
const LAMP_RADIUS := 2.9
const MARKER_REACH := 1.65
const ANSWER_DELAY := .84
const SECOND_TAP := 1.34
const ECHO_LENGTH := 4.5
const WAKE := 7 * 60
const TIDE_AMPLITUDE := 0.28
const TIDE_OFFSET := 0.10
const FIRST_START := 23 * 60 + 10
const FIRST_END := 3 * 60
const NIGHT_START := 23 * 60
const NIGHT_END := 3 * 60 + 30
