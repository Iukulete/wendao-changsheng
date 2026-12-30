extends RefCounted
const Map = preload("res://core/strand.gd")
const Light = preload("res://core/first_light.gd")
const Rules = preload("res://content/first_light.gd")
const Wright = preload("res://core/shipwright.gd")
var wright := Wright.new()
const Passage = Map.Passage
var passage := Passage.new()
const Home = preload("res://core/boat_home.gd")
var home := Home.new()
var net:=preload("res://core/pier_net.gd").new()
const Whale=preload("res://core/whale_tide.gd")
var whale:=Whale.new()
const Rig=preload("res://core/salvage.gd")
var rig:=Rig.new()
const Motor=preload("res://core/oil_motor.gd")
var motor:=Motor.new()
const NAMES := {"wreck":"拾起旧灯","shore":"捡拾漂木","vines":"采集藤条","rack":"拆下晒架",
	"tideline":"拾取搁浅木料","signal":"读取浮标","cave":"进洞休息至明早","slip":"下水口"}
const REWARD := {"shore":"漂木  × 2","vines":"长藤  × 4","rack":"漂木  × 2    ·    晒架已拆除",
	"tideline":"漂木  × 2    ·    晒架得以保留","wreck":"铜制旧灯  × 1"}
var craft := Light.new()
var pos := Map.SPAWN
var boat := Map.PIER
var skiff:=Map.Skiff.new()
const Route=preload("res://core/fairway.gd")
var route:=Route.new()
const Life=preload("res://core/quay_life.gd")
var life:=Life.new()
var aboard := false
var heading := Vector2.RIGHT
var seen := false
var visited := false
var returned := false
var answered := false
# A sound in flight is local to this visit. Only the discovery survives a reload.
enum Echo { QUIET, HAND, OUT, REPLY, HOME, SOUNDING, BELL }
var echo := Echo.QUIET
var echo_age := 0.
var origin := Vector2.ZERO
var exposure := 0
var skill := 0
# Stable wardrobe identifier shared by the map, dialogue and status page.
const ROBES := ["return_tide", "night_watch"]
var robe := "return_tide"
var selected := 0
var preview := false
var seconds := 0.
var distance := 0.
var message := ""
var first_title := false

func _init():
	craft.first_lit.connect(_title)
	clock().occurred.connect(_event)

func _event(id:String,at:int):
	if id==net.EVENT and net.close(at,whale.nursery(at)) and can_land():
		message="泊位的竹签竖起来了。收笼看看。"

func _title():
	first_title = true

func clock():
	return craft.clock

func exposed() -> bool:
	return clock().tide_level()<=Rules.EXPOSED_BELOW

func nearest() -> String:
	if aboard: return "slip"
	if in_port(): return Route.port_site(pos,clock().minute()+seconds)
	if offshore():
		if not home.kit and pos.distance_to(Home.RACK)<1.12: return "flotsam"
		return Passage.nearest(pos,passage.thread)
	var reach := 1.74
	var result := ""
	for id in Map.POINTS:
		if craft.taken(id): continue
		var d := pos.distance_to(Map.POINTS[id])
		if d<reach:
			result = id
			reach = d
	if wright.nearby(pos,clock().minute()) and (result=="" or pos.distance_to(Wright.CAMP)<reach):
		return "wright"
	if result=="" and pos.distance_to(Wright.CAMP)<Wright.REACH: return "bench"
	return result

func reply(slot:int) -> bool:
	if nearest()!="wright": return false
	if wright.topic=="silk" and slot==0:
		passage.told=true
	return wright.choose(slot,answered and returned)

func offshore()->bool:
	return pos.x>24. and not aboard and not in_port()

func in_port()->bool:
	return not aboard and pos.x>=Route.PIER.x-4.

func local_person()->int:
	if not in_port() or still(): return -1
	return life.nearest(pos-Route.PIER,clock().minute()+seconds)

func speak_local()->bool:
	var person:=local_person()
	if person<0: return false
	message=life.speak(person,clock().elapsed(),route.answered)
	return not message.is_empty()

func wait_market():
	if not in_port() or still(): return
	var held:=life.carrying()
	progress(Life.minutes_until_next(clock().minute()))
	if held and not life.carrying(): message="满仓已经下工。柳婶把那碗汤重新热过，端上桌了。"
	else: message=["渔船回来了。西埠头开始卖鱼。","塔吊底下，又卸了两箱货。","晚饭开锅，汤香飘到了桥头。","摊子收了，老鲍提灯巡夜。"][Life.shift(clock().minute())]

func at_sea()->bool:
	return aboard and Route.at_sea(boat)

func port_dock()->bool:
	return at_sea() and Route.dock(boat)

func east_dock()->bool:
	return aboard and boat.distance_to(east_berth())<1.46

func home_berth()->Vector2:
	return Map.Skiff.WEST if skiff.stage>0 else Map.PIER

