extends RefCounted
## Prussian-blue workshop plate. Measurements are in the 1440 x 900 design space.
const Rig=preload("res://core/salvage.gd")
const Motor=preload("res://core/oil_motor.gd")
const BONE:=Color("f5ddac")
const CHALK:=Color("baeadf")
const PALE:=Color("93c9c3")
const GRID:=Color("8bd3cb57")
const FILL:=Color("153841")
const BOX:=Color("20505a")
const ORANGE:=Color("f2ab75")

static func ring(h,p:Vector2,r:float,c:Color,w:=1.5):
	h.draw_arc(p,r,0.,TAU,80,c,w,true)

static func rod(h,a:Vector2,b:Vector2,c:Color,width:float):
	h.bar(a,b,c,width)
	h.bar(a,b,FILL,width-3.)
	for p in [a,b]:
		h.draw_circle(p,width*.61,FILL)
		ring(h,p,width*.61,c)
		ring(h,p,width*.18,c,1.)

static func casing(h,rect:Rect2,c:Color,fill:=FILL):
	h.draw_rect(rect,fill)
	h.draw_rect(rect,c,false,1.65,true)

static func ellipse(h,p:Vector2,r:float,c:Color,w:=1.7,fill:=false):
	var points:=PackedVector2Array()
	for i in 80: points.append(p+Vector2.from_angle(i*TAU/80.)*Vector2(.53,1.)*r)
	if fill: h.draw_colored_polygon(points,FILL)
	points.append(points[0])
	h.draw_polyline(points,c,w,true)

static func tag(h,p:Vector2,label:String,dest:Vector2,side:=false):
	h.txt(p,label,17,BONE,2 if side else 0)
	var b:=p+Vector2(0,10)
	var x:=b.x+(-94 if side else 94)
	h.bar(b,Vector2(x,b.y),PALE)
	h.bar(Vector2(x,b.y),dest,PALE)
	h.draw_circle(dest,4.,BONE,true,-1.,true)

static func bearing(h,s):
	var core:=Vector2(432,400)
	var c:=CHALK if s.rig.stage>0 else PALE
	h.bar(Vector2(166,400),Vector2(682,400),GRID)
	for x in [233.,315.,563.]:
		var p:=Vector2(x,400)
		var r:=109. if x==315. else 93.
		for off in [-19.,0.]:
			ellipse(h,p+Vector2(off,0),r,c,1.8,true)
			ellipse(h,p+Vector2(off,0),r-18.,PALE)
		for i in 12:
			var angle:=i*TAU/12.
			var d:=Vector2.from_angle(angle)*Vector2(.53,1.)
			h.bar(p+d*(r-18),p+d*r,c)
		for y in [-r,r]: h.bar(p+Vector2(-19,y),p+Vector2(0,y),c,1.6)
	ellipse(h,core,102.,BONE,2.)
	ellipse(h,core,68.,BONE,2.)
	for i in 12:
		var d:=Vector2.from_angle(i*TAU/12.)*Vector2(.53,1.)
		var pt:=core+d*85.
		h.draw_circle(pt,10.,BOX)
		ring(h,pt,10.,BONE,1.8)
		h.draw_arc(pt,6.5,3.37,4.86,12,CHALK,1.6,true)
	for x in [381.,502.]:
		for y in [323.,477.]: h.bar(Vector2(x-15,y),Vector2(x+14,y),GRID)
	tag(h,Vector2(149,260),"外圈",Vector2(270,321))
	tag(h,Vector2(693,255),"滚珠",Vector2(434,315),true)
	tag(h,Vector2(680,553),"压盖",Vector2(585,481),true)

