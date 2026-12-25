shader_type spatial;
#include "res://assets/materials/look.gdshaderinc"
// Blue-green tiles under water, with the moving lines of light that waves throw on the bottom (caustics).

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 cell = fract(place.xz / 0.24);
	float joint = step(0.05, min(min(cell.x, 1.0 - cell.x), min(cell.y, 1.0 - cell.y)) * 2.0);
	float own = grain(vec3(floor(place.xz / 0.24), 2.0));
	vec3 tile = mix(vec3(0.05, 0.26, 0.27), vec3(0.12, 0.42, 0.40), own);
	ALBEDO = mix(vec3(0.30, 0.33, 0.29), tile, joint);
	ROUGHNESS = 0.35;
	float lines = caustics(place.xz, TIME);
	EMISSION = vec3(1.0, 0.88, 0.62) * lines * mix(0.45, 0.06, night);
}
