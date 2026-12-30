shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform float dusk;
void vertex(){
	vec3 center=(MODELVIEW_MATRIX*vec4(0.,0.,0.,1.)).xyz;
	POSITION=PROJECTION_MATRIX*vec4(center+vec3(VERTEX.xy,.25),1.);
}
void fragment(){
	float r=length(UV-.5)*2.;
	float glow=pow(max(0.,1.-r),3.);
	ALBEDO=vec3(1.,.48,.135)*(.49+sin(TIME*3.)*.02);
	ALPHA=glow*dusk;
}
