extends RefCounted
const K=preload("res://core/skiff.gd")
const INK:=Color("0e2126f0")
const PAPER:=Color("fff2d4")
const GOLD:=Color("eac18a")
const JADE:=Color("9fe1ce")
const CLOSE:=Rect2(1190,50,168,48)
const FIT:=Rect2(975,742,276,69)
const PAINT:=Rect2(190,751,187,54)
const UNDO:=Rect2(976,821,276,42)
const TAKE:=Rect2(510,692,420,48)
const CAPTIONS:=["把两块旧浮板铺进船中。","杉板依肋弯合，旧灯移上船头。","系上舵索，把红边帆穿进竹骨。","划行更快，顺风更快。无油也能返航。"]

static func hint(s)->String:
	if not s.yard_available(): return ""
	var i:int=s.skiff.nearby(s.pos)
	if i>=0: return "U     取"+K.STOCK[i]
	if s.nearest()=="slip" and s.craft.lit():
		if s.skiff.complete(): return "U     回燕舟    ·    换漆"
		if s.skiff.fitting(): return "U     继续造船"
		return "U     改筏为舟"
	return ""

static func click(game,p:Vector2)->bool:
	var s=game.s
	if not s.skiff.open:
		if game.hide_hud or game.open or not TAKE.has_point(p) or hint(s)=="": return false
		game.yard_action("open")
		return true
	if CLOSE.has_point(p): game.yard_action("exit")
	elif PAINT.has_point(p): game.yard_action("paint")
	elif UNDO.has_point(p): game.yard_action("undo")
	elif FIT.has_point(p): game.yard_action("exit" if s.skiff.complete() else "fit")
	return true

static func guide(h,s):
	if not s.yard_available(): return
	var tip:=hint(s)
	if tip!="":
		h.panel(TAKE.position,TAKE.size,INK)
		h.txt(Vector2(720,724),tip,19,JADE,1)
	elif not s.skiff.complete():
		h.txt(Vector2(54,139),"造舟    "+s.skiff.next_site()+"    U",17,JADE,0,true)
	for pile in h.game.world.skiff.salvage:
		if not pile.visible: continue
		var at:Vector2=h.game.world.cam.unproject_position(pile.global_position+Vector3.UP*(1.+.054*sin(h.clock*3.)))-Vector2(h.left,h.top)
		if Rect2(60,162,1320,511).has_point(at):
			h.diamond(at,8.,INK)
			h.diamond(at,5.,JADE)

static func draw(h,s):
	var k=s.skiff
	var ready:bool=k.salvaged==K.ALL
	h.title(Vector2(86,91),"回 燕 舟",38,PAPER)
	h.txt(Vector2(88,127),"无名岛    /    旧船架",18,GOLD,0,true)
	h.panel(CLOSE.position,CLOSE.size,INK)
	h.txt(CLOSE.get_center()+Vector2(0,7),"Esc    离开",18,PAPER,1)
	for i in 3:
		var x:=518.+i*204.
		var tone:=JADE if k.stage>i else (GOLD if k.stage==i else Color("e8e2d0"))
		if i>0: h.bar(Vector2(x-139,75),Vector2(x-65,75),GOLD)
		h.diamond(Vector2(x-49,75),6.,tone)
		h.txt(Vector2(x+15,82),K.STEP[i],21,tone,1,true)
	h.panel(Vector2(156,703),Vector2(1128,153),INK)
	h.bar(Vector2(408,726),Vector2(408,833),Color("e7c38f58"))
	h.panel(PAINT.position,PAINT.size,Color("123e40" if k.paint==0 else "782e24"))
	h.txt(PAINT.get_center()+Vector2(0,7),"Q    "+K.PAINT[k.paint]+"    换漆",18,PAPER,1)
	if ready:
		h.title(Vector2(450,768),"回燕舟    ·    已下水" if k.complete() else "第"+["一","二","三"][k.stage]+"道工序",26,GOLD)
		h.txt(Vector2(450,809),CAPTIONS[k.stage],19,PAPER)
		h.panel(FIT.position,FIT.size,Color("904029" if k.stage==2 else "22514d"))
		h.txt(FIT.get_center()+Vector2(0,8),"E     "+("回到岸上" if k.complete() else K.STEP[k.stage]),22,PAPER,1)
		if k.fitting(): h.txt(Vector2(1114,846),"X    拆回上一步",16,GOLD,1)
	else:
		for i in 3:
			var x:=550.+i*274.
			h.txt(Vector2(x,766),K.STOCK[i],23,JADE if k.has(i) else GOLD,1)
			h.txt(Vector2(x,810),"已收好" if k.has(i) else K.PLACE[i]+"    U 取材",18,PAPER,1)
