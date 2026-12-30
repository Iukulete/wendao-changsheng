shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never;
uniform float strength;
float grain(vec2 p){
 vec3 p3=fract(p.xyx*vec3(.1031,.103,.0973));
 p3+=dot(p3,p3.yzx+33.33);
 return fract((p3.x+p3.y)*p3.z);
}
void fragment(){
 vec2 p=(UV-.5)*5.;
 float k=floor((p.y+.015*sin(7.*p.x+TIME))*46.);
 float ripple=sin(.82*k+TIME*2.8)+.42*sin(.34*k-TIME*1.1);
 float spray=grain(vec2(floor(p.x*9.+ripple),k));
 float path=1.-smoothstep(.02,.5,abs(p.x-.14*ripple+.23*(spray-.5)));
 float shine=(.045+.42*smoothstep(.76,1.,spray)*max(ripple,0.))*path;
 float mist=.058*(1.-smoothstep(.03,1.3,length(p)));
 float end=1.-smoothstep(.45,1.8,length(p));
 ALBEDO=vec3(1.,.57,.19);
 ALPHA=strength*end*(shine+mist);
}
