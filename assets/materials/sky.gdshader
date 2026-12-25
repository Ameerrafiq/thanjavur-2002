shader_type sky;
// A painted evening sky: colours of the hour, clouds made of noise and lit from the sun's side, stars and the Milky Way.

uniform vec3 top : source_color = vec3(0.2, 0.42, 0.7);
uniform vec3 horizon : source_color = vec3(0.98, 0.7, 0.42);
uniform vec3 cloud : source_color = vec3(1.0, 0.8, 0.6);
uniform float stars = 0.0;
uniform float drift = 0.0;
uniform float disc = 1.0;    // 0 hides the moon, for the night of stars
uniform float cloudy = 1.0;

float grain(vec2 at) {
	vec3 p = fract(vec3(at.xyx) * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float soft(vec2 at) {
	vec2 cell = floor(at);
	vec2 part = fract(at);
	part = part * part * (3.0 - 2.0 * part);
	return mix(mix(grain(cell), grain(cell + vec2(1, 0)), part.x), mix(grain(cell + vec2(0, 1)), grain(cell + vec2(1, 1)), part.x), part.y);
}

float heap(vec2 at) {
	float sum = 0.0;
	float share = 0.5;
	for (int i = 0; i < 5; i++) {
		sum += soft(at) * share;
		at = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6)) * at + 3.7;
		share *= 0.5;
	}
	return sum;
}

void sky() {
	vec3 way = EYEDIR;
	float up = max(way.y, 0.0);
	vec3 color = mix(horizon, top, pow(smoothstep(0.0, 0.70, up), 0.62));
	vec3 lamp = LIGHT0_ENABLED ? LIGHT0_DIRECTION : vec3(0.0, -1.0, 0.0);
	vec3 shine = LIGHT0_COLOR * min(LIGHT0_ENERGY, 1.5);
	float near_sun = max(dot(way, lamp), 0.0);
	color += shine * (pow(near_sun, 8.0) * 0.16 + pow(near_sun, 90.0) * 0.45) * mix(0.12, 1.0, disc);
	if (!AT_CUBEMAP_PASS) {
		if (stars > 0.01 && way.y > 0.0) {
			vec2 at = way.xz / (way.y + 0.35) * 95.0;
			vec2 cell = floor(at);
			float own = grain(cell);
			float dot_size = length(fract(at) - 0.5 - (vec2(grain(cell + 7.0), grain(cell + 13.0)) - 0.5) * 0.6);
			float band = dot(way, normalize(vec3(0.62, 0.28, -0.55)));
			float milky = exp(-band * band * 26.0);
			float dusty = heap(way.xz * 5.0 + way.y * 3.0);
			color += vec3(0.80, 0.88, 1.0) * smoothstep(0.17, 0.02, dot_size) * step(0.93 - 0.17 * milky, own) * (0.12 + 1.9 * pow(fract(own * 57.0), 3.0)) * stars * smoothstep(0.02, 0.2, up);
			// the Milky Way: a bright heart, a softer veil, dark dust in the middle, and very many faint stars
			float veil = exp(-band * band * 11.0);
			float heart = exp(-band * band * 60.0);
			float along = dot(way, normalize(vec3(-0.62, 0.35, -0.70)));
			float dust = smoothstep(0.42, 0.62, heap(vec2(along * 7.0, band * 16.0) + 4.0 + dusty)) * exp(-pow((band + 0.02 + 0.05 * dusty) * 9.0, 2.0));
			vec3 river = mix(vec3(0.20, 0.24, 0.42), vec3(0.62, 0.46, 0.44), heart * (0.5 + dusty)) * (veil * 0.26 + heart * 0.50) * smoothstep(0.24, 0.80, dusty) * (1.0 - 0.82 * dust);
			color += river * stars * mix(1.6, 0.55, cloudy);
			vec2 tiny = way.xz / (way.y + 0.35) * 260.0;
			vec2 spot = floor(tiny);
			color += vec3(0.75, 0.82, 1.0) * smoothstep(0.30, 0.05, length(fract(tiny) - 0.5 - (vec2(grain(spot + 11.0), grain(spot + 19.0)) - 0.5) * 0.75)) * step(0.90 - 0.30 * milky, grain(spot + 3.0)) * grain(spot + 31.0) * (0.45 + 0.75 * heart) * stars * mix(1.0, 0.25, cloudy) * smoothstep(0.05, 0.3, up);
		}
		color += shine * smoothstep(0.99935, 0.99955, near_sun) * 5.0 * disc;
	}
	if (way.y > 0.0) {
		vec2 at = way.xz / (way.y + 0.16) * 1.15 + vec2(drift, drift * 0.3);
		float shape = heap(at + 0.5 * heap(at * 1.7));
		float toward = heap(at + 0.5 * heap(at * 1.7) + lamp.xz * 0.22);
		float body = smoothstep(0.50, 0.64, shape);
		float lit = clamp(0.55 + (shape - toward) * 7.0, 0.0, 1.0);
		vec3 paint = mix(mix(top, cloud, 0.50) * 0.84, cloud * 1.12 + shine * 0.10, lit);
		color = mix(color, paint, body * smoothstep(0.01, 0.16, up) * 0.85 * cloudy);
		if (!AT_CUBEMAP_PASS && up < 0.46) {  // clouds that tower over the horizon, with a flat foot and a bright side
			vec2 dir = normalize(way.xz + 0.0001);
			vec2 foot = dir * 2.4 + vec2(drift * 0.10, 0.0);
			float tall = 0.03 + 0.36 * smoothstep(0.46, 0.72, heap(foot + 5.0));
			vec2 puff = dir * 8.5 * (1.0 + up) + vec2(drift * 0.12, 0.0);  // round the horizon and upwards in the same scale
			float swell = heap(puff);
			float edge = tall - up + (swell - 0.48) * 0.42;
			float heaped = smoothstep(0.0, 0.045, edge) * smoothstep(0.025, 0.085, up) * smoothstep(0.05, 0.13, tall);
			float side = heap(puff + dir * 0.34 + lamp.xz * 0.24);
			float bright = clamp(0.36 + (swell - side) * 4.6 + 0.42 * up / max(tall, 0.05) + 0.20 * near_sun, 0.0, 1.0);
			vec3 heap_paint = mix(mix(horizon, top, 0.42) * 0.92, cloud * 1.10 + shine * 0.12, bright);
			color = mix(color, mix(heap_paint, horizon, 0.45 * smoothstep(0.16, 0.0, up)), heaped * cloudy * 0.95);
		}
	} else {
		color = mix(horizon, horizon * vec3(0.52, 0.46, 0.42), smoothstep(0.0, -0.25, way.y));
	}
	COLOR = color;
}
