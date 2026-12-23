shader_type spatial;
render_mode cull_disabled;

// Phase follows simulation time, including pause, warning and death.
uniform float phase;
uniform int gait;
uniform float stride;

void vertex() {
	vec3 p = VERTEX;
	if (gait == 0) {
		// Opposite diagonal pairs of feet share the same stance.
		float leg = 1.0 - smoothstep(0.06, 0.51, p.y);
		float pair = sign(p.x * p.z);
		VERTEX.x += 0.18 * leg * pair * sin(phase) * stride;
		VERTEX.y += 0.085 * leg * max(0.0, pair * cos(phase)) * stride;
	} else if (gait == 1) {
		float tail = smoothstep(0.0, 2.0, -p.x);
		VERTEX.z += tail * 0.38 * sin(phase + p.x * 1.7);
		VERTEX.y += abs(p.z) * 0.05 * cos(phase);
	} else {
		float arm = gait == 2 ? smoothstep(0.28, 1.0, p.x) : smoothstep(0.31, 0.82, length(p.xz));
		VERTEX.y += arm * 0.083 * sin(phase - p.x * 5.0 + p.z * 8.0);
		VERTEX.z += arm * 0.052 * cos(phase + p.z * 6.0);
		VERTEX.y *= 1.0 + 0.055 * sin(phase);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	if (gait != 0) {
		// Cool reflected light keeps fins and silhouettes legible in deep fog.
		float rim = 1.0 - abs(dot(NORMAL, VIEW));
		EMISSION = COLOR.rgb * vec3(0.12, 0.20, 0.24) + vec3(0.04, 0.13, 0.16) * rim * rim;
	}
	ROUGHNESS = 0.83;
	SPECULAR = 0.19;
}
