shader_type spatial;
render_mode cull_disabled, specular_disabled;
void vertex(){
	float u=UV.x;
	float wave=TIME*3.3-u*6.7;
	VERTEX.y+=u*(.16*sin(wave)-.27)+.12*sin(u*5.2+TIME)*u;
	VERTEX.z+=.33*u*sin(wave+1.)+.08*u*sin(wave*2.3);
	VERTEX.x-=pow(abs(UV.y-.5)*2.,2.)*u*u*-.28;
}
void fragment(){
	float y=abs(UV.y-.5);
	if (UV.x>.73 && y<.28*(UV.x-.73)) discard;
	float band = min(abs(y-.41),abs(UV.x-.085));
	float petal=length((UV-vec2(.32,.5))*vec2(2.9,1.));
	vec3 dye = mix(vec3(.63,.109,.055),vec3(.92,.27,.105),.5+.5*sin(6.*UV.x-TIME*3.3));
	if (band<.017 || abs(petal-.19)<.035 || petal<.07) dye=vec3(.97,.71,.29);
	ALBEDO=dye;
	EMISSION=dye*.12;
}
