shader_type spatial;
render_mode cull_disabled;
#include "res://assets/materials/look.gdshaderinc"
// A koi: the body bends in a wave that grows towards the tail. White, red, gold and black patches; the pattern is its own.
// INSTANCE_CUSTOM: the moment in the stroke, the kind, its own number, and how wide it swings.

varying vec3 body;
varying flat vec2 own;
varying vec3 place;

void vertex() {
	float back = clamp((0.27 - VERTEX.z) / 0.6, 0.0, 1.0);
	float swing = INSTANCE_CUSTOM.a * (0.15 + 1.5 * back * back);
	body = VERTEX;
	VERTEX.x += sin(INSTANCE_CUSTOM.r - back * 4.2) * swing;
	own = INSTANCE_CUSTOM.gb;
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float patches = layered_noise(vec3(body.xz * vec2(9.0, 8.0), own.y * 7.0));
	float spots = layered_noise(vec3(body.xz * vec2(16.0, 13.0), own.y * 13.0 + 3.0));
	vec3 white = vec3(1.0, 0.96, 0.88);
	vec3 red = vec3(1.0, 0.13, 0.02);
	vec3 gold = vec3(1.0, 0.50, 0.05);
	vec3 color = own.x < 0.5 ? mix(white, red, smoothstep(0.50, 0.53, patches))
		: own.x < 1.5 ? gold : own.x < 2.5 ? mix(mix(white, red, smoothstep(0.54, 0.57, patches)), vec3(0.03), smoothstep(0.60, 0.62, spots))
		: own.x < 3.5 ? red * 1.05 : mix(gold, white, smoothstep(0.45, 0.60, patches));
	if (UV.y > 0.5) {
		color = mix(color, white, 0.4);
	}
	float eye = step(length(vec2(body.z - 0.215, body.y - 0.012)), 0.010) * step(0.02, abs(body.x));
	color = mix(color, vec3(0.01), eye);
	float scales = sin(body.z * 190.0 + sin(UV.x * 62.0) * 1.4);
	ALBEDO = color * (0.92 + 0.10 * scales);
	EMISSION = color * caustics(place.xz, TIME) * mix(0.30, 0.02, night) * max(body.y * 10.0 + 0.4, 0.0) + least_light(color) * 2.0;
	ROUGHNESS = 0.32;
	SPECULAR = 0.6;
	RIM = 0.3;
}
