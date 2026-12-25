class_name Mist
extends Node3D
## Mist that lies on the temple tank, the pool and the rice fields: thick around sunrise, thinner in the evening, gone at noon.

## Middle, size, and how thick.
const PLACES: Array[Array] = [
	[Vector3(-21.0, 0.3, -98.5), Vector3(24, 3.0, 19), 0.34],
	[Vector3(63.0, 0.9, 33.0), Vector3(48, 2.6, 48), 0.045],
	[Vector3(-13.0, 0.7, 44.5), Vector3(12, 2.0, 9), 0.09]]

var _looks: Array[FogMaterial] = []


func _ready() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.06
	noise.fractal_octaves = 3
	var drifts := NoiseTexture3D.new()
	drifts.width = 48
	drifts.height = 12
	drifts.depth = 48
	drifts.seamless = true
	drifts.noise = noise
	for place in PLACES:
		var look := FogMaterial.new()
		look.albedo = Color(0.92, 0.94, 1.0)
		look.edge_fade = 0.35
		look.height_falloff = 0.9
		look.density_texture = drifts
		var volume := FogVolume.new()
		volume.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
		volume.size = place[1]
		volume.position = place[0]
		volume.material = look
		add_child(volume)
		_looks.append(look)
	TimeManager.changed.connect(_on_time)
	_on_time(TimeManager.hour)


static func share(hour: float) -> float:
	return maxf(maxf(1.0 - absf(hour - 6.2) / 2.0, 0.65 * (1.0 - absf(hour - 18.9) / 1.1)), 0.22 * TimeManager.night())


func _on_time(hour: float) -> void:
	for i in _looks.size():
		_looks[i].density = (PLACES[i][2] as float) * share(hour)
		(get_child(i) as FogVolume).visible = share(hour) > 0.02
