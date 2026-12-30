extends Node3D
const World = preload("res://core/world.gd")
const Slot = preload("res://store/slot.gd")
const Rig = preload("res://view/rig.gd")
const Ship = preload("res://view/ship.gd")
const Wharf = preload("res://view/wharf.gd")
const Islands = preload("res://view/islands.gd")
const Traveler = preload("res://view/traveler.gd")
const Hud = preload("res://view/hud.gd")
const STORY = preload("res://content/fish_soup.gd")
var world := World.new(STORY)
var camera := Rig.new()
var ship := Ship.new()
var wharf := Wharf.new()
var islands := Islands.new()
var actor := Traveler.new()
var hud := Hud.new()
var slot := Slot.new("user://harbor.json")
var walking := false

func _ready():
	for n in [camera,islands,ship,wharf,actor,hud]: add_child(n)
	camera.build()
	islands.build()
	ship.build()
	wharf.build()
	actor.build(wharf)
	var weather := preload("res://view/atmosphere.gd").new()
	add_child(weather)
	weather.build(camera,actor)
	hud.build()
	_present(0.,true)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--tour="):
			var dir := arg.trim_prefix("--tour=")
			slot = Slot.new(dir.path_join("tour.json"))
			var tour = load("res://tests/tour.gd").new()
			add_child(tour)
			tour.call_deferred("run",self,dir)

func _physics_process(delta):
	var x := int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
	var y := int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))
	var move := Input.get_vector("ui_left","ui_right","ui_up","ui_down")+Vector2(x,y)
	walking = world.step(move,delta,Input.is_key_pressed(KEY_SHIFT))

func _process(delta):
	_present(delta)

func _present(delta: float, snap := false):
	camera.sync(world,delta,snap)
	ship.dusk(camera.dusk)
	wharf.dusk(camera.dusk)
	islands.dusk(camera.dusk)
	actor.sync(world,walking,camera.dusk)
	hud.sync(world,delta)

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: camera.zoom = maxf(7.,camera.zoom-.75)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN: camera.zoom = minf(16.,camera.zoom+.75)
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_RIGHT:
		camera.yaw = clampf(camera.yaw-event.relative.x*.004,-.57,.07)
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_E: hud.say(world.interact())
		KEY_T: world.night = not world.night
		KEY_H: hud.visible = not hud.visible
		KEY_HOME:
			camera.zoom = 14.2
			camera.yaw = -.32
		KEY_F5: hud.say("已存档" if slot.write(world.snapshot()) else "未能写入存档")
		KEY_F9:
			if world.restore(slot.read()):
				_present(0.,true)
				hud.say("已读档")
			else: hud.say("没有可用的存档")
