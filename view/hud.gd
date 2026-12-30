extends CanvasLayer
const FONT = preload("res://art/fonts/NotoSansSC-Variable.ttf")
var title := Label.new()
var quest := Label.new()
var prompt := Label.new()
var guide := Label.new()
var remain := 0.

func build():
	var face := FontVariation.new()
	face.base_font = FONT
	face.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"):500}
	face.variation_embolden = .16
	for node in [title,quest,prompt,guide]:
		add_child(node)
		node.add_theme_font_override("font",face)
		node.add_theme_font_size_override("font_size",19)
		node.add_theme_color_override("font_color",Color("fff0d2"))
		node.add_theme_color_override("font_shadow_color",Color("15242a"))
		node.add_theme_constant_override("shadow_offset_y",2)
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color("14262eda")
		bg.border_color = Color("d7ab64")
		bg.border_width_left = 3
		bg.set_content_margin_all(10.)
		bg.content_margin_left = 17.
		bg.content_margin_right = 17.
		node.add_theme_stylebox_override("normal",bg)
	title.position = Vector2(32,30)
	title.add_theme_font_size_override("font_size",22)
	quest.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	quest.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	quest.position += Vector2(-32,30)
	guide.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	guide.grow_vertical = Control.GROW_DIRECTION_BEGIN
	guide.position += Vector2(32,-28)
	guide.add_theme_font_size_override("font_size",16)
	guide.text = "WASD  行走     Shift  跑     E  交互     滚轮  缩放     H  隐藏"
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.grow_vertical = Control.GROW_DIRECTION_BEGIN
	prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	prompt.position.y -= 116.

func say(line: String):
	if line.is_empty(): return
	prompt.text = line
	remain = 3.0

func sync(world,delta: float):
	title.text = "听 潮 港    /    "+("入夜" if world.night else "午后")
	quest.text = world.errand.story.TITLE+"    ·    "+world.errand.goal()
	remain = maxf(0.,remain-delta)
	var key: String = world.focus()
	if remain <= 0:
		prompt.text = "" if key.is_empty() else "E    "+world.errand.action()
	prompt.visible = not prompt.text.is_empty()
