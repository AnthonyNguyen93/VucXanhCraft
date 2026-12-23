shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

uniform vec4 beam_color : source_color = vec4(0.48, 0.89, 0.90, 1.0);
uniform float intensity : hint_range(0.0, 0.5) = 0.12;

void fragment() {
	float edge_x = 1.0 - abs(UV.x * 2.0 - 1.0);
	float soft_x = pow(clamp(edge_x, 0.0, 1.0), 1.85);
	float fade_y = smoothstep(0.0, 0.25, UV.y) * (1.0 - smoothstep(0.48, 1.0, UV.y));
	float angle_fade = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 0.7);
	ALBEDO = beam_color.rgb;
	ALPHA = soft_x * fade_y * angle_fade * intensity;
}
