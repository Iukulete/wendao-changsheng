extends RefCounted
## Keep the open water behind the float unobstructed. All interaction remains possible by key.
const Home=preload("res://core/boat_home.gd")
const INK:=Color("081d27f4")
const GOLD:=Color("f3d297")
const JADE:=Color("91e1ce")
const TEXT:=Color("fff5e2")
const MUTE:=Color("a6bfbc")
const Stove=preload("res://view/ship_stove.gd")
const Print=preload("res://view/folio.gd")
const Tools=preload("res://view/instruments.gd")
const DECK_KEYS:=["F","E","T","Q","G","N"]
const DECK_WORDS:=["垂钓","陶炉","休息","挪炉子","起锚","下笼"]
const DECK_ACTIONS:=["fish","use","rest","swap","anchor","net"]
const WAIT_NET:=Rect2(486,833,468,41)

static func deck_cell(i:int,extra:=false)->Rect2:
	return Rect2((228. if extra else 310.)+i*164,760,160,58)

static func net_status(s)->String:
	var n=s.net
	if n.ready():
		return "泊位竹签立起。鱼篓满了，先开锅。" if s.home.load_count()>=Home.CAPACITY else "无名岛的鱼笼已合。回泊位抛锚收笼。"
	if n.out(): return "鱼笼留在无名岛，第 %d 日十点合笼。"%int(1+n.due()/1440.)
	return "用绞盘把鱼笼留在泊位。留住灯藻，十点能收灯鳞鱼。"

static func toolbar(h):
	var mouse:Vector2=h.get_local_mouse_position()-Vector2(h.left,h.top)
	var s=h.game.s
	var extra:bool=s.can_net()
	Tools.rim(h,Rect2(203,750,1034,78) if extra else Rect2(285,750,870,78))
	for i in (6 if extra else 5):
		var rc:=deck_cell(i,extra)
		var hot:=rc.has_point(mouse)
		if hot: h.draw_rect(rc,Color("295453"))
		var p:=rc.get_center()
		Print.key(h,p-Vector2(41,0),DECK_KEYS[i],GOLD,33.)
		var word:String=DECK_WORDS[i]
		if i==5 and s.net.out(): word="收笼" if s.net.ready() else "撤空笼"
		h.title(p+Vector2(21,7),word,20,GOLD if hot else TEXT,1)
		if i>0: h.bar(Vector2(rc.position.x-2,773),Vector2(rc.position.x-2,805),Color("daba8447"))

static func click(game,p:Vector2)->bool:
	var h=game.s.home
	if h.screen=="":
		if not h.anchored or game.hide_hud: return false
		var extra:bool=game.s.can_net()
		for i in (6 if extra else 5):
			if deck_cell(i,extra).has_point(p):
				game.deck_action(DECK_ACTIONS[i])
				return true
		var point:=p+Vector2(game.hud.left,game.hud.top)
		if extra and game.s.net.out() and game.world.home.lift_age>=1.:
			var flag:Vector2=game.world.cam.unproject_position(game.world.home.pennant.global_position)
			if point.distance_to(flag)<32.:
				game.deck_action("net")
				return true
		if game.world.home.stove.hit(game.world.cam,point):
			game.deck_action("use")
			return true
		return false
	if h.screen=="line": game.deck_action("fish")
	elif h.screen in ["alone","supper","lesson"]: game.deck_action("use")
	elif h.screen=="cook": Stove.click(game,p)
	elif h.screen=="rest" and game.s.can_net() and game.s.net.out() and not game.s.net.ready() and WAIT_NET.has_point(p):
		game.deck_action("wait_net")
	elif p.y>=761 and p.y<=829 and p.x>250 and p.x<1190:
		if h.screen=="layout": game.deck_action("swap" if p.x<720 else "use")
		else: game.deck_action("one" if p.x<720 else "two")
	return true

static func label(hud,x:float,y:float,words:String,fs:int,c:Color):
	hud.txt(Vector2(x,y),words,fs,c,1,true)

static func choices(hud,left:String,right:String,enabled:=true):
	for i in 2:
		var x:=254.+i*472.
		var ok:=i==0 or enabled
		hud.panel(Vector2(x,764),Vector2(460,62),Color("173c43") if ok else Color("132933"),GOLD if ok else Color("34505b"))
		label(hud,x+230,803,left if i==0 else right,19,GOLD if ok else MUTE)

