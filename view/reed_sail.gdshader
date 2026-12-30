shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform float wind;
uniform float dusk;
void vertex(){
	float bow=sin(UV.x*3.14159);
	float ripple=sin(UV.y*9.+TIME*3.2);
	VERTEX.z+=bow*(.18+.04*ripple)*wind;
	VERTEX.x+=wind*(.026*ripple*UV.x+.04*bow);
}
void fragment(){
	vec2 p=UV;
	float edge=step(p.x,.048)+step(.947,p.x);
	float band=step(.71,p.x)*step(p.x,.865);
	float seam=1.-smoothstep(.012,.033,abs(fract(p.y*4.)-.5));
	float mend=step(.21,p.x)*step(p.x,.41)*step(.51,p.y)*step(p.y,.74);
	float cloth=sin(421.*p.x)*sin(491.*p.y);
	vec3 linen=mix(vec3(.93,.77,.51),vec3(.68,.46,.25),mend*.57);
	linen=mix(linen,vec3(.64,.107,.049),max(edge,band));
	linen*=.94+.064*cloth+.042*sin(19.*p.x)-.16*seam;
	ALBEDO=linen;
	EMISSION=linen*(.092+.285*dusk);
}
