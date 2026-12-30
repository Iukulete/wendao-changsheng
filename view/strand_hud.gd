extends Control
var FONT:=FontVariation.new()
const Folio=preload("res://view/folio.gd")
var title_face:=FontVariation.new()
var journal_face:=FontVariation.new()
var number_face:=FontVariation.new()
var plate:=0
var plate_time:=0.
const Robes=preload("res://view/robes.gd")
const GOLD=Color("f4d59c")
const WHITE=Color("f9f4e5")
const QUIET=Color("b4d0d2")
const INK=Color("0d202bea")
const SEA=Color("8ed7c8")
const Map=preload("res://core/strand.gd")
const Deck=preload("res://view/boat_home_hud.gd")
const Machine=preload("res://view/rigging_hud.gd")
var game
var card:=TextureRect.new()
var miniature:=Sprite2D.new()
var palette:=ShaderMaterial.new()
var skin:=ShaderMaterial.new()
var lens:=ShaderMaterial.new()
var clock:=0.
var displayed:=""
var remaining:=0.
var banner:=0.
var joy:=0.
var pose:=1
const Talk=preload("res://content/shipwright.gd")
var choice:=0
var detail:=false
var opened:=0.
var line_time:=0.
var tip:=""
var height:=900.
var width:=1440.
var left:=0.
var top:=0.
var intro:=5.

func build(owner_game):
	game=owner_game
	FONT.base_font=preload("res://art/fonts/NotoSansSC-Variable.ttf")
	var weight:=TextServerManager.get_primary_interface().name_to_tag("weight")
	FONT.variation_opentype={weight:460}
	title_face.base_font=preload("res://art/fonts/NotoSerifSC-Variable.ttf")
	title_face.variation_opentype={weight:720}
	journal_face.base_font=title_face.base_font
	journal_face.variation_opentype={weight:540}
	number_face.base_font=FONT.base_font
	number_face.variation_opentype={weight:635}
	mouse_filter=MOUSE_FILTER_IGNORE
	var filter:=ColorRect.new()
	filter.mouse_filter=MOUSE_FILTER_IGNORE
	filter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lens.shader=preload("res://view/strand_lens.gdshader")
	filter.material=lens
	game.add_child(filter)
	game.move_child(filter,get_index())
	card.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	card.mouse_filter=MOUSE_FILTER_IGNORE
	card.stretch_mode=TextureRect.STRETCH_SCALE
	skin.shader=preload("res://view/portrait.gdshader")
	skin.set_shader_parameter("joy",Robes.EXPRESSION)
	skin.set_shader_parameter("face",Robes.NIGHT_FACE)
	skin.set_shader_parameter("quiet",Robes.BLINK)
	card.material=skin
	add_child(card)
	palette.shader=preload("res://view/preview.gdshader")
	miniature.material=palette
	miniature.region_enabled=true
	add_child(miniature)

func change():
	pose=1
	detail=false
	joy=0.
	opened=0.
	tip=""

func action():
	if game.page==3: game.panel(-1)
	elif game.page==0:
		if game.s.craft.count("vine")>=2:
			game.s.twist()
			tip="藤绳已收入行囊"
			joy=.84
		else: tip="需要两根长藤"
	elif game.page==1:
		game.s.robe=Robes.other(game.s.robe)
		tip="已换上"+Robes.STYLES[game.s.robe].label
		joy=.83
	else:
		game.s.skill=1-game.s.skill
		tip="已换为"+("轻身步" if game.s.skill==1 else "平步")
		joy=1.18

const Yard=preload("res://view/skiff_hud.gd")
const Voyage=preload("res://view/voyage_hud.gd")
const Quay=preload("res://view/quay_hud.gd")

