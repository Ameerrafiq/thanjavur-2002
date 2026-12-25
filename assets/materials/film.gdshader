shader_type canvas_item;
// Fine film grain and slightly darker corners, laid over the finished picture. It does not read the picture, so it costs nothing.

uniform float grain = 0.018;
uniform float corners = 0.20;

float dice(vec2 at) {
	vec3 p = fract(vec3(at.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void fragment() {
	float speck = dice(floor(FRAGCOORD.xy / 1.5) + floor(TIME * 24.0) * vec2(17.0, 31.0)) - 0.5;
	float far = length((UV - 0.5) * vec2(1.0, 0.86));
	float dark = corners * smoothstep(0.36, 0.78, far);
	float dust = abs(speck) * 2.0 * grain;
	COLOR = vec4(vec3(step(0.0, speck)) * dust / max(dust + dark, 0.001), min(dust + dark, 1.0));
}
