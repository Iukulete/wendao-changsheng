shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float moment;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float h(vec2 p){vec3 a=fract(p.xyx*vec3(.1521,.1242,.125));a+=dot(a,a.zyx+32.184);return fract((a.x+a.y)*a.z);}
float n(vec2 p){
 vec2 k=floor(p),s=fract(p);s=s*s*(3.-2.*s);
 return mix(mix(h(k),h(k+vec2(1.,0)),s.x),mix(h(k+vec2(0,1)),h(k+1.),s.x),s.y);
}
float fb(vec2 p){return .56*n(p)+.27*n(p*2.15)+.12*n(p*4.12)+.05*n(p*9.31);}
void fragment(){
 vec3 ray=normalize(world-INV_VIEW_MATRIX[3].xyz);
 vec2 q=ray.xy/max(.1,-ray.z);
 float y=q.y;
 float t=moment;
 vec2 solar=q-vec2(.243,.105);
 float d=length(solar);
 vec3 light=vec3(1.,.812,.571);
 vec3 sky=mix(vec3(.825,.794,.68),vec3(.17,.338,.496),smoothstep(-.04,.49,y));
 sky=mix(sky,light,exp(-5.6*d)*.91);
 sky+=vec3(.23,.21,.13)*(1.-smoothstep(.036,.037,d));
 vec2 cloud=q*vec2(4.94,16.2)+vec2(.012*t,0.);
 float puff=fb(cloud+.94*fb(cloud*1.1));
 float breaks=.47+.19*sin(q.x*7.+y*17.);
 float bank=smoothstep(.03,.19,y)*smoothstep(breaks-.04,breaks+.19,puff);
 vec3 haze=mix(vec3(.96,.796,.619),vec3(.183,.321,.435),smoothstep(.35,.72,puff));
 sky=mix(sky,haze,bank*.89);
 sky+=vec3(.156,.112,.067)*exp(-4.6*d)*smoothstep(.24,.51,puff)*(1.-smoothstep(.51,.61,puff));
 for(int j=0;j<3;j++){
  float i=float(j);
  float peak=fb(vec2(q.x*(13.+i*3.7)+13.61*i,15.23+i));
  float ridge=.016+(peak*peak)*(.311-i*.092)+.008*sin(q.x*42.+i*17.)-.028*i;
  float gap=1.-.82*exp(-13.*abs(solar.x));
  float b=1.-smoothstep(-.004,.002,y-ridge*gap);
  vec3 mountain=mix(vec3(.377,.533,.581),vec3(.067,.203,.273),i*.46);
  mountain=mix(vec3(.778,.752,.66),mountain,.18+.66*smoothstep(-.04,.13,y));
  sky=mix(sky,mountain,b*.89);
 }
 float veil=1.-smoothstep(-.055,.052,abs(y+.014)+.026*fb(q*vec2(8.,99.)+.013*t));
 sky=mix(sky,vec3(.733,.779,.754),veil*.7);
 ALBEDO=sky;
}
