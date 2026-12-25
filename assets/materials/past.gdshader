shader_type canvas_item;
// While he sees the past, today loses its colour and gets dark at the edges, with gold dust in the air.

uniform sampler2D picture : hint_screen_texture, filter_linear;
uniform float amount : hint_range(0.0, 1.0) = 0.0;

float grain(vec2 at) {
	vec3 p = fract(vec3(at.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void fragment() {
	vec3 now = texture(picture, SCREEN_UV).rgb;
	float grey = dot(now, vec3(0.30, 0.59, 0.11));
	float warm = smoothstep(0.10, 0.45, now.r - now.b) * smoothstep(0.55, 0.95, now.r);  // what is made of gold stays gold
	vec3 old = mix(vec3(grey) * vec3(0.66, 0.60, 0.56), now, warm * 0.85);
	vec2 away = SCREEN_UV - 0.5;
	float edge = smoothstep(0.30, 0.78, length(away * vec2(1.15, 1.0)));
	old = mix(old, vec3(0.10, 0.055, 0.02), edge * 0.75);
	float shine = 0.0;
	for (int i = 0; i < 3; i++) {
		float size = 26.0 + float(i) * 14.0;
		vec2 at = SCREEN_UV * vec2(size * 1.78, size) + vec2(sin(TIME * 0.3 + float(i)) * 0.7, TIME * (0.35 + 0.2 * float(i)));
		vec2 cell = floor(at);
		float own = grain(cell + float(i) * 31.0);
		shine += step(0.965, own) * smoothstep(0.16, 0.0, length(fract(at) - 0.5)) * (0.5 + 0.5 * sin(TIME * 3.0 + own * 90.0));
	}
	COLOR = vec4(mix(now, old + vec3(1.0, 0.72, 0.30) * shine, amount), 1.0);
}
