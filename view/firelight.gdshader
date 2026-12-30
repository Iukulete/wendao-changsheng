shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D sprite:source_color,filter_linear_mipmap,repeat_disable;
uniform float warmth;
uniform float dusk;
uniform bool canopy;
uniform vec2 bounds;
void fragment(){
	vec4 ink=texture(sprite,UV);
	vec2 p=vec2((UV.x-bounds.x)/bounds.y,UV.y);
	vec3 c=ink.rgb;
	if(canopy){
		float lamp=length((p-vec2(.921,.475))*vec2(1.7,1.));
		float glow=exp(-12.*lamp);
		vec3 ambient=mix(vec3(.86,.82,.71),vec3(.33,.43,.62),dusk);
		float reflected=exp(-length((p-vec2(.51,.92))*vec2(3.,2.6)));
		c*=ambient+warmth*(.17+.68*dusk)*(glow+reflected)*vec3(1.,.59,.29);
		c+=warmth*glow*vec3(.28,.155,.046);
	}else{
		// Retain a blue shadow on the far shoulder. Catch the light on the cheek and the hands.
		float direct=1.-smoothstep(.15,1.,p.x+.18*sin(4.*p.y));
		float face=1.-smoothstep(.12,.32,length((p-vec2(.47,.17))*vec2(.64,1.)));
		float flame=(.29+.41*direct+.31*face)*warmth;
		vec3 ambient=mix(vec3(.86,.82,.8),vec3(.55,.62,.81),dusk);
		c*=ambient+vec3(.54,.34,.14)*flame*(.7+.3*dusk);
		c+=vec3(.048,.018,.007)*flame;
	}
	ALBEDO=c;
	ALPHA=ink.a;
	ALPHA_SCISSOR_THRESHOLD=.4;
}
