extends Node3D
const Map=preload("res://core/strand.gd")
const Parts=preload("res://view/pieces.gd")
const Robes=preload("res://view/robes.gd")
const Session=preload("res://core/strand_session.gd")
const Rules=Session.Rules
const PICKUP_SECONDS:=.84
var pickup:=PICKUP_SECONDS
var had_lamp:=false
var resting:=0.
var meet_weight:=0.
var spring_weight:=0.
var listening:=-1.
var beacon:=OmniLight3D.new()
var land := preload("res://view/strand_land.gd").new()
var camp:=preload("res://view/shipwright.gd").new()
var east:=preload("res://view/passage.gd").new()
var home:=preload("res://view/boat_home.gd").new()
var rig:=preload("res://view/rigging.gd").new()
var skiff:=preload("res://view/skiff.gd").new()
var passage_view:=preload("res://view/fairway.gd").new()
var carp:=preload("res://view/fish_lantern.gd").new()
var watch:=preload("res://view/whale_watch.gd").new()
var cam:=Camera3D.new()
var mirror:=SubViewport.new()
var reflected:=Camera3D.new()
var sun:=DirectionalLight3D.new()
var girl:=Sprite3D.new()
var palette:=ShaderMaterial.new()
var props:=Parts.new()
var lamp=preload("res://scenes/old_lamp.tscn").instantiate()
var pools: Array[Node3D]=[]
var ropes:=Parts.new()
var ghost:=MeshInstance3D.new()
var heel:MeshInstance3D
var torch:=OmniLight3D.new()
var focus:=Vector3.ZERO
var zoom:=14.3
var low_memory:bool="--light-rig" in OS.get_cmdline_user_args()
var light_rig:=low_memory
var dark:=0.
var timer:=0.
var motes:=MultiMesh.new()
var scatter: Array[Vector3]=[]
var foot:=Vector3.ZERO

func quality(lite:bool):
	light_rig=lite or low_memory
	mirror.size=Vector2i(512,320) if light_rig else Vector2i(800,500)
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if light_rig else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS

func build():
	add_child(land)
	land.populate()
	add_child(camp)
	add_child(east)
	add_child(home)
	add_child(rig)
	add_child(cam)
	cam.current=true
	cam.projection=Camera3D.PROJECTION_PERSPECTIVE
	cam.fov=rad_to_deg(2.*atan(zoom/52.))
	cam.far=120.
	cam.environment=Environment.new()
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color("c2d9f5")
	# Layer three is the surface itself. The reflected camera only sees the shore.
	quality(light_rig)
	cam.cull_mask=cam.cull_mask & ~16
	mirror.transparent_bg=true
	mirror.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	add_child(mirror)
	mirror.world_3d=get_world_3d()
	mirror.add_child(reflected)
	reflected.current=true
	reflected.environment=cam.environment
	reflected.cull_mask=3|16
	reflected.far=110.
	land.ocean.set_shader_parameter("reflection",mirror.get_texture())
	add_child(watch)
	add_child(skiff)
	skiff.rig.add_child(carp)
	add_child(passage_view)
	watch.set_reflection(mirror.get_texture())
	land.ocean.set_shader_parameter("berth",Map.PIER)
	land.ocean.set_shader_parameter("marker",Map.MARKER)
	land.ocean.set_shader_parameter("reach",Rules.LAMP_RADIUS)
	add_child(beacon)
	beacon.position=Vector3(Map.MARKER.x,1.48,Map.MARKER.y+.18)
	beacon.omni_range=2.75
	beacon.light_color=Color("80efdb")
	add_child(sun)
	sun.rotation_degrees=Vector3(-31,142,0)
	sun.shadow_enabled=true
	sun.shadow_bias=.035
	sun.shadow_normal_bias=.8
	sun.directional_shadow_max_distance=55
	add_child(props)
	add_child(girl)
	palette.shader=preload("res://view/walker.gdshader")
	girl.material_override=palette
	girl.region_enabled=true
	girl.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	girl.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	girl.alpha_scissor_threshold=.38
	girl.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	heel=props.shadow(Vector3.ZERO,1.12,.57)
	add_child(lamp)
	add_child(torch)
	torch.light_color=Color("ffb454")
	torch.omni_range=4.8
	torch.omni_attenuation=1.38
	build_raft()
	var fleck:=SphereMesh.new()
	fleck.radial_segments=5
	fleck.rings=3
	var m:=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color("fff4c9")
	fleck.material=m
	motes.transform_format=MultiMesh.TRANSFORM_3D
	motes.mesh=fleck
	motes.instance_count=104
	for i in motes.instance_count:
		scatter.append(Vector3(land.rng.randf_range(-14.,20.),land.rng.randf_range(.45,3.4),land.rng.randf_range(-7.,7.)))
	var n:=MultiMeshInstance3D.new()
	n.multimesh=motes
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

