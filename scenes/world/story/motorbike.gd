class_name Motorbike
extends Node3D
## Appa's motorbike: rides along a line of places, with a headlight, and stops for the boy. +Z is forward.

signal arrived

const SPEED := 5.2
const WHEEL := 0.30
const SEAT := 0.78

var riding := false

var _path := Curve3D.new()
var _along := 0.0
var _speed := 0.0
var _wheels: Array[Node3D] = []
var _light := SpotLight3D.new()
var _glow: MeshInstance3D
var _rider: PersonModel
var _solid := StaticBody3D.new()
var _engine := AudioStreamPlayer3D.new()


func _ready() -> void:
	_build()
	_light.position = Vector3(0, 0.86, 0.72)
	_light.rotation = Vector3(deg_to_rad(-7.0), PI, 0)
	_light.light_color = Color(1.0, 0.86, 0.62)
	_light.light_energy = 9.0
	_light.light_volumetric_fog_energy = 3.0
	_light.spot_range = 26.0
	_light.spot_angle = 27.0
	_light.spot_attenuation = 0.8
	_light.shadow_enabled = true
	add_child(_light)
	_engine.stream = Soundscape.endless(load("res://assets/sounds/engine.wav"))
	_engine.unit_size = 9.0
	_engine.volume_db = -9.0
	add_child(_engine)
	lit(false)


func lit(on: bool) -> void:
	_light.visible = on
	_glow.visible = on


## Rides along these places and gives "arrived" at the end.
func ride(places: PackedVector3Array, rider: PersonModel) -> void:
	_path.clear_points()
	for i in places.size():
		var pull := Vector3.ZERO
		if i > 0 and i < places.size() - 1:
			pull = (places[i + 1] - places[i - 1]) * 0.20
		_path.add_point(places[i], -pull, pull)
	_along = 0.0
	_speed = SPEED
	_rider = rider
	riding = true
	lit(true)
	_engine.play()
	_solid.process_mode = Node.PROCESS_MODE_DISABLED
	_follow(0.0)


func _physics_process(delta: float) -> void:
	if riding:
		_follow(delta)


func _follow(delta: float) -> void:
	var left := _path.get_baked_length() - _along
	var wanted := minf(SPEED, 0.35 + left * 0.9)
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player:  # never into the boy
		var way := global_basis.inverse() * (player.global_position - global_position)
		if way.z > 0.0 and way.z < 5.2 and absf(way.x) < 1.1:
			wanted = 0.0
	_speed = move_toward(_speed, wanted, delta * (4.0 if wanted > _speed else 7.0))
	_along += _speed * delta
	var here := _path.sample_baked(_along)
	var ahead := _path.sample_baked(minf(_along + 0.6, _path.get_baked_length()))
	var turned := 0.0
	if ahead.distance_to(here) > 0.05:
		var yaw := atan2(ahead.x - here.x, ahead.z - here.z)
		turned = angle_difference(rotation.y, yaw)
		rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-7.0 * delta)) if delta > 0.0 else yaw
	rotation.z = lerpf(rotation.z, clampf(-turned * 0.8, -0.25, 0.25), 0.1)
	global_position = here + Vector3.UP * 0.006 * sin(_along * 9.0)
	for wheel in _wheels:
		wheel.rotate_x(_speed * delta / WHEEL)
	_engine.pitch_scale = 0.72 + 0.75 * _speed / SPEED
	if left < 0.25:
		riding = false
		_engine.stop()
		rotation.z = 0.0
		_solid.process_mode = Node.PROCESS_MODE_INHERIT
		arrived.emit()


func speed() -> float:
	return _speed if riding else 0.0


