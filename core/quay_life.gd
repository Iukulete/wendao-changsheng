extends RefCounted
## One world minute per real second. All positions are local to the port.
## Routes are sampled from the clock so the pier is the same after resting or reloading.
const Route=preload("res://core/fairway.gd")
const Rules=preload("res://content/first_light.gd")
enum { COOK, PORTER, FISHER, TEA, RUNNER, WATCH, MENDER }
const NAMES:=["柳婶","石满仓","阿沅","方掌柜","小满","老鲍","闻绣"]
const JOBS:=["汤摊","脚夫","鱼贩","茶铺","跑堂","巡灯","补帆"]
const HOURS:=[[390,1200],[360,1200],[285,905],[360,1305],[405,1140],[0,1440],[480,1100]]
const SOUP:=Vector2(8.92,2.37)
const CLOCKS:=[420,720,1050,1230]
const SLOTS:=["早市","午间","晚市","掌灯"]
const CALLS:=[
	["早起的，鱼汤多舀一勺！","留着那只蓝碗，满仓还没下工。","葱花自己添啊。"],
	["先卸轴套，纸包别沾水！","借过，借过！","这箱上岸就收工。"],
	["银鲫还在跳呢！","阿满，借只空篓来！","小的放回海里吧。"],
	["来碗热茶暖暖手。","砚汀的信，压在茶盘底下。","最后一壶，算我的。"],
	["茶来啦，小心烫！","楼下再添两双筷子！","灶上还留着你的饭呢。"],
	["木板返潮，当心脚底。","那边的船，缆绳再绕一圈！","灯都亮了，慢点靠。"],
	["这道破口得补两层。","红边的帆？我认得那针脚。","线头剪了，明早来取。"]]
var taken:=-1
var served:=-1

static func present(id:int,minute:float)->bool:
	return minute>=HOURS[id][0] and minute<HOURS[id][1]

static func shift(m:float)->int:
	if m<285. or m>=1200.: return 3
	if m<660.: return 0
	if m<990.: return 1
	return 2

static func minutes_until_next(m:int)->int:
	for time in CLOCKS:
		if time>m: return time-m
	return 1440-m+CLOCKS[0]

static func phase(minute:float,wait:float,walk:float)->float:
	var point:=fposmod(minute,2.*(wait+walk))
	return clampf((point-wait)/walk,0.,1.)-clampf((point-2.*wait-walk)/walk,0.,1.)

static func patrol(points:Array,u:float)->Vector2:
	var k:=u*(points.size()-1)
	var i:=mini(floori(k),points.size()-2)
	return points[i].lerp(points[i+1],k-i)

func location(id:int,m:float)->Vector2:
	match id:
		COOK: return SOUP+Vector2(.28*phase(m,6.,1.2),0.)
		PORTER:
			# After unloading, everyone eats, including on days the player never visits.
			if m>=1140.:
				return location(PORTER,1139.99).lerp(Vector2(7.41,2.25),smoothstep(1140.,1148.,m))
			return patrol([Vector2(10.08,.14),Vector2(8.23,1.21),Vector2(4.87,1.46),Vector2(.38,1.38)],phase(m+3.,6.,12.))
		FISHER: return Vector2(.12,-.52).lerp(Vector2(1.32,-.74),phase(m,9.,2.))
		TEA: return Vector2(3.79,-6.08).lerp(Vector2(5.55,-6.43),phase(m+2.,8.,3.))
		RUNNER: return patrol([Vector2(3.07,-5.8),Vector2(3.26,-2.17),Vector2(4.08,.44),Vector2(6.09,1.85)],phase(m+12.,6.,10.))
		WATCH: return patrol([Vector2(-2.73,2.48),Vector2(-.31,2.44),Vector2(1.61,2.54)],phase(m+6.,7.,6.))
		MENDER: return Vector2(8.64,-5.54)
	return Vector2.ZERO

func nearest(p:Vector2,minute:float)->int:
	var pick:=-1
	var best:=1.64
	for id in NAMES.size():
		if not present(id,minute): continue
		var target:=location(id,minute)
		var d:=p.distance_to(target)
		if d>=best or absf(Route.Plan.ground(p)-Route.Plan.ground(target))>.59: continue
		pick=id
		best=d
	return pick

func carrying()->bool:
	return taken>=0 and served<0

func update(now:int):
	if carrying() and now-taken>=1140-(taken+Rules.WAKE)%1440:
		taken=-1

func action(id:int,minute:int)->String:
	if id==COOK and served<0 and not carrying() and minute<1140: return "替柳婶捎一碗鱼汤"
	if id==PORTER and carrying(): return "把鱼汤递给石满仓"
	return "与"+NAMES[id]+"说话"

func speak(id:int,now:int,lit:bool)->String:
	var minute:=(now+Rules.WAKE)%1440
	if id<0 or id>=NAMES.size() or not present(id,minute): return ""
	update(now)
	match id:
		COOK:
			if carrying(): return "柳婶「找扛木箱的满仓，趁热，酉正前送到。」"
			if served>=0: return "柳婶「瞧你船尾那盏鱼灯，就知道满仓好好吃过饭了。」"
			if minute>=1140: return "柳婶「他都吃上啦。明早来，我再盛一碗。」"
			taken=now
			return "柳婶「劳驾，给扛箱子的满仓捎碗汤。十九时他就下工了。」"
		PORTER:
			if carrying():
				served=now
				return "满仓「热的！这盏小鱼灯给你，挂船上，夜里好认。」"
			if served>=0: return "满仓「下回看见鱼灯，我先给你留个好泊位。」"
			if minute>=1140: return "满仓「跑了一天，还是这碗鱼汤香。」"
			return "满仓「汤摊那头是不是喊我？手腾不出来啊。」"
		FISHER: return "阿沅「今早捞到一条灯鳞鱼，搁桶里，连桶底的裂缝都看见了。」"
		TEA: return "方掌柜「楼下都在问谁敲的钟。喝口茶，慢慢说。」" if lit else "方掌柜「茶钱先记着。邵师傅留的信，你看了没？」"
		RUNNER: return "小满「砚汀的纸怕潮。你那船要是有间干舱，准能接到活。」"
		WATCH:
			if lit: return "老鲍「两声报平安。今夜过礁，我少操一份心了。」"
			return "老鲍「水一退，南边的铜轨就露头了。顺着找那口钟。」"
		MENDER: return "闻绣「这帆是邵伯缝的吧？他收针总爱多绕一圈。」"
	return ""

func record()->Dictionary:
	return {"taken":taken,"served":served}

func restore(data:Variant,now:int,moored:bool,first:int)->bool:
	if not data is Dictionary: return false
	for k in ["taken","served"]:
		var t=data.get(k)
		if not (t is float or t is int) or not is_finite(t) or t!=floorf(t) or t< -1 or t>now: return false
		if t>=0 and (not moored or t<first): return false
	if data.taken<0: return data.served<0
	var start:=int(data.taken)+Rules.WAKE
	var end:=int(data.served if data.served>=0 else now)+Rules.WAKE
	if start%1440<390 or end<start or end%1440>=1140 or floori(start/1440.)!=floori(end/1440.): return false
	taken=int(data.taken)
	served=int(data.served)
	return true
