shader_type spatial;
render_mode unshaded, shadows_disabled;
#include "res://assets/materials/look.gdshaderinc"
// Old mirror glass: what a mirrored second camera sees, with dust on it, and dark spots where the silver is gone.

uniform sampler2D mirror : filter_linear, repeat_disable;
uniform float dust : hint_range(0.0, 1.0) = 1.0;

varying vec3 spot;

void vertex() {
	spot = VERTEX;
}

void fragment() {
	vec3 seen = texture(mirror, vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y) + (layered_noise(spot * 3.0) - 0.5) * 0.003).rgb;
	float blind = smoothstep(0.72, 0.88, layered_noise(spot * 2.6 + 9.0) + 0.24 * smoothstep(0.55, 1.0, length(spot.xy * vec2(1.05, 0.70))));
	float veil = dust * mix(0.90, 0.99, layered_noise(spot * 14.0));
	ALBEDO = mix(mix(seen * vec3(0.86, 0.90, 0.84), vec3(0.010, 0.009, 0.007), blind * 0.85), vec3(0.030, 0.027, 0.022), veil);
}