func _build() -> void:
	var kit := MeshKit.new()
	var steel := Materials.moving(Materials.iron())
	var paint := Materials.moving(Materials.polished())
	var chrome := Color(0.82, 0.82, 0.80)
	var black := Color(0.09, 0.09, 0.09)
	var red := Color(0.50, 0.06, 0.05)
	# frame, engine and exhaust
	kit.tube(steel, PackedVector3Array([Vector3(0, 0.86, 0.46), Vector3(0, 0.40, 0.30), Vector3(0, 0.26, 0.10), Vector3(0, 0.28, -0.22), Vector3(0, 0.66, -0.34)]), PackedFloat32Array([0.022]), black, 8)
	kit.tube(steel, PackedVector3Array([Vector3(0, 0.80, 0.44), Vector3(0, 0.70, -0.10), Vector3(0, 0.70, -0.70)]), PackedFloat32Array([0.024]), black, 8)
	kit.box(steel, Vector3(0.24, 0.20, 0.30), _at(0, 0.36, 0.06), Color(0.46, 0.46, 0.45), 0.05)
	for i in 6:  # cooling fins
		kit.box(steel, Vector3(0.21, 0.012, 0.20), Transform3D(Basis(Vector3.RIGHT, -0.35), Vector3(0, 0.48 + i * 0.026, 0.13 + i * 0.010)), Color(0.56, 0.56, 0.54), 0.004)
	kit.lathe(steel, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.08, 0.02), Vector2(0.06, 0.045), Vector2(0.0, 0.05)]), Transform3D(Basis(Vector3.BACK, -PI / 2), Vector3(0.12, 0.36, 0.06)), chrome, 18)
	kit.tube(steel, PackedVector3Array([Vector3(0.10, 0.52, 0.22), Vector3(0.13, 0.30, 0.30), Vector3(0.14, 0.20, 0.10), Vector3(0.15, 0.24, -0.25), Vector3(0.15, 0.30, -0.80)]), PackedFloat32Array([0.020, 0.020, 0.022, 0.042, 0.040]), chrome, 10)
	# tank with a stripe, side covers and seat
	_blob(kit, paint, Vector3(0, 0.88, 0.17), Vector3(0.145, 0.125, 0.27), red)
	kit.box(paint, Vector3(0.296, 0.022, 0.30), _at(0, 0.88, 0.17), Color(0.90, 0.72, 0.30), 0.010)
	kit.box(paint, Vector3(0.22, 0.20, 0.24), _at(0, 0.60, -0.20), red, 0.05)
	_blob(kit, paint, Vector3(0, 0.76, -0.72), Vector3(0.10, 0.075, 0.24), red)
	kit.box(Materials.moving(Materials.clay()), Vector3(0.27, 0.10, 0.74), _at(0, SEAT + 0.015, -0.40), black, 0.045, 0.10, 0.004)
	kit.box(paint, Vector3(0.10, 0.06, 0.03), _at(0, 0.72, -0.98), Color(0.70, 0.05, 0.04), 0.010)
	kit.box(steel, Vector3(0.20, 0.12, 0.012), _at(0, 0.58, -0.98), Color(0.95, 0.80, 0.20), 0.004)
	# carrier behind the seat
	for side: float in [-1.0, 1.0]:
		kit.tube(steel, PackedVector3Array([Vector3(side * 0.10, 0.80, -0.70), Vector3(side * 0.12, 0.90, -0.95)]), PackedFloat32Array([0.010]), chrome, 6)
	# fork, handlebar, mirrors and lamp
	for side: float in [-1.0, 1.0]:
		kit.tube(steel, PackedVector3Array([Vector3(side * 0.085, 0.92, 0.48), Vector3(side * 0.085, WHEEL, 0.70)]), PackedFloat32Array([0.020]), chrome, 8)
		kit.tube(steel, PackedVector3Array([Vector3(side * 0.075, 0.68, -0.45), Vector3(side * 0.075, WHEEL, -0.60)]), PackedFloat32Array([0.022]), chrome, 8)
		kit.tube(steel, PackedVector3Array([Vector3(0, 0.97, 0.47), Vector3(side * 0.12, 1.04, 0.45), Vector3(side * 0.34, 1.05, 0.33)]), PackedFloat32Array([0.013]), chrome, 8)
		kit.tube(Materials.moving(Materials.clay()), PackedVector3Array([Vector3(side * 0.25, 1.05, 0.38), Vector3(side * 0.36, 1.05, 0.32)]), PackedFloat32Array([0.019]), black, 8)
		kit.tube(steel, PackedVector3Array([Vector3(side * 0.22, 1.05, 0.40), Vector3(side * 0.28, 1.22, 0.42)]), PackedFloat32Array([0.006]), chrome, 5)
		kit.lathe(steel, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.055, 0.0), Vector2(0.045, 0.025), Vector2(0.0, 0.03)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(side * 0.28, 1.25, 0.42)), black, 14)
		_guard(kit, paint, Vector3(side * 0.0, WHEEL, 0.70 if side > 0 else -0.60), red)
	kit.lathe(steel, PackedVector2Array([Vector2(0.0, -0.10), Vector2(0.07, -0.07), Vector2(0.095, 0.0), Vector2(0.10, 0.03)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.90, 0.60)), black, 20)
	kit.lathe(steel, PackedVector2Array([Vector2(0.10, 0.03), Vector2(0.09, 0.04), Vector2(0.0, 0.05)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.90, 0.60)), Color(0.90, 0.90, 0.86), 20)
	kit.commit(self).gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	var shine := MeshKit.new()
	shine.lathe(Materials.light("headlight", 3.5, 1.0), PackedVector2Array([Vector2(0.088, 0.0), Vector2(0.05, 0.012), Vector2(0.0, 0.015)]), Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0.90, 0.648)), Color(1.0, 0.90, 0.68), 18)
	_glow = shine.commit(self)
	_glow.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	for z: float in [0.70, -0.60]:
		_wheels.append(_wheel(Vector3(0, WHEEL, z)))
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.5, 1.1, 1.9)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = Vector3(0, 0.55, 0)
	_solid.collision_layer = 4
	_solid.collision_mask = 0
	_solid.add_child(collision)
	add_child(_solid)


