shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_opaque;

uniform float time_sec = 0.0;

varying float v_depth;
varying vec3 v_world;

void vertex() {
	v_depth = COLOR.r;
	float w = sin(VERTEX.x * 0.42 + time_sec * 1.45) * 0.03 + cos(VERTEX.z * 0.36 + time_sec * 1.15) * 0.025;
	VERTEX.y += w * clamp(v_depth * 3.0, 0.0, 1.0);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 shallow_col = vec3(0.10, 0.82, 0.74);
	vec3 mid_col = vec3(0.028, 0.47, 0.61);
	vec3 deep_col = vec3(0.012, 0.17, 0.34);

	float t_mid = smoothstep(0.04, 0.48, v_depth);
	float t_deep = smoothstep(0.45, 0.95, v_depth);
	vec3 col = mix(shallow_col, mid_col, t_mid);
	col = mix(col, deep_col, t_deep);

	// Soft stylized watercolor ripples
	float ripple = sin(v_world.x * 0.65 - v_world.z * 0.25 + time_sec * 0.9) * 0.5 + 0.5;
	float cross_ripple = sin(v_world.z * 1.28 + v_world.x * 0.38 - time_sec * 0.74) * 0.5 + 0.5;
	col = mix(col, shallow_col * 1.08, smoothstep(0.65, 0.96, ripple * 0.65 + cross_ripple * 0.35) * (1.0 - t_deep) * 0.31);
	// Break up the horizon with two crossing sets of wind ripples.
	vec2 wind = v_world.xz * vec2(2.1, 3.7);
	float crest = sin(wind.x + ripple * 3.0 + time_sec) * cos(wind.y - cross_ripple * 4.0 - time_sec * 0.73);
	float near_field = 1.0 - smoothstep(25.0, 85.0, length(VERTEX));
	float sparkle = smoothstep(0.84, 0.98, crest) * near_field;
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * vec3(ripple - 0.5, 0.0, cross_ripple - 0.5) * 0.20);
	float rim = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 3.0);
	col = mix(col, vec3(0.55, 0.77, 0.78), rim * 0.54);

	// Crisp cream coastal shoreline foam edge
	float foam_band = 1.0 - smoothstep(0.005, 0.075, v_depth);
	float breaker = abs(v_depth - 0.095 - ripple * 0.028 - 0.02 * sin(time_sec * 1.6));
	float foam_wave = (1.0 - smoothstep(0.0, 0.012, breaker)) * cross_ripple * 0.85;
	float foam = clamp(foam_band + foam_wave, 0.0, 1.0) * step(0.001, v_depth);
	col = mix(col, vec3(0.955, 0.935, 0.885), foam * 0.85);

	ALBEDO = mix(col, vec3(0.84, 0.98, 1.0), sparkle * 0.66);
	ROUGHNESS = 0.28;
	SPECULAR = 0.35;
	ALPHA = clamp(mix(0.60, 0.88, t_mid) + foam * 0.20 + rim * 0.08, 0.0, 1.0);
	if (!FRONT_FACING) {
		ALBEDO = mix(vec3(0.20, 0.66, 0.70), col, 0.45);
		ALPHA = 0.52;
	}
}
