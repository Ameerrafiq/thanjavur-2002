shader_type spatial;
#include "res://assets/materials/look.gdshaderinc"
// The land around the town: bare trodden earth near the houses, then grass, then rice fields with low earth walls between them.

uniform sampler2D earth : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float broad = layered_noise(vec3(place.xz * 0.09, 1.0));
	float fine = layered_noise(vec3(place.xz * 1.6, 5.0));
	vec3 soil = texture(earth, place.xz * 0.31).rgb * mix(0.55, 0.85, broad);
	vec3 grass = mix(vec3(0.085, 0.110, 0.028), vec3(0.200, 0.205, 0.060), fine);
	vec2 cell = abs(fract(place.xz / vec2(19.0, 13.0) + 0.06 * broad) - 0.5);
	float ridge = smoothstep(0.465, 0.485, max(cell.x, cell.y));
	vec3 rice = mix(mix(vec3(0.12, 0.20, 0.035), vec3(0.24, 0.29, 0.06), grain(vec3(floor(place.xz / vec2(19.0, 13.0) + 0.06 * broad), 3.0))), soil, ridge);
	float out_there = smoothstep(26.0, 44.0, abs(place.x - 2.0) + (broad - 0.5) * 16.0);
	vec3 color = mix(soil, grass, smoothstep(0.40, 0.62, broad * 0.6 + fine * 0.4));
	ALBEDO = mix(color, rice * mix(0.8, 1.15, fine), out_there);
	NORMAL_MAP = texture(bumps, place.xz * 0.31).xyz;
	EMISSION = least_light(ALBEDO) * 1.5;
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
}
