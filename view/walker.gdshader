shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://view/iris.gdshaderinc"
uniform sampler2D atlas : source_color,filter_linear_mipmap,repeat_disable;
uniform bool opposite_step;
void fragment(){
	vec2 frame_uv=UV;
	if(opposite_step){
		// Front atlas, second key. Exchange the leading boot below the sword tip.
		vec2 px=UV*vec2(textureSize(atlas,0));
		if(px.y>615. && abs(px.x-942.)<112.){
			frame_uv.x=(1884.-px.x)/float(textureSize(atlas,0).x);
		}
	}
	vec4 texel=texture(atlas,frame_uv);
	ALBEDO=iris_color(texel.rgb,UV*vec2(textureSize(atlas,0)))*COLOR.rgb;
	ALPHA=texel.a;
	ALPHA_SCISSOR_THRESHOLD=.38;
}
