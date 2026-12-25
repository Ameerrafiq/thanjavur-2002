shader_type spatial;
render_mode sss_mode_skin;
#include "res://assets/materials/look.gdshaderinc"
// Skin: light goes a little way in (subsurface scattering), the rim catches light, and at night it is never quite black.

uniform float light = 0.8;

void fragment() {
	vec3 color = COLOR.rgb * light;
	ALBEDO = color;
	EMISSION = least_light(color) * 3.0;
	ROUGHNESS = 0.58;
	SPECULAR = 0.4;
	SSS_STRENGTH = 0.4;
	RIM = 0.22;
	RIM_TINT = 0.6;
}
