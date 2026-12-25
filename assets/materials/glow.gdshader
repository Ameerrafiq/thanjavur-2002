shader_type spatial;
render_mode unshaded, shadows_disabled;
// Things that give light: flames, tubes, bulbs, stars and lit windows. "by_day" is what stays on in daylight.

global uniform float night;
uniform float power = 2.5;
uniform float by_day : hint_range(0.0, 1.0) = 1.0;
uniform float twinkle : hint_range(0.0, 1.0) = 0.0;

varying float own;

void vertex() {
	own = fract(sin(dot(floor(MODEL_MATRIX[3].xyz * 7.0), vec3(12.9, 78.2, 37.7))) * 43758.5);
}

void fragment() {
	float on = mix(by_day, 1.0, night);
	on *= 1.0 - twinkle * (0.5 + 0.5 * sin(TIME * (2.0 + own * 3.0) + own * 40.0));
	ALBEDO = pow(COLOR.rgb, vec3(2.2)) * mix(0.03, power, on);
}
