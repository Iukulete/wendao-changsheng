extends RefCounted
## One delivery, advanced only at the relevant station.
var story
var stage := 0

func _init(definition):
	story = definition

func complete() -> bool:
	return stage == story.STEPS.size()

func goal() -> String:
	return story.EPILOGUE if complete() else story.STEPS[stage].goal

func action() -> String:
	return "" if complete() else story.STEPS[stage].action

func target() -> String:
	return "" if complete() else story.STEPS[stage].at

func visit(id: String) -> String:
	if id.is_empty() or id != target():
		return ""
	var line: String = story.STEPS[stage].reply
	stage += 1
	return line