static func winch(h,s):
	for z in [0.,9.]:
		casing(h,Rect2(200-z,518+z,423.+2*z,10),PALE)
	for x in [267.,541.]:
		for sign_x in [-1.,1.]:
			rod(h,Vector2(x+sign_x*50,511),Vector2(x,403),PALE,12.)
	casing(h,Rect2(249,321,312,145),PALE,BOX)
	for i in 26:
		var x:=268.+i*10.
		h.bar(Vector2(x,323),Vector2(x+12,465),BONE,3.)
	for x in [261.,537.]:
		casing(h,Rect2(x,291,14,204),CHALK)
		for y in [301.,479.]: ring(h,Vector2(x+7,y),3.4,BONE)
	casing(h,Rect2(207,385,387,17),CHALK)
	rod(h,Vector2(595,393),Vector2(635,310),BONE,14.)
	casing(h,Rect2(633,300,45,17),BONE)
	for y in [463.,471.]: h.bar(Vector2(464,y),Vector2(654,y),BONE,1.5)
	h.bar(Vector2(654,463),Vector2(654,530),BONE,2.)
	if s.rig.stage==Rig.Stage.CARGO:
		casing(h,Rect2(619,513,69,46),BONE,BOX)
		for x in [632.,676.]: h.bar(Vector2(x,514),Vector2(x,559),BONE,3.)
	else: h.draw_arc(Vector2(644,529),10.,0.,PI*1.14,18,BONE,3.,true)
	tag(h,Vector2(163,254),"卷筒",Vector2(318,333))
	tag(h,Vector2(660,239),"手柄",Vector2(646,306),true)

static func drive(h,s):
	var on:bool=s.rig.engaged and s.craft.lit()
	var center:=Vector2(503,401)
	var a:float=h.plate_time*.36 if on else .27
	var c:=BONE if on else PALE
	for rad in [155.,148.,127.,121.]: ring(h,center,rad,c)
	for i in 12:
		var v:=Vector2.from_angle(a+i*TAU/12)
		var edge:=center+v*140.
		h.bar(center+v*31.,center+v*119.,CHALK,2.7)
		h.bar(center+v*42.,center+v*113.+v.orthogonal()*28.,PALE)
		h.bar(edge-v*21.,edge+v*21.,FILL,13.)
		h.bar(edge-v*21.,edge+v*21.,c,8.)
		h.bar(edge-v*20.,edge+v*20.,BOX,4.)
		h.draw_circle(center+v*124.,3.,CHALK,true,-1.,true)
	for r in [31.,24.,8.]: ring(h,center,r,CHALK)
	ring(h,Vector2(231,401),52.,PALE)
	ring(h,Vector2(231,401),45.,PALE)
	var pedal:=Vector2(231,401)+Vector2.from_angle(-a*2.)*38.
	rod(h,Vector2(231,401),pedal,BONE,12.)
	casing(h,Rect2(pedal.x-27,pedal.y-6,54,12),BONE)
	var gap:=0. if on else 21.
	casing(h,Rect2(269,393,75.-gap,16),CHALK)
	casing(h,Rect2(344,393,116,16),CHALK)
	casing(h,Rect2(325-gap,376,15,50),c,BOX)
	casing(h,Rect2(344,376,15,50),c,BOX)
	for i in 3:
		var pts:=PackedVector2Array()
		for j in 93: pts.append(Vector2(165+j*5.5,505+i*13+sin(j*.41+i*.9)*3.))
		h.draw_polyline(pts,Color("a0dadca8"),1.2,true)
	tag(h,Vector2(157,291),"踏板",Vector2(215,353))
	tag(h,Vector2(165,558),"离合接合" if on else "离合脱开",Vector2(338,429))
	tag(h,Vector2(688,236),"折叶",Vector2(609,295),true)

