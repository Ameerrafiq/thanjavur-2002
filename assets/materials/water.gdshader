shader_type spatial;
render_mode depth_draw_always, shadows_disabled;
#include "res://assets/materials/look.gdshaderinc"
// Clear water. It bends what lies below (refraction), takes away red light with every metre, mirrors what stands around it (a real
// second camera), and mirrors more at a flat angle (Fresnel).

uniform sampler2D below : hint_screen_texture, filter_linear;
uniform sampler2D distance_below : hint_depth_texture, filter_nearest;
uniform sampler2D mirror : filter_linear, repeat_disable;
uniform float mirrored = 0.0;
uniform vec3 tint : source_color = vec3(0.30, 0.62, 0.58);
uniform float clear = 3.0;

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float waves(vec2 at) {
	return soft_noise(vec3(at * 2.2 + TIME * 0.16, TIME * 0.35)) + 0.45 * soft_noise(vec3(at.yx * 5.3 - TIME * 0.22, TIME * 0.5 + 9.0));
}

float metres(vec2 uv, mat4 back) {
	vec4 at = back * vec4(uv * 2.0 - 1.0, textureLod(distance_below, uv, 0.0).r, 1.0);
	return -at.z / at.w;
}

void fragment() {
	float here = waves(place.xz);
	vec2 slope = vec2(waves(place.xz + vec2(0.03, 0.0)) - here, waves(place.xz + vec2(0.0, 0.03)) - here) / 0.03;
	vec3 up = normalize(vec3(-slope.x * 0.045, 1.0, -slope.y * 0.045));
	NORMAL = normalize((VIEW_MATRIX * vec4(up, 0.0)).xyz);
	float through = max(metres(SCREEN_UV, INV_PROJECTION_MATRIX) + VERTEX.z, 0.0);
	vec2 bent = SCREEN_UV + slope * 0.012 * smoothstep(0.0, 0.8, through) / max(-VERTEX.z * 0.25, 1.0);
	float deeper = metres(bent, INV_PROJECTION_MATRIX) + VERTEX.z;
	if (deeper < 0.0) {  // what stands in front of the water must not be bent into it
		bent = SCREEN_UV;
		deeper = through;
	}
	vec3 bottom = textureLod(below, bent, 0.0).rgb;
	vec3 left = exp(-deeper / clear * (vec3(1.0) - tint) * 2.2);  // red goes first
	vec3 murk = tint * tint * mix(0.16, 0.006, night);
	vec3 deep = bottom * left + murk * (1.0 - left);
	vec2 at = vec2(SCREEN_UV.x, 1.0 - SCREEN_UV.y) + slope * vec2(0.010, 0.016);
	vec3 around = textureLod(mirror, clamp(at, 0.002, 0.998), 0.0).rgb;
	float flatness = 0.05 + 0.95 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.4);
	float edge = smoothstep(0.10, 0.0, through) * smoothstep(0.35, 0.65, soft_noise(vec3(place.xz * 9.0, TIME * 0.6)));
	ALBEDO = vec3(0.0);
	EMISSION = mix(deep, around, flatness * mirrored) + edge * 0.10 * mix(1.0, 0.1, night);
	ROUGHNESS = 0.05;
	SPECULAR = 0.6;
}
