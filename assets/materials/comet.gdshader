shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, shadows_disabled, depth_draw_never;
#include "res://assets/materials/look.gdshaderinc"
// The tail of the star: white and gold near the head, green and violet at the end, in streaks that run away from it.
// UV.y is the distance behind the head in metres.

uniform float long = 90.0;
uniform float power = 1.0;

varying float behind;
varying vec3 own;

void vertex() {
	behind = clamp(UV.y / long, 0.0, 1.0);
	own = VERTEX;
}

void fragment() {
	float streaks = layered_noise(vec3(own.x * 2.4, own.y * 0.10 - TIME * 9.0, own.z * 2.4));
	float edge = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.5);
	vec3 color = mix(vec3(1.0, 0.93, 0.74), vec3(0.98, 0.58, 0.20), smoothstep(0.0, 0.22, behind));
	color = mix(color, vec3(0.22, 0.80, 0.62), smoothstep(0.18, 0.55, behind));
	color = mix(color, vec3(0.40, 0.24, 0.86), smoothstep(0.5, 1.0, behind));
	ALBEDO = color * edge * pow(1.0 - behind, 1.8) * mix(0.35, 1.9, smoothstep(0.35, 0.75, streaks)) * power;
}
