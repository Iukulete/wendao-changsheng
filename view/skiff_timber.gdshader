shader_type spatial;
render_mode cull_disabled;
uniform vec3 lacquer:source_color=vec3(.083,.355,.36);
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
	vec3 base=mix(COLOR.rgb,lacquer,1.-COLOR.a);
	float line=UV.y*23.+1.7*sin(UV.x*1.4+local.z*7.)+.25*sin(UV.x*11.);
	float grain=.076*sin(line)+.039*sin(line*2.4+UV.x*5.);
	float edge=smoothstep(.0,.1,UV.y)*(1.-smoothstep(.9,1.,UV.y));
	ALBEDO=base*(.81+.22*edge+grain);
	EMISSION=base*(.065+.11*(1.-COLOR.a));
	ROUGHNESS=mix(.5,.8,COLOR.a);
}
