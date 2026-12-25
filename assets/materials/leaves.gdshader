shader_type spatial;
render_mode cull_disabled;
// Leaves and grass that move in the wind and let some sunlight through.

uniform sampler2D leaf : source_color, filter_linear_mipmap, repeat_disable;
uniform bool use_leaf = true;
uniform vec3 middle = vec3(0.0);  // centre of the crown; light then falls on it as on one soft ball
uniform float roundness : hint_range(0.0, 1.0) = 0.8;
uniform float sway = 0.05;

void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = 0.6 + 0.4 * sin(TIME * 0.5 + at.x * 0.15);
	float loose = use_leaf ? 1.0 : UV.y;
	vec3 push = vec3(sin(TIME * 1.7 + at.x * 1.3 + at.y), 0.4 * sin(TIME * 2.3 + at.z * 2.0), cos(TIME * 1.3 + at.z * 1.1));
	VERTEX += inverse(mat3(MODEL_MATRIX)) * push * sway * gust * loose;
	vec3 from_middle = normalize(at - middle);
	vec3 round_normal = normalize(inverse(mat3(MODEL_MATRIX)) * from_middle);
	NORMAL = normalize(mix(NORMAL, round_normal, roundness));
}

void fragment() {
	// leaves right in front of the camera make place, as a grid of dots that gets finer
	float far = smoothstep(0.7, 3.4, -VERTEX.z);
	if (far < fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.0671, 0.00584))))) {
		discard;
	}
	vec3 color = pow(COLOR.rgb, vec3(2.2));
	if (use_leaf) {
		vec4 picture = texture(leaf, UV);
		ALPHA = picture.a;
		ALPHA_SCISSOR_THRESHOLD = 0.45;
		color *= picture.rgb * vec3(1.75, 1.6, 1.5);
	}
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;  // keep the light of the round crown on both sides of a leaf
	}
	color *= mix(0.62, 1.18, clamp(UV.y * (use_leaf ? -1.0 : 1.0) + (use_leaf ? 1.0 : 0.0), 0.0, 1.0));  // dark inside, light at the tips
	ALBEDO = color;
	BACKLIGHT = color * vec3(1.35, 1.15, 0.35);  // sunlight that comes through the leaf
	ROUGHNESS = 0.62;
	RIM = 0.25;
	RIM_TINT = 0.8;
	SPECULAR = 0.2;
}
