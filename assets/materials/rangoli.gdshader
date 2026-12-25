shader_type spatial;
render_mode blend_mix, shadows_disabled;
#include "res://assets/materials/look.gdshaderinc"
// A flower of coloured powder on the ground, drawn by calculation. Each copy has its own colours and number of petals.

instance uniform float own = 0.0;

vec3 powder(float number) {
	return 0.5 + 0.5 * cos(6.283 * (vec3(0.0, 0.33, 0.62) + number * 0.37 + own * 0.21));
}

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float far = length(at);
	float petals = 6.0 + 2.0 * floor(mod(own, 3.0));
	float around = atan(at.y, at.x);
	float wave = abs(cos(around * petals * 0.5));
	float edge = 0.62 + 0.34 * wave;
	float ring = floor(far / edge * 5.0);
	vec3 color = powder(ring);
	float line = smoothstep(0.10, 0.04, abs(fract(far / edge * 5.0) - 0.5) * 2.0 - 0.86 + 0.06);
	color = mix(vec3(0.92, 0.90, 0.85), color * vec3(0.95, 0.85, 0.85), line);
	float dust = soft_noise(vec3(at * 60.0, own));
	ALBEDO = color * color * mix(0.75, 1.1, dust);
	ALPHA = smoothstep(edge, edge - 0.03, far) * mix(0.70, 1.0, dust);
	ROUGHNESS = 1.0;
}