func east_berth()->Vector2:
	return Map.Skiff.EAST if skiff.complete() else Passage.BERTH

func on_deck()->Vector2:
	return boat+Vector2(.09,.06) if skiff.stage>0 else boat+Vector2(0.,(.5-selected)*Map.CELL)

func yard_available()->bool:
	return passage.landed and not aboard and not offshore() and not in_port() and not still() and not preview and home.screen==""

func yard(action:String)->bool:
	if not skiff.open:
		if action!="open" or not yard_available(): return false
		var index:=skiff.nearby(pos)
		if index>=0:
			skiff.salvaged|=1<<index
			message="收好%s    ·    %s"%[skiff.STOCK[index],skiff.next_site()]
			return true
		if nearest()!="slip":
			message=skiff.next_site()
			return false
		if not craft.lit():
			message="先把两块浮板系好，安回旧灯。"
			return false
		skiff.open=true
		message=""
		return true
	match action:
		"exit":
			skiff.open=false
			message="回燕舟已系稳。按 E 登船。" if skiff.complete() else skiff.next_site()
		"paint": skiff.paint=1-skiff.paint
		"undo":
			if not skiff.fitting(): return false
			skiff.stage-=1
			boat=home_berth()
		"fit":
			if skiff.complete() or skiff.salvaged!=skiff.ALL: return false
			skiff.stage+=1
			boat=home_berth()
		_: return false
	return true

func radius()->float:
	return (Passage.RADIUS if passage.planted else Rules.LAMP_RADIUS)+(1.8 if skiff.stage>0 else 0.)

func cycle()->int:
	return floori(clock().elapsed()/1440.)

func take_dew(slot:int)->bool:
	if nearest()!="dew" or not passage.take(slot,cycle()): return false
	if slot==1: message="灵气第一次走过掌心。去东边的断桥试试。"
	elif passage.awakened: message="归潮莲在甲板上扎了根。灯光一直照到了井边。"
	else: message="归潮莲在甲板上扎了根。明早，花心会再结一滴露。"
	return true

func draw_dew()->bool:
	if not aboard or not passage.blooms(cycle()): return false
	passage.awakened=true
	passage.harvest=cycle()
	message="一滴露落在掌心。东边那座断桥，能过去了。"
	return true

func still()->bool:
	return skiff.open or rig.busy() or whale.playing or wright.talking() or passage.choosing or passage.looking or home.frozen()

func rig_work()->Rig.Work:
	var rack:=not aboard and pos.distance_to(Map.POINTS.rack)<1.74
	var dock:=craft.lit() and can_land() and (aboard or nearest()=="slip")
	return rig.available(rack,dock,aboard,boat)

func motor_work()->Motor.Work:
	var station:=seen and not aboard and nearest()=="signal"
	var dock:=craft.lit() and can_land() and (aboard or nearest()=="slip")
	return motor.available(station,dock,rig.stage==Rig.Stage.DRIVE)

func under_power()->bool:
	return motor.running and aboard and rig.engaged and not home.anchored and home.screen=="" and not still()

func reserve_home()->float:
	if can_land(): return 0.
	if Route.at_sea(boat):
		var entry:=Vector2(minf(boat.x,22.6),Route.EDGE)
		return ceilf((Route.home_distance(boat)+Map.home_distance(entry,true))*10./Motor.DISTANCE_PER_MARK)/10.
	return ceilf(Map.home_distance(boat,skiff.complete())*10./Motor.DISTANCE_PER_MARK)/10.

func inspect_rig()->bool:
	if still() or home.anchored or home.screen!="" or passage.leap>0. or preview: return false
	rig.ledger=true
	return true

func work_rig()->bool:
	if not rig.ledger: return false
	var task:=motor_work()
	if task!=Motor.Work.NONE:
		if not motor.apply(task,clock().elapsed()): return false
		rig.stow()
		if task==Motor.Work.SALVAGE:
			message="取出备用机和最后一罐油。装好明轮后，在无名岛下水口接轴。"
		else:
			rig.engaged=true
			message="杂油机接上了明轮。行船时按住 Shift 用油，松开改脚踏。"
		return true
	var job:=rig_work()
	if not rig.apply(job,clock().elapsed()): return false
	match job:
		Rig.Work.TAKE: message="轴承还能转。去下水口，装好旧灯后按 I 修绞盘。"
		Rig.Work.FIT: message="绞盘咬住了。往东划到铜标前的红绳处，按 I 下钩。"
		Rig.Work.CAST:
			wright.raised=false
			heading=Vector2.RIGHT
			message=""
		Rig.Work.MOUNT: message="明轮装好了。按 I 接上备用机。" if motor.found>=0 else "明轮装好了。北坡退役浮标边，还留着巡标所的机箱。"
		Rig.Work.CLUTCH: _clutch_note()
	return true