func _input(e):
	if game.s.whale.playing: return
	if not e is InputEventMouseButton or e.button_index!=MOUSE_BUTTON_LEFT: return
	var p:Vector2=e.position-Vector2(left,top)
	if game.s.rig.hauling:
		Machine.Instruments.handle(game,p,e.pressed)
		get_viewport().set_input_as_handled()
		return
	if not e.pressed: return
	if Yard.click(game,p):
		get_viewport().set_input_as_handled()
		return
	if game.s.rig.ledger:
		Machine.click(self,p)
		get_viewport().set_input_as_handled()
		return
	if not game.open and Deck.click(game,p):
		get_viewport().set_input_as_handled()
		return
	if game.s.passage.choosing:
		for i in 2:
			if Rect2(240+i*492,699,468,102).has_point(p): game.decide(i+1)
		get_viewport().set_input_as_handled()
		return
	if game.s.passage.looking:
		game.s.passage.looking=false
		get_viewport().set_input_as_handled()
		return
	if game.s.wright.talking():
		if Rect2(885,663,432,165).has_point(p): answer(floori((p.y-663.)/55.))
		elif Rect2(1185,830,139,53).has_point(p): game.s.wright.leave()
		get_viewport().set_input_as_handled()
		return
	if game.open:
		if p.x>=1310 and p.y<108: game.panel(-1)
		elif p.x>835 and p.x<1358 and p.y>=132 and p.y<212:
			game.panel(clampi(int((p.x-836.)/128.),0,3))
		elif game.page==1 and Rect2(850,418,490,59).has_point(p) and not detail: detail=true
		elif game.page==1 and detail and Rect2(850,600,490,76).has_point(p): detail=false
		elif game.page==1 and (detail and Rect2(850,215,490,385).has_point(p) or Rect2(846,220,205,197).has_point(p)): turn()
		elif p.x>852 and p.x<1330 and p.y>=684 and p.y<=773: action()
		elif p.x<812: joy=1.15
		get_viewport().set_input_as_handled()
	elif Rect2(1063,34,107,46).has_point(p) and not game.hide_hud and not game.s.home.anchored:
		game.open_ledger()
		get_viewport().set_input_as_handled()
	elif p.x>1172 and p.y<84 and not game.hide_hud:
		game.panel(3 if p.x<1294 else 0)
		get_viewport().set_input_as_handled()
	elif p.y>85. and p.y<748. and not game.hide_hud and not game.s.home.anchored:
		if game.inspect_machine(e.position): get_viewport().set_input_as_handled()

func refresh(delta:float):
	var s=game.s
	clock+=delta
	opened+=delta
	var dim:=float(game.open or s.rig.ledger)
	lens.set_shader_parameter("workshop",s.rig.ledger)
	lens.set_shader_parameter("cooking",s.home.screen=="cook" and not s.whale.playing)
	if s.rig.ledger: plate_time+=delta
	lens.set_shader_parameter("menu",dim)
	lens.set_shader_parameter("night",game.world.dark)
	var a:float=s.whale.age
	lens.set_shader_parameter("spectacle",maxf(.001,minf(a,s.Whale.DURATION-a)) if s.whale.playing else 0.)
	if s.whale.playing:
		banner=0.
		line_time=0.
		remaining=0.
		s.message=""
		s.first_title=false
	width=get_viewport_rect().size.x
	height=get_viewport_rect().size.y
	lens.set_shader_parameter("layout_size",Vector2(width,height))
	left=(width-1440.)*.5
	top=(height-900.)*.5
	if s.message!="":
		displayed=s.message
		s.message=""
		remaining=2.8
		# The pickup has a dedicated dialogue frame instead of a second toast.
		if line_time>0.: remaining=0.
	if s.first_title:
		s.first_title=false
		banner=3.6
		remaining=0.
	if not game.open:
		intro-=delta
		line_time-=delta
		remaining-=delta
		banner-=delta
	joy=maxf(0.,joy-delta)
	var profile:bool=game.open
	var found:bool=line_time>0. and line_time<4.55 and not game.hide_hud and not profile
	card.visible=profile or found
	miniature.visible=profile and game.page==1
	if miniature.visible: update_miniature(s.robe)
	if card.visible:
		var style:Dictionary=Robes.STYLES[s.robe]
		card.texture=style.portrait
		var alpha:=1. if profile else smoothstep(0.,.31,4.55-line_time)*smoothstep(0.,.21,line_time)
		var h:=(787. if s.robe=="return_tide" else 868.) if profile else 420.
		card.size=Vector2(h*card.texture.get_width()/card.texture.get_height(),h)
		card.position=Vector2(left+(791. if profile else 425.)-card.size.x,height-h+3.+(1.-alpha)*9.)
		card.modulate=Color(1.,1.,1.,alpha)
		skin.set_shader_parameter("alternate",s.robe=="night_watch")
		var f:=fmod(opened if profile else 4.55-line_time,10.71)
		var closed:=minf(absf(f-(3.34 if profile else 2.87)),absf(f-8.62))
		var grin:=smoothstep(.08,.26,joy) if profile else 0.
		skin.set_shader_parameter("mouth",grin)
		var smile:=1.-smoothstep(.074,.119,absf(joy-.46)) if profile else 0.
		skin.set_shader_parameter("eyes",maxf(smile,1.-smoothstep(.043,.078,closed)))
	queue_redraw()

