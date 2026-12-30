shader_type spatial;
uniform sampler2D base_color : source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D details : hint_normal,filter_linear_mipmap_anisotropic;
uniform sampler2D orm : hint_default_white,filter_linear_mipmap_anisotropic;
uniform mat4 local_space;
uniform float flame;
varying vec3 local;
void vertex(){
 local=(local_space*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec3 c=texture(base_color,UV).rgb;
 vec3 pbr=texture(orm,UV).rgb;
 float y=local.y/.48;
 float band=smoothstep(.192,.241,y)*(1.-smoothstep(.536,.572,y));
 float amber=smoothstep(.43,.68,c.r)*smoothstep(.12,.28,c.g-c.b);
 float pane=band*amber;
 float heat=1.-smoothstep(.018,.24,abs(y-.38));
 float metal=clamp(pbr.b,0.,.72)*(1.-pane);
 vec3 light=mix(vec3(1.,.31,.04),vec3(1.,.65,.215),heat);
 ALBEDO=c*mix(1.,.66,pane);
 NORMAL_MAP=texture(details,UV).rgb;
 NORMAL_MAP_DEPTH=.78;
 METALLIC=metal;
 ROUGHNESS=clamp(pbr.g,.32,.91);
 EMISSION=c*(.034+.15*metal)+flame*(pane*light*(.54+.35*heat)+.08*c*band);
}
