extends RefCounted
const Rig=preload("res://core/salvage.gd")
const Motor=preload("res://core/oil_motor.gd")
const Wright=preload("res://core/shipwright.gd")
const Plate=preload("res://view/engine_plate.gd")
const Print=preload("res://view/folio.gd")
const Instruments=preload("res://view/instruments.gd")
const BUTTON:=Rect2(820,668,478,68)
const SWITCH:=Rect2(811,742,501,62)
const CLOSE:=Rect2(1233,118,86,60)
const BRASS=Color("f1cd88")
const JADE=Color("90dbbf")
const INK=Color("0b1e25f6")
const TASK=["拾起轴承","装上手摇绞盘","放钩打捞","装上脚踏明轮"]
const SKETCH=["晒架边的铁匣","甲七号轴承","手摇绞盘","折叶传动箱","脚踏明轮"]

static func hint(h,s):
	var job:int=s.rig_work()
	var task:int=s.motor_work()
	h.txt(Vector2(1151,63),"I   机务",18,BRASS if job or task else h.WHITE,2,true)
	if task!=Motor.Work.NONE:
		h.panel(Vector2(548,686),Vector2(344,48),INK)
		h.txt(Vector2(720,718),"I    开启巡标所的维护箱" if task==Motor.Work.SALVAGE else "I    主机接入明轮",21,JADE,1)
		return
	if job==Rig.Work.CLUTCH:
		if s.motor.installed(): Instruments.fuel(h,s)
		else:
			h.txt(Vector2(1385,98),"备用机线索    ·    北坡浮标" if s.motor.found<0 else "回无名岛下水口接轴",17,BRASS,2,true)
			h.txt(Vector2(1385,127),"脚踏    Z  切换划桨" if s.rig.engaged else "划桨    Z  接合明轮",17,JADE,2,true)
	elif job!=Rig.Work.NONE:
		var msg:String=TASK[job-1]
		h.panel(Vector2(581,686),Vector2(278,48),INK)
		h.txt(Vector2(720,718),"I     "+msg,21,JADE,1)
	elif s.aboard and s.rig.stage==Rig.Stage.WINCH and s.boat.x<17.:
		var diff:Vector2=Rig.MOORING-s.boat
		var dir:="东" if diff.x>0 else "西"
		if absf(diff.y)>absf(diff.x): dir="南" if diff.y>0 else "北"
		h.txt(Vector2(1385,98),"红绳    往"+dir+"划",17,JADE,2,true)



static func available(s)->bool:
	return s.seen or s.rig.stage==Rig.Stage.DRIVE or s.nearest()=="signal"

static func preferred(s)->int:
	if s.motor_work()!=Motor.Work.NONE or s.nearest()=="signal": return 1
	if s.motor.installed() and s.rig_work()==Rig.Work.NONE: return 1
	return 0

static func turn(h):
	if not available(h.game.s): return
	h.plate=1-h.plate
	h.plate_time=0.

static func actionable(h,s)->bool:
	if s.motor_work()!=Motor.Work.NONE: return h.plate==1
	return h.plate==0 and s.rig_work()!=Rig.Work.NONE

static func click(h,p:Vector2):
	if CLOSE.has_point(p): h.game.s.rig.stow()
	elif BUTTON.has_point(p): h.game.ledger_action()
	elif SWITCH.has_point(p): turn(h)

static func details(s,engine:bool)->Array:
	if engine:
		if s.motor_work()==Motor.Work.SALVAGE:
			return ["封存的备用机","待取","风轮折损，启用备机。值夜人留油一罐。","维护箱里有一台小型杂油机。","给浮标供电的备用油还没开封。"]
		if s.motor.found<0:
			return ["巡标所的机箱","待查","北坡的铜环早已不转，箱上的封条却还在。","去船棚东边的气象浮标，按 E 读试航录。","再按 I 查看机箱。"]
		if not s.motor.installed():
			return ["乙三号备用机","已取","卸开发电端，露出一道熟悉的轴槽。","装好脚踏明轮后，回无名岛下水口接轴。","原来的踏板可以留着。"]
		if not s.craft.lit():
			return ["乙三号杂油机","收存","主机已连同明轮收好。","在无名岛下水口重新扎筏、安灯。","装回后保留原有余油。"]
		return ["乙三号杂油机","在舟","海上无风的时候，也能赶在天黑前回家了。","按住 Shift 用油，松开改脚踏。出湾要升帆。","灯鳞鱼可在陶炉熬油。" if s.home.kit else "回潮台旧渔排上的陶炉，可用来熬鱼油。"]
	var r=s.rig
	if r.stage>=Rig.Stage.WINCH and not s.craft.lit():
		return [SKETCH[r.stage],"收存","旧机件都收好了。","回无名岛下水口重新扎筏、安灯。","装回后仍是原来那套机件。"]
	match r.stage:
		Rig.Stage.BURIED: return [SKETCH[0],"待查","细沙里露出半枚铜环。","去西北晒架脚边，拨开沙子取出轴承。","不用拆架，旧卷筒也在一旁。"]
		Rig.Stage.BEARING: return [SKETCH[1],"已取","抹去盐霜，滚珠还转得动。","先扎筏安灯，再去无名岛下水口。","把旧卷筒和轴承装回去。"]
		Rig.Stage.WINCH: return [SKETCH[2],"起重","铜标西侧，有根打了死结的红绳。","从下水口往东划。贴近红绳，收帆下钩。","先挂低档。货物离底后再换快档。"]
		Rig.Stage.CARGO: return [SKETCH[3],"在舟","箱盖内侧刻着一行字。『无风亦可还乡。』","把机箱带回无名岛下水口。","将踏板和折叶接上轴。"]
	return [SKETCH[4],"接合" if r.engaged else "脱开","踏动明轮，逆风回港也快了。","Z 切换明轮与划桨，V 升降红边帆。","北坡浮标旁还藏着一台备用机。" if s.motor.found<0 else "按 Q 翻阅巡标所的主机图。"]

