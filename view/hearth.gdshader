shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform float dusk;
uniform float strength;
float rand2(vec2 p){
	return fract(sin(dot(p,vec2(19.7,81.3)))*12571.41);
}
float mist(vec2 v){
	vec2 i=floor(v),f=fract(v);
	f=f*f*(3.-2.*f);
	return mix(mix(rand2(i),rand2(i+vec2(1,0)),f.x),mix(rand2(i+vec2(0,1)),rand2(i+1.),f.x),f.y);
}
void fragment(){
	vec2 p=floor(vec2((UV.x-.5)*3.6,(1.-UV.y)*4.5)*68.)/68.;
	float h=p.y;
	float t=TIME;
	float x=p.x+.17*h+.043*h*sin(2.4*h-1.51*t);
	float curls=mist(vec2(x*3.,h*2.-1.27*t));
	float wisp=mist(vec2(x*6.4+t*.32,h*5.-2.1*t));
	float w=.058+.095*h;
	float waver=x+(.34+.15*h)*(curls-.5);
	float plume=1.-smoothstep(.2*w,1.6*w,abs(waver));
	plume*=smoothstep(.31,.68,h)*(1.-smoothstep(1.5,4.35,h))*(.29+.43*wisp)*(.83-.35*dusk);
	vec3 smoke=mix(vec3(.97,.89,.77),vec3(.53,.62,.78),dusk);
	float d=abs(p.x+.07*sin(h*12.-t*7.)*h);
	float tip=.42+.16*sin(t*7.+p.x*14.)+.13*sin(t*11.6+p.x*24.);
	float flame=(1.-smoothstep(.12,.245,d+h*.21))*(1.-smoothstep(tip*.45,tip,h));
	float ember=0.;
	for(int j=0;j<9;j++){
		float k=float(j);
		float a=fract(k*.618+t*(.36+.13*sin(k*24.)));
		vec2 s=vec2(.181*sin(k*4.3+t*1.32+a*3.)-.24*a,.21+1.17*a);
		ember+=step(length(p-s),.012+.008*(1.-a))*(1.-a);
	}
	float glow=exp(-4.7*length((p-vec2(0.,.22))*vec2(1.,.86)));
	float fire=clamp(1.6*flame+glow*.62+ember,0.,1.);
	ALBEDO=mix(smoke,mix(vec3(1.,.32,.062),vec3(1.,.9,.43),flame),smoothstep(0.,.17,fire));
	ALPHA=max(plume,fire)*strength;
}
