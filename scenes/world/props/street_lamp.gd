@tool
class_name StreetLamp
extends StaticBody3D
## A cement electricity pole with a cross-arm for the wires and a tube light.

const CEMENT := Color(0.62, 0.59, 0.53)
const POWER := 3.2

var _light := OmniLight3D.new()
var _own := randf()


func _ready() -> void:
	var kit := MeshKit.new()
	var high := 5.35
	kit.tube(Materials.plaster(), PackedVector3Array([Vector3.ZERO, Vector3(0, 1.4, 0), Vector3(0, high, 0)]), PackedFloat32Array([0.125, 0.11, 0.075]), CEMENT, 8)
	kit.box(Materials.iron(), Vector3(0.07, 0.07, 0.62), _at(0, 4.80, 0), Color(0.30, 0.25, 0.21), 0.006)
	for i in 3:  # china insulators, one above the other
		kit.lathe(Materials.plastic(), PackedVector2Array([Vector2(0.03, 0), Vector2(0.045, 0.02), Vector2(0.025, 0.045), Vector2(0.04, 0.07), Vector2(0, 0.09)]),
			_at(0.0, 4.81 + i * 0.13, 0.10), Color(0.86, 0.82, 0.74), 10)
	kit.tube(Materials.iron(), PackedVector3Array([Vector3(0, 4.35, 0.05), Vector3(0, 4.62, 0.40), Vector3(0, 4.66, 0.72)]), PackedFloat32Array([0.018]), Color(0.34, 0.33, 0.30), 7)
	kit.box(Materials.iron(), Vector3(0.13, 0.05, 1.05), _at(0, 4.66, 1.05), Color(0.42, 0.46, 0.42), 0.012)
	kit.tube(Materials.lamp(), PackedVector3Array([Vector3(0, 4.615, 0.58), Vector3(0, 4.615, 1.52)]), PackedFloat32Array([0.019]), Color(0.90, 0.97, 1.0), 8)
	kit.box(Materials.iron(), Vector3(0.20, 0.30, 0.13), _at(0, 1.75, 0.13), Color(0.33, 0.38, 0.35), 0.012)  # fuse box
	kit.commit(self).set_instance_shader_parameter("wall_top", 20.0)
	_light.position = Vector3(0, 4.35, 1.05)
	_light.light_color = Color(0.92, 0.94, 0.84)
	_light.omni_range = 13.0
	_light.omni_attenuation = 1.3
	_light.distance_fade_enabled = true
	_light.distance_fade_begin = 45.0
	_light.distance_fade_length = 12.0
	_light.visible = false
	add_child(_light)
	if not Engine.is_editor_hint():
		TimeManager.changed.connect(_on_time)
		_on_time(TimeManager.hour)


func is_lit() -> bool:
	return _light.visible


## A tube blinks a few times before it stays on, and each lamp has its own moment.
func _on_time(hour: float) -> void:
	var since := (hour - 18.45 - _own * 0.25 if hour > 12.0 else 5.75 + _own * 0.2 - hour) * 60.0
	var blinking := since < 1.5 and sin(since * 40.0 + _own * 9.0) < 0.2
	_light.visible = since > 0.0 and TimeManager.power
	_light.light_energy = 0.25 if blinking else POWER


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
