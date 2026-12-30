shader_type spatial;
render_mode cull_disabled;
uniform bool streamer=false;
void vertex(){
	if(streamer){
		VERTEX.z+=UV.x*.12*sin(UV.x*6.-TIME*3.1);
		VERTEX.y+=UV.x*.09*sin(UV.x*5.-TIME*4.);
	}else{
		VERTEX.z+=sin(UV.y*18.84955)*sin(UV.x*3.14159)*.037*sin(TIME*2.4);
	}
}
float circle(vec2 p,float r){return 1.-smoothstep(r-.008,r+.008,length(p));}
void fragment(){
	vec2 p=UV-vec2(.53,.50);
	p.x*=.76;
	vec3 red=vec3(.59,.055,.026);
	vec3 ink=vec3(.033,.235,.26);
	vec3 dye=vec3(.91,.802,.565);
	// A broken jade ring, like the hairpin, over two tide lines.
	float moon=circle(p,.195)*(1.-circle(p-vec2(-.047,.04),.173));
	dye=mix(dye,ink,moon);
	dye=mix(dye,red,circle(p-vec2(-.089,.085),.055));
	float sea=p.y+.19+.04*sin(12.*p.x)+.16*p.x;
	dye=mix(dye,ink,(1.-smoothstep(.006,.019,abs(sea)))*(1.-smoothstep(.1,.3,abs(p.x))));
	dye=mix(dye,ink,(1.-smoothstep(.003,.011,abs(sea+.038)))*(1.-smoothstep(.02,.23,abs(p.x+.04))));
	float edge=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y)*1.48);
	if(edge<.051 || (edge>.066 && edge<.076) || streamer){dye=red;}
	if(edge<.012){dye*=.54;}
	float fold=.91+.10*sin(UV.y*37.699);
	ALBEDO=dye*(fold+.026*sin(UV.x*355.)+.02*sin(UV.y*464.));
	ROUGHNESS=.94;
	BACKLIGHT=dye*.44;
}
