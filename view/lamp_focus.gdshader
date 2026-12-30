shader_type canvas_item;
render_mode unshaded;
uniform sampler2D image : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform vec2 center;
uniform float macro;
uniform float power;
void fragment() {
 vec2 uv=SCREEN_UV;
 vec2 d=uv-center;
 d.x*=SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x;
 float r=length(d);
 float blur=smoothstep(.26,.56,abs(d.y))*.49+smoothstep(.51,.88,r)*.43;
 float off=smoothstep(.242,.334,abs(d.x));
 float far_field=1.-smoothstep(.56,.77,uv.y);
 vec3 c=textureLod(image,uv,0.).rgb;
 
 float bg=max(off, 1.-smoothstep(.057,.104,uv.y))*far_field;
 float soft=mix(blur,clamp(.2*blur+bg*.94,0.,.98),macro);
 vec3 haze=textureLod(image,uv,mix(1.8,3.7,macro)).rgb;
 c=mix(c,haze,soft);
 vec3 warm=textureLod(image,uv,4.).rgb;
 c+=max(vec3(0.),warm-vec3(.62,.49,.31))*vec3(.23,.12,.03)*power;
 c*=1.-.235*smoothstep(.29,1.02,r);
 COLOR=vec4(c,1.);
}
