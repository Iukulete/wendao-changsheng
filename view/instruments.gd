extends RefCounted
## Brass instruments share a 270-degree sweep. The needle shows the actual reading.
const Motor=preload("res://core/oil_motor.gd")
const Rig=preload("res://core/salvage.gd")
const Print=preload("res://view/folio.gd")
const INK:=Color("0b2129f6")
const BRASS:=Color("edc287")
const PALE:=Color("d9e8df")
const JADE:=Color("8edac5")
const ALERT:=Color("ffac85")
const DIM:=Color("aec8c6")
const START:=PI*.75
const ARC:=PI*1.5
const WIND:=Rect2(926,681,234,54)
const SHIFT:=Rect2(926,742,234,47)
const RETRY:=Rect2(926,796,234,43)

static func rim(h,rect:Rect2):
	var a:=rect.position
	var b:=rect.end
	var pts:=PackedVector2Array([a+Vector2(11,0),Vector2(b.x-11,a.y),Vector2(b.x,a.y+11),b-Vector2(0,11),b-Vector2(11,0),Vector2(a.x+11,b.y),Vector2(a.x,b.y-11),a+Vector2(0,11)])
	h.draw_colored_polygon(pts,INK)
	pts.append(pts[0])
	h.draw_polyline(pts,Color("b99562cc"),1.4,true)
	for p in [a+Vector2(13,13),b-Vector2(13,13),Vector2(a.x+13,b.y-13),Vector2(b.x-13,a.y+13)]:
		h.draw_circle(p,2.65,Color("ab8a5f"),true,-1,true)
		h.bar(p-Vector2(1,-1),p+Vector2(1,-1),INK,1.)

static func dial(h,p:Vector2,r:float,val:float,mark:float,pressure:bool,warn:bool):
	var arc_end:=START+ARC
	var current:=START+ARC*clampf(val,0.,1.)
	var cut:=START+ARC*clampf(mark,0.,1.)
	var col:=ALERT if warn else JADE
	h.draw_circle(p,r+4.,Color("081b22"),true,-1,true)
	h.draw_arc(p,r+3.,0.,TAU,96,BRASS,1.7,true)
	h.draw_arc(p,r,0.,TAU,96,Color("976843"),1.,true)
	h.draw_arc(p,r-6.,START,arc_end,80,Color("496063"),5.5,true)
	if pressure: h.draw_arc(p,r-6.,cut,arc_end,36,Color("b55941"),5.5,true)
	elif mark>0.: h.draw_arc(p,r-6.,START,cut,64,Color("98754b"),5.5,true)
	if val>.001: h.draw_arc(p,r-6.,START,current,72,col,4.,true)
	var count:=20 if pressure else 12
	for i in count+1:
		var d:=Vector2.from_angle(START+ARC*i/count)
		var major:=i%(5 if pressure else 3)==0
		h.bar(p+d*(r-11.),p+d*(r-(21. if major else 15.)),PALE if major else DIM,1.8 if major else 1.)
	if mark>0.:
		var v:=Vector2.from_angle(cut)
		var n:=v.orthogonal()*5.5
		h.draw_colored_polygon(PackedVector2Array([p+v*(r-12.),p+v*(r+1.)-n,p+v*(r+1.)+n]),ALERT if pressure else BRASS)
	var needle:=Vector2.from_angle(current)
	var width:=needle.orthogonal()*2.8
	h.draw_colored_polygon(PackedVector2Array([p-needle*9.+width,p+needle*(r-9.),p-needle*9.-width]),h.WHITE)
	h.draw_circle(p,6.,BRASS,true,-1,true)
	h.draw_circle(p,3.,INK,true,-1,true)

static func amount(value:float)->String:
	# Never round the fuel up to the return mark while the gauge still reports a shortfall.
	if value>0. and value<.1: return "<0.1"
	return "%.1f"%(floorf(value*10.)/10.)

