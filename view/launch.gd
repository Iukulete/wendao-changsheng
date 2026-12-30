extends CanvasLayer
## Render the machinery and both ends of the island before control goes to the player.
## No input, clock advances, save data or on-screen jumps between warm-up views.
func prepare(world,state):
	var start:=Time.get_ticks_msec()
	layer=120
	var paper:=ColorRect.new()
	paper.color=Color("0c2026")
	add_child(paper)
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var line:=Label.new()
	line.text="听    潮"
	line.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	line.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	line.add_theme_font_override("font",preload("res://art/fonts/NotoSerifSC-Variable.ttf"))
	line.add_theme_font_size_override("font_size",28)
	line.add_theme_color_override("font_color",Color("d4bb8d"))
	paper.add_child(line)
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Only the disposable session gets a raft. The player's session stays at the wreck.
	var sample=world.Session.new()
	var original_zoom:float=world.zoom
	var strength:float=world.lamp.strength
	sample.pos=sample.Map.POINTS.signal
	for span in [16.,5.8]:
		world.zoom=span
		world.sync(sample,0.,false,true)
		await RenderingServer.frame_post_draw
	for key in ["wreck","shore","vines","rack"]: sample.craft.gather(key)
	sample.craft.twist_rope()
	sample.craft.twist_rope()
	for cell in [Vector2i.ZERO,Vector2i.DOWN]: sample.craft.place(cell,sample.Map.AREA)
	sample.craft.lash()
	sample.craft.mount_lamp(Vector2i.DOWN)
	sample.aboard=true
	sample.rig.dates.assign([0,0,0,0])  # Drive stage derives from its four fitting dates.
	sample.rig.engaged=true
	sample.motor.apply(sample.Motor.Work.SALVAGE,0)
	sample.motor.apply(sample.Motor.Work.CONNECT,0)
	sample.motor.running=true
	world.lamp.strength=1.
	# Include the slipway, both light volumes and a close shot for the castings.
	for view in [Vector2(10.9,11.7),Vector2(12.3,4.95),Vector2(13.94,9.5),Vector2(14.15,9.5),Vector2(14.9,9.5),Vector2(15.8,9.5),Vector2(16.4,9.5)]:
		sample.boat=Vector2(view.x,sample.Map.PIER.y)
		sample.pos=sample.boat
		world.zoom=view.y
		world.sync(sample,0.,true,true)
		await RenderingServer.frame_post_draw
	world.zoom=original_zoom
	world.lamp.strength=strength
	world.sync(state,0.,false,true)
	await RenderingServer.frame_post_draw
	print("WARM ready in ",Time.get_ticks_msec()-start," ms")
	visible=false
	queue_free()
