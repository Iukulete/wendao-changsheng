shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture,filter_linear_mipmap;
uniform float menu;
uniform bool workshop;
uniform bool cooking;
uniform vec2 layout_size=vec2(1440.,900.);
float grit(vec2 p){
 vec3 h = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 h += dot(h,h.yzx+33.33);
 return fract((h.x+h.y)*h.z);
}
// Woven fibres and an ink wash are attached to the page, never the camera.
vec3 leaf(vec2 p){
 float tooth = grit(floor(p));
 float fibre = grit(floor(p*vec2(.13,1.2)));
 float stock = (tooth-.5)*.046+(fibre-.5)*.016;
 if(workshop && p.x<768.){
   vec2 grid=abs(mod(p-vec2(108.,112.),32.)-16.);
   float ruling=1.-smoothstep(.22,.87,min(grid.x,grid.y));
   float stain=length((p-vec2(426.,380.))/530.);
   return mix(vec3(.093,.25,.298),vec3(.035,.12,.16),stain*.84)+.016*ruling+stock*.65;
 }
 float gutter=p.x-(workshop?768.:804.);
 float x=clamp(gutter/610.,0.,1.);
 float pool=smoothstep(505.,976.,p.y+25.*sin(p.x*.018)+12.*sin(p.x*.043));
 vec3 paper=mix(vec3(.973,.945,.871),vec3(.908,.875,.778),x*x);
 paper=mix(paper,vec3(.60,.735,.684),pool*.64);
 paper-=vec3(.166,.146,.118)*exp(-max(gutter,0.)*.071);
 return paper+stock;
}
uniform float night;
uniform float spectacle;
void fragment(){
 vec2 uv=SCREEN_UV;
 vec3 c=textureLod(scene,uv,0.).rgb;
 float dist=length((uv-vec2(.5,.54))*vec2(.84,1.));
 float tilt=1.-smoothstep(.015,.38,uv.y)+smoothstep(.762,.996,uv.y);
 vec3 blur=textureLod(scene,uv,1.76+tilt*1.13).rgb;
 c=mix(c,blur,tilt);
 vec3 halo=textureLod(scene,uv,3.8).rgb;
 c=pow(c,vec3(1.09,1.07,1.09));
 c+=max(halo-.48,vec3(0.))*.32;
 c=mix(c,vec3(.92,.82,.69),.23*(1.-night)*(1.-smoothstep(.065,.4,uv.y)));
 float light=exp(-pow(abs(uv.x-.64+.48*uv.y)*4.4,2.))*(1.-smoothstep(.07,.66,uv.y));
 c+=light*vec3(.12,.096,.061)*(1.-night);
 c*=1.-.61*smoothstep(.22,.69,dist);
 c=mix(c,halo*vec3(.38,.48,.58)+vec3(.018,.049,.094),menu);
 vec2 p=(uv-.5)*layout_size+vec2(720.,450.);
 if(cooking){
   vec2 d=abs(p-vec2(720.,754.5))-vec2(494.,121.5);
   c*=1.-.51*exp(-length(max(d,vec2(0.)))/14.);
   if(max(d.x,d.y)<=0.) c=leaf(vec2(804.+(p.x-226.)*.62,280.+p.y-633.));
 }
 if(menu>.5){
   if(workshop){
     vec2 d=abs(p-vec2(720.,450.))-vec2(636.,366.);
     c*=.85-.52*exp(-length(max(d,vec2(0.)))/21.);
     if(max(d.x,d.y)<=0.) c=leaf(p);
   } else if(p.x>=804.) c=leaf(p);
   else{
     vec2 a=(p-vec2(404.,423.))/469.;
     c=mix(c,vec3(.101,.231,.231),.37)+vec3(.11,.21,.185)*exp(-dot(a,a)*1.32);
     c+=.017*(grit(floor(p))-.5);
   }
 }
 if(spectacle>0.){
  vec3 sharp=textureLod(scene,uv,0.).rgb;
  c=mix(sharp,c,.21);
  c*=1.-.29*smoothstep(.24,.67,dist);
  c=mix(c,vec3(.025,.073,.103),1.-smoothstep(.0,.57,spectacle));
 }
 COLOR=vec4(c,1.);
}
