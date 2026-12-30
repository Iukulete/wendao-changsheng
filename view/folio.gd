extends RefCounted
## Shared print colours, die-cut controls and small engraved signs.
const INK:=Color("193b3b")
const LIGHT:=Color("49625e")
const JADE:=Color("1a6963")
const LINE:=Color("53695a58")
const VERMILION:=Color("a33829")
const IVORY:=Color("fff1cd")
const EDGE:=Color("b98e55")
const EMPTY:=Color("68756b")

static func key(h,p:Vector2,label:String,col:Color,w:=36.):
	h.draw_rect(Rect2(p-Vector2(w*.5,14),Vector2(w,28)),Color(col,.68),false,1.25,true)
	h.count_text(p+Vector2(0,6),label,16,col,1)

static func chop(h,p:Vector2,words:String):
	var q:=PackedVector2Array([Vector2(-17,-30),Vector2(16,-29),Vector2(17,27),Vector2(12,30),Vector2(-16,29)])
	for i in q.size(): q[i]+=p
	h.draw_colored_polygon(q,VERMILION)
	h.draw_rect(Rect2(p-Vector2(13,26),Vector2(26,52)),Color("ffdbabc4"),false,1.,true)
	h.title(p+Vector2(0,-3),words.left(1),19,IVORY,1)
	h.title(p+Vector2(0,20),words.right(1),19,IVORY,1)

static func command(h,rect:Rect2,label:String,k:String):
	var a:=rect.position
	var b:=rect.end
	var c:=rect.get_center()
	var hover:=rect.has_point(h.get_local_mouse_position()-Vector2(h.left,h.top))
	var pts:=PackedVector2Array([a+Vector2(9,0),Vector2(b.x-9,a.y),Vector2(b.x,a.y+9),b-Vector2(0,9),b-Vector2(9,0),Vector2(a.x+9,b.y),Vector2(a.x,b.y-9),a+Vector2(0,9)])
	h.draw_colored_polygon(pts,Color("236659") if hover else INK)
	for dy in [-1.,1.]:
		var y:float=c.y+dy*(rect.size.y*.5-4.)
		h.bar(Vector2(a.x+11,y),Vector2(b.x-11,y),Color("deb376a4"))
	h.diamond(Vector2(a.x+28,c.y),4.,EDGE)
	h.title(c+Vector2(-12,8),label,23,IVORY,1)
	key(h,Vector2(b.x-42,c.y),k,IVORY,61. if k=="Enter" else 42.)

static func border(h):
	for i in 3:
		var center:=Vector2(394,436)
		h.draw_arc(center,313.+i*8.,2.7,6.36,164,Color("d8b57649" if i!=1 else "d8b57690"),1.,true)
	for i in 36:
		var u:=Vector2.from_angle(PI*(1.+i/36.))
		h.bar(Vector2(394,436)+u*326.,Vector2(394,436)+u*(344. if i%6==0 else 334.),Color("e0be8273"),1.3)
	h.bar(Vector2(799,-h.top),Vector2(799,900+h.top),EDGE,2.)
	h.bar(Vector2(812,-h.top),Vector2(812,900+h.top),Color("977754aa"))
	# Tide lines continue into wider windows. Their hue comes from the page wash.
	for i in 8:
		var points:=PackedVector2Array()
		for j in 96:
			var x:=813.+j*7.+j*maxf(0.,h.left/92.)
			var y:=880.-(i+1)*7.+14.*sin(j*.133+i*.084)+8.*cos(j*.21)+.024*(x-1030.)
			points.append(Vector2(x,y))
		h.draw_polyline(points,Color("46766b24"),1.,true)

static func tabs(h,s):
	border(h)
	chop(h,Vector2(877,76),"归舟")
	var location:="回潮台" if s.offshore() else ("东六泊" if s.aboard else "无名岛")
	h.title(Vector2(915,81),location,32,INK)
	var m:int=s.clock().minute()
	h.txt(Vector2(1049,80),"第 %d 日    %02d:%02d"%[s.clock().day(),m/60,m%60],17,LIGHT)
	key(h,Vector2(1341,72),"Esc",LIGHT,57.)
	h.bar(Vector2(855,209),Vector2(1341,209),LINE)
	for i in 4:
		var x:=902.+128.*i
		var active:bool=h.game.page==i
		var hover:=Rect2(x-64.,131.,128.,78.).has_point(h.get_local_mouse_position()-Vector2(h.left,h.top))
		var col:=VERMILION if active else (JADE if hover else LIGHT)
		h.title(Vector2(x,178),["行囊","状态","身法","手记"][i],30 if active else 24,col,1)
		if active:
			h.bar(Vector2(x-42,208),Vector2(x+42,208),col,2.)
			h.diamond(Vector2(x,208),5.,col)

static func trace(h,o:Vector2,points:Array,c:Color,w:=2.):
	var poly:=PackedVector2Array()
	for p in points: poly.append(o+Vector2(p[0],p[1]))
	h.draw_polyline(poly,c,w,true)

