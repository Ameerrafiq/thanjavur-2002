shader_type spatial;
#include "res://assets/materials/look.gdshaderinc"
// Old painted lime plaster. The paint colour comes from the vertices; age is added here:
// faded patches, places where the paint is gone, rain marks below the roof and dust near the ground.

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float age : hint_range(0.0, 1.0) = 0.6;
uniform float daylight = 0.0;  // light from the street in a small open room, for which the bounce light is too coarse
instance uniform float wall_top = 3.1;

varying vec3 spot;
varying vec3 side;
varying float place;

void vertex() {
	spot = VERTEX;
	side = NORMAL;
	place = MODEL_MATRIX[3].x * 0.37 + MODEL_MATRIX[3].z * 0.61;
}

void fragment() {
	vec3 way = abs(side);
	vec2 uv;
	vec3 right;
	vec3 up = vec3(0.0, 1.0, 0.0);
	if (way.y > max(way.x, way.z)) {
		uv = spot.xz;
		right = vec3(1.0, 0.0, 0.0);
		up = vec3(0.0, 0.0, 1.0);
	} else if (way.x > way.z) {
		uv = spot.zy;
		right = vec3(0.0, 0.0, 1.0);
	} else {
		uv = spot.xy;
		right = vec3(1.0, 0.0, 0.0);
	}
	vec2 moved = uv + vec2(place, place * 0.3);
	float broad = texture(noise, moved * 0.11).r;
	float fine = texture(noise, moved * 0.53 + 0.3).r;
	float brush = dot(texture(paint, moved * 0.45).rgb, vec3(0.333)) / 0.43;

	vec3 color = pow(COLOR.rgb, vec3(2.2)) * mix(1.0, brush, 0.75);
	color *= mix(0.80, 1.16, broad);  // sun-bleached and darker areas

	// Paint that has come off, showing older lime below it.
	float gone = smoothstep(0.66, 0.70, broad * 0.6 + fine * 0.4 + 0.10 * smoothstep(1.2, 0.0, spot.y)) * age;
	float rim = smoothstep(0.63, 0.67, broad * 0.6 + fine * 0.4 + 0.10 * smoothstep(1.2, 0.0, spot.y)) * age - gone;
	color = mix(color, vec3(0.50, 0.45, 0.37) * brush, gone * 0.75);
	color *= 1.0 - 0.25 * clamp(rim, 0.0, 1.0);

	// Rain runs down in narrow, dark marks from the roof edge.
	float marks = texture(noise, vec2(moved.x * 1.7, moved.y * 0.07)).r;
	float below = smoothstep(1.7, 0.0, wall_top - spot.y) * step(spot.y, wall_top + 1.0);
	below *= 1.0 - step(0.7, way.y);
	color *= 1.0 - 0.50 * age * below * smoothstep(0.45, 0.8, marks);

	// Black growth where the rain comes down: runs of different length below the top of a wall, and dark patches on top of it.
	float down = wall_top - spot.y + (spot.y > wall_top ? 0.7 : 0.0);
	float run = texture(noise, vec2(moved.x * 0.9, 0.37)).r * 0.6 + texture(noise, vec2(moved.x * 3.1, moved.y * 0.05 + 0.71)).r * 0.4;
	float soot = smoothstep(0.0, 0.30, (run - 0.42) * 3.2 - down) * step(-0.12, down) * step(way.y, 0.7);
	soot = max(soot, step(0.7, side.y) * smoothstep(0.40, 0.62, fine * 0.6 + broad * 0.4) * 0.8);
	soot *= 0.45 + 0.55 * fract(place * 7.3);  // one house was painted last year, another long ago
	color = mix(color, vec3(0.035, 0.036, 0.030), soot * age * 1.05);

	// Dust that splashes up from the road.
	float dust = smoothstep(0.55 + 0.35 * broad, 0.0, spot.y);
	color = mix(color, vec3(0.36, 0.23, 0.13), dust * 0.55 * age);

	// Corners are knocked and rubbed lighter; dark, green damp creeps up from the ground.
	float grit = layered_noise(vec3(moved * 9.0, side.x * 3.0 + side.y * 5.0));
	float edge = smoothstep(0.50, 1.0, (1.0 - COLOR.a) + (grit - 0.5) * 0.9);
	color = mix(color, vec3(0.62, 0.56, 0.46), edge * 0.45 * age);
	float damp = smoothstep(0.62, 0.74, broad * 0.55 + fine * 0.45 + 0.16 * smoothstep(0.7, 0.0, spot.y)) * smoothstep(1.4, 0.1, spot.y) * age;
	color = mix(color, vec3(0.085, 0.095, 0.045), damp * 0.55);
	// Each patch of paint is a little warmer or cooler, as if painted by hand.
	color *= mix(vec3(0.88, 0.94, 1.06), vec3(1.10, 1.03, 0.92), smoothstep(0.3, 0.7, layered_noise(vec3(moved * 0.8, 4.0))));

	vec3 bump = texture(bumps, moved * 0.45).xyz * 2.0 - 1.0;
	bump.xy *= 0.65;
	mat3 to_view = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX);
	NORMAL = normalize(to_view * (right * bump.x + up * bump.y) + NORMAL * max(bump.z, 0.4));
	float step_down = (1.0 - gone) * 0.004 + grit * 0.002;  // the paint is a thin layer on the lime
	NORMAL = bumped(NORMAL, VERTEX, step_down * smoothstep(16.0, 5.0, -VERTEX.z));
	ALBEDO = color;
	EMISSION = night_glow(color) + color * daylight * (1.0 - night);
	ROUGHNESS = clamp(0.80 + (grit - 0.5) * 0.35 + gone * 0.12 - damp * 0.30, 0.3, 1.0);
	SPECULAR = 0.3;
	RIM = 0.07;
	RIM_TINT = 0.6;
}
