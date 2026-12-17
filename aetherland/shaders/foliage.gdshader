shader_type spatial;
uniform float wind = 0.0;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float s = sin(TIME * 1.6 + w.x * 0.12 + w.z * 0.09) * wind * max(VERTEX.y, 0.0);
	VERTEX.x += s;
	VERTEX.z += s * 0.6;
}
void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(2.2));
	ROUGHNESS = 0.9;
}