static func icon(h,o:Vector2,id:String,c:Color):
	var accent:=VERMILION if c!=EMPTY else c
	match id:
		"old_lamp":
			h.draw_arc(o+Vector2(0,-6),13.,PI,TAU,24,c,1.8,true)
			trace(h,o,[[-14,-7],[-7,-12],[7,-12],[14,-7],[-14,-7]],c)
			trace(h,o,[[-11,-7],[-8,11],[8,11],[11,-7]],c)
			trace(h,o,[[-14,16],[-7,11],[7,11],[14,16],[-14,16]],c)
			h.diamond(o+Vector2(0,2),5.,accent)
		"wood":
			for i in 2:
				var p:=o+Vector2(-10+5*i,3+9*i)
				var end:=p+Vector2(21,-14)
				h.draw_arc(p,5.3,0.,TAU,16,c,1.7,true)
				h.draw_circle(p,1.85,accent)
				trace(h,p,[[-3,-4],[18,-18],[23,-17],[26,-12],[24,-9],[3,4]],c,1.65)
				h.bar(p+Vector2(6,-5),end-Vector2(2,0),Color(c,.63),1.)
		"vine":
			trace(h,o,[[-13,17],[-5,10],[0,4],[3,-8],[12,-16]],c)
			trace(h,o,[[0,3],[-8,1],[-13,-5],[-14,-12],[-4,-9],[0,3]],c)
			trace(h,o,[[-4,9],[5,3],[15,3],[10,10],[2,12],[-4,9]],c)
			h.diamond(o+Vector2(6,-12),3.,accent)
		"rope":
			for i in 3:
				h.draw_arc(o+Vector2(i-2,-1),6.+i*4.,-.45,5.74,36,c,1.85,true)
			trace(h,o,[[5,-4],[9,4],[18,12],[13,16]],c)
			trace(h,o,[[-13,3],[-5,9],[-2,15]],accent,3.)
		"fish":
			trace(h,o,[[-17,-5],[-9,0],[-3,-6],[9,-9],[17,-3],[13,5],[4,8],[-9,4],[-16,10],[-15,2],[-17,-5]],c)
			trace(h,o,[[7,-8],[5,-1],[9,6]],c,1.5)
			h.draw_circle(o+Vector2(11,-3),1.9,accent)
			h.bar(o+Vector2(-6,11),o+Vector2(12,11),c,1.)
		"step","wind":
			trace(h,o,[[-17,11],[-10,5],[-6,-9],[5,-12],[9,-3],[7,5],[13,7],[16,11],[15,14],[-16,14],[-17,11]],c)
			trace(h,o,[[-7,-4],[3,-1],[8,-4]],accent)
			if id=="wind":
				for i in 3: h.bar(o+Vector2(-20,-10+i*5),o+Vector2(-10-i,-11+i*5),c,1.5)
				h.diamond(o+Vector2(13,-13),4.,accent)

static func inventory(h,s):
	var items:=["old_lamp","wood","vine","rope"]
	var names:=["铜制旧灯","漂木","长藤","藤绳"]
	if s.home.kit:
		items.append("fish")
		names.append("鱼篓")
	h.title(Vector2(868,269),"随身物品",27,INK)
	h.txt(Vector2(1324,266),"存量",16,LIGHT,2)
	for i in items.size():
		var y:=318.+i*(59. if s.home.kit else 74.)
		var count:int=s.home.load_count() if items[i]=="fish" else s.craft.count(items[i])
		var ink:=INK if count else EMPTY
		icon(h,Vector2(890,y),items[i],ink)
		h.txt(Vector2(934,y+8),names[i],21,ink)
		if items[i]=="fish": h.txt(Vector2(1018,y+7),"银鲫 %d   灯鳞鱼 %d"%s.home.fish,17,LIGHT)
		h.count_text(Vector2(1318,y+9),str(count),24,ink,2)
		h.bar(Vector2(868,y+28),Vector2(1320,y+28),LINE)
	var msg:="红绸背面，有一行小字。" if s.passage.thread and not s.passage.told else "两根长藤可搓成一根藤绳，用来扎筏、系灯。"
	h.txt(Vector2(867,631),msg,19,JADE,0,false,h.journal_face)

static func skills(h,s):
	h.title(Vector2(868,270),"行走身法",27,INK)
	for i in 2:
		var y:=337.+i*137.
		var selected:bool=s.skill==i
		var col:=JADE if selected else LIGHT
		h.draw_arc(Vector2(900,y+14),38.,0.,TAU,48,Color(col,.46),1.3,true)
		icon(h,Vector2(900,y+14),"wind" if i else "step",col)
		h.title(Vector2(965,y+9),"轻身步" if i else "平步",26,INK)
		if selected:
			h.diamond(Vector2(1244,y),4.,VERMILION)
			h.txt(Vector2(1317,y+6),"已装备",17,VERMILION,2)
		h.txt(Vector2(965,y+48),"足尖借力，陆上加快约 28%。" if i else "稳稳落脚，方便拾取与造筏。",18,LIGHT)
		h.bar(Vector2(866,y+83),Vector2(1320,y+83),LINE)
	h.txt(Vector2(866,630),"踏潮   断桥或潮沟两端按空格，借水而行。" if s.passage.awakened else "雾气散去，水下的暗礁仍依稀可见。",19,JADE,0,false,h.journal_face)
