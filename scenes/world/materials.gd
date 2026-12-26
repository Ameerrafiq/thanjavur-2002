class_name Materials
extends RefCounted
## The materials that the detailed parts of the town share. Each is made once.

const TEXTURES := "res://assets/textures/"

static var _made: Dictionary = {}


static func plaster() -> ShaderMaterial:
	return _shader("plaster", {"paint": "plaster_painted_color.jpg", "bumps": "plaster_normal.jpg", "noise": "noise.png"})


static func road() -> ShaderMaterial:
	return _shader("road", {"earth": "earth_color.jpg", "gravel": "gravel_color.jpg", "bumps": "earth_normal.jpg", "noise": "noise.png"})


static func asphalt() -> ShaderMaterial:
	return _shader("asphalt", {"tar": "asphalt_color.jpg", "bumps": "asphalt_normal.jpg", "earth": "earth_color.jpg", "noise": "noise.png"})


static func leaves() -> ShaderMaterial:
	return _shader("leaves", {"leaf": "neem_leaves.png"})


## The same leaves without a picture: each is its own small shape.
static func plants() -> ShaderMaterial:
	return _shader("plants", {})


static func fields() -> ShaderMaterial:
	return _shader("fields", {"earth": "earth_color.jpg", "bumps": "earth_normal.jpg"})


## Plaster that is painted every year, for the mosque and the church.
static func fresh_plaster() -> ShaderMaterial:
	if not _made.has("fresh"):
		var material: ShaderMaterial = plaster().duplicate()
		material.set_shader_parameter("age", 0.16)
		_made["fresh"] = material
	return _made["fresh"]


## The walls of a room that is open to the street.
static func room() -> ShaderMaterial:
	if not _made.has("room"):
		var material: ShaderMaterial = plaster().duplicate()
		material.set_shader_parameter("age", 0.10)
		material.set_shader_parameter("daylight", 0.16)
		_made["room"] = material
	return _made["room"]


## Wood and bark use a picture. The others are one plain surface with noise. Colour comes from the vertices.
static func wood() -> ShaderMaterial:
	return _surface("wood", {"roughness": 0.66, "scale": Vector2(0.8, 0.8), "brighter": 3.6, "dents": 0.0, "wear": 0.45, "rim": 0.12}, "wood")


static func bark() -> ShaderMaterial:
	return _surface("bark", {"roughness": 0.92, "scale": Vector2(2.0, 0.7), "brighter": 3.2, "rim": 0.15}, "bark")


## Granite blocks, for the temple and the tank. The blocks go on over neighbouring parts.
static func stone() -> ShaderMaterial:
	return _surface("stone", {"roughness": 0.80, "scale": Vector2(0.42, 0.42), "brighter": 2.5, "dents": 0.003, "wear": 0.7, "by_place": true}, "stone")


## The great tower far behind the temple, lit by lamps on the ground in the evening.
static func great_tower() -> ShaderMaterial:
	return _shader("great_tower", {"picture": "stone_color.jpg"})


## The water between young rice plants: still, and a mirror for the sky.
static func paddy() -> ShaderMaterial:
	return _surface("paddy", {"roughness": 0.10, "metal": 0.75, "uneven": 0.25, "dents": 0.0, "wear": 0.0, "rim": 0.0})


## The same granite under water, with the moving light that waves throw on it (caustics).
static func wet_stone(water_level: float) -> ShaderMaterial:
	if not _made.has("wet_stone"):
		var material: ShaderMaterial = stone().duplicate()
		material.set_shader_parameter("water_level", water_level)
		_made["wet_stone"] = material
	return _made["wet_stone"]


## Burnt clay of roof tiles: every tile shows another piece of the picture.
static func tile() -> ShaderMaterial:
	return _surface("tile", {"roughness": 0.80, "scale": Vector2(1.3, 1.3), "brighter": 1.35, "dents": 0.001, "wear": 0.4, "by_place": true}, "tile")


