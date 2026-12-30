shader_type spatial;
render_mode specular_disabled;
uniform vec4 tint : source_color;
varying vec3 at;
varying float h;
varying float up;
float hash(vec3 x){
	x=fract(x*vec3(.1031,.1030,.0973));
	x+=dot(x,x.yxz+33.33);
	return fract((x.x+x.y)*x.z);
}
float n(vec3 x){
	vec3 p=floor(x),f=fract(x);
	f=f*f*(3.-2.*f);
	return mix(mix(mix(hash(p),hash(p+vec3(1,0,0)),f.x),mix(hash(p+vec3(0,1,0)),hash(p+vec3(1,1,0)),f.x),f.y),
	           mix(mix(hash(p+vec3(0,0,1)),hash(p+vec3(1,0,1)),f.x),mix(hash(p+vec3(0,1,1)),hash(p+1.),f.x),f.y),f.z);
}
void vertex(){
	h=VERTEX.y+.5;
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=normalize(MODEL_NORMAL_MATRIX*NORMAL).y;
}
void fragment(){
	vec3 p=floor(at*31.)/31.;
	vec3 a=p*vec3(4.,2.,4.);
	a.x-=a.y*.44;
	float seam=n(a);
	float f=n(a*3.)*.29+n(a*.42)*.25+seam*.46;
	float patch=floor(f*11.)/11.;
	vec3 rock=tint.rgb*(.77+patch*.75+hash(p)*.08);
	rock*=.79+.22*smoothstep(.28,.34,seam);
	float moss=smoothstep(1.08,1.16,h*.63+clamp(up,0.,1.)*.17+f*.79);
	vec3 col=mix(rock,mix(vec3(.23,.29,.21),vec3(.56,.59,.32),patch),moss);
	ALBEDO=col*mix(vec3(.44,.57,.67),vec3(1.),smoothstep(-1.13,-.13,at.y));
}