func clutch():
	if not aboard or rig.stage!=Rig.Stage.DRIVE or still() or home.anchored or home.screen!="": return
	rig.engaged=not rig.engaged
	_clutch_note()

func _clutch_note():
	motor.running=false
	message="脚踏明轮已接合" if rig.engaged else "明轮已脱开    ·    划桨"

func lamp_shoal()->bool:
	return can_land() and whale.nursery(clock().elapsed())

func watch_tide():
	if still() or home.screen!="" or passage.leap>0.: return
	if in_port() or at_sea():
		message="这里听不见鲸鸣。得回无名岛的浅湾。"
		return
	var now:int=clock().elapsed()
	if whale.first<0 and aboard:
		progress(1440-now%1440)
	elif whale.gather(now,boat,aboard and not home.anchored,not aboard and nearest()=="slip"):
		message="一缕灯藻缠上了手腕。离灯后能抵挡 %d 分钟寂潮。"%whale.charge
	elif whale.available(now):
		if whale.nursery(now): message="藻群在无名岛泊位。可以留下钓灯鳞鱼，或下船拾取。"
		else: message="湾内就有漂藻。收起侧板，靠近青色水纹按 L。"

func end_watch():
	whale.playing=false
	message="鲸已潜入深海。铜标以西的浅水里，漂来一带灯藻。"

func can_net()->bool:
	return aboard and can_land() and home.built and home.anchored and home.invited and rig.stage>=Rig.Stage.WINCH

func tend_net()->bool:
	if not can_net() or home.screen!="" or still(): return false
	var queue=clock().timeline
	if not net.out():
		if not net.lower(queue): return false
		message="鱼笼系在泊位了。第 %d 日十点合笼，船可以走。"%int(1+net.due()/1440.)
	else:
		var kind:=net.fish
		if not net.lift(queue,home):
			message="鱼篓满了。先煮一尾，笼里的鱼还在。"
			return true
		message="收回了空笼。留在舷边，抛锚过夜就有早饭。" if kind<0 else "绞盘带起一尾%s。鱼笼收回了船上。"%Home.FISH[kind]
	return true

func deck(action:String)->bool:
	if rig.busy() or whale.playing or not aboard or not home.kit or not craft.lit(): return false
	var ui:=home.screen
	if action=="cancel":
		if ui!="": home.cancel()
		else: home.anchored=false
		return true
	match ui:
		"layout":
			if action=="swap": home.proposed=not home.proposed
			elif action=="use":
				home.accept()
				message="炉子安稳了。试试在船边下钩。"
			else: return false
		"line":
			if action!="fish": return false
			message=home.haul()
		"cook":
			if action=="swap" and home.fish[1-home.dish]>0: home.dish=1-home.dish
			elif action in ["one","two"]: return home.serve(action=="two",boat,clock().minute(),home_berth())
			elif action=="oil":
				if not home.anchored or not home.built or home.dish!=1 or home.fish[1]<1 or not motor.refill(): return false
				home.fish[1]-=1
				home.cancel()
				message="一尾灯鳞鱼熬出 %d 格油。油箱剩余 %.1f / %d 格。"%[Motor.BATCH,motor.fuel,Motor.CAPACITY]
			else: return false
		"rest":
			if action=="wait_net" and can_net() and net.out() and not net.ready():
				home.cancel()
				progress(net.due()-clock().elapsed())
				return true
			if action not in ["one","two"]: return false
			home.cancel()
			var until:=Wright.START if action=="one" else Rules.WAKE
			var minutes:=posmod(until-clock().minute(),1440)
			message="日头西斜，北坡又升起了炊烟。" if action=="one" else "清晨的潮水轻轻拍着船底。"
			progress(minutes if minutes>0 else 1440)
		"supper","lesson","alone":
			if action!="use": return false
			if ui=="supper": home.screen="lesson"
			else: home.cancel()
		"":
			if action=="anchor":
				motor.running=false
				if home.anchored:
					home.anchored=false
					message="侧板已经收好。"
				else:
					wright.raised=false
					if home.built: home.anchored=true
					else: home.preview()
			elif not home.anchored: return false
			elif action=="net": return tend_net()
			elif action=="swap": home.preview()
			elif action=="fish":
				if not home.cast(boat,lamp_shoal()): message="鱼篓满了。按 E 生火煮汤。"
			elif action=="use":
				if not home.menu(): message="锅里还缺条鱼。按 F 下钩。"
			elif action=="rest": home.screen="rest"
			else: return false
		_: return false
	return true

func cross(to:Vector2):
	passage.launch=pos
	heading=pos.direction_to(to)
	# Commit a valid endpoint. Intermediate positions only exist in the view.
	pos=to
	passage.leap=Passage.FLIGHT