## Worn sandstone slabs to walk on.
static func paving() -> ShaderMaterial:
	return _surface("paving", {"roughness": 0.72, "scale": Vector2(0.55, 0.55), "brighter": 1.9, "dents": 0.0015, "wear": 0.5, "by_place": true}, "tile")


static func clay() -> ShaderMaterial:
	return _surface("clay", {"roughness": 0.82, "dents": 0.0025})


static func polished() -> ShaderMaterial:
	return _surface("polished", {"roughness": 0.36, "uneven": 0.7, "dents": 0.0008, "wear": 0.35})


## A signboard with a tube light over it.
static func board() -> ShaderMaterial:
	return _surface("board", {"roughness": 0.5, "uneven": 0.6, "dents": 0.0008, "wear": 0.5, "lit": 0.85})


static func iron() -> ShaderMaterial:
	return _surface("iron", {"roughness": 0.52, "uneven": 0.6, "wear": 0.8})


static func plastic() -> ShaderMaterial:
	return _surface("plastic", {"roughness": 0.36, "uneven": 0.25, "dents": 0.0004, "wear": 0.2, "rim": 0.25})


static func brass() -> ShaderMaterial:
	return _surface("brass", {"roughness": 0.30, "metal": 0.85, "uneven": 0.4, "wear": 0.3})


## Flames. They burn by day too.
static func glow() -> ShaderMaterial:
	return light("glow", 1.9, 1.0, 0.25)


## Tube lights, that go on when it gets dark.
static func lamp() -> ShaderMaterial:
	return light("lamp", 2.4, 0.12)


## Rooms behind a window, lit when it gets dark.
static func window() -> ShaderMaterial:
	return shader("window")


static func light(name: String, power: float, by_day: float, twinkle := 0.0) -> ShaderMaterial:
	if not _made.has(name):
		var material := ShaderMaterial.new()
		material.shader = load("res://assets/materials/glow.gdshader")
		material.set_shader_parameter("power", power)
		material.set_shader_parameter("by_day", by_day)
		material.set_shader_parameter("twinkle", twinkle)
		_made[name] = material
	return _made[name]


## The same surface for things that move. Its noise sticks to the thing and not to the place.
static func moving(material: ShaderMaterial) -> ShaderMaterial:
	if not _made.has(material):
		var copy: ShaderMaterial = material.duplicate()
		copy.set_shader_parameter("moves", true)
		_made[material] = copy
	return _made[material]


static func _surface(name: String, values: Dictionary, picture := "") -> ShaderMaterial:
	if not _made.has(name):
		var material := ShaderMaterial.new()
		material.shader = load("res://assets/materials/surface.gdshader")
		for key: String in values:
			material.set_shader_parameter(key, values[key])
		if picture:
			material.set_shader_parameter("picture", load(TEXTURES + picture + "_color.jpg"))
			material.set_shader_parameter("bumps", load(TEXTURES + picture + "_normal.jpg"))
			if ResourceLoader.exists(TEXTURES + picture + "_arm.jpg"):
				material.set_shader_parameter("shade", load(TEXTURES + picture + "_arm.jpg"))
		_made[name] = material
	return _made[name]


## A shader without pictures.
static func shader(name: String) -> ShaderMaterial:
	return _shader(name, {})


static func _shader(name: String, textures: Dictionary) -> ShaderMaterial:
	if not _made.has(name):
		var material := ShaderMaterial.new()
		material.shader = load("res://assets/materials/%s.gdshader" % name)
		for key: String in textures:
			material.set_shader_parameter(key, load(TEXTURES + textures[key]))
		_made[name] = material
	return _made[name]


static func cloth() -> ShaderMaterial:
	return _shader("cloth", {})


## Thin cloth and paper that light shines through, and that glows softly around a lamp.
static func paper() -> ShaderMaterial:
	return _shader("paper", {})