func turn():
	pose=[1,3,0,2][pose]

func draw_costume():
	if detail:
		var center:=Vector2(1094,417)
		draw_circle(center,193.,Color("14323c"))
		for delta in [0.,PI]:
			draw_arc(center,197.,.10+delta,PI-.10+delta,96,Color("c2a572aa"),1.4,true)
		for sign_x in [-1.,1.]: diamond(center+Vector2(197.*sign_x,0.),5.,GOLD)
		txt(Vector2(1094,650),"Q   转身          Z   收起",19,Folio.INK,1)
		return
	var pivot:=Vector2(948,322)
	draw_circle(pivot,89.,Color("112d38"))
	for delta in [0.,PI]:
		draw_arc(pivot,91.,.1+delta,PI-.1+delta,68,Color("c2a572aa"),1.4,true)
		draw_arc(pivot,86.,.35+delta,PI-.35+delta,68,Color("c2a57255"),1.,true)
	for sign_x in [-1.,1.]:
		diamond(pivot+Vector2(91*sign_x,0),4,GOLD)
	for i in 14:
		var direction:=Vector2.from_angle(i*TAU/14.)
		bar(pivot+direction*80,pivot+direction*85,Color("c2a57265"))
	txt(Vector2(949,444),"Q   转身     Z   放大",16,Folio.INK,1)

func update_miniature(id:String):
	var slot:=Robes.frame(id,pose%3,0)
	var scale_factor:float=(364. if detail else 152.)/slot.height
	var sz:Vector2=slot.region.size*scale_factor
	var foot:=Vector2(left+1094,top+599) if detail else Vector2(left+948,top+396)
	var flip:=pose==3
	var anchor:float=slot.anchor
	var x:float=foot.x-(slot.region.size.x-anchor if flip else anchor)*scale_factor
	miniature.texture=slot.sheet
	miniature.region_rect=slot.region
	miniature.flip_h=flip
	miniature.scale=Vector2.ONE*scale_factor
	miniature.position=Vector2(x+sz.x*.5,foot.y-sz.y*.5)
	palette.set_shader_parameter("pupils",slot.pupils)

func txt(p:Vector2,t:String,fs:int=20,c:Color=WHITE,align:=0,outline:=false,face:Font=null):
	if face==null: face=title_face if fs>=26 else FONT
	var span:=face.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	p.x-=span*align*.5
	if outline: draw_string_outline(face,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,5,Color("102235ad"))
	draw_string(face,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,c)

func title(p:Vector2,t:String,fs:int,c:Color,align:=0):
	txt(p,t,fs,c,align,false,title_face)

