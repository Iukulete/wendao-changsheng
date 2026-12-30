shader_type canvas_item;
render_mode unshaded;
#include "res://view/iris.gdshaderinc"
void fragment(){
	COLOR.rgb=iris_color(COLOR.rgb,UV/TEXTURE_PIXEL_SIZE);
}
