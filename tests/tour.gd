extends Node
## Exercise production controls through Input, including the actual viewport and save slot.
var game
var folder: String
var filming := false

func require(ok: bool, desc: String):
	if not ok:
		printerr("FAIL ",desc," at ",game.world.pos)
		get_tree().quit(1)

func shot(id: String):
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	require(img.save_jpg(folder.path_join(id+".jpg"),.96)==OK,"capture")
	print("tour ",id," ",game.world.pos," ",game.world.errand.stage)

func tap(key: Key):
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	await get_tree().process_frame

func pause_for_film(seconds: float):
	if filming: await get_tree().create_timer(seconds).timeout

func wheel(button: MouseButton, count: int):
	for i in count:
		for down in [true,false]:
			var event := InputEventMouseButton.new()
			event.button_index = button
			event.pressed = down
			Input.parse_input_event(event)
			Input.flush_buffered_events()
		await get_tree().process_frame

func walk(action: String, axis: int, goal: float):
	var dir := signf(goal-game.world.pos[axis])
	Input.action_press(action)
	for i in 400:
		await get_tree().physics_frame
		if (goal-game.world.pos[axis])*dir<=.03: break
	Input.action_release(action)
	require(absf(game.world.pos[axis]-goal)<.14,action)
	await get_tree().create_timer(.37).timeout

func run(root, dir: String):
	game = root
	folder = dir
	filming = OS.get_cmdline_user_args().has("--mode=film")
	Engine.time_scale = 1. if filming else 2.
	await get_tree().create_timer(.45).timeout
	await shot("start")
	await tap(KEY_H)
	await pause_for_film(1.)
	await walk("ui_right",0,1.6)
	await shot("day")
	await pause_for_film(.6)
	await walk("ui_right",0,7.4)
	await wheel(MOUSE_BUTTON_WHEEL_UP,4)
	require(is_equal_approx(game.camera.zoom,11.2),"zoom in")
	await walk("ui_up",1,.61)
	await tap(KEY_H)
	await shot("fish")
	await pause_for_film(.7)
	await tap(KEY_E)
	require(game.world.errand.stage==1,"got fish")
	await pause_for_film(2.2)
	await tap(KEY_F5)
	await tap(KEY_H)
	await tap(KEY_HOME)
	require(is_equal_approx(game.camera.zoom,14.2),"reset view")
	await walk("ui_left",0,2.)
	await walk("ui_up",1,-3.18)
	require(game.actor.position.y>.5 and game.actor.position.y<.92,"on stairs")
	await shot("steps")
	await walk("ui_up",1,-6.12)
	await tap(KEY_H)
	await shot("tea")
	await pause_for_film(.7)
	await tap(KEY_E)
	require(game.world.errand.stage==2,"got soup")
	await pause_for_film(2.)
	await tap(KEY_H)
	await walk("ui_down",1,2.)
	await walk("ui_left",0,-7.7)
	await tap(KEY_H)
	await pause_for_film(.6)
	await tap(KEY_E)
	await get_tree().create_timer(1.7).timeout
	require(game.world.errand.stage==3 and game.camera.dusk==1.,"return")
	await shot("return")
	await pause_for_film(1.)
	await tap(KEY_H)
	await walk("ui_right",0,1.6)
	await shot("night")
	await pause_for_film(1.4)
	if filming:
		print("film PASS")
		get_tree().quit()
		return
	await tap(KEY_F9)
	require(game.world.errand.stage==1 and absf(game.world.pos.x-7.4)<.14 and not game.world.night,"load")
	print("tour PASS")
	get_tree().quit()
