shader_type spatial;
render_mode blend_add, unshaded, cull_back, shadows_disabled, depth_draw_opaque;
#include "res://assets/materials/look.gdshaderinc"
// Somebody from the past, made of gold dust: bright at the edges, grains that rise, and more solid the clearer he sees.

uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float clear : hint_range(0.0, 1.0) = 1.0;

varying vec3 spot;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float loose = (1.0 - clear) * 0.05 + (1.0 - amount) * 0.25;
	VERTEX += NORMAL * loose * sin(TIME * 2.3 + spot.y * 9.0 + spot.x * 7.0);
}

void fragment() {
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.7);
	float dust = layered_noise(vec3(spot.x * 30.0, spot.y * 30.0 - TIME * 2.5, spot.z * 30.0));
	float grains = smoothstep(0.45, 0.72, dust);
	float body = mix(grains * 0.55, 0.20 + 0.25 * dust, clear);
	float here = smoothstep(1.0 - amount, 1.0 - amount + 0.25, dust * 0.75 + 0.25);
	ALBEDO = mix(vec3(1.0, 0.52, 0.12), vec3(1.0, 0.86, 0.50), edge) * (body * 1.4 + edge * 2.1) * here * amount;
}
