shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 spine[39];
uniform float moment;
varying vec3 skin;
varying vec3 wp;
varying float part;
vec4 station(float x){
 float t=clamp(x*.5,0.,37.999);
 int k=int(floor(t));
 return mix(spine[k],spine[k+1],fract(t));
}
void vertex(){
 skin=VERTEX;
 part=UV2.x;
 float x=min(75.99,skin.x);
 if(part>1.5 && part<2.5) x=73.5;
 if(part>.5 && part<1.5) x=mix(19.,x,.58);
 vec4 joint=station(x);
 vec3 axis=normalize(station(x+.76).xyz-station(x-.76).xyz);
 vec3 across=normalize(cross(axis,vec3(0.,1.,0.)));
 vec3 up=cross(across,axis);
 float a=joint.w;
 vec3 y=up*cos(a)+across*sin(a);
 vec3 z=across*cos(a)-up*sin(a);
 vec3 local=skin-vec3(x,0.,0.);
 if(part>.5 && part<1.5) local.y+=UV.x*(3.9*sin(moment*.98-.7-UV.x*.79)+2.5);
 if(part>1.5 && part<2.5) local.y+=1.66*UV.x*UV.x*sin(moment*2.-UV.x);
 VERTEX=joint.xyz+mat3(axis,y,z)*local;
 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float h(vec2 p){vec3 a=fract(p.xyx*vec3(.1521,.1242,.125));a+=dot(a,a.zyx+32.184);return fract((a.x+a.y)*a.z);}
float n(vec2 p){
 vec2 k=floor(p),s=fract(p);s=s*s*(3.-2.*s);
 return mix(mix(h(k),h(k+vec2(1.,0)),s.x),mix(h(k+vec2(0,1)),h(k+1.),s.x),s.y);
}
float thin(float x,float w){return 1.-smoothstep(.0,w,abs(x));}
void fragment(){
 vec3 N=normalize(cross(dFdx(wp),dFdy(wp)));
 vec3 V=normalize(INV_VIEW_MATRIX[3].xyz-wp);
 if(dot(N,V)<0.) N=-N;
 vec3 sun=normalize(vec3(.51,.65,-.56));
 float fres=pow(max(0.,1.-dot(N,V)),3.);
 float side=abs(skin.z);
 vec2 q=vec2(skin.x,skin.y+.3*side);
 if(part>.5)q=vec2(skin.x,side+.38*skin.y);
 float mottling=n(q*.41)+.5*n(q*1.17)+.23*n(q*4.07);
 float dotting=n(q*11.6);
 float x=skin.x;
 float jaw=1.49-.128*x+.2*sin(x*.48);
 float edge=mix(jaw-.16,-2.52+1.29*sin(x*.22+.7),smoothstep(10.,24.,x));
 float white=1.-smoothstep(-.33,.25,skin.y-edge+(mottling-.8)*smoothstep(7.,25.,x)*1.15);
 vec3 deep=vec3(.052,.111,.169),teal=vec3(.115,.332,.352);
 vec3 c=mix(deep,teal,clamp(.51*mottling+.32*N.y,0.,1.));
 float swirl=sin(q.x*.63+n(q*.21)*4.+q.y*1.86);
 float silk=thin(swirl,.119)*smoothstep(.32,.95,mottling);
 c+=vec3(.078,.138,.125)*silk;
 if(part<.5){
  float flute=atan(abs(skin.z),.2-skin.y)*51.+x*.08;
  float fold=sin(flute);
  vec3 throat=vec3(.69,.739,.696)*(.85+.117*fold+.065*mottling);
  throat-=.135*thin(fold+.78,.22)*(1.-smoothstep(14.,37.,x));
  c=mix(c,throat,white);
  float lip=skin.y-jaw;
  c+=vec3(.33,.238,.091)*thin(lip-.145,.17)*(1.-smoothstep(8.,14.,x));
  c=mix(c,vec3(.024,.039,.052),thin(lip,.16)*(1.-smoothstep(10.,14.,x)));
  // Gold iris, recessed lid, and two worn tear grooves on each side.
  vec2 e=vec2(x-12.82,skin.y-1.27);
  e.y-=.09*e.x;
  float socket=length(e*vec2(.65,1.16));
  c*=.54+.46*smoothstep(.49,1.16,socket);
  c+=vec3(.49,.315,.141)*thin(socket-.71,.118)*smoothstep(-.15,.45,e.y);
  float width=.51*(1.-.87*exp(-pow(abs(moment-9.16)*5.,2.)));
  float oval=length(e*vec2(1.31,1./width));
  float iris=length(e+vec2(.086,.0));
  vec3 eye=mix(vec3(1.,.76,.34),vec3(.87,.34,.093),smoothstep(.18,.48,iris));
  eye+=vec3(.32,.39,.24)*thin(iris-.43,.068);
  eye=mix(vec3(.01,.029,.051),eye,smoothstep(.224,.259,iris)*(1.-smoothstep(.46,.53,iris)));
  eye+=vec3(.82,.96,.97)*thin(length(e+vec2(.166,-.137)),.133);
  c=mix(c,eye,1.-smoothstep(.86,.99,oval));
  float furrow=abs(skin.y-1.07-.247*(x-14.)-.399*sin(x*.51));
  c+=vec3(.53,.416,.207)*(thin(furrow,.122)+.47*thin(furrow-.25,.076))*smoothstep(14.,16.,x)*(1.-smoothstep(21.,26.,x));
 }else{
  float rail=abs(UV.y-.5);
  c=mix(c,vec3(.71,.756,.662),smoothstep(.39,.5,rail)*.83);
 }
 float vein=q.y-.54*sin(.57*x+.61*n(q*.17))-.21*sin(x*1.54);
 float run=thin(vein-3.13,.097)+.7*thin(vein-3.52,.061);
 float grains=smoothstep(.89,.975,n(q*vec2(2.64,3.05)));
 float speck=grains*smoothstep(-.6,2.2,skin.y+1.9)*(1.-smoothstep(4.81,8.,skin.y));
 float lit=smoothstep(4.,7.1,moment-x*.039)*(1.-smoothstep(11.,13.,moment-x*.082));
 c+=vec3(.134,.731,.646)*(speck+run*.68*smoothstep(15.,19.,x))*lit;
 c*=.785+.215*smoothstep(-.66,.6,dot(N,sun))+.21*N.y;
 c+=.079*(dotting-.5)+.066*(mottling-.79);
 c+=vec3(.95,.697,.363)*pow(max(0.,dot(N,sun)),3.)*.41;
 float wet=max(dot(reflect(-V,N),sun),0.);
 c+=vec3(.95,.84,.64)*pow(wet,20.)*(.23+dotting*.53);
 c+=vec3(.28,.39,.42)*fres*(.52+.48*N.y);
 c=mix(vec3(.5,.714,.721),c,.64+.36*smoothstep(-.31,.61,wp.y));
 ALBEDO=c;
}
