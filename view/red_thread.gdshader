shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
void vertex(){
 float u=UV.x;
 VERTEX.y+=u*(.15*sin(u*8.-TIME*3.)-.19+.06*sin(u*16.-TIME*5.));
 VERTEX.z+=u*.27*sin(u*6.-TIME*3.3);
}
void fragment(){
 vec2 p=UV;
 if(p.x>.93+.14*abs(p.y-.5)) discard;
 float stitch=step(.87,fract(p.x*14.))*step(.41,p.y)*step(p.y,.59);
 float hem=step(.402,abs(p.y-.5));
 vec3 silk=mix(vec3(.79,.067,.047),vec3(1.,.69,.31),max(hem,stitch));
 ALBEDO=silk;
 EMISSION=.73*silk;
}
