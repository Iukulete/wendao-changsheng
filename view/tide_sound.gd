extends Node
## Non-musical foley and optional, pre-rendered speech. No network or global bus changes.
const Session=preload("res://core/strand_session.gd")
const Rules=Session.Rules
const RATE:=22050
var surf:=AudioStreamPlayer.new()
var touch:=AudioStreamPlayer.new()
var taps:=AudioStreamPlayer.new()
var far:=AudioStreamPlayer.new()
var wood:=AudioStreamPlayer.new()
var wash:=AudioStreamPlayer.new()
var coals:=AudioStreamPlayer.new()
var crackle_left:=.15
var dock_time:=0.
var mallet:=AudioStreamPlayer.new()
var rng:=RandomNumberGenerator.new()
var last_step:=0
var last_age:=-1.
var pickup_age:=-1.
var strokes:=0.
var rowing:=false
var tug:=false
var call_air:=AudioStreamPlayer.new()
var impact:=AudioStreamPlayer.new()
var exhale:=AudioStreamPlayer.new()
var hull:=AudioStreamPlayer.new()
var diesel:=AudioStreamPlayer.new()
var cue:=-1.
var pawl:=-1
var slipping:=false
var voice:=AudioStreamPlayer.new()
var spoken:=""
var clips:={}

func _ready():
	rng.seed=264010
	build(surf,"surf",12.,-10.)
	build(touch,"foot",.24,-11.)
	build(wood,"wood",.39,-9.)
	add_child(mallet)
	mallet.stream=wood.stream
	build(taps,"bronze",1.24,-7.)
	build(far,"distant",1.53,-10.)
	build(wash,"water",.71,-8.)
	build(coals,"fire",.21,-28.)
	build(call_air,"pressure",5.8,-6.)
	build(impact,"break",4.96,-5.)
	build(exhale,"plume",3.62,-6.)
	build(hull,"strain",.84,-13.)
	build(diesel,"motor",1.,-13.)
	diesel.max_polyphony=1
	add_child(voice)
	voice.volume_db=-4.
	for key in ["lamp","supper","alone"]:
		var path:="res://art/voice/%s.wav"%key
		if ResourceLoader.exists(path): clips[key]=load(path)
	surf.play()

