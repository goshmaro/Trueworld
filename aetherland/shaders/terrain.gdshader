shader_type spatial;
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = NORMAL;
}
void fragment() {
	float fine = texture(noise_tex, wp.xz * 0.11).r;
	float broad = texture(noise_tex, wp.xz * 0.009).r;
	vec3 c = COLOR.rgb * (0.72 + fine * 0.35 + broad * 0.22);
	float rock = 1.0 - smoothstep(0.66, 0.82, wn.y + (fine - 0.5) * 0.2);
	float layers = texture(noise_tex, vec2((wp.x + wp.z) * 0.004, wp.y * 0.045)).r;
	c = mix(c, mix(vec3(0.27, 0.24, 0.23), vec3(0.66, 0.58, 0.49), layers), rock);
	c *= mix(0.65, 1.0, smoothstep(-0.2, 1.2, wp.y));
	ALBEDO = pow(c, vec3(2.2));
	ROUGHNESS = 0.95;
}
