shader_type spatial;
render_mode unshaded;
uniform sampler2D mountains : source_color,filter_linear_mipmap;
uniform vec4 tint:source_color;
uniform float macro;
void fragment(){
 ALBEDO=textureLod(mountains,UV,macro*3.75).rgb*tint.rgb;
}
