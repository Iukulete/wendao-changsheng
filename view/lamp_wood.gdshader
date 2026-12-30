shader_type spatial;
uniform vec4 tint : source_color;
varying vec3 point;
varying vec3 orient;
float hash(vec2 a){
 vec3 p=fract(a.xyx*vec3(.1031,.1030,.0973));
 p+=dot(p,p.yzx+33.33);
 return fract((p.x+p.y)*p.z);
}
float n(vec2 p){
 vec2 i=floor(p), f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void vertex(){point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; orient=NORMAL;}
void fragment(){
 vec2 v = abs(orient.y)>.5 ? point.xz : vec2(point.x+point.z,point.y);
 float slow=n(v*vec2(4.,13.));
 v.y+=.008*slow+.002*n(v*vec2(20.,65.));
 float cut=n(v*vec2(13.,450.));
 float longgrain=n(v*vec2(6.,150.));
 float grain=.75+.23*cut+.34*longgrain+.17*slow;
 grain-=.39*smoothstep(.79,.945,cut);
 vec2 edge=min(UV,1.-UV);
 float rim = min(edge.x*6.,edge.y);
 grain *= .61+.39*smoothstep(0.,.045,rim)+.12*smoothstep(.016,.026,rim)*(1.-smoothstep(.04,.11,rim));
 ALBEDO=tint.rgb*grain;
 ROUGHNESS=.57+cut*.34;
}
