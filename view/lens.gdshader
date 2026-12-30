shader_type canvas_item;
render_mode unshaded;
uniform sampler2D viewport_image : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform vec2 center;
void fragment() {
	vec2 uv = SCREEN_UV;
	float span = abs(uv.y-center.y);
	float blur = .65*smoothstep(.34,.69,span) + .9*smoothstep(.83,1.,uv.y);
	blur *= smoothstep(.15,.39,length(uv-center));
	vec3 c = textureLod(viewport_image,uv,0.).rgb;
	c = mix(c,textureLod(viewport_image,uv,1.94).rgb,clamp(blur*.8,0.,.78));
	vec2 v = uv*(1.-uv);
	float outer = 1.-smoothstep(0.,.047,v.x*v.y);
	c *= 1.-.12*outer;
	COLOR = vec4(c,1.);
}