func count_text(p:Vector2,t:String,fs:int,c:Color,align:=0):
	txt(p,t,fs,c,align,false,number_face)

func bar(a:Vector2,b:Vector2,c:=Color("dfca9c67"),thick:=1.):
	draw_line(a,b,c,thick,true)

func diamond(p:Vector2,r:float,c:Color):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func panel(p:Vector2,sz:Vector2,c:Color,edge:Color=Color("dacdaa59")):
	var box:=StyleBoxFlat.new()
	box.bg_color=c
	box.border_color=edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(6)
	draw_style_box(box,Rect2(p,sz))

func pages(s):
	Folio.tabs(self,s)
	var label:=""
	match game.page:
		0:
			Folio.inventory(self,s)
			label="搓制藤绳"
		1:
			draw_costume()
			if not detail: draw_status(s)
			label="换上"+Robes.STYLES[Robes.other(s.robe)].label
		2:
			Folio.skills(self,s)
			label="装备"+("轻身步" if s.skill==0 else "平步")
		3:
			draw_notes(s)
			label="合上手记"
	if tip!="": txt(Vector2(1094,681),tip,17,Folio.VERMILION,1)
	Folio.command(self,Rect2(866,707,455,61),label,"Enter")
	txt(Vector2(1094,809),"←   →    切换页签          Esc    返回",17,Folio.LIGHT,1)

func draw_status(s):
	var style:Dictionary=Robes.STYLES[s.robe]
	title(Vector2(1080,278),"无名剑修",34,Folio.INK)
	txt(Vector2(1081,319),"凡身   /   初识灵气" if s.passage.awakened else "凡身   /   未入道",18,Folio.JADE)
	title(Vector2(1081,372),style.label,25,Folio.VERMILION)
	txt(Vector2(1081,405),style.stitch,17,Folio.LIGHT)
	for i in 2:
		var y:=485.+i*53
		var a=["寂潮侵蚀","庇护"][i]
		var b=[str(s.exposure)+" / 45","已受庇护" if s.protected_now() else "无"][i]
		txt(Vector2(866,y),a,19,Folio.LIGHT)
		count_text(Vector2(1320,y),b,21,Folio.VERMILION if i==0 and s.exposure else Folio.INK,2)
		bar(Vector2(866,y+16),Vector2(1320,y+16),Folio.LINE)
		if i==0 and s.exposure>0: bar(Vector2(866,y+16),Vector2(866+454*s.exposure/45.,y+16),Folio.VERMILION,3.)
	var warm:bool=s.home.warmth>0
	title(Vector2(866,600),"鱼汤余温    %d 分钟"%s.home.warmth if warm else "叩仙门",21,Folio.JADE)
	txt(Vector2(866,635),"寂潮中离开灯下才消耗，清晨七点消散。" if warm else "仙舟能送人到门前。境界未至，门便不开。",19,Folio.INK,0,false,journal_face)

