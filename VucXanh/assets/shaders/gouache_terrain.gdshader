shader_type spatial;
render_mode diffuse_burley;

uniform sampler2D grain_tex : filter_linear_mipmap, repeat_enable;
uniform float grain_strength : hint_range(0.0, 0.20) = 0.04;

varying vec3 v_world_pos;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 world_uv = v_world_pos.xz * 0.085;
	float g = (texture(grain_tex, world_uv).r - 0.5) * grain_strength;
	float broad = sin(v_world_pos.x * 0.38 + cos(v_world_pos.z * 0.41)) * 0.035;
	float ripple = sin(v_world_pos.x * 1.65 + v_world_pos.z * 0.82 + cos(v_world_pos.z * 1.05));
	float seabed = (1.0 - smoothstep(-0.9, -0.1, v_world_pos.y)) * (1.0 - smoothstep(6.0, 10.0, -v_world_pos.y));
	ALBEDO = clamp(COLOR.rgb * (0.93 + broad + ripple * seabed * 0.045) + vec3(g), 0.0, 1.0);
	// Refracted light on shallow sand. Fade before the deep wreck.
	vec2 p = v_world_pos.xz * 2.3;
	float net = sin(p.x + 1.4 * cos(p.y * 0.72 + TIME)) + cos(p.y + sin(p.x + TIME * 0.8));
	float light_line = 1.0 - smoothstep(0.0, 0.19, abs(net));
	ALBEDO += vec3(0.095, 0.16, 0.145) * light_line * seabed * (1.0 - smoothstep(16.0, 45.0, length(VERTEX)));
	ROUGHNESS = 0.96;
	METALLIC = 0.0;
	SPECULAR = 0.02;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float ramp = smoothstep(-0.18, 0.42, dot(NORMAL, LIGHT));
		float lit_mix = clamp(ramp * ATTENUATION, 0.0, 1.0);
		// Warm sand bounce in shadows above water, deep cool teal in seabed shadows
		vec3 shadow_col = v_world_pos.y > -0.35 ? ALBEDO * vec3(0.80, 0.74, 0.66) : ALBEDO * vec3(0.52, 0.70, 0.78);
		DIFFUSE_LIGHT += mix(shadow_col, ALBEDO, lit_mix) * LIGHT_COLOR * 0.44;
	} else {
		float ndotl = smoothstep(-0.05, 0.65, dot(NORMAL, LIGHT));
		DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * ndotl * 0.90;
	}
}