func shortcut()->Vector2:
	if not passage.awakened or aboard or preview: return Vector2.ZERO
	for bank in [Map.POINTS.shore,Map.BANK]:
		if pos.distance_to(bank)<1.21:
			return Map.BANK if bank==Map.POINTS.shore else Map.POINTS.shore
	return Vector2.ZERO

func sailcloth():
	if rig.busy() or home.anchored or home.screen!="": return
	if wright.toggle(aboard):
		message="红边帆吃满了西风    ·    向东加速" if wright.raised else "已收帆"
	elif wright.owns_sail(): message="登船后才能升帆"

func protected_now() -> bool:
	return in_port() or pos.distance_to(Map.POINTS.cave)<1.85 or (craft.lit() and pos.distance_to(boat)<=radius())

func at_marker() -> bool:
	return aboard and boat.distance_to(Map.MARKER)<(3.38 if skiff.complete() else Rules.MARKER_REACH)

func in_reach() -> bool:
	if in_port(): return nearest()=="bell"
	return craft.taken("wreck") and (not craft.lit() or pos.distance_to(boat)<=radius())

func knock() -> bool:
	if in_port():
		if nearest()!="bell":
			message="码头南沿有座旧潮钟。"
			return false
		if not exposed() and not route.answered:
			message="水还淹着引线。按 T 等潮退。"
			return false
		if echo==Echo.BELL and echo_age<Rules.SECOND_TAP: return false
		route.answered=true
		echo=Echo.BELL
		origin=Route.BELL
		echo_age=0.
		message="一声问渡。"
		return true
	if at_sea():
		origin=boat
		echo=Echo.SOUNDING
		echo_age=0.
		message=route.sailing_hint(boat)
		return true
	if not in_reach():
		message = "离旧灯太远了" if craft.lit() else "手里还没有灯"
		return false
	if echo!=Echo.QUIET and echo_age<(1.65 if echo==Echo.REPLY else .65): return false
	echo_age = 0.
	origin = boat if craft.lit() else pos
	if not craft.lit():
		echo = Echo.HAND
		message = "灯底刻着一行小字    ·    东六泊    无名岛"
	elif at_marker():
		echo = Echo.REPLY
		message = "……"
	elif aboard and wright.raised and not east_dock():
		echo = Echo.OUT
		message = "绕开铜标，向东追那道青光。"
	elif visited and not can_land():
		echo = Echo.HOME
		message = "灯影指向了来时的浅滩"
	else:
		echo = Echo.OUT
		message = "水面浮起一串微光"
	return true

func _listen(delta:float):
	if echo==Echo.QUIET: return
	var previous:=echo_age
	echo_age+=delta
	if echo==Echo.BELL and previous<Rules.SECOND_TAP and echo_age>=Rules.SECOND_TAP:
		message="两声报平安。海上那道回音，原来是从这里来的。"
	if echo==Echo.REPLY and previous<Rules.ANSWER_DELAY and echo_age>=Rules.ANSWER_DELAY:
		answered=true
		message="海雾里，有人也叩了灯。"
	if echo_age>=Rules.ECHO_LENGTH: echo=Echo.QUIET

func progress(minutes: int):
	if still(): return
	for i in minutes:
		craft.clock.advance(1)
		life.update(clock().elapsed())
		if clock().minute()==Rules.WAKE:
			var catch_note:=home.dawn(not net.out())
			if catch_note!="": message=catch_note
			if whale.day_start(clock().elapsed(),aboard and not at_sea() and home.screen==""):
				# A jump to dawn discards the fractional minute left over from the night.
				seconds=0.
				wright.raised=false
				echo=Echo.QUIET
				heading=Vector2.UP
				message=""
				return
			elif whale.available(clock().elapsed()) and not Route.at_sea(boat): message="湾外又传来一声鲸鸣。灯藻正向西漂。"
		if clock().minute()==600 and whale.nursery(clock().elapsed()) and clock().elapsed()!=net.due():
			message="灯藻漂到了无名岛下水口。鱼群跟了过来。"
		if not aboard and not in_port() and not Map.safe(pos,clock().tide_level()):
			pos = Map.BANK if pos.x>3.5 else Map.POINTS.shore
			preview = false
			message = "涨潮了，已退回高处"
		if clock().silent_tide_active() and not protected_now():
			if whale.charge>0:
				whale.charge-=1
				exposure=0
				if whale.charge==0: message="腕上的藻光熄灭了。"
				continue
			if home.warmth>0:
				home.warmth-=1
				exposure=0
				if home.warmth==0: message="最后一点暖意散了。快回灯下。"
				continue
			exposure += 1
			if exposure==1: message = "寂潮已至    ·    赶往岩洞或灯下"
			if exposure>=45:
				var away:=offshore()
				pos = Passage.LAND if away else Map.POINTS.cave
				preview = false
				exposure = 0
				craft.clock.advance(1440-clock().minute()+420 if clock().minute()>420 else 420-clock().minute())
				message = "循着灯光摸回了渡头。醒来已是清晨。" if away else "最后一口气撑到了洞口。醒来已是清晨。"
				return
		else:
			exposure = 0
		if clock().minute()==22*60+50 and not protected_now(): message = "藻光渐暗，快去灯下避一避。" if offshore() else "藻光渐暗，快去岩洞或灯下避一避。"

