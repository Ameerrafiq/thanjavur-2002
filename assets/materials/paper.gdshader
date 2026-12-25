shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://assets/materials/look.gdshaderinc"
global uniform float lamps;
// Paper and thin cloth: the light of the sun and of lamps goes through to the other side (translucency), with fibres and folds
// that let less through. Colour comes from the vertices. COLOR.a below 1 is a lamp inside: 0.5 is a bright one.

varying vec3 spot;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(TIME * 1.7 + spot.x * 2.1 + spot.z * 1.3) * 0.006;
}

void fragment() {
	float fibres = layered_noise(vec3(spot.x * 38.0, spot.y * 9.0, spot.z * 38.0));
	float folds = layered_noise(spot * 3.1);
	vec3 color = pow(COLOR.rgb, vec3(2.2)) * mix(0.82, 1.12, folds) * mix(0.88, 1.08, fibres);
	float lamp = clamp((1.0 - COLOR.a) * 2.0, 0.0, 1.0);
	ALBEDO = color;
	BACKLIGHT = color * vec3(1.0, 0.86, 0.66) * mix(0.62, 0.95, fibres);
	// a flame inside: brightest near its height, deeper in colour towards the edge
	vec3 hot = mix(color * color * 2.4, color + vec3(0.30, 0.17, 0.04), smoothstep(0.35, 1.0, clamp(dot(NORMAL, VIEW), 0.0, 1.0)));
	float flicker = 0.90 + 0.10 * sin(TIME * 7.0 + spot.x * 9.0) * sin(TIME * 4.3 + spot.z * 5.0);
	EMISSION = least_light(color) + hot * lamp * flicker * mix(0.25, 1.5, lamps) * mix(0.75, 1.1, fibres);
	ROUGHNESS = 0.92;
	SPECULAR = 0.12;
}