func draw_notes(s):
	var found:bool=s.craft.taken("wreck")
	var note:="我在一片陌生的沙滩上醒来。"
	if found: note="灯底刻了许多地名。东六泊，无名岛。"
	var trial:="礁石背后露着一截铜杆，像是旧浮标。"
	if s.seen: trial="机炉尚有余力，舟已抵门前。境界未至，门未开。"
	var sea:="得有条能下水的筏子，才好去海上看看。"
	if s.craft.lit(): sea="叩一叩灯，海上便有一线光向东游去。"
	if s.visited: sea="靠近航标时，灯芯颤了一下。再去试试叩灯。"
	if s.answered: sea="我只叩了一声。雾里却有人，轻轻回了两声。"
	if s.passage.landed: sea="铜月下还有一口老井。每天清晨七时，结露一滴。"
	if s.passage.planted: sea="甲板上的归潮莲把灯光送到了更远的地方。"
	if s.passage.thread: sea="爹，鞋跟我补好了，搁在第二块船板底下。"
	var rows:=[[("灯 底 铭 文" if found else "初 醒"),note],
		[("旧 浮 标  ·  试 航 录" if s.seen else "崖 下"),trial],
		[("红 绸 上 的 字" if s.passage.thread else "回 潮 台") if s.passage.landed else ("雾 中 回 音" if s.answered else "湾 外"),sea]]
	if s.whale.first>=0:
		var now:int=s.clock().elapsed()
		var entry:="它转身时，山上的松林也跟着转了。"
		if s.whale.charge>0: entry="腕上灯藻还能挡 %d 分钟寂潮。明早七时散尽。"%s.whale.charge
		elif s.whale.nursery(now): entry="下水口能钓灯鳞鱼。拾走灯藻，鱼群就会散。"
		elif s.whale.available(now): entry="十时前可在铜标西侧捞灯藻。留下会引鱼回岸。"
		else: entry="第 %d 日清晨，再去无名岛湾口看看。"%int(1+(s.whale.latest(now)+s.Whale.PERIOD)/1440.)
		rows[0]=["沧 溟 鲸    ·    三 日 一 潮",entry]
	if s.route.answered:
		rows[1]=["听 潮 港    ·    旧 坞","一声问渡，两声报平安。两道礁口又亮起了灯。"]
		if not s.passage.thread: rows[2]=["砚 汀","修船铺掌柜带着轴套去了砚汀，那里有座纸坊。"]
	for i in 3:
		var y:=273.+i*137.
		count_text(Vector2(867,y-2),"0%d"%(i+1),16,Folio.VERMILION)
		title(Vector2(906,y),rows[i][0].replace(" ",""),23,Folio.JADE)
		txt(Vector2(867,y+46),rows[i][1],19,Folio.INK,0,false,journal_face)
		bar(Vector2(867,y+77),Vector2(1320,y+77),Folio.LINE)
	var next:=""
	if s.home.kit: next="鱼笼留到天亮，便有早饭。" if s.home.invited else "登船按 G 抛锚。傍晚能在无名岛请邵伯喝汤。"
	elif s.passage.told: next="回潮井南边那副旧渔排上，好像还有一只陶炉。"
	elif s.wright.stage>0: next=Talk.note(s)
	elif s.returned: next="北坡的旧船棚，灶里有一层新灰。"
	elif s.craft.lit() and s.whale.first<0: next="拂晓前，海底有低鸣。登船按 L 守到清晨。"
	if s.skiff.complete() and (s.at_sea() or s.in_port() or not s.route.answered): next=Voyage.notes(s)
	elif s.passage.landed and not s.skiff.complete(): next="改筏为舟    ·    "+s.skiff.next_site()+"，按 U。"
	elif s.net.out(): next=Deck.net_status(s)
	elif s.home.invited and s.rig.stage>=s.Rig.Stage.WINCH: next="在无名岛抛锚，按 N 留笼，灯藻能引来灯鳞鱼。"
	txt(Vector2(867,665),next,17,Folio.JADE)

func choices()->Array:
	return game.s.wright.options(game.s.answered and game.s.returned)

func pick(by:int):
	choice=posmod(choice+by,choices().size())

func answer(index:int):
	if game.s.reply(index):
		if game.s.wright.topic=="gift": game.sounds.wood.play()
		choice=0

