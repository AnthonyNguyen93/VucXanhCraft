shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform vec4 lit_color : source_color = vec4(0.95, 0.90, 0.80, 1.0);
uniform vec4 shadow_color : source_color = vec4(0.55, 0.50, 0.45, 1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool use_albedo_tex = false;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform sampler2D grain_tex : filter_linear_mipmap, repeat_enable;
uniform float grain_strength : hint_range(0.0, 0.25) = 0.045;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_strength : hint_range(0.0, 4.0) = 0.0;

varying vec3 v_shadow_tint;

void fragment() {
	vec3 tex_rgb = vec3(1.0);
	if (use_albedo_tex) {
		tex_rgb = texture(albedo_tex, UV * uv_scale).rgb;
	}
	float grain = (texture(grain_tex, UV * 3.0).r - 0.5) * grain_strength;
	ALBEDO = clamp(lit_color.rgb * tex_rgb + vec3(grain), 0.0, 1.0);
	v_shadow_tint = clamp(shadow_color.rgb * tex_rgb + vec3(grain * 0.5), 0.0, 1.0);
	ROUGHNESS = 0.94;
	METALLIC = 0.0;
	SPECULAR = 0.04;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	EMISSION = emission_color.rgb * emission_strength;
}

void light() {
	if (LIGHT_IS_DIRECTIONAL) {
		float ramp = smoothstep(-0.16, 0.44, dot(NORMAL, LIGHT));
		float lit_mix = clamp(ramp * ATTENUATION, 0.0, 1.0);
		vec3 gouache = mix(v_shadow_tint, ALBEDO, lit_mix);
		DIFFUSE_LIGHT += gouache * LIGHT_COLOR * 0.44;
	} else {
		float ndotl = smoothstep(-0.08, 0.60, dot(NORMAL, LIGHT));
		DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * ndotl * 0.90;
	}
}