static func draw(hud,s):
	var h=s.home
	var m:int=s.clock().minute()
	var where:="无名岛泊位" if s.can_land() else ("回潮台泊位" if s.east_dock() else ("铜标渔场" if h.fishing_ground(s.boat) else "东六泊"))
	hud.txt(Vector2(51,65),where,24,TEXT,0,true)
	hud.txt(Vector2(52,101),"%02d:%02d    %s"%[m/60,m%60,"寂潮  ·  灯下" if s.clock().silent_tide_active() else "抛锚"],18,GOLD,0,true)
	hud.txt(Vector2(1386,65),"银鲫  %d      灯鳞鱼  %d"%h.fish,20,TEXT,2,true)
	hud.txt(Vector2(1386,101),"鱼篓  %d / %d"%[h.load_count(),Home.CAPACITY],18,GOLD,2,true)
	if h.screen=="line":
		var bite:bool=h.hooked()
		var msg:="浮漂沉了！     F   收线" if bite else "先等一等，漂尖还在水面上。"
		var pos:Vector2=hud.game.world.cam.unproject_position(hud.game.world.home.float_pos)-Vector2(hud.left,hud.top)
		var pin:=pos-Vector2(0,62)
		if bite:
			var left:=clampf(1.-(h.age-h.bite)/Home.WINDOW,0.,1.)
			hud.draw_circle(pin,24.,INK,true,-1,true)
			hud.draw_arc(pin,20.,-PI*.5,-PI*.5+TAU*left,56,JADE if left>.25 else GOLD,3.,true)
			hud.count_text(pin+Vector2(0,7),"F",19,TEXT,1)
		else: hud.diamond(pin,4.,GOLD)
		hud.panel(Vector2(484,748),Vector2(472,65),INK,JADE if bite else Color("77644c"))
		label(hud,720,790,msg,23,JADE if bite else TEXT)
		label(hud,720,855,"Esc    收竿",17,MUTE)
		return
	if hud.remaining>0.: label(hud,720,133,hud.displayed,22,TEXT)
	if h.screen=="cook":
		Stove.draw(hud,s)
		return
	if h.screen=="":
		var hint:="铜标附近，能钓到腹下发光的鱼。"
		if h.fishing_ground(s.boat): hint="水下有一群灯鳞鱼。"
		if h.load_count()>0 and s.can_land(): hint="邵伯还在北坡，喊他来喝碗汤吧。" if h.can_host(s.boat,m,s.home_berth()) else "傍晚五点，邵伯会在北坡生火。"
		if h.invited and h.load_count()<Home.CAPACITY: hint="鱼笼已下水。抛锚过夜，天亮收鱼。"
		if s.whale.first<0: hint="在甲板守到天亮，听听海里那阵低鸣。"
		elif s.lamp_shoal(): hint="灯藻聚在船边。这里也能钓到灯鳞鱼了。"
		elif s.whale.available(s.clock().elapsed()) and not s.whale.nursery(s.clock().elapsed()): hint="青色的灯藻正在漂向无名岛。起锚后可在铜标西侧捞取。"
		if s.net.out(): hint=net_status(s)
		elif s.can_net():
			var day:=int(1+s.net.closing(s.clock().elapsed())/1440.)
			hint="N 留笼在泊位，第 %d 日十点合笼。若灯藻漂到岸边，能收灯鳞鱼。"%day
		elif h.invited and s.can_land(): hint="装好绞盘，便能把笼子留在泊位。随船抛锚过夜，清晨能收银鲫。"
		var pot=hud.game.world.home.stove
		if pot.hit(hud.game.world.cam,hud.get_local_mouse_position()):
			var at:Vector2=hud.game.world.cam.unproject_position(pot.to_global(Vector3.UP*.62))-Vector2(hud.left,hud.top)
			hud.diamond(at-Vector2(0,9),5.,GOLD)
			label(hud,at.x,at.y-24.,"E  开锅" if h.load_count()>0 else "F  先钓一尾鱼",17,TEXT)
		label(hud,720,736,hint,18,JADE)
		toolbar(hud)
		label(hud,720,854,"鱼汤余温    %d 分钟"%h.warmth if h.warmth else "B   行囊        J   手记        F5   保存",17,MUTE)
		return
	hud.panel(Vector2(226,637),Vector2(988,243),INK,Color("a6976888"))
	hud.diamond(Vector2(262,680),5.,JADE)
	var title:=""
	var msg:=""
	var foot:="Esc    返回"
	match h.screen:
		"layout":
			title="旧渔排    /    试摆侧板" if not h.built else "船上布置"
			msg="陶炉靠外，矮桌靠里。起航时，连板一起收回。" if h.proposed else "陶炉靠里，矮桌靠外。起航时，连板一起收回。"
			choices(hud,"Q    交换位置","E    就这样摆")
		"rest":
			title="枕潮小憩"
			msg="鱼笼留在水里。清晨七点收一尾银鲫，记得给鱼篓留个空位。" if h.invited else "灯下能安心睡一晚。回到无名岛，晚饭时还可以请邵伯来坐坐。"
			choices(hud,"1    等到下一个傍晚    17:00","2    睡到清晨    07:00")
			if s.net.out():
				msg=net_status(s)
				if s.can_net() and not s.net.ready():
					foot=""
					hud.panel(WAIT_NET.position,WAIT_NET.size,Color("173c43"),JADE)
					label(hud,720,860,"3    等到合笼    10:00",19,JADE)
		"alone","supper","lesson":
			title="无 名 剑 修" if h.screen=="alone" else "邵 伯"
			var reply:=""
			if h.screen=="alone":
				msg="刚醒过来那天，喝一口水都得先把沙子滤掉。"
				reply="现在，居然能坐在自己的船上挑鱼刺了。"
			elif h.screen=="supper":
				msg="我瞧见你往锅里下鱼，还想着给你送只碗。"
				reply="走近才看清，连我的那只都摆好了。"
				if not h.first_guest:
					msg="在岸上就闻见香味了。这回我自个儿带了筷子。"
					reply="……那双鞋？合脚。再也不往里灌沙了。" if s.passage.told else "你这炉子，火候倒比我那口老灶好拿捏。"
			else:
				msg="吃了你的鱼，教你个省事的法子。把笼口往里折，绳子拴在舷边。"
				reply="随船留一夜，早上有银鲫。有了绞盘，也能拴在泊位等灯藻。"
				if not h.first_guest:
					msg="你的笼子我替你看过了。结打得好。"
					reply="往后我在岸上瞧见这点火，就知道你平安。"
			hud.txt(Vector2(285,788),reply,23,TEXT)
			foot="E    听他说下去" if h.screen=="supper" else "E    收碗"
	hud.txt(Vector2(285,690),title,24,GOLD)
	hud.txt(Vector2(285,739),msg,21,TEXT)
	label(hud,720,859,foot,17,MUTE)
