shader_type spatial;
render_mode specular_disabled;
uniform vec4 tint : source_color;
uniform bool wood;
varying vec3 local;
float rand(vec2 a) {
	vec3 p = fract(a.xyx * vec3(.1031, .1030, .0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}
void vertex(){ local=VERTEX; }
void fragment(){
	vec2 p = floor((local.xz+local.y*vec2(.17,1.))*52.)/52.;
	float f = rand(p);
	float g = rand(floor(vec2(p.x*3.,(p.y+.012*sin(p.x*3.))*52.)));
	float grain = wood ? .887+.154*g+.039*f : .92+.12*f;
	float edge = min(min(UV.x,1.-UV.x)*8.,min(UV.y,1.-UV.y));
	grain *= edge<.036 ? .74 : (edge<.085 ? 1.08 : 1.);
	ALBEDO = tint.rgb*grain;
}