func tick(delta: float):
	if rig.hauling:
		if rig.advance(delta,clock().elapsed()): message="捞起一箱齿轮和折叶。回无名岛下水口按 I 装明轮。"
		return
	if whale.playing:
		whale.advance(delta)
		if not whale.playing: end_watch()
		return
	if still(): return
	passage.leap=maxf(0.,passage.leap-delta)
	var result:=home.animate(delta)
	if result!="": message=result
	_listen(delta)
	seconds += delta
	if seconds>=1.:
		var steps := floori(seconds)
		seconds -= steps
		progress(steps)

func wait_here() -> void:
	if still() or home.anchored or passage.leap>0.: return
	if in_port():
		var was_low:=exposed()
		for minute in 1440:
			progress(1)
			# Stop with the sleepers clear of the wave crests, not at the first
			# instant the copper contact peeks through the surface.
			if was_low and not exposed(): break
			if not was_low and clock().tide_level()<=-.20: break
		message="退潮了。船坞里露出两条铜轨，尽头正是潮钟。" if exposed() else "水又漫上了旧船坞。"
		return
	if (offshore() or aboard and boat.x>Passage.LIMIT) and protected_now():
		progress(1440-clock().elapsed()%1440)
		message="莲叶上滚着一滴新露。在甲板按 R 引气。" if passage.blooms(cycle()) else "天亮了，井口又起了薄雾。"
		return
	if offshore():
		message="这里离灯太远。去西边的渡头过夜。"
		return
	if nearest() not in ["cave","signal","slip","tideline","wright","bench"] and not protected_now():
		message = "到岩洞、浮标或下水口歇一会儿"
		return
	_listen(Rules.ECHO_LENGTH)
	var now: int = clock().minute()
	var next := 1020 if now<1020 else (1210 if now<1210 else (1390 if now<1390 else 1860))
	message = ""
	progress(next-now)
	if message=="":
		if clock().silent_tide_active(): message="寂潮来了。灯还亮着。" if craft.lit() and protected_now() else "寂潮来了。"
		elif exposed(): message="礁脊露出来了。" if clock().minute()<1110 else "天黑了。"
		else: message="海风渐缓"

func _course(step:Vector2)->Vector2:
	if skiff.complete():
		if Route.at_sea(boat): return Route.advance(boat,step,clock().tide_level())
		if boat.x>=Route.MOUTH and boat.y+step.y>Route.EDGE:
			var exit:=Map.sail(boat,step,wright.raised,true)
			if exit.x>=Route.MOUTH:
				return Route.advance(Vector2(exit.x,Route.EDGE),Vector2(0.,boat.y+step.y-Route.EDGE),clock().tide_level())
	return Map.sail(boat,step,wright.raised,skiff.complete())

func _sail(v:Vector2,delta:float,power:bool):
	var previous:=motor.fuel
	if power and rig.engaged and motor.installed() and previous>0.:
		var duration:=minf(delta,motor.reach()/Motor.SPEED)
		var next:=_course(v*Motor.SPEED*duration)
		motor.burn(boat.distance_to(next))
		boat=next
		# If the tank runs dry mid-frame, spend the remaining time on pedals or sail.
		if motor.fuel>0.:
			if previous>Motor.WARNING and motor.fuel<=Motor.WARNING: message="余油只剩四分之一。松开 Shift，留油返航。"
			return
		delta=maxf(0.,delta-duration)
		message="油用尽了。脚踏接上明轮，旧灯还亮着。"
	var oar:=Rig.PEDAL if rig.engaged else Wright.ROW_SPEED
	if skiff.complete() and not rig.engaged: oar=3.8
	var speed:=(5.55 if skiff.complete() else Wright.FAIR_WIND) if wright.raised and v.x>0. else oar
	boat=_course(Vector2(v.x*speed,v.y*oar)*delta)