static func motor(h,s):
	var m=s.motor
	var on:bool=m.installed() and m.fuel>0. and s.rig.engaged and s.craft.lit()
	var a:float=h.plate_time*1.13 if on else -.8
	var center:=Vector2(399,472)
	var pin:=center+Vector2.from_angle(a)*46.
	var wrist:=Vector2(399,pin.y-sqrt(151.*151.-pow(pin.x-399.,2.)))
	casing(h,Rect2(223,572,358,15),CHALK)
	for x in [282.,530.]: rod(h,Vector2(x,565),center,PALE,16.)
	for x in [333.,452.]:
		casing(h,Rect2(x,249,13,154),CHALK,BOX)
		for i in 10:
			var y:=263.+i*13.
			var dx:float=-24. if x<400. else 13.
			h.bar(Vector2(x+dx,y),Vector2(x+dx+24,y),CHALK,2.)
	casing(h,Rect2(317,228,165,21),CHALK)
	for x in [333.,452.]: casing(h,Rect2(x,219,14,10),BONE)
	for i in 6: h.bar(Vector2(348+i*14,252),Vector2(353+i*14,268),GRID)
	for rad in [96.,89.,73.,69.,23.,12.]: ring(h,center,rad,CHALK)
	for i in 8:
		var v:=Vector2.from_angle(a+i*PI*.25)
		h.bar(center+v*22.,center+v*68.,PALE,3.)
		h.draw_circle(center+v*81.,3.,BONE)
	casing(h,Rect2(349,wrist.y-22,100,44),BONE,BOX)
	for i in 3: h.bar(Vector2(350,wrist.y-17+i*5),Vector2(448,wrist.y-17+i*5),BONE)
	rod(h,wrist,pin,BONE,17.)
	casing(h,Rect2(200,314,63,150),CHALK)
	casing(h,Rect2(195,303,73,11),BONE)
	casing(h,Rect2(220,292,22,11),BONE)
	var marks:float=m.fuel if m.found>=0 else Motor.CAPACITY
	if marks>0.: h.draw_rect(Rect2(207,457-marks*11.,49,marks*11.),Color("eeb260bd"))
	for i in 13:
		var y:=457.-i*11.
		h.bar(Vector2(212,y),Vector2(235 if i%3==0 else 221,y),BONE if i>=marks else FILL,1.5)
	h.draw_polyline(PackedVector2Array([Vector2(232,464),Vector2(232,482),Vector2(288,482),Vector2(288,235),Vector2(315,235)]),BONE,2.,true)
	for i in [0.,8.]:
		h.draw_polyline(PackedVector2Array([Vector2(481,241+i),Vector2(550-i,241+i),Vector2(550-i,369),Vector2(594,369+i)]),PALE,2.,true)
	casing(h,Rect2(584,335,35,155),CHALK,BOX)
	for i in 6: h.bar(Vector2(591,420+i*9),Vector2(611,420+i*9),PALE)
	h.bar(Vector2(601,490),Vector2(601,519),CHALK,5.)
	tag(h,Vector2(150,244),"油箱",Vector2(229,299))
	tag(h,Vector2(703,278),"气缸",Vector2(460,297),true)
	tag(h,Vector2(702,548),"飞轮",Vector2(484,504),true)

static func draw(h,s):
	var left:=Vector2(111,112)
	h.draw_rect(Rect2(left,Vector2(629,676)),GRID,false,1.3,true)
	for i in 40:
		var x:=113.+i*16.
		h.bar(Vector2(x,112),Vector2(x,112+(9 if i%5==0 else 4)),PALE)
		h.bar(Vector2(x,788),Vector2(x,788-(9 if i%5==0 else 4)),PALE)
	h.title(Vector2(144,172),"东海联合重工" if h.plate==0 else "东六泊巡标所",26,BONE)
	h.txt(Vector2(706,169),"传 动 图    /    甲 七" if h.plate==0 else "剖 视 图    /    乙 三",16,CHALK,2)
	h.bar(Vector2(143,190),Vector2(708,190),GRID)
	if h.plate==1: motor(h,s)
	elif s.rig.stage<Rig.Stage.WINCH: bearing(h,s)
	elif s.rig.stage<Rig.Stage.DRIVE: winch(h,s)
	else: drive(h,s)
	h.bar(Vector2(143,618),Vector2(708,618),GRID)
	h.title(Vector2(143,657),"本舟沿革",21,BONE)
	h.txt(Vector2(708,655),"机件示意    ·    无名岛",16,PALE,2)
	var dates:Array=s.rig.dates if h.plate==0 else [s.motor.found,s.motor.fitted]
	var names:Array=["晒架取轴","绞盘上筏","机箱出水","明轮下水"] if h.plate==0 else ["浮标取机","主机接轴"]
	var shown:=0
	for i in dates.size():
		if dates[i]<0: continue
		var t:int=dates[i]+s.Rules.WAKE
		var x:=144+(i%2)*293
		var y:=701+floori(i*.5)*39
		h.txt(Vector2(x,y),names[i],17,CHALK)
		h.txt(Vector2(x+99,y),"第%d日   %02d:%02d"%[1+floori(t/1440.),floori(t/60.)%24,t%60],16,BONE)
		shown+=1
	if not shown: h.txt(Vector2(144,706),"待记    ·    "+names[0],18,PALE)
	if h.plate==1 and s.motor.installed(): h.txt(Vector2(144,742),"灯鳞鱼油    ·    已熬 %d 次"%s.motor.batches,17,CHALK)