func build(player:AudioStreamPlayer,kind:String,seconds:float,db:float):
	var length:=roundi(RATE*seconds)
	var samples:=PackedByteArray()
	samples.resize(length*2)
	var low:=0.
	var body:=0.
	var air:=0.
	var pulse:=0.
	var deep:=0.
	for i in length:
		var t:=float(i)/RATE
		var noise:=rng.randf_range(-1.,1.)
		air+=.45*(noise-air)
		body+=.063*(noise-body)
		low+=.012*(body-low)
		var value:=0.
		match kind:
			"pressure":
				# Moving air in the resonant cavity, turbulent onset, descending rasp.
				var u:=t/seconds
				deep+=.036*(body-deep)
				pulse+=TAU*(83.-37.*u+16.*sin(u*3.6)+2.42*sin(t*6.4)+2.*deep)/RATE
				var rough:=sin(pulse)+.37*sin(2.013*pulse+.8*sin(t*4.))+.14*sin(3.09*pulse)
				value=(.184*rough+low*1.24+deep*.63+body*.076)*smoothstep(.04,1.95,t)*(1.-smoothstep(3.11,5.8,t))
				value*=.89+.089*sin(t*10.1)+.047*sin(t*29.)
			"break":
				deep+=.015*(low-deep)
				var boom:=sin(TAU*(34.*t-2.44*t*t)+.63*sin(t*8.))*exp(-2.05*t)
				var surge:=1.12*low+1.79*deep+.38*body+.094*air
				value=(.32*boom+surge*(.86+.16*sin(t*4.9+.53*sin(t*8.))))*smoothstep(.0,.083,t)*(1.-smoothstep(.64,4.96,t))
			"plume":
				deep+=.18*(air-deep)
				var breath:=(body*.68+low*.97+.211*(air-deep)+.26*deep)
				value=breath*smoothstep(.0,.135,t)*(1.-smoothstep(.5,3.62,t))*(.79+.14*sin(t*13.81)+.06*cos(t*37.2))
			"strain":
				var rub:=pow(.5+.5*cos(TAU*t*(16.+6.83*t)),3.)
				value=(.74*body+.41*sin(TAU*(137.*t+53.*t*t)+noise*.29))*rub*smoothstep(.0,.083,t)*(1.-smoothstep(.25,.839,t))
			"surf":
				var a:=TAU*t/seconds
				var swell:=.51+.27*sin(a*3.+.63*sin(a*2.))+.16*sin(a*5.+1.3)
				value=(.62*body+.84*low+.092*air*swell)*swell
				value*=minf(1.,minf(t,seconds-t)*75.)
			"motor":
				var fire:=fmod(t*12.,1.)
				var hit:=exp(-fire*6.)
				value=(.47*body+.24*low+.24*air*hit+.22*sin(TAU*84.*t+.63*sin(TAU*t*12.)))*(.46+hit)
				value+=.095*noise*exp(-82.*absf(fire-.47))
				value*=minf(1.,minf(t,seconds-t)*180.)
			"water":
				var push:=smoothstep(0.,.055,t)*exp(-t*5.6)
				value=(1.47*body+air*(.18+.15*sin(63.*t)))*push
			"foot":
				var grit:=.57*air*exp(-38.*t)+.24*noise*exp(-21.*absf(t-.064))
				value=(grit+2.*body*exp(-25.*t))*smoothstep(0.,.006,t)
			"fire":
				value=(noise*.35+body*1.8)*exp(-135.*t)
				value+=air*.41*exp(-212.*absf(t-.036))
				value+=.19*(body+air)*exp(-38.*absf(t-.108))
			"wood":
				value=.63*air*exp(-83.*t)+.48*sin(TAU*146.*t)*exp(-32.*t)
				value+=.27*sin(TAU*324.*t)*exp(-23.*t)
			"bronze","distant":
				# Inharmonic shell modes, the same metal heard across water.
				var near:=kind=="bronze"
				var hit:=TAU*t
				value=.31*sin(hit*717.)*exp(-5.6*t)+.16*sin(hit*721.7)*exp(-6.1*t)
				value+=.15*sin(hit*1322.8)*exp(-8.7*t)+.12*sin(hit*2335.4)*exp(-12.8*t)
				if near: value+=.13*sin(hit*3933.)*exp(-21.*t)+.47*air*exp(-113.*t)
				value*=smoothstep(0.,.002 if near else .016,t)
		samples.encode_s16(i*2,roundi(clampf(value,-1.,1.)*32766.))
	var clip:=AudioStreamWAV.new()
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate=RATE
	clip.data=samples
	if kind in ["surf","motor"]:
		clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
		clip.loop_end=length
	add_child(player)
	player.stream=clip
	player.max_polyphony=3
	player.volume_db=db

func reset(s):
	speak("")
	for p in [taps,far,touch,wood,wash,coals,call_air,impact,exhale,hull,diesel]: p.stop()
	cue=-1.
	last_age=-1.
	pickup_age=-1.
	last_step=floori(s.distance*1.62)
	rowing=false
	tug=false

func watch(t:float,dt:float):
	if cue<0.:
		for p in [wood,coals,taps,far,wash]: p.stop()
		rowing=false
	var quiet:=smoothstep(1.23,3.4,t)*(1.-smoothstep(4.6,6.37,t))
	surf.volume_db=move_toward(surf.volume_db,-11.-quiet*23.,dt*35.)
	for at in [.42,8.78]:
		if cue<at and t>=at:
			call_air.pitch_scale=.79 if at>8. else 1.
			call_air.play()
	for at in [4.79,12.22,17.85]:
		if cue<at and t>=at:
			impact.pitch_scale=.81 if at==17.85 else (1.31 if at>10. else 1.)
			impact.play()
	if cue<6.94 and t>=6.94: exhale.play()
	for at in [2.19,6.08,13.65,19.61]:
		if cue<at and t>=at:
			hull.pitch_scale=.82+.17*sin(at*1.7)
			hull.play()
	if cue<20.1 and t>=20.1: wash.play()
	cue=t