func build_raft():
	for side in 2:
		var board=Parts.new()
		add_child(board)
		pools.append(board)
		for i in 6:
			var p:=Vector3(0.,-.056,(i-2.5)*Map.CELL/6.)
			var grain:=ShaderMaterial.new()
			grain.shader=preload("res://view/lamp_wood.gdshader")
			grain.set_shader_parameter("tint",Color(["985734","bf8152","855038","ae744f","a56c47","bb7955"][i]))
			board.part(board.cube,grain,p,Vector3(1.36+(i%3)*.03,.112,.22))
			for x in [-.58,.58]:
				board.round_part(p+Vector3(x,.057,0),.021,.008,"433b32",.95,6)
		for z in [-.48,.48]:
			board.round_part(Vector3(0,-.18,z),.111,1.54,"693c24",1.,10,Vector3(0,0,PI*.5),"plank")
		board.finish()
	add_child(ropes)
	for side in [-.413,.413]:
		ropes.round_part(Vector3(side,-.165,0),.091,2.91,"815032",.99,10,Vector3(PI*.5,0,0),"plank")
		for x in [side-.038,side,side+.038]:
			ropes.line(Vector3(x,.014,-1.36),Vector3(x,.014,1.36),.018,"e4b46c")
			for z in [-1.36,1.36]: ropes.line(Vector3(x,.015,z),Vector3(x,-.24,z),.018,"ab7949")
	ropes.finish()
	ghost.mesh=BoxMesh.new()
	ghost.scale=Vector3(1.36,.12,1.36)
	var m:=StandardMaterial3D.new()
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ghost.material_override=m
	ghost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ghost)

func signal_water(s)->float:
	var on:bool=s.echo!=Session.Echo.QUIET
	var reply:bool=s.echo==Session.Echo.REPLY
	var a:float=s.echo_age
	var flash:=0.
	if reply:
		for when in [Rules.ANSWER_DELAY,Rules.SECOND_TAP]:
			if a>=when: flash+=exp(-(a-when)*5.)
	beacon.light_energy=(.38 if s.visited else 0.)+flash*1.77
	var home:bool=s.echo==Session.Echo.HOME or (reply and a>=Rules.ANSWER_DELAY)
	var start:Vector2=Map.MARKER if reply else s.origin
	var goal:Vector2=s.home_berth() if home else Map.MARKER
	if s.echo==Session.Echo.OUT and s.wright.raised: goal=s.east_berth()
	if s.echo==Session.Echo.SOUNDING: goal=s.route.waypoint(s.origin)
	if s.echo==Session.Echo.BELL:
		goal=Session.Route.BERTH
		reply=true
	land.ocean.set_shader_parameter("trace",Vector4(start.x,start.y,goal.x,goal.y))
	land.ocean.set_shader_parameter("echo_age",a if on and s.craft.lit() and s.echo!=Session.Echo.HAND else -1.)
	land.ocean.set_shader_parameter("echo_end",Rules.ECHO_LENGTH)
	land.ocean.set_shader_parameter("answer",Vector2(Rules.ANSWER_DELAY,Rules.SECOND_TAP) if reply else Vector2(-1.,-1.))
	land.ocean.set_shader_parameter("beacon",float(s.visited)*.52+flash)
	return (exp(-a*4.) if on else 0.)+flash*.6

