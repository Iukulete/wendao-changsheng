shader_type spatial;
render_mode unshaded,cull_disabled,shadows_disabled;
uniform sampler2D reflection: source_color,filter_linear,repeat_disable;
uniform float moment;
uniform vec3 nose;
uniform vec3 back;
uniform vec3 tail;
uniform float roll;
varying vec3 p;
varying vec3 world;
float h(vec2 f){vec3 a=fract(f.xyx*vec3(.1521,.1242,.125));a+=dot(a,a.zyx+32.184);return fract((a.x+a.y)*a.z);}
float n(vec2 f){
 vec2 k=floor(f),s=fract(f);s=s*s*(3.-2.*s);
 return mix(mix(h(k),h(k+vec2(1.,0)),s.x),mix(h(k+vec2(0,1)),h(k+1.),s.x),s.y);
}
float crest(vec2 q,float t){
 float r=length((q-vec2(-3.,-42.))*vec2(.62,1.));
 float a=r-(t-5.24)*5.2;
 float b=r-(t-14.05)*6.97;
 float outflow=.67*exp(-.18*abs(a))*cos(a*1.26)+.73*exp(-.22*abs(b))*cos(b*1.46);
 return outflow*(.19+.81*smoothstep(1.,18.,length(q)));
}
void vertex(){
 vec2 q=VERTEX.xz-vec2(0.,91.5);
 float t=moment;
 float swell=sin(.92*q.x+.82*q.y+1.53*t)*.076+sin(.35*q.x+q.y*1.42-t*1.81)*.054;
 VERTEX.y+=swell+crest(q,t)*roll;
 p=vec3(q.x,VERTEX.y,q.y);world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 float t=moment;
 vec2 q=p.xz;
 float s=n(q*vec2(.72,2.2)+vec2(-.22*t,.57*t));
 float w=n(q*vec2(1.86,7.71)-.79*t+2.*s);
 float r=n(q*vec2(3.86,16.52)+vec2(.54*t,.77*t)+w);
 float wave=crest(q,t);
 vec3 ray=normalize(world-INV_VIEW_MATRIX[3].xyz);
 float glare=exp(-abs(ray.x-.24+.114*(s-.5))*15.);
 float fog=smoothstep(55.,208.,-q.y);
 float ripples=.22*(s-.53)+.149*(w-.5)+.048*(r-.55);
 vec3 sea=mix(vec3(.039,.161,.217),vec3(.209,.415,.456),smoothstep(.01,52.,-q.y))+ripples+.062*wave;
 sea+=vec3(.97,.61,.29)*glare*(.19+.7*smoothstep(.67,.96,w*.62+s*.5));
 vec2 shift=vec2(.016*(r-.5)+.023*(w-.5),.044*(s-.5)+.034*(w-.5)+.042*wave);
 vec4 mirror=texture(reflection,vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+shift);
 sea=mix(sea,mirror.rgb*vec3(.59,.662,.701),mirror.a*.69);
 float rollup=smoothstep(3.,7.41,t)*(1.-smoothstep(12.,16.6,t));
 float front=length((q-nose.xz)*vec2(.76,1.))-8.88;
 float mid=length((q-back.xz)*vec2(.427,1.))-10.79;
 float aft=length((q-tail.xz)*vec2(.84,.73))-5.86;
 float band=abs(min(front,mid)+1.7*(s-.5)+.81*sin(q.x*1.9+2.*t));
 float spray=exp(-.61*band)*rollup+exp(-.24*abs(aft))*smoothstep(14.3,17.,t)*(1.-smoothstep(19.52,21.9,t));
 spray+=smoothstep(.117,.42,wave)*.69;
 float near_raft=length(q*vec2(1.,.58));
 spray+=.69*exp(-3.7*abs(near_raft-1.18+.18*s));
 float foam=smoothstep(.2,.99,w+.49*s)*spray+.16*smoothstep(.83,.99,s*.5+w*.76);
 sea=mix(sea,vec3(.904,.918,.86),min(1.,foam));
 float path=n(q*vec2(.113,.17)+vec2(.04*t,.116*t));
 float bio=smoothstep(.64,.91,s*.35+w*.67+.28*r)*smoothstep(.47,.72,path);
 float advance=smoothstep(1.,4.,t)*(.48+.51*smoothstep(10.,17.,t));
 sea+=vec3(.121,.702,.675)*bio*advance*(1.-fog);
 sea+=vec3(.061,.22,.19)*spray;
 sea+=vec3(.93,.49,.142)*exp(-3.82*abs(q.x-.44+.24*(w-.5))-.77*abs(q.y-1.))*(w+.26);
 sea=mix(sea,vec3(.685,.751,.742),fog);
 ALBEDO=sea;
}
