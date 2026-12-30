shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D scene_color : hint_screen_texture, filter_linear, repeat_disable;
uniform vec4 deck;
uniform vec4 pier;
uniform vec4 bridge;
uniform float night = 0.;
varying vec2 sea;
float hash(vec2 p){
	vec3 f = fract(p.xyx*vec3(.1031,.1030,.0973));
	f+= dot(f, f.yzx+33.33);
	return fract((f.x+f.y)*f.z);
}
float noise(vec2 p){
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void vertex(){sea=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float rect(vec2 p,vec4 r) {
	vec2 d=abs(p-r.xy)-r.zw;
	return length(max(d,vec2(0.)))+min(max(d.x,d.y),0.);
}
// Orthographic camera: a one metre rise corresponds to a known UV delta.
float solid(vec2 uv,float level) {
	float gap=texture(scene_depth,uv).r-level;
	return step(0.,gap)*(1.-smoothstep(.0019,.0034,gap));
}
void fragment(){
	vec2 p = floor(sea*25.)/25.;
	float t = TIME*.38;
	vec2 q = vec2(p.x*.94+p.y*.34, p.y*.94-p.x*.34);
	float n = noise(q*vec2(.56,1.2)+.12*t);
	float w = noise(q*vec2(1.8,11.)+vec2(t,n*2.2));
	float w2 = noise(q*vec2(1.,6.)-vec2(t,.5*t));
	float light = floor((n*.52+w*.26+w2*.22)*12.)/12.;
	vec3 color = mix(vec3(.026,.205,.255),vec3(.115,.52,.56),light);
	color += vec3(.03,.16,.075)*smoothstep(.61,.94,n)*w2;
	color=mix(color, vec3(.3,.61,.72),1.-smoothstep(.24,.74,SCREEN_UV.y));
	color+=vec3(.18,.23,.22)*smoothstep(.74,.82,w*.65+w2*.35);
	vec2 pos=p+vec2(.55,-.36)+vec2(n*.31,w*.13);
	float shore=min(rect(pos,pier),min(rect(pos,deck),rect(pos,bridge)));
	color*=mix(vec3(.26,.41,.49),vec3(1.),smoothstep(-.32,.8,shore));
	color*=mix(vec3(1.),vec3(.31,.42,.59),night);
	// Short, rippled reflections. Test opaque surfaces along the reflected view ray.
	vec2 uv=SCREEN_UV;
	vec2 metre=vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1])*.5;
	float above=PROJECTION_MATRIX[2][2]*.5;
	float jitter=(w-.5)*.23+(w2-.5)*.16;
	vec3 echo=vec3(0.);
	float strength=0.;
	for(int k=1;k<=12;k++){
		float d=float(k)*.19+jitter;
		vec2 ray=uv+metre*vec2(jitter*.65,-d*.84);
		float front=(texture(scene_depth,ray).x-FRAGCOORD.z)/above;
		float err=abs(front+d*.55);
		if(ray.y>0. && err<.27){
			echo=texture(scene_color,ray).rgb;
			strength=(1.-d*.36)*(.6+.39*w);
			break;
		}
	}
	color=mix(color,echo*vec3(.76,.9,1.),strength*.47);
	// Broken seam just outside the silhouette of piles and exposed rock.
	float edge=FRAGCOORD.z-.34*above;
	float foam=0.;
	for(int k=-1;k<=1;k++){
		vec2 dir=vec2(float(k),-.64);
		float spread=.076+jitter*.25+sin(t*2.+p.x*2.)*.021;
		foam=max(foam,solid(uv+dir*metre*spread,edge));
		foam=max(foam,solid(uv+dir*metre*spread*2.,edge)*.41);
	}
	foam*=1.-solid(uv,edge);
	color=mix(color,mix(vec3(.7,.88,.85),vec3(.28,.43,.56),night),foam*smoothstep(.32,.67,.5*w+.5*w2)*.65);
	ALBEDO=color;
	ALPHA=smoothstep(.24,.47,SCREEN_UV.y);
}