func move(axis: Vector2,delta: float,power:=false) -> bool:
	motor.running=false
	if axis.is_zero_approx() or preview or still() or home.anchored or passage.leap>0.: return false
	var initial := pos
	var v := axis.normalized()
	if aboard:
		var before:=boat
		_sail(v,delta,power)
		if at_sea() or Route.at_sea(before):
			var report:=route.travel(before,boat,clock().elapsed())
			if report!="": message=report
		elif boat.x>=Passage.LIMIT and v.x>0. and not wright.raised:
			message="逆着这股潮，得按 V 升帆。" if wright.owns_sail() else "顶不住这股潮。傍晚去北坡问问船匠。"
		pos=on_deck()
		if not visited and at_marker():
			visited = true
			message = "航标亮了。灯芯在颤。"
	else:
		var step := v*delta*(4.55 if skill==1 else 3.55)
		if in_port():
			var pieces:=maxi(1,ceili(step.length()/.09))
			for i in pieces:
				for part in [Vector2(step.x/pieces,0),Vector2(0,step.y/pieces)]:
					if Route.port_walk(pos+part): pos+=part
			distance+=pos.distance_to(initial)
			heading=v
			return initial!=pos
		for part in [Vector2(step.x,0),Vector2(0,step.y)]:
			var d:float=(pos+part).distance_to(Wright.CAMP)
			if d<.94 and d<pos.distance_to(Wright.CAMP) and wright.present(clock().minute()): continue
			if Map.safe(pos+part,clock().tide_level()): pos+=part
		distance += pos.distance_to(initial)
	heading = v
	return initial!=pos

func cell() -> Vector2i:
	return Vector2i(0,selected)

func switch_cell():
	if home.anchored or home.screen!="": return
	if skiff.stage>0: return
	if not aboard and nearest()=="slip": selected=1-selected
	elif aboard:
		selected=1-selected
		pos=on_deck()

func prompt() -> String:
	var id := nearest()
	match id:
		"port_dock": return "登上回燕舟    ·    西返无名岛"
		"bell": return "细看铜轨" if exposed() or route.answered else "查看水下的旧坞"
		"market": return "看修船铺的木牌"
		"apprentice": return "同船铺学徒说话"
		"tea": return "读茶铺的留书"
		"flotsam": return "拆下旧渔排上的折板和陶炉"
		"dock": return "登上回燕舟    ·    无名岛在西边" if skiff.complete() else "登筏    ·    无名岛在西边"
		"dew":
			if passage.awakened and passage.planted: return "细看井壁的刻字"
			return "接住一滴灵露" if passage.ready(cycle()) else "听井    ·    明早再结露"
		"step": return "踏潮越过断桥" if passage.awakened else "察看断桥"
		"silk": return "解下红绸，读背面的字"
		"back": return "踏潮回到井边"
	if id=="wright": return "同火边的老人说话" if wright.stage==Wright.Stage.STRANGER else "同邵伯说话"
	if id=="bench": return "查看旧船棚"
	if aboard:
		if port_dock(): return "靠岸    ·    听潮港"
		if at_sea(): return "叩灯寻路"
		if east_dock(): return "靠岸    ·    回潮台"
		if can_land(): return "靠岸"
		if at_marker(): return "再叩一次" if answered else "叩灯听潮"
		if wright.raised: return "叩灯寻渡"
		return "照亮归途" if visited else "循光找航标"
	if id=="tideline" and not exposed(): return "潮沟未露，等潮"
	if id!="slip": return NAMES.get(id,"")
	if skiff.fitting(): return "船身在架上    U 继续造船"
	if skiff.complete(): return "登上回燕舟"
	if craft.lit(): return "登筏出湾" if wright.owns_sail() else "登筏试航"
	if craft.lashed(): return "安灯  ·  "+("北侧" if selected==0 else "南侧")
	if craft.boards().size()==2: return "捆扎浮板"
	if preview: return "放置浮板    Q 换位    Esc 取消"
	return "试放浮板  ·  木 × 2"

func can_land() -> bool:
	return boat.distance_to(home_berth())<1.45

