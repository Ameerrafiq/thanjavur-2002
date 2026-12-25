shader_type spatial;
render_mode cull_disabled;
// The boy's shirt: washed cotton with thin blue and brown checks. UV is the place on the body, in metres.

float band(float at, float every, float width) {
	float d = abs(fract(at / every) - 0.5) * every;
	float soft = fwidth(at) + 0.0004;
	return smoothstep(width + soft, width - soft, d);
}

void fragment() {
	vec3 color = COLOR.rgb * vec3(0.55, 0.51, 0.42);
	float blue = max(band(UV.x, 0.034, 0.0036), band(UV.y, 0.034, 0.0036));
	float brown = max(band(UV.x + 0.008, 0.034, 0.0010), band(UV.y + 0.008, 0.034, 0.0010));
	float near = smoothstep(0.012, 0.004, fwidth(UV.x) + fwidth(UV.y));  // far away the checks melt together
	color = mix(color, color * vec3(0.30, 0.42, 0.62), mix(0.20, blue, near) * 0.75);
	color = mix(color, color * vec3(0.55, 0.30, 0.20), brown * near * 0.7);
	ALBEDO = color;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
	BACKLIGHT = color * 0.35;
	RIM = 0.22;
	RIM_TINT = 0.6;
}
