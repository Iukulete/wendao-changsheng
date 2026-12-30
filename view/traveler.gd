extends Node3D
const Plan = preload("res://core/port_plan.gd")
const SHEET = preload("res://art/Traveler.png")
var sprite := Sprite3D.new()
var contact: MeshInstance3D

func build(pieces):
	sprite.texture = SHEET
	sprite.hframes = 4
	sprite.vframes = 4
	sprite.pixel_size = 1.53/(SHEET.get_height()*.25)
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(sprite)
	contact = pieces.shadow(Vector3.ZERO,.94,.51)

func sync(world, moving: bool, dusk: float):
	var p: Vector2 = world.pos
	var h := Plan.ground(p)
	var floor_height := h
	if Plan.STEPS.has_point(p):
		var rise := Plan.YARD_HEIGHT/Plan.RISERS
		floor_height = ceilf(h/rise)*rise
		# Plant the shadow on the tread while the body travels up a continuous slope.
		h += rise*.52*smoothstep(0.,rise,h)*smoothstep(0.,rise,Plan.YARD_HEIGHT-h)
	position = Vector3(p.x,h,p.y)
	contact.position = Vector3(p.x,floor_height+.016,p.y)
	sprite.frame = 4*world.facing + (floori(world.distance*2.8)%4 if moving else 0)
	sprite.position.y = [.69,.655,.70,.653][world.facing]
	if moving:
		sprite.position.y += .029*absf(sin(PI*world.distance*1.4))
	sprite.modulate = Color("fff5e6").lerp(Color("d8c9c4"),dusk)