static func fuel(h,s):
	var m=s.motor
	var need:float=s.reserve_home()
	var short:bool=need>m.fuel
	var low:bool=m.fuel<=Motor.WARNING
	var col:=ALERT if short or low else BRASS
	var mode:="机航" if s.under_power() else ("脚踏" if s.rig.engaged else "划桨")
	if s.wright.raised: mode+=" · 挂帆"
	rim(h,Rect2(1035,85,362,145))
	dial(h,Vector2(1104,157),49.,m.fuel/Motor.CAPACITY,need/Motor.CAPACITY,false,short or low)
	h.title(Vector2(1104,190),"油",17,BRASS,1)
	h.txt(Vector2(1173,120),mode,17,PALE)
	var level:=amount(m.fuel)
	h.count_text(Vector2(1371,120),level+" / %d"%Motor.CAPACITY,18,col,2)
	h.bar(Vector2(1173,132),Vector2(1371,132),Color("cca87263"))
	var text:="金标   返港 %.1f 格"%need
	if need==0.: text="已到无名岛泊位"
	elif short: text="返港需 %.1f    缺 %.1f 格"%[need,ceilf((need-m.fuel)*10.)/10.]
	h.txt(Vector2(1173,158),text,17,ALERT if short else JADE)
	var first:="Shift   按住机航" if m.fuel>0. else "油尽   可熬灯鳞鱼油"
	if not s.rig.engaged: first="明轮已脱开"
	elif s.under_power(): first="松开 Shift 改脚踏"
	h.txt(Vector2(1173,187),first,16,DIM)
	h.txt(Vector2(1173,211),"Z   切换划桨" if s.rig.engaged else "Z   接合明轮",16,DIM)

static func handle(game,p:Vector2,down:bool):
	if not down:
		game.wind(false,true)
	elif WIND.has_point(p):
		game.wind(true,true)
	elif SHIFT.has_point(p):
		game.shift_gear()
	elif RETRY.has_point(p):
		game.wind(false,true)
		game.s.rig.stow()

static func button(h,rect:Rect2,key:String,words:String,enabled:bool,held:=false):
	var hot:=enabled and rect.has_point(h.get_local_mouse_position()-Vector2(h.left,h.top))
	var col:=BRASS if enabled else Color("94a5a4")
	var fill:=Color("32685f") if held else (Color("255052") if hot else Color("143137"))
	h.draw_rect(rect,fill)
	h.draw_rect(rect,Color(col,.88 if held or hot else .41),false,1.,true)
	var p:=rect.get_center()
	Print.key(h,p-Vector2(82,0),key,col,46.)
	h.txt(p+Vector2(25,6),words,18,col,1)

static func haul(h,r):
	var slipping:bool=r.slip>0.
	var danger:bool=r.tension>=Rig.WARNING
	var buried:bool=r.lift<Rig.BREAKOUT
	var state:="低档起货" if buried else ("快速收绳" if r.fast else "已经离底")
	var tip:="按住收绳，接近红区时松手。" if buried else ("松手可锁住进度。" if r.fast else "松开后可换快档。")
	if r.jammed():
		state="快档带不动"
		tip="先松手换低档，拔出淤泥再提速。"
	elif not r.winding and r.lift>0.:
		state="棘爪已锁住"
		tip="再收一段，先拔出淤泥。" if buried else ("换快档能收得更快。" if not r.fast else "货物已离底，继续收绳。")
	if danger:
		state="松手卸力" if r.winding else "张力回落中"
		tip="棘爪会咬住卷筒，货物不会回沉。"
	if slipping:
		state="过载打滑"
		tip="等棘爪复位，再按住收绳。"
	var alert:bool=slipping or danger or r.jammed()
	rim(h,Rect2(249,655,942,207))
	var p:=Vector2(362,759)
	dial(h,p,76.,r.tension,Rig.WARNING,true,danger or slipping)
	h.count_text(p+Vector2(0,45),"%d%%"%floori(r.tension*100.),18,ALERT if danger else PALE,1)
	h.txt(p+Vector2(0,64),"张力",15,DIM,1)
	h.title(Vector2(478,710),state,27,ALERT if alert else h.WHITE)
	h.txt(Vector2(885,708),"快档" if r.fast else "低档",18,BRASS,2)
	h.txt(Vector2(479,747),tip,18,PALE)
	var a:=Vector2(480,781)
	h.bar(a,a+Vector2(401,0),Color("496063"),8.)
	if r.lift>0.: h.bar(a,a+Vector2(401.*r.lift,0),JADE,8.)
	h.diamond(a+Vector2(401.*Rig.BREAKOUT,0),7.,BRASS)
	h.diamond(a+Vector2(401.*r.lift,0),6.,h.WHITE)
	h.txt(a+Vector2(0,38),"起吊",17,DIM)
	h.txt(a+Vector2(401.*Rig.BREAKOUT,38),"离底",16,BRASS,1)
	h.count_text(a+Vector2(401,38),"%d%%"%floori(r.lift*100.),19,JADE,2)
	button(h,WIND,"E","松开卸力" if r.winding else "按住收绳",not slipping,r.winding)
	button(h,SHIFT,"Q","换低档" if r.fast else "换快档",not r.winding and not slipping)
	button(h,RETRY,"Esc","收钩重来",true)
