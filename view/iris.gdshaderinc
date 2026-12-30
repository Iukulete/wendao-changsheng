// Sprite palette in atlas pixels. Preserve the white reflections and dark lashes.
uniform vec4 pupils;
vec3 iris_color(vec3 ink, vec2 p) {
	if (pupils.x < 0.0) return ink;
	vec2 q=distance(p,pupils.xy)<distance(p,pupils.zw) ? p-pupils.xy : p-pupils.zw;
	float edge=1.-smoothstep(.6,1.22,length((q+vec2(0.,6.))/vec2(17.,5.)));
	float eye=1.-smoothstep(.48,1.18,length(q/vec2(10.,6.2)));
	float catchlight=1.-smoothstep(.5,3.3,length(q-vec2(2.,.7)));
	ink=mix(ink,vec3(.092,.041,.125),edge*.57);
	return mix(ink,vec3(.39,.23,.55)+.5*catchlight,eye*.53);
}
