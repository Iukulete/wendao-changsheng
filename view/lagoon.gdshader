shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D vista : source_color,filter_linear_mipmap,repeat_disable;
uniform sampler2D reflection : source_color,filter_linear,repeat_disable;
uniform float tide;
uniform float dusk;
uniform float drift;
uniform vec2 lamp;
uniform float lit;
uniform vec2 vessel;
uniform float hull;
uniform vec4 skiff;
uniform float splash;
uniform vec4 channel;
uniform float rowing;
uniform vec2 marker;
uniform vec2 berth;
uniform vec4 trace;
uniform vec2 answer;
uniform float echo_age = -1.;
uniform float echo_end;
uniform float beacon;
uniform float reach;
uniform vec4 step_path;
uniform float step_phase = -1.;
uniform vec3 float_mark;
uniform vec3 kelp;
varying vec3 p;
varying float bottom;
float hash(vec2 v){vec3 a=fract(v.xyx*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float n(vec2 coord){
 vec2 a=floor(coord),u=fract(coord);u=u*u*(3.-2.*u);
 return mix(mix(hash(a),hash(a+vec2(1,0)),u.x),mix(hash(a+vec2(0,1)),hash(a+1.),u.x),u.y);
}
void vertex(){
 bottom=VERTEX.y;
 VERTEX.y=tide+.011*sin(2.8*VERTEX.x+1.3*TIME)*sin(3.7*VERTEX.z+TIME);
 p=VERTEX;
}
void fragment(){
 vec2 st=SCREEN_UV;
 vec2 q=floor(p.xz*48.)/48.;
 float depth=max(.0,p.y-bottom);
 float t=TIME;
 float r=n(q*vec2(1.3,4.7)+vec2(.13*t,.47*t));
 float s=n(q*vec2(3.9,13.)-vec2(.32*t,.65*t)+r);
 float b=n(q*.94+vec2(.14*t,s*.11));
 float shaft=exp(-pow(abs(st.x-.83+drift)*4.6,2.));
 vec2 sky=vec2(st.x*.87+.067+drift,.34+st.y*1.45);
 vec3 far=texture(vista,sky).rgb;
 far=mix(far,vec3(.077,.124,.246)+far*vec3(.16,.27,.41),dusk);
 vec3 sea=mix(vec3(.036,.18,.235),vec3(.19,.457,.435),1.-smoothstep(.15,2.2,depth));
 sea=mix(vec3(.68,.76,.63),sea,smoothstep(-.13,.44,depth));
 sea+=(r-.55)*.093+(s-.5)*.058+(b-.46)*.135;
 float surf=abs(depth-.089-.063*sin(q.x*2.+t*1.86+b*7.)-.122*(r-.5));
 float foam=(1.-smoothstep(.009,.062,surf))*smoothstep(.25,.58,s+.29*r);
 foam+=.47*smoothstep(.85,1.,max(r,s))*(1.-smoothstep(.05,.76,depth));
 foam+=.32*smoothstep(.84,.93,s)*smoothstep(.58,.81,r);
 vec2 boat=q-vessel;
 float d=length(boat*mix(vec2(1.,.69),vec2(.46,1.18),skiff.x));
 if(skiff.x>.5){
  float aft=-dot(boat,skiff.zw);
  float off=abs(dot(boat,vec2(-skiff.w,skiff.z)));
  float v=off-.88-max(0.,aft-1.)*.29+.1*sin(t*4.+aft*7.);
  foam+=skiff.y*.81*smoothstep(.25,.69,s)*exp(-abs(v)*7.)*smoothstep(0.,1.4,aft)*(1.-smoothstep(1.5,5.,aft));
  foam+=splash*1.48*exp(-4.3*abs(d-1.-(1.-splash)*1.76))*(r+.38);
 }
 foam+=hull*(.34+rowing*.45)*smoothstep(.37,.7,s)*exp(-4.6*abs(d-1.-.14*sin(t*2.)));
 sea=mix(sea,vec3(.93,.985,.879),clamp(foam,0.,1.));
 sea=mix(sea,sea*vec3(.29,.47,.66)+vec3(.0,.013,.06),dusk);
 float blend=smoothstep(.18,.385,st.y);
 vec3 c=mix(far,sea,blend);
 float gold=smoothstep(.777,.966,s*.72+r*.39)*shaft;
 c+=mix(vec3(1.,.75,.39),vec3(.19,.4,.65),dusk)*gold*smoothstep(.19,.31,st.y)*(.92-.58*blend);
 c+=.37*smoothstep(.86,.96,s)*smoothstep(.46,.69,r)*smoothstep(.23,.5,st.y);
 float shadow=exp(-dot(mix(vec2(.95,.58),vec2(.46,1.06),skiff.x),abs(boat)));
 vec2 shift=vec2(.019*(r-.5)+.008*(s-.5),.016*(s-.5)+.037*(r-.5));
 vec4 refl=texture(reflection,vec2(st.x,1.-st.y)+shift);
 c=mix(c,refl.rgb*vec3(.58,.74,.81),blend*refl.a*.48*smoothstep(.04,.37,depth));
 c*=1.-hull*.61*shadow;
 vec2 moor=q-vec2(-9.07,7.35);
 float wave=min(min(length(moor),length(q-vec2(-11.87,6.67))),length(q-marker));
 float ripple=abs(wave-.54-.078*sin(t*2.+r*4.)-.13*r);
 c+=vec3(.52,.64,.59)*(1.-smoothstep(.009,.052,ripple))*smoothstep(.29,.61,s);
 vec2 l=q-lamp;
 float reflected=exp(-abs(l.x+.34*(r-.5))*3.9-abs(l.y-.84)*.98);
 c+=lit*vec3(1.,.51,.144)*(exp(-length(l)*1.12)*.73+reflected*(s*1.6+.42));
 vec3 jade=vec3(.24,.83,.73);
 if(kelp.z>0.){
  vec2 drift_uv=q-kelp.xy;
  drift_uv.y+=.185*sin(drift_uv.x*3.+t*.86)+.18*(s-.5);
  float leaf=length(drift_uv*vec2(.74,1.72));
  float band=exp(-leaf*1.43)*(.24+.66*smoothstep(.28,.72,s)+.48*r);
  c+=jade*band+vec3(.66,.69,.39)*smoothstep(.52,.76,band);
  for(int i=0;i<7;i++){
   float fi=float(i);
   vec2 fish=vec2(sin(fi*3.8+t*.69)*1.27,cos(fi*2.32+t*.9)*.74);
   vec2 dxy=drift_uv-fish;
   dxy.y+=.038*sin(17.*dxy.x+t*4.6+fi);
   c+=vec3(.81,.571,.169)*exp(-13.*length(dxy*vec2(.7,2.37)));
  }
 }
 if(float_mark.z>0.){
  float bite=step(1.5,float_mark.z);
  float drop=length(q-float_mark.xy)+.021*(s-.5);
  float ring=fract(t*(.91+.81*bite));
  float circles=exp(-40.*abs(drop-.08-ring*(.28+.47*bite)))*(1.-ring);
  circles+=.67*exp(-35.*abs(drop-.17+.046*sin(t*6.)));
  c+=mix(vec3(.8,.65,.33),jade,bite)*(circles+exp(-5.*drop)*.44)*(.6+bite);
 }
 if(step_phase>=0.){
  for(int k=0;k<3;k++){
   float phase=.21+.22*float(k);
   vec2 contact=mix(step_path.xy,step_path.zw,smoothstep(0.,1.,phase));
   float elapsed=step_phase-phase;
   float rr=length(q-contact)+.041*(s-.5);
   float crest=exp(-24.*abs(rr-.085-elapsed*2.2));
   c+=jade*(crest+exp(-rr*7.))*(.53+.37*r)*smoothstep(-.04,.0,elapsed)*(1.-smoothstep(.08,.38,elapsed));
  }
 }
 vec3 amber=vec3(.98,.63,.27);
 if(channel.x>.5 && q.x>18. && q.y>1.){
  // Leeward breakers show the two safe gaps. The wake between them
  // changes direction with the very same tide that moves the hull.
  vec2 reef=vec2(31.75,7.4);
  if(q.x>37.75){reef=vec2(43.75,11.6);}
  vec2 offset=abs(q-reef);
  float surf_edge=length(vec2(offset.x,max(0.,2.96-offset.y)));
  float breaker=(1.-smoothstep(.0,.47,abs(surf_edge-.82-.21*sin(t*2.+q.y*4.))))*smoothstep(.31,.67,r);
  c+=vec3(.39,.49,.43)*breaker;
  float stream=smoothstep(34.5,36.,q.x)*(1.-smoothstep(39.5,41.,q.x))*smoothstep(3.,5.5,q.y)*(1.-smoothstep(13.75,16.,q.y));
  float rush=n(vec2(q.x*5.,q.y*1.45-t*channel.y*6.));
  c+=jade*stream*smoothstep(.65,.91,rush)*abs(channel.y);
  float corridor=exp(-6.*abs(offset.y-.27*(s-.5)))*(1.-smoothstep(2.6,5.1,offset.x));
  float dashes=pow(.5+.5*cos(5.*q.x-t*3.*(1.-channel.w*2.)),6.);
  c+=channel.z*amber*corridor*(.18+.67*dashes);
 }
 c+=jade*beacon*exp(-3.5*abs(q.x-marker.x+.34*(r-.5))-abs(q.y-marker.y-.58))*(s+.16);
 float rim=abs(length(boat)-reach+.064*(r-.5));
 c+=lit*dusk*amber*(1.-smoothstep(.012,.09,rim))*smoothstep(.42,.94,s)*.53;
 if(echo_age>=0.){
  bool reply=answer.x>0.;
  vec2 start=trace.xy;
  vec2 v=trace.zw-start;
  float span=max(.01,length(v));
  vec2 axis=v/span;
  vec2 off=q-start;
  float a=echo_age-(reply ? answer.x : 0.);
  float along=dot(off,axis);
  float across=dot(off,vec2(axis.y,-axis.x))+.12*sin(3.3*along-t*1.36)+.32*(r-.5);
  float dist=length(off)+.10*(r-.5);
  float rings=exp(-15.*abs(dist-echo_age*3.8))*exp(-echo_age*1.32);
  if(reply){
   rings+=exp(-16.*abs(dist-a*3.8))*exp(-max(a,0.)*.68);
   float later=echo_age-answer.y;
   rings+=exp(-16.*abs(dist-later*3.8))*exp(-max(later,0.)*.68);
  }
  float head=max(a,0.)*4.7;
  float trail=smoothstep(.0,.28,along)*(1.-smoothstep(min(span,head),min(span,head)+.42,along));
  float beads=pow(.5+.5*cos(10.6*along-3.6*a),4.);
  float shimmer=(.2+.86*beads+.6*s)*exp(-6.4*abs(across));
  float arrive=smoothstep(span-.8,span+.3,head)*exp(-2.2*length(q-trace.zw));
  vec3 tint=distance(trace.zw,berth)<.1 ? amber : jade;
  c+=jade*rings*(.29+s)+tint*(shimmer*trail+arrive)*smoothstep(0.,.6,a)*(1.-smoothstep(echo_end-1.2,echo_end,echo_age));
 }
 ALBEDO=c;
}