func conversation(s):
	var lines:=Talk.words(s)
	var opts:=choices()
	var intro_name:bool=s.wright.topic=="supper" or s.wright.topic=="tracks"
	var name_tag:="火边的老人" if intro_name else "邵 伯"
	panel(Vector2(86,646),Vector2(1268,233),Color("091923f4"),Color("efcf897e"))
	bar(Vector2(109,662),Vector2(109,857),Color("b05a3f"),3.)
	diamond(Vector2(109,688),6.,GOLD)
	bar(Vector2(853,672),Vector2(853,853),Color("ddb57556"))
	txt(Vector2(143,702),name_tag,26,GOLD)
	txt(Vector2(143,754),lines[0],23)
	txt(Vector2(143,798),lines[1],23)
	txt(Vector2(143,848),"北坡    /    六泊船棚",16,QUIET)
	if s.wright.topic=="gift": txt(Vector2(799,848),"已收下   ·   红边帆",18,SEA,2)
	for i in opts.size():
		var y:=665.+i*55.
		if choice==i:
			panel(Vector2(884,y),Vector2(432,49),Color("253b41"),Color("edc17aab"))
			diamond(Vector2(885,y+24),5.,GOLD)
		txt(Vector2(904,y+32),str(i+1),17,GOLD)
		txt(Vector2(938,y+32),Talk.LABELS[opts[i]],19,GOLD if choice==i else WHITE)
	txt(Vector2(900,853),"↑ ↓   选择       E   确认",16,QUIET)
	txt(Vector2(1308,853),"Esc   离开",16,QUIET,2)

func offering(s):
	panel(Vector2(213,582),Vector2(1014,275),Color("091c26f6"),Color("c7aa74a3"))
	diamond(Vector2(253,627),6.,SEA)
	txt(Vector2(277,635),"回潮井",25,GOLD)
	txt(Vector2(1192,632),"辰初结露   ·   每日一滴",17,QUIET,2)
	var first:bool=not s.passage.awakened and not s.passage.planted
	txt(Vector2(247,676),"井里还剩一滴灵露。要让它先养活什么？" if first else "天一亮，井里果然又凝了一滴露。",22,WHITE)
	for i in 2:
		var x:=240.+492.*i
		var owned:bool=s.passage.awakened if i==0 else s.passage.planted
		panel(Vector2(x,699),Vector2(468,102),Color("102732") if owned else Color("183943"),Color("365463") if owned else GOLD)
		var title:String=["1     引气入体","2     在甲板种下归潮莲"][i]
		txt(Vector2(x+23,740),title,22,QUIET if owned else GOLD)
		var benefit:String=["习得踏潮，立刻渡过断桥。","扩大灯的庇护，明早可在船上引气。"][i]
		if s.passage.awakened and i==1: benefit="扩大灯的庇护，守住井边整夜。"
		if s.passage.planted and i==0: benefit="在这里引气，或登船按 R 饮露。"
		txt(Vector2(x+23,778),"已经有了" if owned else benefit,18,QUIET if owned else WHITE)
	txt(Vector2(720,835),"明早七时还能再取。          Esc    暂且留着" if first else "Esc    暂且留着",17,SEA,1)

