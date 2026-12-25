class_name Materials
extends RefCounted
## The materials that the detailed parts of the town share. Each is made once.

const TEXTURES := "res://assets/textures/"

static var _made: Dictionary = {}


static func plaster() -> ShaderMaterial:
	return _shader("plaster", {"paint": "plaster_painted_color.jpg", "bumps": "plaster_normal.jpg", "noise": "noise.png"})


static func road() -> ShaderMaterial:
	return _shader("road", {"earth": "earth_color.jpg", "gravel": "gravel_color.jpg", "bumps": "earth_normal.jpg", "noise": "noise.png"})


static func leaves() -> ShaderMaterial:
	return _shader("leaves", {"leaf": "neem_leaves.png"})


## Wood, bark and clay use a picture. The others are one plain surface. Colour comes from the vertices.
static func wood() -> StandardMaterial3D:
	return _standard("wood", 0.72, "wood", Vector3(0.8, 0.8, 1), 2.1)


static func bark() -> StandardMaterial3D:
	return _standard("bark", 0.92, "bark", Vector3(2.0, 0.7, 1), 2.6)


static func clay() -> StandardMaterial3D:
	return _standard("clay", 0.85)


static func polished() -> StandardMaterial3D:
	return _standard("polished", 0.42)


static func iron() -> StandardMaterial3D:
	return _standard("iron", 0.55)


static func plastic() -> StandardMaterial3D:
	return _standard("plastic", 0.38)


static func brass() -> StandardMaterial3D:
	var material := _standard("brass", 0.32)
	material.metallic = 0.85
	return material


static func glow() -> StandardMaterial3D:
	var material := _standard("glow", 1.0)
	material.emission_enabled = true
	material.emission = Color(1.0, 0.55, 0.2)
	material.emission_energy_multiplier = 2.5
	return material


static func _shader(name: String, textures: Dictionary) -> ShaderMaterial:
	if not _made.has(name):
		var material := ShaderMaterial.new()
		material.shader = load("res://assets/materials/%s.gdshader" % name)
		for key: String in textures:
			material.set_shader_parameter(key, load(TEXTURES + textures[key]))
		_made[name] = material
	return _made[name]


static func _standard(name: String, roughness: float, picture := "", scale := Vector3.ONE, brighter := 1.0) -> StandardMaterial3D:
	if not _made.has(name):
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
		material.roughness = roughness
		material.metallic_specular = 0.35
		if picture:
			material.albedo_texture = load(TEXTURES + picture + "_color.jpg")
			material.albedo_color = Color(brighter, brighter, brighter)
			material.normal_enabled = true
			material.normal_texture = load(TEXTURES + picture + "_normal.jpg")
			material.uv1_scale = scale
		_made[name] = material
	return _made[name]
