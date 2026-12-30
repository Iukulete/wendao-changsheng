shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never,shadows_disabled;
uniform float moment;
uniform vec3 nose;
uniform vec3 vent;
uniform vec3 back;
uniform vec3 tail;
varying float visibility;
varying float soft;
varying float kind;
varying float seed;
varying vec3 tint;
float hash(vec2 p){vec3 a=fract(p.xyx*vec3(.1521,.1242,.125));a+=dot(a,a.zyx+32.184);return fract((a.x+a.y)*a.z);}
float n(vec2 p){
 vec2 k=floor(p),s=fract(p);s=s*s*(3.-2.*s);
 return mix(mix(hash(k),hash(k+vec2(1.,0)),s.x),mix(hash(k+vec2(0,1)),hash(k+1.),s.x),s.y);
}
void vertex(){
 vec4 data=INSTANCE_CUSTOM;
 float t=moment;
 float a=data.x;
 float b=data.y;
 float c=data.z;
 float k=data.w;
 float side=step(.5,b)*2.-1.;
 vec3 center=vec3(0.);
 vec2 extent=vec2(0.);
 float alpha=0.;
 float fluff=0.;
 float sway=0.;
 vec3 ink=vec3(.773,.911,.916);
 if(k<.2){
  // Bow wave. Ballistic water jets, side-spray and the curtain peeling off the rostrum.
  float u=fract(t*(.64+.51*b)+a*6.);
  float v=c*1.58;
  center=mix(nose,back,min(v,1.));
  center.x+=max(v-1.,0.)*31.-6.7+u*(b-.1)*5.;
  center.z+=6.+3.7*sin(c*3.14)+u*(2.+3.*b)+a;
  float active=smoothstep(3.43+2.*c,5.67+1.7*c,t)*(1.-smoothstep(10.8+3.*c,13.43+3.*c,t));
  float scale=1.-.69*smoothstep(6.66,9.,t);
  center.y=.03+u*(1.-u)*(3.+21.*pow(b,4.))*scale;
  extent=vec2(.058+.092*a,.13+.57*a);
  sway=.37*(u-.5);
  alpha=active*(.46+.52*a);
  if(a<.16){
   fluff=1.;
   extent=vec2(3.4,1.83)*(1.+u);
   alpha*=.47*(1.-u);
  }
 }else if(k<.4){
  // Exhalation. The air spreads downwind after losing upward momentum.
  float u=clamp((t-6.84-1.7*c)/3.27,0.,1.);
  float arc=4.*u*(1.-u);
  center=vent+vec3(1.8*u+(a-.5)*u*15.+u*u*9.,arc*(8.5+7.3*b)+u*3.,(b-.5)*u*5.);
  extent=vec2(.051,.26);
  sway=u*(a-.2);
  alpha=smoothstep(.0,.067,u)*(1.-smoothstep(.45,.94,u));
  if(b>.63){
   extent=vec2(1.12+u*8.,1.42+u*8.);
   fluff=1.;
   alpha*=.163;
  }
  ink=mix(vec3(.815,.924,.951),vec3(1.,.849,.606),a);
 }else if(k<.6){
  float u=fract(t*.92+c);
  center=mix(nose,back,a);
  center.x+=(b-.5)*6.+1.;
  center.z+=8.23+2.47*a+.85*b;
  center.y+=1.1+3.*c-12.*u*u;
  center.z+=u*1.27;
  alpha=smoothstep(4.6,7.,t)*(1.-smoothstep(10.,13.9,t))*smoothstep(.05,.38,center.y)*.54;
  extent=vec2(.029+.053*b,.21+u*1.65);
  sway=.138*(b-.52);
 }else if(k<.8){
  float u=fract(a+t*.73);
  center=tail+vec3(11.*(b-.5)+2.6*u,0.,(c-.5)*20.);
  center.y=(1.-u)*u*(4.7+34.2*c);
  alpha=smoothstep(15.87,17.88,t)*(1.-smoothstep(19.4,21.65,t))*(1.-u);
  extent=vec2(.09,.46);
  if(c<.29){
   fluff=1.;
   alpha*=.31;
   extent=vec2(3.61,2.6)*(1.+u);
  }
 }else{
  center=vec3((a-.5)*164.+t*.49,1.52+b*3.76,-29.-c*37.);
  extent=vec2(37.,5.+b*4.76);
  fluff=1.;
  alpha=.131*(1.-.69*smoothstep(2.5,5.6,t)+.52*smoothstep(17.,20.,t));
  ink=vec3(.77,.842,.816);
 }
 VERTEX.xy*=extent;
 VERTEX.x+=sway*VERTEX.y;
 VERTEX+=center;
 visibility=alpha;
 soft=fluff;
 kind=k;
 seed=c;
 tint=ink;
}
void fragment(){
 if(visibility<.003) discard;
 float dist=length((UV-.5)*2.);
 float alpha=visibility*(1.-smoothstep(.11,1.,dist));
 if(soft>.5){
  vec2 f=UV*vec2(5.,3.)+vec2(seed*51.,-moment*.42);
  alpha*=smoothstep(.24,.79,n(f)*.67+.41*n(f*2.54));
 }
 ALBEDO=tint;
 ALPHA=alpha;
}