func interact() -> void:
	if still() or home.anchored or passage.leap>0.: return
	var id := nearest()
	if id=="": return
	if in_port():
		match id:
			"port_dock":
				if life.carrying(): life.taken=-1
				aboard=true
				route.west=true
				pos=on_deck()
				heading=Vector2.LEFT
				message="往西南找外礁灯。收帆也能回家。"
			"bell":
				message="铜轨上刻着「东六泊」。按 F 叩钟，替远行的人报平安。" if exposed() or route.answered else "两道铜光沉在水下。退潮才能够着，按 T 等候。"
			"market":
				message="修窗，补帆。掌柜去砚汀送轴套了，怕雨的经纸先搁楼上。"
			"apprentice":
				if route.answered:
					message="「我听见了！今晚过礁的船，总算又有灯领路了。」"
				elif exposed():
					message="「快看脚下那对铜轨！顺着轨子敲一下钟，海那头听得见。」"
				else:
					message="「这灯上的字……东六泊？等水退了，你去看看南边的旧船坞。」"
			"tea":
				message="「邵师傅，岛上那盏灯又亮了。您若听见两响，便是有人平安靠岸。」"
		return
	if id=="flotsam":
		home.kit=true
		message="折板里还夹着根竹钓竿。登船按 G 试装。"
	elif id=="dock":
		aboard=true
		pos=on_deck()
		message="G    抛锚试装侧板" if home.kit and not home.built else "向西划。铜标两侧都能过。"
	elif id=="dew":
		if passage.ready(cycle()):
			passage.choosing=true
			message=""
		elif passage.awakened and passage.planted: message="井壁上刻着『后来的人，也要喝水。』"
		elif protected_now(): message="灯光照到了井边。在这里按 T 就能等到清晨。"
		else: message="水珠还没聚起来。回到灯下，按 T 歇到清晨。"
	elif id=="step":
		if passage.awakened: cross(Passage.LEDGE)
		else: message="对岸系着一条红绸。若能引气入体，也许可以踏水。"
	elif id=="silk":
		passage.thread=true
		message="『爹，鞋跟我补好了，搁在第二块船板底下。』"
	elif id=="back": cross(Passage.EDGE)
	elif id=="bench":
		message="锅底有新灰。棚柱上刻着『酉初生火』。"
	elif id=="wright":
		heading=Vector2.RIGHT if pos.x<Wright.CAMP.x else Vector2.LEFT
		wright.start()
		if passage.thread and not passage.told: wright.topic="silk"
		message=""
	elif id=="signal":
		seen=true
		message = "试航录  ·  机炉可载人登天。仙门只认叩门者本人的境界。"
	elif id=="cave":
		var m: int = clock().minute()
		progress(420-m if m<420 else 1860-m)
		message = "石壁挡住了寂潮。又听见了鸟鸣。"
	elif id=="slip": _build()
	elif id=="tideline" and not exposed(): wait_here()
	elif craft.gather(id): message = REWARD[id]

func twist():
	message = "藤绳  × 1" if craft.twist_rope() else "还需要两根长藤"

func _build():
	if aboard:
		if port_dock():
			aboard=false
			wright.raised=false
			boat=Route.BERTH
			pos=Route.LAND
			message="听潮港    ·    靠稳了。" if route.moored else "听潮港    ·    栈桥南沿，有座缺了槌的潮钟。"
			route.moored=true
			echo=Echo.QUIET
		elif at_sea():
			message=route.sailing_hint(boat)
		elif east_dock():
			aboard=false
			wright.raised=false
			passage.landed=true
			boat=east_berth()
			pos=Passage.LAND
			message="回潮台    ·    井南边搁浅了一副旧渔排。" if not home.kit else "回潮台    ·    靠稳了。"
		elif can_land():
			aboard = false
			wright.raised=false
			boat=home_berth()
			pos = Map.POINTS.slip
			returned = visited
			message="已返航    ·    回燕舟系在下水口" if skiff.complete() else "已返航    ·    筏与灯都留在下水口"
			if route.answered: message="无名岛    ·    旧灯微微一晃。两声，是报平安。"
		else: message = "靠近东边的木栈或西边的下水口"
	elif craft.lit():
		if skiff.fitting():
			yard("open")
			return
		aboard = true
		pos=on_deck()
		message = "按 V 升帆，从铜标的北侧或南侧绕过。" if wright.owns_sail() else "向东寻找航标"
	elif craft.lashed():
		if not craft.mount_lamp(cell()): message = "安灯需要一盏旧灯和一根藤绳"
		else: message = ""
	elif craft.boards().size()==2:
		message = "两块浮板已系紧" if craft.lash() else "需要一根藤绳    ·    按 R 搓绳"
	elif not preview:
		if craft.boards().has(cell()): switch_cell()
		preview = true
	elif craft.place(cell(),Map.AREA):
		preview = false
		message = "已放下第%s块浮板" % ("一" if craft.boards().size()==1 else "二")
		if craft.boards().size()==1: switch_cell()
	else: message = "这处已经有浮板" if craft.boards().has(cell()) else "需要两份漂木"

func recover():
	if rig.busy() or nearest()!="slip" or aboard: return
	if skiff.stage>0:
		message="甲板已入榫。按 U 回船架。" if skiff.fitting() else "旧灯和甲板已经固定在回燕舟上。"
		return
	preview = false
	if craft.remove_lamp():
		echo=Echo.QUIET
		message="收回旧灯与藤绳"
	elif craft.unlash(): message="解开藤绳"
	elif craft.recover(cell()): message="收回两份木料"
	else: message="此处没有浮板    ·    按 Q 换位"

func snapshot() -> Dictionary:
	return {"version":1,"pos":[pos.x,pos.y],"boat":[boat.x,boat.y],"aboard":aboard,
		"answered":answered,"wright":wright.record(),"passage":passage.record(),"home":home.record(),"whale":whale.record(),"rig":rig.record(),
		"seen":seen,"visited":visited,"returned":returned,"skill":skill,"robe":robe,"selected":selected,
		"elapsed":clock().elapsed(),"exposure":exposure,"craft":craft.record(),"motor":motor.record(),"net":net.record(),"skiff":skiff.record(),"route":route.record(),"quay":life.record()}

