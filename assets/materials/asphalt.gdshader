shader_type spatial;
#include "res://assets/materials/look.gdshaderinc"
// An old asphalt road: cracks, darker patches, two paths rubbed smooth by tyres, a worn white line, puddles that mirror the
// sky, and red earth that creeps in from both sides. UV.x is metres from the middle, UV.y is metres along the road.

uniform sampler2D tar : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D earth : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float half_width = 4.0;

void fragment() {
	float broad = texture(noise, UV * 0.045).r;
	float fine = texture(noise, UV.yx * 0.23 + 0.4).r;
	vec3 color = texture(tar, UV * 0.30).rgb * mix(0.85, 1.35, broad) * vec3(1.06, 1.0, 0.93) * 1.25;
	// a patch where somebody dug for a water pipe
	vec2 cell = floor(UV / vec2(2.6, 7.0));
	vec2 inside = abs(fract(UV / vec2(2.6, 7.0)) - 0.5);
	float dug = step(0.80, grain(vec3(cell, 4.0))) * step(max(inside.x * 1.3, inside.y * 2.1), 0.40);
	color = mix(color, vec3(0.040, 0.040, 0.043) * mix(0.8, 1.3, fine), dug * 0.8);
	// tyres
	float worn = smoothstep(0.42, 0.10, abs(abs(abs(UV.x) - half_width * 0.48) - 0.72));
	color *= 1.0 - 0.28 * worn * smoothstep(0.25, 0.6, fine);
	// the line in the middle, rubbed away in places
	float line = step(abs(UV.x), 0.065) * step(fract(UV.y / 5.0), 0.52) * smoothstep(0.34, 0.52, fine * 0.7 + broad * 0.5);
	color = mix(color, vec3(0.62, 0.60, 0.54), line * 0.85);
	// earth from the sides
	float side = smoothstep(half_width - 1.15, half_width - 0.15, abs(UV.x) + (broad - 0.5) * 1.5 + (fine - 0.5) * 0.5);
	vec3 soil = texture(earth, UV * 0.42).rgb * 0.92;
	float grit = layered_noise(vec3(UV * 16.0, 2.0));
	color = mix(color, soil, clamp(side + smoothstep(0.66, 0.84, broad * 0.5 + fine * 0.3 + grit * 0.3) * 0.5, 0.0, 1.0));
	// puddles lie in the low places
	float low = broad * 0.62 + texture(noise, UV * 0.19 + 0.7).r * 0.38;
	float wet = smoothstep(0.655, 0.665, low) * (1.0 - side);
	float damp = smoothstep(0.60, 0.665, low);
	color *= mix(1.0, 0.45, damp);
	NORMAL_MAP = mix(texture(bumps, UV * 0.30).xyz, vec3(0.5, 0.5, 1.0), wet);
	NORMAL_MAP_DEPTH = 0.9;
	ALBEDO = color * mix(1.0, 0.5, wet);
	EMISSION = least_light(color);
	ROUGHNESS = mix(mix(0.90, 0.55, max(damp, worn * 0.5)), 0.04, wet);
	SPECULAR = mix(0.25, 0.6, wet);
}
