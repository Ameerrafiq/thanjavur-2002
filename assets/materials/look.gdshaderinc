// Shared by the surfaces of the town: noise that is calculated instead of read from a picture, and small bumps made from it.

global uniform float night;

// The least light, a little blue, so that no shadow is a black hole. By day it helps the backs of houses, where the bounce light
// is measured inside the closed house and finds only darkness.
vec3 least_light(vec3 color) {
	return color * mix(vec3(0.085, 0.092, 0.115), vec3(0.026, 0.031, 0.050), night);
}

float grain(vec3 at) {
	at = fract(at * 0.1031);
	at += dot(at, at.zyx + 31.32);
	return fract((at.x + at.y) * at.z);
}

float soft_noise(vec3 at) {
	vec3 cell = floor(at);
	vec3 part = fract(at);
	part = part * part * (3.0 - 2.0 * part);
	return mix(
		mix(mix(grain(cell), grain(cell + vec3(1, 0, 0)), part.x), mix(grain(cell + vec3(0, 1, 0)), grain(cell + vec3(1, 1, 0)), part.x), part.y),
		mix(mix(grain(cell + vec3(0, 0, 1)), grain(cell + vec3(1, 0, 1)), part.x), mix(grain(cell + vec3(0, 1, 1)), grain(cell + vec3(1, 1, 1)), part.x), part.y),
		part.z);
}

float layered_noise(vec3 at) {
	return soft_noise(at) * 0.55 + soft_noise(at * 2.13 + 7.1) * 0.29 + soft_noise(at * 4.41 + 3.7) * 0.16;
}

// Tilts a normal along the slope of "height" (in metres), as seen on the screen.
vec3 bumped(vec3 normal, vec3 at, float height) {
	vec3 across = dFdx(at);
	vec3 down = dFdy(at);
	vec3 a = cross(down, normal);
	vec3 b = cross(normal, across);
	float size = dot(across, a);
	vec3 slope = sign(size) * (dFdx(height) * a + dFdy(height) * b);
	return normalize(abs(size) * normal - slope);
}

// The moving net of light that waves throw on the bottom.
float light_net(vec2 at, float time) {
	vec2 bent = at + 0.35 * vec2(soft_noise(vec3(at * 1.3, time)), soft_noise(vec3(at.yx * 1.3 + 5.0, time)));
	float ridge = 1.0 - abs(2.0 * soft_noise(vec3(bent * 2.1, time * 0.7)) - 1.0);
	return pow(ridge, 7.0);
}

float caustics(vec2 at, float time) {
	return light_net(at, time * 0.45) + light_net(at * 1.35 + 3.0, time * 0.38 + 4.0) * 0.7;
}