static func restore(s: Dictionary):
	if not s.get("craft") is Dictionary: return null
	for field in ["seen","aboard","visited","returned"]:
		if not s.get(field) is bool: return null
	for field in ["elapsed","exposure","skill","selected","version"]:
		var n = s.get(field)
		if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(n) or n<0 or n>100000000 or int(n)!=n:
			return null
	if s.version!=1 or s.exposure>=45 or s.skill>1 or s.selected>1: return null
	for field in ["pos","boat"]:
		if not s.get(field) is Array or s[field].size()!=2: return null
		for n in s[field]:
			if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(n) or absf(n)>80: return null
	var fresh := new()
	var loadout = Light.rebuild(s.craft,Map.AREA,int(s.elapsed))
	if loadout==null: return null
	fresh.craft=loadout
	loadout.first_lit.connect(fresh._title)
	fresh.clock().occurred.connect(fresh._event)
	fresh.pos=Vector2(s.pos[0],s.pos[1])
	fresh.boat=Vector2(s.boat[0],s.boat[1])
	fresh.seen=s.seen
	fresh.visited=s.visited
	if not s.get("answered",false) is bool: return null
	fresh.answered=s.get("answered",false)
	if fresh.answered and (not s.visited or not s.craft.ever): return null
	fresh.returned=s.returned
	fresh.aboard=s.aboard
	fresh.skill=int(s.skill)
	var saved_robe=s.get("robe", ROBES[0])
	if not saved_robe is String or saved_robe not in ROBES: return null
	fresh.robe=saved_robe
	fresh.exposure=int(s.exposure)
	fresh.selected=int(s.selected)
	if s.returned and not s.visited: return null
	if s.has("wright") and not fresh.wright.restore(s.wright,s.aboard,fresh.answered and s.returned,int(s.elapsed)): return null
	if s.has("passage") and not fresh.passage.restore(s.passage,fresh.cycle(),fresh.wright.owns_sail()): return null
	if s.has("home") and not fresh.home.restore(s.home,fresh.passage.landed,s.aboard,fresh.wright.raised): return null
	if s.has("whale") and not fresh.whale.restore(s.whale,int(s.elapsed),s.craft.ever): return null
	if s.has("rig") and not fresh.rig.restore(s.rig,s.craft.ever,int(s.elapsed)): return null
	var winch_date:int=fresh.rig.dates[1] if fresh.rig.stage>=Rig.Stage.WINCH else -1
	if s.has("net") and not fresh.net.restore(s.net,fresh.clock().timeline,winch_date,fresh.home.invited,fresh.whale): return null
	var drive_date:int=fresh.rig.dates.back() if fresh.rig.stage==Rig.Stage.DRIVE else -1
	if s.has("motor") and not fresh.motor.restore(s.motor,int(s.elapsed),fresh.seen,drive_date,fresh.home.built): return null
	if s.has("skiff") and not fresh.skiff.restore(s.skiff,fresh.passage.landed,loadout.lit(),not s.aboard and not fresh.offshore()): return null
	if not fresh.route.restore(s.get("route",fresh.route.record()),int(s.elapsed),fresh.skiff.complete(),fresh.boat): return null
	if not s.has("route") and Route.at_sea(fresh.boat): return null
	if s.has("quay") and not fresh.life.restore(s.quay,int(s.elapsed),fresh.route.moored,fresh.route.first): return null
	if fresh.life.carrying() and not fresh.in_port(): return null
	if fresh.skiff.complete():
		var d:Vector2=(fresh.boat-Map.MARKER).abs()
		if d.x<Map.Skiff.CLEARANCE.x-.001 and d.y<Map.Skiff.CLEARANCE.y-.001: return null
	if s.aboard:
		if not loadout.lit(): return null
		if not fresh.at_sea() and (fresh.boat.x<fresh.home_berth().x-.001 or fresh.boat.x>fresh.east_berth().x+.001 or fresh.boat.y< -5.): return null
		if fresh.boat.x>Passage.LIMIT+.001 and not fresh.wright.owns_sail(): return null
		if not fresh.pos.is_equal_approx(fresh.on_deck()): return null
	elif fresh.in_port():
		if not fresh.route.moored or not fresh.boat.is_equal_approx(Route.BERTH) or not Route.port_walk(fresh.pos): return null
	elif fresh.offshore():
		if not loadout.lit() or not fresh.passage.landed or not fresh.boat.is_equal_approx(fresh.east_berth()): return null
		if not Passage.walkable(fresh.pos) or fresh.pos.x>34. and not fresh.passage.awakened: return null
	elif not fresh.boat.is_equal_approx(fresh.home_berth()) or not Map.safe(fresh.pos,loadout.clock.tide_level()):
		return null
	return fresh
