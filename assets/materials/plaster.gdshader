shader_type spatial;
// Old painted lime plaster. The paint colour comes from the vertices; age is added here:
// faded patches, places where the paint is gone, rain marks below the roof and dust near the ground.

uniform sampler2D paint : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;
uniform float age : hint_range(0.0, 1.0) = 0.6;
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
	color *= 1.0 - 0.50 * age * below * smoothstep(0.45, 0.8, marks);

	// Dust that splashes up from the road.
	float dust = smoothstep(0.55 + 0.35 * broad, 0.0, spot.y);
	color = mix(color, vec3(0.36, 0.23, 0.13), dust * 0.55 * age);

	vec3 bump = texture(bumps, moved * 0.45).xyz * 2.0 - 1.0;
	bump.xy *= 0.6;
	mat3 to_view = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX);
	NORMAL = normalize(to_view * (right * bump.x + up * bump.y) + NORMAL * max(bump.z, 0.4));
	ALBEDO = color;
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
}