func sync(s,dt:float,walking:bool,snap:=false):
	if watch.previous>=0. and not s.whale.playing: snap=true
	timer+=dt
	var time:int=s.clock().minute()
	var night:=1. if time<300 else (1.-smoothstep(300.,410.,time) if time<720 else smoothstep(1040.,1210.,time))
	dark=move_toward(dark,night,1. if snap else dt*.92)
	var rise:float=s.clock().tide_level()+.209+.016*sin(timer*2.7)
	if s.whale.playing:
		var a:float=s.whale.age
		rise+=.11*sin(a*3.4)*(.27 if s.whale.steady else 1.)
	# At low tide the two shoreward beams rest on the sand until pushed clear.
	for dz in [-1.2,-.6,0.,.6,1.2]:
		rise=maxf(rise,Map.height(s.boat+Vector2(-.74,dz))+.088)
	var center:=skiff.sync(s,Vector3(s.boat.x,rise,s.boat.y),timer,dt,snap,walking)
	rise=center.y
	var rebuilt:bool=s.skiff.stage>0
	passage_view.sync(s,dark,timer)
	carp.sync(s.life.served>=0,dark,timer)
	var flow:=Session.Route.current(s.boat,s.clock().tide_level())
	land.ocean.set_shader_parameter("channel",Vector4(float(rebuilt),flow,float(s.route.answered),float(s.route.west)))
	land.ocean.set_shader_parameter("berth",s.home_berth())
	land.ocean.set_shader_parameter("skiff",Vector4(float(rebuilt),skiff.wake,s.heading.x,s.heading.y))
	land.ocean.set_shader_parameter("splash",skiff.drop)
	rig.sync(s,center,timer,dt,snap)
	var ebb:int=s.clock().elapsed()
	var kelp:Vector2=s.whale.patch(ebb)
	land.ocean.set_shader_parameter("kelp",Vector3(kelp.x,kelp.y,float(s.whale.available(ebb))))
	home.sync(s,center,dark,dt,timer,snap)
	if home.lift_age<1.: rig.spool.rotation.z-=TAU*2.*smoothstep(0.,1.,home.lift_age)
	var fishing:bool=s.home.screen=="line"
	land.ocean.set_shader_parameter("float_mark",Vector3(home.float_pos.x,home.float_pos.z,2. if s.home.hooked() else (1. if fishing else 0.)))
	east.sync(s,center,dark,timer)
	land.ocean.set_shader_parameter("reach",s.radius())
	land.ocean.set_shader_parameter("step_path",Vector4(s.passage.launch.x,s.passage.launch.y,s.pos.x,s.pos.y))
	land.ocean.set_shader_parameter("step_phase",1.-s.passage.leap/Map.Passage.FLIGHT if s.passage.leap>0. else -1.)
	camp.sync(s,center,dark,dt,timer,snap,home.guest)
	ropes.position=center
	ropes.visible=s.craft.lashed() and not rebuilt
	var held:bool=s.craft.taken("wreck") and not s.craft.lit()
	resting=0. if walking or snap else resting+dt
	if snap or walking or not held: listening=-1.
	elif not had_lamp: listening=0.
	elif listening>=0.: listening+=dt
	if snap or walking or not held: pickup=PICKUP_SECONDS
	elif not had_lamp: pickup=0.
	else: pickup=minf(PICKUP_SECONDS,pickup+dt)
	had_lamp=s.craft.taken("wreck")
	var bending:=pickup<PICKUP_SECONDS
	var mount:=Map.ground(Map.POINTS.wreck)
	for i in 2:
		var pt:=center+Vector3(0,0,(i-.5)*Map.CELL)
		pools[i].rotation.y=PI*.5 if rebuilt else 0.
		if rebuilt: pt=center+Vector3((i-.5)*Map.CELL,0,0)
		pools[i].position=pt
		pools[i].visible=s.craft.boards().has(Vector2i(0,i))
		if s.craft.lit_at(Vector2i(0,i)): mount=pt+Vector3(.48,.01,0)
		if i==s.selected: ghost.position=pt
	if rebuilt: mount=center+(skiff.LAMP if s.skiff.stage>=2 else Vector3(1.,.012,0.))
	ghost.visible=s.preview
	ghost.material_override.albedo_color=Color("85f8d7a0") if s.craft.can_place(s.cell(),Map.AREA) else Color("ff9e8199")
	foot=Map.ground(s.pos)
	if s.in_port(): foot.y=Session.Route.HEIGHT+Session.Route.Plan.ground(s.pos-Session.Route.PIER)+.013
	spring_weight=0. if snap or s.passage.leap>0. else move_toward(spring_weight,float(s.passage.choosing),dt*3.8)
	var at_well:=Map.Passage.WELL+Vector2(-1.17 if s.pos.x<Map.Passage.WELL.x else 1.17,.52)
	if spring_weight>0.:
		foot=foot.lerp(Map.ground(at_well),smoothstep(0.,1.,spring_weight))
	if s.passage.leap>0.:
		foot=east.arc(Map.ground(s.passage.launch),foot,1.-s.passage.leap/Map.Passage.FLIGHT)
	heel.visible=s.passage.leap<=0.
	# Bring both figures to the fire for the conversation. The simulation retains the approach position.
	meet_weight=0. if snap else move_toward(meet_weight,float(s.wright.talking()),dt*3.2)
	if meet_weight>0.:
		var mark:=Session.Wright.CAMP+Vector2(1.72 if s.pos.x>Session.Wright.CAMP.x else -1.72,0.)
		foot=foot.lerp(Map.ground(mark),smoothstep(0.,1.,meet_weight))
	if s.aboard: foot.y=rise+.016
	if rig.reach>0.: foot=foot.lerp(center+Vector3(.047,.016,.276),rig.reach)
	if home.weight>0.: foot=foot.lerp(home.mark,home.weight)
	var side:bool=absf(s.heading.x)>.45 or s.passage.choosing
	var row:int=0 if side else (1 if s.heading.y>0 else 2)
	var white:bool=s.robe=="return_tide"
	var on_foot:bool=walking and not s.aboard
	if white and side and s.heading.y>.45 and not on_foot: row=3
	var col:int=floori(s.distance*2.38)%4 if on_foot else 0
	var slot:=Robes.frame(s.robe,row,col,on_foot)
	var facing_left:bool=side and s.heading.x<0
	if s.passage.choosing:
		facing_left=at_well.x>Map.Passage.WELL.x
		slot=Robes.listen(true,false) if white else Robes.frame(s.robe,0,0,false)
	if home.wing.visible and not s.whale.playing:
		facing_left=home.side<0.
		slot=Robes.listen(true,s.home.screen=="alone") if white else Robes.frame(s.robe,0,0,false)
	if bending:
		slot=Robes.reach(s.robe,pickup)
		facing_left=s.pos.x>Map.POINTS.wreck.x
		var stand:=mount+Vector3(.47 if facing_left else -.47,0.,.04)
		foot=foot.lerp(stand,smoothstep(0.,.26,pickup)*(1.-smoothstep(.54,.84,pickup)))
	elif white and not on_foot and not s.passage.choosing and not home.wing.visible:
		var examining:bool=held and (side or (listening>=0. and listening<5.4) or (row==1 and resting>2.7))
		var reply:bool=s.echo==Session.Echo.REPLY and s.echo_age>=Rules.ANSWER_DELAY and s.echo_age<Rules.SECOND_TAP
		if examining:
			var shut:bool=(listening>1.61 and listening<1.98) or (resting>5. and fmod(resting,5.14)<.13)
			slot=Robes.listen(true,shut)
			if listening>=0. and listening<5.4: facing_left=s.pos.x>Map.POINTS.wreck.x
		elif reply and not walking:
			slot=Robes.listen(true,true)
			facing_left=s.boat.x>Map.MARKER.x
	if s.rig.hauling:
		slot=Robes.reach(s.robe,.30+sin(s.rig.lift*TAU*4.)*.117)
		facing_left=false
	if girl.texture!=slot.sheet:
		girl.texture=slot.sheet
		palette.set_shader_parameter("atlas",slot.sheet)
	palette.set_shader_parameter("pupils",slot.pupils)
	palette.set_shader_parameter("opposite_step",slot.sheet==Robes.FRONT and col==1)
	girl.region_rect=slot.region
	girl.pixel_size=(1.92 if white else 1.76)/slot.height
	girl.flip_h=facing_left
	var offset:float=(slot.region.size.x*.5-slot.anchor)*girl.pixel_size*(-1. if girl.flip_h else 1.)
	var bob:=.025*absf(sin(s.distance*3.74)) if walking and not s.aboard else .0
	girl.position=foot+Vector3(offset,(slot.region.size.y*.5-1.)*girl.pixel_size+bob,.0)
	heel.position=foot+Vector3(0,.025,0)
	if held:
		var grip:=Robes.grip(slot,row,col)
		if bending:
			var end:=Vector3(.51,.792,.12) if white else Vector3(0.,.277,.16)
			grip=Vector3(.46,.39,.15).lerp(end,smoothstep(.63,.84,pickup))
		if girl.flip_h: grip.x*=-1.
		var hand:=foot+grip+Vector3.UP*bob
		mount=mount.lerp(hand,smoothstep(.46,.70,pickup))
	lamp.position=mount
	lamp.set_lit(s.craft.lit())
	torch.position=mount+Vector3.UP*.53
	var warmth:=signal_water(s)
	if listening>1.08 and listening<2.4: warmth+=.39*exp(-2.7*(listening-1.08))
	if bending: warmth+=smoothstep(.39,.53,pickup)*(1.-smoothstep(.53,.84,pickup))
	torch.light_energy=lamp.strength*1.74+warmth*1.28+(.2 if not held and not s.craft.lit() else 0.)
	land.ocean.set_shader_parameter("lit",lamp.strength)
	land.ocean.set_shader_parameter("lamp",Vector2(mount.x,mount.z))
	girl.modulate=Color("fff6eb").lerp(Color("9baeda"),dark).lerp(Color("ffe2b1"),lamp.strength*maxf(0.,1.-foot.distance_to(mount)*.26))
	var by_fire:=1.-smoothstep(.65,3.1,foot.distance_to(camp.ashes))
	girl.modulate=girl.modulate.lerp(Color("ffd3ac"),camp.hot*by_fire*.52)
	girl.modulate=girl.modulate.lerp(Color("ffdfbc"),home.weight*(.2+.36*home.hot))
	var target:=foot+Vector3(clampf(-s.pos.x*.25,-1.55,2.28) if not s.aboard else .24,1.02,0)
	if s.aboard and s.wright.raised: target.x+=1.55
	if s.offshore(): target.x=lerpf(foot.x,31.34,.45)
	target.z-=clampf(foot.z*.28,-1.6,1.42)
	if s.passage.choosing: target=east.basin+Vector3.UP*.57
	if s.passage.looking: target=Vector3(20.49,1.21,-3.33)
	if s.rig.hauling: target=center+Vector3(.62,.31,0.)
	if s.wright.talking(): target=foot.lerp(camp.actor,.52)+Vector3.UP*.66
	if s.at_sea():
		var look:Vector2=Session.Route.BERTH if s.port_dock() else s.route.waypoint(s.boat)
		var ahead:Vector2=(look-s.boat).limit_length(1.68)
		target=center+Vector3(ahead.x,1.12,ahead.y)
	if s.in_port(): target=foot+Vector3(.29,1.06,-.66)
	if home.wing.visible:
		target=home.center+Vector3(home.side*.71,-.15,.91) if fishing else home.center
		if s.home.screen=="cook":
			target=home.center.lerp(home.stove.global_position+Vector3.UP*.36,.82)
	if s.skiff.open: target=center+Vector3.UP*(1.31 if s.skiff.complete() else .32)
	var weight:=1. if snap else 1.-exp(-dt*4.4)
	focus=focus.lerp(target,weight)
	var span:=minf(zoom,11.7) if s.aboard or s.preview else zoom
	if rebuilt and s.aboard: span=minf(zoom,8.7)
	if s.at_sea(): span=minf(zoom,11.8)
	if s.in_port(): span=minf(zoom,9.75)
	if s.offshore(): span=minf(zoom,10.55)
	if s.passage.looking: span=17.8
	if s.rig.hauling: span=4.95
	if s.passage.choosing: span=7.85
	if listening>=0. and is_equal_approx(zoom,14.3):
		span=lerpf(span,8.6,smoothstep(.04,.82,listening)*(1.-smoothstep(4.13,5.36,listening)))
	if s.wright.talking(): span=6.35
	if home.wing.visible: span=6.32 if fishing else 5.36
	if s.home.screen=="cook": span=3.64
	if s.skiff.open: span=7.32 if s.skiff.complete() else 4.92
	cam.fov=lerpf(cam.fov,rad_to_deg(2.*atan(span/52.)),weight)
	cam.position=focus+Vector3(-2.3,12.3,22.9).slerp(Vector3(9.35,10.5,21.97),skiff.yard)
	cam.look_at(focus)
	watch.frame(s,self)
	# Use the actual framebuffer height. The reflected camera never sees the close mesh.
	var pixels:=cam.get_window().size.y*.5/tan(deg_to_rad(cam.fov)*.5)
	for casting in [rig.station,rig.cradle,rig.casing]:
		casting.update_detail(cam,pixels,light_rig)
	var sea_y:float=s.clock().tide_level()
	var eye:=cam.position
	eye.y=2.*sea_y-eye.y
	var aim:=focus
	aim.y=2.*sea_y-aim.y
	reflected.fov=cam.fov
	reflected.position=eye
	reflected.look_at(aim)
	cam.environment.ambient_light_energy=lerpf(.346,.34,dark)
	cam.environment.ambient_light_color=Color("cadbf7").lerp(Color("6590d0"),dark)
	sun.light_energy=lerpf(.81,.395,dark)
	sun.light_color=Color("ffe1ae").lerp(Color("76a9ee"),dark)
	land.sync(s,dark,focus.x,walking)
	for i in scatter.size():
		var p:=scatter[i]+Vector3(.49*sin(i+timer*.43),.22*sin(i*4.+timer*.89),.27*cos(i+timer*.45))
		var size:=.012+.026*pow(absf(sin(i*1.91+timer*1.21)),7.)
		motes.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*size),p))
