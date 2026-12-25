shader_type spatial;
#include "res://assets/materials/look.gdshaderinc"
// Wood, clay, metal, plastic and stone. Colour comes from the vertices; alpha is 0 at the edges of a box.
// Noise makes the colour and the roughness uneven, edges are worn lighter, and the rim catches light (Fresnel).

uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D shade : filter_linear_mipmap, repeat_enable, hint_default_white;  // red: shade in the joints, green: roughness
uniform bool by_place = false;  // the picture lies on the world and not on each part, so blocks go on over neighbours
uniform vec2 scale = vec2(1.0);
uniform float brighter = 1.0;
global uniform float lamps;
uniform float lit = 0.0;  // how strongly a tube light in front of it shines on it at night
uniform float roughness = 0.8;
uniform float metal = 0.0;
uniform float uneven = 0.5;   // how much the noise shows in colour and roughness
uniform float dents = 0.0015; // height of the noise, in metres
uniform float wear = 0.5;
uniform float rim = 0.12;
uniform bool moves = false;
uniform float water_level = -1000.0;  // below this height the stone is under water

varying vec3 spot;
varying vec3 facing;

void vertex() {
	spot = VERTEX + (moves ? vec3(0.0) : MODEL_MATRIX[3].xyz);
	if (by_place) {
		spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		facing = abs(normalize(mat3(MODEL_MATRIX) * NORMAL));
	}
}

void fragment() {
	vec2 uv = UV * scale;
	if (by_place) {
		uv = (facing.y > max(facing.x, facing.z) ? spot.xz : facing.x > facing.z ? vec2(spot.z, -spot.y) : vec2(spot.x, -spot.y)) * scale;
	}
	vec3 joints = texture(shade, uv).rgb;
	float broad = layered_noise(spot * 1.7);
	float fine = layered_noise(spot * 11.0);
	vec3 color = pow(COLOR.rgb, vec3(2.2)) * texture(picture, uv).rgb * brighter;
	color *= mix(vec3(1.0), mix(vec3(0.70, 0.74, 0.84), vec3(1.26, 1.18, 1.04), smoothstep(0.25, 0.75, broad)), uneven);
	float edge = smoothstep(0.55, 1.0, (1.0 - COLOR.a) + (fine - 0.5) * 0.8);
	color = mix(color, color * 1.5 + 0.035, edge * wear);
	NORMAL_MAP = texture(bumps, uv).xyz;
	float near = smoothstep(14.0, 5.0, -VERTEX.z);
	if (near > 0.0) {
		NORMAL = bumped(NORMAL, VERTEX, fine * dents * near);
	}
	ALBEDO = color;
	EMISSION = least_light(color);
	EMISSION += color * lit * lamps;
	float below = smoothstep(water_level + 0.14, water_level, spot.y);
	if (below > 0.0) {  // wet and green at the edge, and further down with waves of light
		float deeper = clamp(water_level - spot.y, 0.0, 3.0);
		ALBEDO = mix(color, color * vec3(0.42, 0.52, 0.38), below);
		EMISSION += vec3(1.0, 0.90, 0.62) * caustics(spot.xz + spot.y * 0.3, TIME) * smoothstep(0.02, 0.25, deeper) * mix(0.34, 0.03, night) / (0.7 + deeper);
	}
	METALLIC = metal;
	ROUGHNESS = clamp(roughness + (fine - 0.5) * 0.45 * uneven + (broad - 0.5) * 0.25 * uneven - edge * 0.08 + (joints.g - 0.9) * 0.3 * float(by_place), 0.12, 1.0);
	AO = joints.r;
	AO_LIGHT_AFFECT = 0.4;
	SPECULAR = 0.38;
	RIM = rim;
	RIM_TINT = 0.55;
}