func speak(key:String):
	if spoken==key: return
	voice.stop()
	spoken=key
	voice.stream=clips.get(key)
	if voice.stream!=null: voice.play()

func dialogue(s,menu:bool,line_time:float):
	if menu or s.whale.playing or s.rig.busy():
		speak("")
	elif s.home.screen=="supper" and s.home.first_guest:
		speak("supper")
	elif s.home.screen=="alone":
		speak("alone")
	elif s.home.screen=="" and line_time>0. and line_time<=3.87:
		speak("lamp")
	else:
		speak("")

func sync(s,dt:float,menu:bool,walking:bool):
	var powered:bool=not menu and walking and s.under_power()
	if powered and not diesel.playing: diesel.play()
	elif not powered and diesel.playing: diesel.stop()
	if s.whale.playing:
		watch(s.whale.age,dt)
		return
	if cue>=0.: reset(s)
	var ambient:=-18. if menu or voice.playing else (-7. if s.aboard else -10.)
	surf.volume_db=move_toward(surf.volume_db,ambient,dt*22.)
	if menu: return
	if s.rig.hauling:
		var tooth:=floori(s.rig.lift*34.)
		if s.rig.slip>0. and not slipping: hull.play()
		elif tooth>pawl and pawl>=0: wood.play()
		if tooth>=23 and pawl<23: wash.play()
		pawl=tooth
		slipping=s.rig.slip>0.
	elif pawl>=0:
		if s.rig.stage==Session.Rig.Stage.CARGO: wash.play()
		pawl=-1
		slipping=false
	if s.home.hooked() and not tug: wash.play()
	tug=s.home.hooked()
	if s.in_port():
		var minute:int=s.clock().minute()
		var local:Vector2=s.pos-Session.Route.PIER
		dock_time-=dt
		if dock_time<=0. and minute>=360 and minute<1140:
			var distance:=local.distance_to(Vector2(-.39,-1.49))
			if distance<7.4 and not mallet.playing:
				mallet.volume_db=-15.-1.7*distance
				mallet.pitch_scale=rng.randf_range(.75,.88)
				mallet.play()
			dock_time=rng.randf_range(1.3,3.1)
		var stove_gap:=local.distance_to(Session.Life.SOUP)
		if Session.Life.present(Session.Life.COOK,minute) and stove_gap<4.2:
			crackle_left-=dt
			if crackle_left<=0.:
				coals.volume_db=-18.-stove_gap*3.
				coals.play()
				crackle_left=.33
	elif s.home.anchored or s.wright.present(s.clock().minute()):
		var distance:float=.3 if s.home.anchored else s.pos.distance_to(Session.Wright.STOVE)
		if distance<5.:
			crackle_left-=dt
			if crackle_left<=0.:
				coals.volume_db=rng.randf_range(-28.,-17.)-distance*3.7
				coals.pitch_scale=rng.randf_range(.59,1.34)
				coals.play()
				crackle_left=rng.randf_range(.08,.67)
	if pickup_age>=0.:
		pickup_age+=dt
		if pickup_age>=1.12:
			pickup_age=-1.
			far.play()
		elif pickup_age>=.51 and pickup_age-dt<.51:
			taps.play()
	if s.echo in [Session.Echo.REPLY,Session.Echo.BELL]:
		for when in [Rules.ANSWER_DELAY,Rules.SECOND_TAP]:
			if last_age<when and s.echo_age>=when: far.play()
	last_age=s.echo_age if s.echo!=Session.Echo.QUIET else -1.
	if walking and s.aboard:
		strokes-=dt
		if not rowing or strokes<=0.:
			wash.play()
			strokes=.36 if powered else (.52 if s.rig.engaged else .81)
	rowing=walking and s.aboard
	var step:=floori(s.distance*1.62)
	if step!=last_step and walking and not s.aboard:
		touch.pitch_scale=rng.randf_range(.87,1.06)
		touch.play()
	last_step=step

func strike():
	last_age=-1.
	pickup_age=-1.
	taps.play()