func _wheel(at: Vector3) -> Node3D:
	var kit := MeshKit.new()
	var tyre := PackedVector3Array()
	var rim := PackedVector3Array()
	for k in 29:
		var way := Vector3(0, cos(TAU * k / 28), sin(TAU * k / 28))
		tyre.append(way * (WHEEL - 0.035))
		rim.append(way * (WHEEL - 0.075))
	kit.tube(Materials.moving(Materials.clay()), tyre, PackedFloat32Array([0.040]), Color(0.07, 0.07, 0.07), 9)
	kit.tube(Materials.moving(Materials.iron()), rim, PackedFloat32Array([0.013]), Color(0.80, 0.80, 0.78), 6)
	for k in 14:
		var a := TAU * k / 14
		kit.tube(Materials.moving(Materials.iron()), PackedVector3Array([Vector3((k % 2) * 0.05 - 0.025, 0, 0), Vector3(0, cos(a), sin(a)) * (WHEEL - 0.08)]), PackedFloat32Array([0.003]), Color(0.76, 0.76, 0.74), 4)
	kit.lathe(Materials.moving(Materials.iron()), PackedVector2Array([Vector2(0.0, -0.07), Vector2(0.05, -0.05), Vector2(0.05, 0.05), Vector2(0.0, 0.07)]), Transform3D(Basis(Vector3.BACK, PI / 2), Vector3.ZERO), Color(0.55, 0.55, 0.54), 14)
	var wheel := Node3D.new()
	wheel.position = at
	kit.commit(wheel).gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	add_child(wheel)
	return wheel


func _guard(kit: MeshKit, paint: Material, middle: Vector3, color: Color) -> void:
	for k in 9:
		var a := lerpf(-0.9, 1.0, k / 9.0)
		var b := lerpf(-0.9, 1.0, (k + 1) / 9.0)
		var points: Array[Vector3] = []
		for corner: Vector2 in [Vector2(-0.058, a), Vector2(-0.058, b), Vector2(0.058, b), Vector2(0.058, a)]:
			points.append(middle + Vector3(corner.x, cos(corner.y) * (WHEEL + 0.045), -sin(corner.y) * (WHEEL + 0.045) * signf(middle.z) * -1.0))
		kit.quad(paint, points, color)
		points.reverse()
		kit.quad(paint, points, color.darkened(0.4))


func _blob(kit: MeshKit, material: Material, at: Vector3, size: Vector3, color: Color) -> void:
	var line := PackedVector2Array()
	for k in 11:
		var a := PI * k / 10 - PI / 2
		line.append(Vector2(pow(cos(a), 0.65), sin(a)))
	kit.lathe(material, line, Transform3D(Basis(Vector3(size.x, 0, 0), Vector3(0, 0, size.z), Vector3(0, -size.y, 0)), at), color, 20)


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
