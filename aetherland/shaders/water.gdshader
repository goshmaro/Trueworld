shader_type spatial;
render_mode cull_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = wp.xz;
	float t = TIME;
	vec2 g = vec2(cos(p.x * 0.31 + t) + 0.6 * cos((p.x + p.y) * 0.83 + t * 1.7),
		cos(p.y * 0.27 - t * 0.8) + 0.6 * cos((p.x - p.y) * 0.71 - t * 1.3)) * 0.06;
	NORMAL = normalize((VIEW_MATRIX * vec4(-g.x, 1.0, -g.y, 0.0)).xyz);
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	float depth = max(VERTEX.z - v.z / v.w, 0.0);
	float deep = smoothstep(0.0, 6.0, depth);
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	vec3 c = mix(vec3(0.08, 0.50, 0.52), vec3(0.01, 0.10, 0.28), deep);
	c = mix(c, vec3(0.35, 0.60, 0.85), f);
	float foam = (1.0 - smoothstep(0.15, 1.1, depth)) * (0.6 + 0.4 * sin(depth * 9.0 - t * 2.5));
	ALBEDO = mix(c, vec3(0.9), foam);
	ROUGHNESS = 0.05;
	SPECULAR = 0.6;
	ALPHA = clamp(mix(0.55, 0.97, deep) + f + foam, 0.0, 1.0) * smoothstep(0.0, 0.15, depth);
}
