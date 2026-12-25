shader_type spatial;
render_mode cull_disabled;
#include "res://assets/materials/look.gdshaderinc"
// Clothes and hair. The vertex colour is brightness (0.5 is normal), its alpha is 0 in the border of a saree or veshti.
// UV is the place on the body in metres, so patterns move with the cloth.

uniform vec3 main_color : source_color = vec3(0.8);
uniform vec3 border_color : source_color = vec3(0.8, 0.6, 0.2);
uniform vec3 pattern_color : source_color = vec3(0.3, 0.4, 0.6);
uniform int pattern = 0;      // 0 plain, 1 checks, 2 stripes, 3 small flowers
uniform float every = 0.034;  // distance between checks, stripes or flowers
uniform float shine = 0.0;    // silk and hair

float band(float at, float width) {
	float d = abs(fract(at / every) - 0.5) * every;
	float soft = fwidth(at) + 0.0004;
	return smoothstep(width + soft, width - soft, d);
}

void fragment() {
	float light = COLOR.r * 2.0;
	vec3 color = main_color;
	float near = smoothstep(0.022, 0.006, fwidth(UV.x) + fwidth(UV.y));  // far away the pattern melts together
	if (pattern == 1) {
		float wide = max(band(UV.x, every * 0.11), band(UV.y, every * 0.11));
		float thin = max(band(UV.x + every * 0.24, every * 0.03), band(UV.y + every * 0.24, every * 0.03));
		color = mix(color, pattern_color, mix(0.22, wide, near) * 0.72);
		color = mix(color, color * vec3(0.55, 0.32, 0.22), thin * near * 0.7);
	} else if (pattern == 2) {
		color = mix(color, pattern_color, mix(0.25, band(UV.x, every * 0.14), near));
	} else if (pattern == 3) {
		vec2 cell = UV / every;
		cell.x += 0.5 * mod(floor(cell.y), 2.0);
		vec2 at = fract(cell) - 0.5;
		float petals = 0.20 + 0.09 * cos(atan(at.y, at.x) * 5.0);
		color = mix(color, pattern_color, mix(0.12, smoothstep(petals + 0.05, petals - 0.05, length(at)), near));
	}
	color = mix(border_color, color, smoothstep(0.35, 0.65, COLOR.a));
	float weave = near > 0.0 ? soft_noise(vec3(UV * 900.0, 1.0)) : 0.5;
	color *= light * mix(0.92, 1.06, weave) * mix(0.90, 1.08, layered_noise(vec3(UV * 9.0, 3.0)));
	ALBEDO = color;
	EMISSION = least_light(color) * 1.8;
	ROUGHNESS = mix(0.90, 0.46, shine);
	SPECULAR = mix(0.2, 0.45, shine);
	BACKLIGHT = color * 0.30;
	RIM = 0.30;
	RIM_TINT = 0.6;
}
