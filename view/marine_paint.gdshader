shader_type spatial;
// glTF COLOR_0 is linear. Compatibility shades in sRGB, unlike Forward+.
// Convert before interpolation so the light casting matches the close albedo.
void vertex() {
	if (OUTPUT_IS_SRGB) {
		vec3 c = max(COLOR.rgb, vec3(0.0));
		COLOR.rgb = mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c));
	}
}
void fragment() {
	ALBEDO = COLOR.rgb;
	METALLIC = 0.14;
	ROUGHNESS = 0.71;
}
