shader_type spatial;
#include "res://assets/materials/look.gdshaderinc"
// Trodden earth lane: hard and pale where people walk, loose and darker along the walls.
// UV.x is metres from the middle, UV.y is metres along the lane.

uniform sampler2D earth : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable;

void fragment() {
	float broad = texture(noise, UV * 0.07).r;
	float fine = texture(noise, UV.yx * 0.31).r;
	vec3 loose = texture(earth, UV * 0.42).rgb;
	vec3 hard = texture(gravel, UV.yx * 0.36).rgb;
	float middle = smoothstep(2.9, 1.5, abs(UV.x) + (broad - 0.5) * 1.8);
	vec3 color = mix(loose * vec3(0.80, 0.78, 0.76), hard * 1.12, middle);
	// two shallow tracks of bicycles and carts
	float tracks = smoothstep(0.24, 0.05, abs(abs(UV.x + (broad - 0.5) * 0.5) - 0.72));
	color *= 1.0 - 0.20 * tracks * smoothstep(0.3, 0.6, fine);
	color *= mix(0.72, 1.18, broad);
	float wet = smoothstep(0.66, 0.76, broad * 0.5 + fine * 0.5);
	color = mix(color, color * vec3(0.50, 0.47, 0.46), wet);  // damp spots, that shine a little
	// grass and moss creep in from the walls, and in small islands on the way
	float creeping = smoothstep(1.85, 2.75, abs(UV.x) + (broad - 0.5) * 2.2 + (fine - 0.5) * 0.7);
	float blades = layered_noise(vec3(UV * vec2(30.0, 22.0), 6.0));
	vec3 moss = mix(vec3(0.060, 0.088, 0.018), vec3(0.21, 0.23, 0.055), blades * 0.8 + 0.2 * fine);
	color = mix(color, moss, creeping * smoothstep(0.28, 0.55, blades) * 0.85);
	float pebbles = layered_noise(vec3(UV * 14.0, 1.0));
	color *= mix(1.0, 0.62, smoothstep(2.9, 3.7, abs(UV.x)));  // dirt that gathers along the walls
	NORMAL_MAP = texture(bumps, UV * 0.42).xyz;
	NORMAL_MAP_DEPTH = mix(1.3, 0.7, middle);
	ALBEDO = mix(vec3(dot(color, vec3(0.333))), color, 0.80) * vec3(1.06, 1.08, 0.96);
	NORMAL = bumped(NORMAL, VERTEX, pebbles * 0.006 * (1.0 - wet) * smoothstep(12.0, 4.0, -VERTEX.z));
	EMISSION = least_light(ALBEDO) * 1.5;
	ROUGHNESS = mix(0.86 + pebbles * 0.12, 0.42, wet);
	SPECULAR = 0.2;
}
