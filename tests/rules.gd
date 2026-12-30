extends SceneTree
const World = preload("res://core/world.gd")
const Plan = preload("res://core/port_plan.gd")
const Slot = preload("res://store/slot.gd")
var failures := 0
var checks := 0
const STORY = preload("res://content/fish_soup.gd")
var w := World.new(STORY)

class Departure:
	const ID := "departure"
	const TITLE := "开船"
	const STEPS := [
		{"at":"lamp", "goal":"检查船灯", "action":"取灯", "reply":"灯已备好"},
		{"at":"fish", "goal":"到鱼摊", "action":"辞行", "reply":"一路顺风"}
	]
	const EPILOGUE := "已辞行"
	const NIGHT_ON_COMPLETION := false

func check(ok: bool, message: String):
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",message)

func go(p: Vector2):
	for i in 500:
		if w.pos.distance_to(p)<.055: break
		w.step((p-w.pos).normalized(),1./60.,false)
	check(w.pos.distance_to(p)<.055,"unreachable "+str(p))

func _initialize():
	for step in w.errand.story.STEPS:
		check(Plan.MARKS.has(step.at) and not step.reply.is_empty(),"quest station")
	check(w.interact()=="" and w.errand.stage==0,"out of range")
	check(not Plan.valid(Vector2(-2.,3.)),"edge")
	check(Plan.slide(w.pos,Vector2(0.,18.)).y<5.,"tunneling")
	check(Plan.ground(Plan.STEPS.get_center())==Plan.YARD_HEIGHT*.5,"height")
	go(Vector2(7.4,2.))
	go(Vector2(7.4,.55))
	check(w.interact()!="" and w.errand.stage==1,"fish")
	check(w.interact()=="" and w.errand.stage==1,"repeat")
	var slot := Slot.new("user://test-"+str(OS.get_process_id())+".json")
	check(slot.write(w.snapshot()),"write")
	go(Vector2(2.,.55))
	go(Vector2(2.,-6.2))
	check(w.interact()!="" and w.errand.stage==2,"tea")
	check(slot.write(w.snapshot()),"overwrite")
	check(w.focus()=="" and w.errand.target()=="lamp","goal advanced")
	go(Vector2(2.,2.))
	go(Vector2(-7.7,2.))
	check(w.interact()!="" and w.night and w.errand.stage==3,"return")
	check(w.restore(slot.read()) and w.errand.stage==2,"restore")
	var old := w.snapshot()
	for bad in [{"x":-50.},{"version":21},{"night":2},{"face":1.5},{"stage":9},{"quest":"other"},{"z":"0"}]:
		var invalid := old.duplicate()
		invalid.merge(bad,true)
		check(not w.restore(invalid) and old==w.snapshot(),"invalid save")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(slot.path))
	check(w.restore(slot.read()) and w.errand.stage==1,"backup")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(slot.path+".bak"))
	var alt := World.new(Departure)
	check(alt.errand.target()=="lamp" and alt.errand.goal()=="检查船灯","alternate order")
	alt.pos = Vector2(-7.7,2.)
	check(alt.interact()=="灯已备好" and alt.errand.action()=="辞行","alternate content")
	alt.pos = Vector2(7.4,.6)
	check(alt.interact()=="一路顺风" and alt.errand.complete() and not alt.night,"alternate finish")
	check(alt.interact()=="" and alt.errand.goal()=="已辞行","finished")
	check(not w.restore(alt.snapshot()),"isolated quest")
	print("rules: ",checks," checks, ", failures," failures")
	quit(int(failures>0))