static func equipment(h,s,engine:bool):
	if engine:
		if s.motor.found<0:
			h.title(Vector2(820,523),"备用油封存记录",22,Print.JADE)
			h.txt(Vector2(820,575),"值夜留用    ·    仅存一罐",19,Print.LIGHT)
			return
		h.title(Vector2(820,512),"油箱存量",22,Print.JADE)
		h.count_text(Vector2(1294,512),"%s  /  %d 格"%[Instruments.amount(s.motor.fuel),Motor.CAPACITY],22,Print.INK,2)
		for i in int(Motor.CAPACITY):
			var p:=Vector2(820+i*40.,543)
			var frac:=clampf(s.motor.fuel-i,0.,1.)
			h.draw_rect(Rect2(p,Vector2(34,10)),Color("48594735"))
			if frac>0.: h.draw_rect(Rect2(p,Vector2(frac*34.,10)),Print.VERMILION if s.motor.fuel<=Motor.WARNING else Print.JADE)
		var info:="熬油一尾可添 %d 格    ·    机航速度 %.1f"%[Motor.BATCH,Motor.SPEED]
		if s.aboard and not s.can_land(): info="无名岛返港预留    %.1f 格"%s.reserve_home()
		h.txt(Vector2(820,598),info,18,Print.LIGHT)
	elif s.rig.stage==Rig.Stage.DRIVE:
		for i in 3:
			var p:=Vector2(826+i*162.,527.)
			h.txt(p,["划桨","脚踏","东行顺风"][i],18,Print.LIGHT)
			h.count_text(p+Vector2(0,59),"%.1f"%[Wright.ROW_SPEED,Rig.PEDAL,Wright.FAIR_WIND][i],35,Print.INK)
			if i<2: h.bar(p+Vector2(124,-20),p+Vector2(124,66),Print.LINE)
	else:
		h.title(Vector2(820,519),"工序",22,Print.JADE)
		h.bar(Vector2(841,553),Vector2(1260,553),Print.LINE,2.)
		for i in 4:
			var p:=Vector2(841+i*139.,553)
			var col:=Print.JADE if i<s.rig.stage else (Print.VERMILION if i==s.rig.stage else Print.LIGHT)
			h.diamond(p,7. if i==s.rig.stage else 4.,col)
			h.txt(p+Vector2(0,42),["取轴","修绞盘","起货","装明轮"][i],18,col,1)



static func draw(h,s):
	if s.rig.hauling:
		Instruments.haul(h,s.rig)
		return
	var engine:bool=h.plate==1
	var entry:=details(s,engine)
	Plate.draw(h,s)
	h.bar(Vector2(768,84),Vector2(768,816),Print.EDGE,2.)
	h.bar(Vector2(783,91),Vector2(783,809),Print.LINE)
	h.draw_rect(Rect2(84,84,1272,732),Color("c3ad79ba"),false,1.6,true)
	h.title(Vector2(820,157),"舟中机务",25,Print.JADE)
	h.txt(Vector2(975,156),"卷二    备用动力" if engine else "卷一    人力传动",17,Print.LIGHT)
	Print.key(h,Vector2(1269,148),"Esc",Print.LIGHT,54.)
	h.bar(Vector2(819,188),Vector2(1299,188),Print.LINE)
	h.title(Vector2(819,267),entry[0],41,Print.INK)
	Print.chop(h,Vector2(1276,254),entry[1])
	var serial:=Motor.PLATE if engine else Rig.PLATE
	if engine and s.motor.found<0 and s.motor_work()==Motor.Work.NONE: serial="东六泊巡标所    ·    退役备件"
	if not engine and s.rig.stage==0 and s.rig_work()==Rig.Work.NONE: serial="铭牌覆着一层沙"
	h.txt(Vector2(820,310),serial,17,Print.LIGHT)
	h.txt(Vector2(820,372),entry[2],20,Print.JADE,0,false,h.journal_face)
	h.txt(Vector2(820,414),entry[3],19,Print.INK)
	h.txt(Vector2(820,446),entry[4],19,Print.INK)
	h.bar(Vector2(820,471),Vector2(1295,471),Print.LINE)
	equipment(h,s,engine)
	var action:="合上图册"
	if actionable(h,s):
		var job:int=s.rig_work()
		if engine: action="取出备用机与封存油" if s.motor_work()==Motor.Work.SALVAGE else "接入明轮"
		elif job==Rig.Work.CLUTCH: action="脱开明轮" if s.rig.engaged else "接合明轮"
		else: action=TASK[job-1]
	Print.command(h,BUTTON,action,"E")
	if available(s): h.txt(Vector2(1059,782),"Q    翻至人力传动" if engine else "Q    翻至备用动力",18,Print.JADE,1)
	else: h.txt(Vector2(1059,782),"I    合上机务图册",17,Print.LIGHT,1)

