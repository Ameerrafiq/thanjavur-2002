shader_type spatial;
render_mode unshaded, shadows_disabled;
// Behind a window: a room with a bulb and a picture on the wall, and a cotton curtain on a wire over the lower half.
// UV is in metres from the middle of the window.

global uniform float night;
uniform float power = 1.0;

varying flat float own;

void vertex() {
	vec3 front = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 middle = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - cross(vec3(0.0, 1.0, 0.0), front) * UV.x - vec3(0.0, UV.y, 0.0);
	own = 0.5 + 0.5 * sin(middle.x * 1.7 + middle.z * 2.3 + middle.y * 1.1);  // smooth, so all corners agree
}

void fragment() {
	vec2 at = UV;
	vec3 light = pow(COLOR.rgb, vec3(2.2));
	// the room: the wall is brightest near the bulb
	vec2 bulb = vec2(mix(-0.28, 0.28, own), 0.34);
	float far = length((at - bulb) * vec2(1.0, 1.15));
	vec3 room = light * (0.34 + 1.10 * exp(-far * far * 7.0));
	vec2 frame = abs(at - vec2(-bulb.x * 0.9, 0.30)) - vec2(0.10, 0.13);
	float picture = smoothstep(0.012, 0.0, max(frame.x, frame.y));
	room = mix(room, light * mix(vec3(0.20, 0.10, 0.06), vec3(0.42, 0.30, 0.16), smoothstep(-0.02, -0.03, max(frame.x, frame.y))), picture);
	// the curtain: folds, a flower print and a hem, with light shining through
	float folds = sin(at.x * 46.0 + sin(at.x * 13.0 + own * 9.0) * 1.6 + at.y * 1.5);
	float edge = 0.10 + 0.012 * cos(at.x * 34.0) + step(0.72, own) * 0.8;  // some are drawn all the way up
	vec3 dye = mix(vec3(1.0, 0.62, 0.40), mix(vec3(0.62, 0.86, 0.74), vec3(1.0, 0.86, 0.62), step(0.62, own)), step(0.33, own));
	vec2 print = fract(at * 9.0 + vec2(0.0, floor(at.x * 9.0) * 0.5)) - 0.5;
	dye *= mix(vec3(1.0), vec3(0.74, 0.46, 0.42), smoothstep(0.20, 0.13, length(print)));
	vec3 curtain = light * dye * (0.50 + 0.17 * folds + 0.50 * exp(-far * far * 3.0));
	curtain *= 1.0 - 0.45 * smoothstep(0.03, 0.0, abs(at.y - edge + 0.02));
	vec3 paint = mix(room, curtain, smoothstep(0.006, -0.006, at.y - edge));
	float corner = smoothstep(0.50, 0.36, abs(at.x)) * smoothstep(0.60, 0.44, abs(at.y));
	ALBEDO = paint * mix(0.45, 1.0, corner) * mix(0.10, power, night);
}
