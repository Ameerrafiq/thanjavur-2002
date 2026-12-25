shader_type spatial;
render_mode depth_draw_always, shadows_disabled;
#include "res://assets/materials/look.gdshaderinc"
// Clear water in a stone pool. It bends what lies below, mirrors what stands around it (a real second camera), and mirrors
// more at a flat angle (Fresnel).

uniform sampler2D below : hint_screen_texture, filter_linear;
uniform sampler2D mirror : filter_linear, repeat_disable;
uniform float mirrored = 0.0;
uniform vec3 tint : source_color = vec3(0.30, 0.62, 0.58);

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float waves(vec2 at) {
	return soft_noise(vec3(at * 2.2 + TIME * 0.16, TIME * 0.35)) + 0.45 * soft_noise(vec3(at.yx * 5.3 - TIME * 0.22, TIME * 0.5 + 9.0));
}

void fragment() {
	float here = waves(place.xz);
	vec2 slope = vec2(waves(place.xz + vec2(0.03, 0.0)) - here, waves(place.xz + vec2(0.0, 0.03)) - here) / 0.03;
	vec3 up = normalize(vec3(-slope.x * 0.045, 1.0, -slope.y * 0.045));
	NORMAL = normalize((VIEW_MATRIX * vec4(up, 0.0)).xyz);
	vec3 deep = textureLod(below, SCREEN_UV + slope * 0.004, 0.0).rgb * mix(vec3(1.0), tint, 0.65);
	vec2 at = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + slope * vec2(0.010, 0.016);
	vec3 around = textureLod(mirror, clamp(at, 0.002, 0.998), 0.0).rgb;
	float flatness = 0.06 + 0.94 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.2);
	ALBEDO = vec3(0.0);
	EMISSION = mix(deep, around, flatness * mirrored);
	ROUGHNESS = 0.06;
	SPECULAR = 0.6;
}