func _draw():
	if not game: return
	draw_set_transform(Vector2(left,top))
	var s=game.s
	if s.skiff.open:
		Yard.draw(self,s)
		return
	if s.rig.busy():
		Machine.draw(self,s)
		return
	if s.whale.playing:
		var a:float=s.whale.age
		if not game.hide_hud and a>.5 and a<3.25:
			txt(Vector2(1384,848),("M   恢复运镜" if s.whale.steady else "M   固定镜头")+"       Esc   跳过",17,WHITE,2,true)
		if not game.hide_hud and a>18.83 and a<21.77:
			var fade:=smoothstep(18.83,19.4,a)*(1.-smoothstep(21.12,21.77,a))
			txt(Vector2(720,169),"沧  溟  鲸",39,Color(WHITE,fade),1,true)
			txt(Vector2(720,211),"东  六  泊     ·     初  次  换  气",17,Color(GOLD,fade),1,true)
		return
	if s.passage.choosing:
		offering(s)
		return
	if s.passage.looking:
		txt(Vector2(720,793),"海上有半轮铜月。风一吹，它就转了一下。",23,WHITE,1,true)
		txt(Vector2(720,851),"任意键    收回视线",17,GOLD,1,true)
		return
	if s.wright.talking():
		conversation(s)
		return
	if game.open:
		pages(s)
		return
	if s.home.screen!="" or (s.home.anchored and not game.hide_hud):
		Deck.draw(self,s)
		return
	if game.hide_hud: return
	var m:int=s.clock().minute()
	var tide:="礁脊已露" if s.exposed() else "潮沟被淹"
	if s.clock().silent_tide_active(): tide="寂潮  ·  "+("庇护中" if s.protected_now() else "%d / 45"%s.exposure)
	if s.clock().silent_tide_active() and not s.protected_now() and s.home.warmth>0: tide="寂潮  ·  余温 %d 分钟"%s.home.warmth
	if s.whale.charge>0: tide="灯藻  ·  可御寂潮 %d 分钟"%s.whale.charge
	var location:="无  名  岛"
	if s.offshore(): location="回  潮  台"
	elif s.aboard and s.boat.x>Map.Passage.LIMIT: location="东  六  泊    /    湾  外"
	if s.pos.x>19.4 and not s.clock().silent_tide_active(): tide="灯下" if s.protected_now() else "灯外"
	if s.in_port() or s.port_dock():
		location="听  潮  港    /    西  码  头"
		tide="旧坞露出" if s.exposed() else "水漫旧坞"
	elif s.at_sea():
		location="东  六  泊    /    外  礁" if s.boat.x<46.5 else "听  潮  港    /    港  外"
	txt(Vector2(54,63),location,25,WHITE,0,true)
	txt(Vector2(54,95),"%02d:%02d    %s"%[m/60,m%60,tide],17,GOLD,0,true)
	txt(Vector2(1385,63),"B   行囊",18,WHITE,2,true)
	txt(Vector2(1268,63),"J   手记",18,WHITE,2,true)
	if not s.preview: Machine.hint(self,s)
	if line_time>0.:
		if line_time>3.87: return
		panel(Vector2(239,691),Vector2(888,170),Color("091b2af1"))
		diamond(Vector2(447,732),5.,GOLD)
		txt(Vector2(467,739),"无 名 剑 修",21,GOLD)
		bar(Vector2(600,732),Vector2(1087,732))
		txt(Vector2(445,791),"灯芯还是温的……",24)
		if line_time<2.65:
			txt(Vector2(642,791),"刚才那一声，是从海上传来的？",24)
			txt(Vector2(1086,834),"F   轻叩灯盏",17,SEA,2)
		return
	if banner>0.:
		var a:=smoothstep(.0,.48,banner)*smoothstep(0.,.52,3.6-banner)
		txt(Vector2(720,201),"问 道",22,Color(GOLD,a),1)
		txt(Vector2(720,297),"归 舟",77,Color(WHITE,a),1)
		bar(Vector2(615,331),Vector2(825,331),Color(GOLD,a))
		diamond(Vector2(720,331),6,Color(GOLD,a))
	elif remaining>0.:
		var message_x:=720.
		if s.aboard and s.motor.installed():
			message_x=minf(message_x,1011.-FONT.get_string_size(displayed,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x*.5)
		txt(Vector2(message_x,132),displayed,23,WHITE,1,true)
	if s.passage.leap>0.: return
	var id:String=s.nearest()
	if s.offshore() and not s.home.kit and id!="flotsam" and s.pos.distance_to(s.Home.RACK)<4.72:
		var site:=Map.ground(s.Home.RACK)+Vector3.UP*(.99+.06*sin(clock*2.4))
		diamond(game.world.cam.unproject_position(site)-Vector2(left,top),6.,GOLD)
	for item in Map.POINTS:
		if s.aboard or s.craft.taken(item) or id==item: continue
		if item=="slip" and not s.craft.taken("wreck"): continue
		if item=="tideline" and not s.exposed(): continue
		var pt:=Map.ground(Map.POINTS[item])
		var dist:float=Map.POINTS[item].distance_to(s.pos)
		if dist>(5.62 if item=="wreck" else 3.25): continue
		pt.y+=(1.88 if item in ["cave","signal","rack"] else .77)
		var point:Vector2=game.world.cam.unproject_position(pt)-Vector2(left,top)
		if point.y<119: continue
		var r:=5.+sin(clock*3.)*1.2
		diamond(point,r+2.,Color("291c1b98"))
		diamond(point,r,GOLD)
	Yard.guide(self,s)
	Voyage.guide(self,s)
	if s.in_port(): Quay.draw(self,s)
	if id!="" and banner<=0.:
		var prompt:String=s.prompt()
		prompt=("E    " if not s.aboard or s.can_land() or s.east_dock() or s.port_dock() else "F    ")+prompt
		var w:=FONT.get_string_size(prompt,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+52.
		panel(Vector2(720-w*.5,758),Vector2(w,52),INK)
		txt(Vector2(720,792),prompt,21,GOLD,1)
	var hint:="W A S D    行走" if intro>0. else ""
	if id in ["cave","signal","tideline"]: hint="T    等潮"
	if id=="bench": hint="T    歇到傍晚" if m<1020 else "T    歇一会儿"
	if id=="wright": hint="T    等潮"
	if id=="slip":
		hint="WASD  划行" if s.aboard else "Q  换位      X  拆回      R  搓绳      T  等潮"
		if not s.aboard and s.skiff.stage>0: hint="T  等潮"
		if not s.aboard and not s.preview: hint+="      G  望海"
		if s.at_marker() and s.answered: hint="W 或 S   绕开铜标，再向东" if s.wright.owns_sail() else "A   向西划回下水口"
		if s.aboard and s.wright.owns_sail(): hint+=("      V   收帆" if s.wright.raised else "      V   升起红边帆")
	if s.offshore() and not s.protected_now(): hint="西边渡头有灯，能避寂潮"
	if s.pos.x>Map.Passage.LIMIT and s.protected_now(): hint+="      T  歇到清晨"
	if s.aboard and s.passage.blooms(s.cycle()): hint+="      R  饮露引气"
	if s.aboard and s.home.kit: hint+="      G  抛锚" if s.home.built else "      G  试装侧板"
	if s.aboard and s.whale.first<0 and not s.at_sea(): hint+="      L  守到天亮"
	var elapsed:int=s.clock().elapsed()
	if s.whale.available(elapsed) and id=="slip" and not s.at_sea():
		if s.whale.nursery(elapsed):
			if not s.aboard: hint="L   拾岸边灯藻  ·  抵潮 20 分钟      留下可引来灯鳞鱼"
		elif s.aboard:
			var kelp:Vector2=s.whale.patch(elapsed)
			var v:=Vector3(kelp.x,s.clock().tide_level()+.54,kelp.y)
			var loc:Vector2=game.world.cam.unproject_position(v)-Vector2(left,top)
			if loc.x>45. and loc.x<1395.: diamond(loc,6.,SEA)
			if s.boat.distance_to(kelp)<1.18:
				hint="L   取鲜藻  ·  抵潮 45 分钟          留下，十时鱼群将到无名岛"
			else: hint+="     灯藻在"+("东" if kelp.x>s.boat.x else "西")+"边"
	if s.shortcut()!=Vector2.ZERO: hint="空格    踏潮越过潮沟"
	if s.in_reach() and (not s.aboard or s.can_land()): hint+=("      " if hint!="" else "")+"F  叩灯"
	if s.in_port():
		hint="西栈桥登船      南沿有座潮钟      北阶通茶铺"
		if id=="bell": hint="F   叩响潮钟" if s.exposed() or s.route.answered else "T   等到退潮"
		elif id in ["market","apprentice"]: hint="沿石阶上去，茶铺里有人留了信"
		elif id=="port_dock": hint="往东走，去南沿看看旧船坞"
	txt(Vector2(720,863),hint,17,WHITE,1,true)
