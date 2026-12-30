shader_type canvas_item;
render_mode unshaded;
uniform sampler2D joy : source_color,filter_linear;
uniform sampler2D quiet : source_color,filter_linear;
uniform float eyes;
uniform float mouth;
uniform sampler2D face : source_color,filter_linear;
uniform bool alternate;
float region(vec2 p, vec2 center,vec2 radius){
 return 1.-smoothstep(.72,1.,length((p-center)/radius));
}
void fragment(){
 vec2 p=UV*1254.;
 if (alternate){
  // Share the original head and bangs across outfits, feather into the collar.
  vec4 head=texture(face,UV);
  float collar=smoothstep(409.,431.,p.y);
  float hair=smoothstep(290.,525.,p.y);
  float behind=smoothstep(55.,160.,abs(p.x-807.));
  COLOR=mix(COLOR,head,1.-mix(collar,hair,behind));
 }
 float blink=max(region(p,vec2(779.,312.),vec2(52.,32.)),region(p,vec2(869.,274.),vec2(36.,26.)));
 float smile=region(p,vec2(853.,355.),vec2(29.,20.));
 vec3 expression=texture(joy,UV).rgb;
 if(!alternate){
  // Only replace eyelids and lips. Preserve the original gaze between blinks.
  blink=max(region(p,vec2(867.,606.),vec2(83.,41.)),region(p,vec2(1031.,568.),vec2(58.,39.)));
  smile=region(p,vec2(959.,721.),vec2(48.,27.));
  expression=texture(quiet,UV).rgb;
 }
 COLOR.rgb=mix(COLOR.rgb,expression,max(eyes*blink,mouth*smile));
 COLOR.a=smoothstep(.09,.90,COLOR.a);
}
