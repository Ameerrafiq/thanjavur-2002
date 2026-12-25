shader_type spatial;
render_mode cull_disabled;
#include "res://assets/materials/look.gdshaderinc"
// Washing, flags and curtains: they move in the wind, and light shines through them. UV.y is 0 where they hang from.

varying vec3 spot;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = 0.5 + 0.5 * sin(TIME * 0.6 + spot.x * 0.2 + spot.z * 0.2);
	VERTEX += NORMAL * sin(TIME * 2.6 + spot.x * 3.0 + spot.z * 3.0 + spot.y * 2.0) * 0.022 * gust;
}

void fragment() {
	float threads = soft_noise(spot * 60.0);
	vec3 color = pow(COLOR.rgb, vec3(2.2)) * mix(0.82, 1.12, layered_noise(spot * 3.0)) * mix(0.93, 1.05, threads);
	ALBEDO = color;
	EMISSION = least_light(color);
	BACKLIGHT = color * 0.75;
	ROUGHNESS = 0.92;
	SPECULAR = 0.15;
	RIM = 0.5;
	RIM_TINT = 0.7;
}
