shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform float tide;
uniform vec2 beacon;
uniform float heat;
varying vec3 wp;
float hash(vec2 v){vec3 a=fract(v.xyx*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float n(vec2 p){
 vec2 a=floor(p),u=fract(p); u=u*u*(3.-2.*u);
 return mix(mix(hash(a),hash(a+vec2(1,0)),u.x),mix(hash(a+vec2(0,1)),hash(a+1.),u.x),u.y);
}
void vertex(){wp=VERTEX;}
void fragment(){
 vec2 uv=floor(wp.xz*55.)/55.;
 float coarse=n(uv*1.75)+.52*n(uv*5.1)+.19*n(uv*18.);
 float speck=hash(uv);
 float wind=n(uv*vec2(1.5,18.)+coarse);
 float grass=smoothstep(.44,.78,(wp.y-.4)*.85+coarse*.67-.18);
 float footpath = 1.-smoothstep(.28,1.5,abs(uv.y+3.62-.52*sin(uv.x*.79))+.5*wind);
 grass*=1.-.94*footpath;
 float lines=sin(27.*(uv.x*.26+uv.y+.21*n(uv*.9))+.67*coarse);
 vec3 sand=mix(vec3(.515,.375,.274),vec3(1.,.828,.61),coarse*.78);
 sand+=.028*wind+.12*(speck-.5)-.13*step(.96,speck)+.038*lines;
 vec3 moss=mix(vec3(.086,.15,.13),vec3(.48,.555,.215),wind*.67+speck*.36);
 float dry=smoothstep(.017,.246,wp.y-tide+.078*(coarse-.8));
 vec3 soil=mix(vec3(.37,.34,.30)+sand*.29,sand,dry);
 soil=mix(soil,moss,grass);
 if(wp.x>24.){
  vec3 slate=mix(vec3(.16,.205,.21),vec3(.625,.65,.565),.65*coarse+.14*wind);
  float cracks=1.-smoothstep(.015,.06,abs(sin(uv.x*3.9+uv.y*1.8+coarse*3.)));
  slate-=.12*cracks;
  soil=mix(slate*.69,mix(slate,vec3(.26,.47,.32),.75*grass),dry);
 }
 float glint=smoothstep(.75,.98,n(uv*vec2(3.,26.)+TIME*.14));
 EMISSION=(1.-dry)*glint*vec3(.25,.203,.116)*(1.-heat*.72);
 float dapple=smoothstep(.29,.72,n(uv*.51+vec2(.014*TIME,.012*TIME))+.12*coarse);
 float edge=smoothstep(0.,2.3,abs(uv.x+5.)-3.)*.45+.5*smoothstep(1.,-2.5,wp.z);
 float light=1.-edge*(1.-dapple)*.67;
 ALBEDO=soil*light;
 ROUGHNESS=1.;
}
