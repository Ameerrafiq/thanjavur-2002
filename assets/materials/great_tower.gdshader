shader_type spatial;
render_mode fog_disabled;
#include "res://assets/materials/look.gdshaderinc"
// The great stone tower behind the temple: honey-coloured granite. It brings its own, thinner haze, because the haze of the
// streets would hide it when the sun stands behind it. In the evening lamps on the ground shine up at it.

uniform sampler2D picture : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 haze : source_color = vec3(0.9, 0.85, 0.75);
global uniform float lamps;

varying vec3 spot;
varying vec3 out_there;

void vertex() {
	spot = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	out_there = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec3 facing = abs(out_there);
	vec2 uv = facing.y > max(facing.x, facing.z) ? spot.xz : facing.x > facing.z ? vec2(spot.z, -spot.y) : vec2(spot.x, -spot.y);
	vec3 color = pow(COLOR.rgb, vec3(2.2)) * texture(picture, uv * 0.42).rgb * 2.4;
	color *= mix(vec3(0.62, 0.64, 0.70), vec3(1.22, 1.14, 1.0), smoothstep(0.25, 0.70, layered_noise(spot * vec3(0.5, 0.22, 0.5))));  // rain and age
	float far = (1.0 - lamps) * mix(0.42, 0.22, smoothstep(8.0, 45.0, spot.y));  // the haze is thickest near the ground
	ALBEDO = color * (1.0 - far);
	float shine = 0.10 + 0.90 * clamp(dot(out_there, vec3(-0.30, -0.45, 0.84)), 0.0, 1.0);  // tops of ledges stay dark
	EMISSION = night_glow(color) + color * vec3(1.0, 0.80, 0.50) * 1.5 * shine * lamps + haze * far * 0.8;
	ROUGHNESS = 0.85;
	SPECULAR = 0.3;
}
