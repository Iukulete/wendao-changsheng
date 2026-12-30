extends RefCounted
## A single catch is spent on exactly one choice. Show the resulting stock, not just the recipe.
const Print=preload("res://view/folio.gd")
const Instruments=preload("res://view/instruments.gd")
const Motor=preload("res://core/oil_motor.gd")
const Home=preload("res://core/boat_home.gd")
const SWAP:=Rect2(887,642,166,54)
const CLOSE:=Rect2(1058,642,129,54)
const ACT:=["one","two","oil"]
const NAMES:=["趁热喝","请邵伯上船","熬鱼油"]
const DISABLED:=Color("63665b")

static func count(s)->int:
	return 3 if s.motor.installed() else 2

static func cell(s,i:int)->Rect2:
	var step:=948./count(s)
	return Rect2(246.+step*i,705.,step-12.,108.)

static func enabled(s,i:int)->bool:
	var h=s.home
	if h.screen!="cook" or not h.anchored or h.fish[h.dish]<1: return false
	if i==0: return true
	if i==1: return h.can_host(s.boat,s.clock().minute(),s.home_berth())
	return i==2 and h.built and h.dish==1 and s.motor.space()

static func reason(s,i:int)->String:
	var h=s.home
	if i==1 and not enabled(s,i):
		if not s.can_land(): return "回无名岛泊位请客"
		return "17:00 至 22:50 可请客"
	if i==2:
		if h.dish!=1: return "只取灯鳞鱼的腹脂"
		if not s.motor.space(): return "油箱须空出 %d 格"%Motor.BATCH
		return "余油  %s → %s 格"%[Instruments.amount(s.motor.fuel),Instruments.amount(minf(Motor.CAPACITY,s.motor.fuel+Motor.BATCH))]
	return "余温  %d → %d 分钟"%[h.warmth,maxi(h.warmth,Home.WARMTH[h.dish])]

static func click(game,p:Vector2):
	var s=game.s
	if CLOSE.has_point(p): game.deck_action("cancel")
	elif SWAP.has_point(p) and s.home.fish[1-s.home.dish]>0: game.deck_action("swap")
	else:
		for i in count(s):
			if cell(s,i).has_point(p) and enabled(s,i):
				game.deck_action(ACT[i])
				return

static func bowl(h,p:Vector2,c:Color):
	h.draw_arc(p,15.,.09,PI-.09,28,c,1.9,true)
	h.bar(p-Vector2(16,0),p+Vector2(16,0),c,2.)
	h.bar(p+Vector2(-8,16),p+Vector2(8,16),c,2.)
	for i in [-1.,1.]:
		var line:=PackedVector2Array()
		for j in 11:
			line.append(p+Vector2(5*i+1.7*sin(j*.61+h.clock*2.4+i),-4.-j*1.34))
		h.draw_polyline(line,c,1.55,true)

static func option(h,s,i:int,mouse:Vector2):
	var rect:=cell(s,i)
	var active:=enabled(s,i)
	var hover:=rect.has_point(mouse) and active
	var col:=Print.JADE if active else DISABLED
	var a:=rect.position
	var ink:=Print.INK if active else DISABLED
	var bg:=Color("d3dfd0") if hover else (Color("fff9e79a") if active else Color("938d7214"))
	h.draw_rect(rect,bg)
	h.draw_rect(rect,Color(col,.91 if hover else .46),false,1.6 if hover else 1.,true)
	if active: h.bar(a+Vector2(0,1),a+Vector2(rect.size.x,1),col,2.3)
	var icon:=a+Vector2(42,52)
	if i==0: bowl(h,icon,col)
	elif i==1:
		bowl(h,icon-Vector2(9,10),col)
		bowl(h,icon+Vector2(10,12),col)
	else:
		Print.trace(h,icon,[[-7,-20],[7,-20],[7,-10],[14,-4],[14,19],[-14,19],[-14,-4],[-7,-10],[-7,-20]],col)
		h.bar(icon+Vector2(-9,-16),icon+Vector2(9,-16),col,2.)
		h.draw_arc(icon+Vector2(0,8),5.,-.45,PI+.45,18,col,1.7,true)
		Print.trace(h,icon,[[-5,6],[0,-2],[5,6]],col,1.7)
	h.title(a+Vector2(79,45),NAMES[i],23,ink)
	h.txt(a+Vector2(79,82),reason(s,i),17,col)
	Print.key(h,Vector2(rect.end.x-30,a.y+31),str(i+1),col,31.)

static func draw(h,s):
	var b=s.home
	var mouse:Vector2=h.get_local_mouse_position()-Vector2(h.left,h.top)
	h.draw_rect(Rect2(226,633,988,243),Color("916f42bf"),false,1.5,true)
	h.draw_rect(Rect2(232,639,976,231),Color("98795868"),false,1.,true)
	Print.icon(h,Vector2(272,669),"fish",Print.JADE)
	h.title(Vector2(313,679),"船尾陶炉",26,Print.INK)
	h.bar(Vector2(450,657),Vector2(450,681),Print.LINE)
	h.title(Vector2(476,678),Home.FISH[b.dish],23,Print.VERMILION)
	h.txt(Vector2(594,676),"鱼篓存 %d 尾    ·    本次用一尾"%b.fish[b.dish],17,Print.LIGHT)
	if b.fish[1-b.dish]>0:
		Print.key(h,Vector2(929,670),"Q",Print.JADE)
		h.txt(Vector2(961,677),"换鱼",17,Print.JADE)
	Print.key(h,Vector2(1082,670),"Esc",Print.LIGHT,52.)
	h.txt(Vector2(1121,677),"返回",17,Print.LIGHT)
	for i in count(s): option(h,s,i,mouse)
	var foot:="鱼汤余温只在离灯遇寂潮时消耗，清晨散尽。"
	if enabled(s,1) and not b.invited:
		foot="多摆一只碗，正好问问邵伯，夜里怎么下鱼笼。"
	elif enabled(s,2):
		var shortage:float=s.reserve_home()-s.motor.fuel
		if shortage>0.:
			foot="返港尚缺 %.1f 格。"%(ceilf(shortage*10.)/10.)+("这一尾能补足，熬油后就不能用它煮汤了。" if shortage<=Motor.BATCH else "熬油后仍要脚踏一段。")
		else: foot="余油足够返港。喝汤可留住暖意，熬油可备下次出航。"
	h.txt(Vector2(720,851),foot,18,Print.INK,1,false,h.journal_face)
