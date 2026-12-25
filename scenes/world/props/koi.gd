@tool
class_name Koi
extends MultiMeshInstance3D
## Koi that swim around in a pond. They keep a little distance, turn at the edge, come up to people who sit still,
## and flee when something falls into the water. The shader bends their bodies.

const COUNT := 26
const NEAR := 45.0

var area := Vector2(10, 7)
## A round place in the middle where they cannot go.
var stay_out := 0.0

var _at := PackedVector3Array()
var _heading := PackedFloat32Array()
var _speed := PackedFloat32Array()
var _goal := PackedVector3Array()
var _size := PackedFloat32Array()
var _stroke := PackedFloat32Array()
var _afraid := 0.0
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = 31
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = _fish()
	multimesh.instance_count = COUNT
	multimesh.custom_aabb = AABB(Vector3(-area.x / 2 - 1, -2, -area.y / 2 - 1), Vector3(area.x + 2, 2.5, area.y + 2))
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visibility_range_end = NEAR
	for i in COUNT:
		_at.append(_anywhere())
		_goal.append(_anywhere())
		_heading.append(_random.randf() * TAU)
		_speed.append(0.3)
		_size.append(_random.randf_range(0.75, 1.35))
		_stroke.append(_random.randf() * 9.0)
	_draw(0.0)


## Something fell into the water: everybody away from there.
func flee(from: Vector3) -> void:
	var here := to_local(from)
	_afraid = 1.0
	for i in COUNT:
		var away := (_at[i] - here) * Vector3(1, 0, 1)
		if away.length() < 5.0:
			_goal[i] = _inside(_at[i] + away.normalized() * 5.0)
			_speed[i] = 2.4


func _anywhere() -> Vector3:
	return _inside(Vector3(_random.randf_range(-0.5, 0.5) * area.x, _random.randf_range(-0.75, -0.22), _random.randf_range(-0.5, 0.5) * area.y))


func _inside(at: Vector3) -> Vector3:
	at.x = clampf(at.x, -area.x / 2, area.x / 2)
	at.z = clampf(at.z, -area.y / 2, area.y / 2)
	var flat := Vector2(at.x, at.z)
	if flat.length() < stay_out:
		flat = (flat if flat.length() > 0.01 else Vector2.RIGHT).normalized() * stay_out
	return Vector3(flat.x, at.y, flat.y)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var eye := get_viewport().get_camera_3d()
	if not eye or eye.global_position.distance_to(global_position) > NEAR:
		return
	_afraid = move_toward(_afraid, 0.0, delta * 0.35)
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var visitor := to_local(player.global_position) if player else Vector3(999, 0, 0)
	var calm := player and _afraid == 0.0 and (player as Player).velocity.length() < 0.3 and absf(visitor.x) < area.x / 2 + 3.5 and absf(visitor.z) < area.y / 2 + 3.5
	for i in COUNT:
		var way := (_goal[i] - _at[i]) * Vector3(1, 0, 1)
		if way.length() < 0.5 or _random.randf() < 0.002:
			_goal[i] = _inside(visitor * Vector3(1, 0, 1) + Vector3(_random.randf_range(-1.6, 1.6), -0.16, _random.randf_range(-1.6, 1.6))) if calm and i % 3 else _anywhere()
		for k in COUNT:  # not through each other
			var apart := (_at[i] - _at[k]) * Vector3(1, 0, 1)
			if k != i and apart.length() < 0.5:
				way += apart.normalized() * (0.5 - apart.length()) * 6.0
		_heading[i] = lerp_angle(_heading[i], atan2(way.x, way.z), 1.0 - exp(-(1.6 + 3.0 * _afraid) * delta))
		_speed[i] = lerpf(_speed[i], 0.28 + 0.16 * sin(_stroke[i] * 0.21), 1.0 - exp(-0.9 * delta))
		var next := _at[i] + Vector3(sin(_heading[i]), 0, cos(_heading[i])) * _speed[i] * delta
		next.y = lerpf(next.y, _goal[i].y, 0.4 * delta)
		_at[i] = _inside(next)
	_draw(delta)


func _draw(delta: float) -> void:
	for i in COUNT:
		_stroke[i] += delta * (3.0 + _speed[i] * 9.0)
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _heading[i]).scaled(Vector3.ONE * _size[i]), _at[i]))
		multimesh.set_instance_custom_data(i, Color(_stroke[i], i % 5, i * 0.37, 0.05 + _speed[i] * 0.05))


## A koi of half a metre, that looks to +Z.
func _fish() -> ArrayMesh:
	var material := Materials.shader("koi")
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := [[0.27, 0.004, 0.004], [0.25, 0.030, 0.030], [0.19, 0.050, 0.055], [0.10, 0.062, 0.075], [0.0, 0.060, 0.078], [-0.10, 0.042, 0.055], [-0.19, 0.018, 0.028], [-0.23, 0.008, 0.024]]
	const AROUND := 10
	for row: Array in half:
		for k in AROUND + 1:
			var a := TAU * k / AROUND
			tool.set_uv(Vector2(float(k) / AROUND, 0.0))
			tool.set_normal(Vector3(cos(a), sin(a), 0.0))
			tool.add_vertex(Vector3(cos(a) * row[1], sin(a) * row[2], row[0]))
	for r in half.size() - 1:
		for k in AROUND:
			var a := r * (AROUND + 1) + k
			for index: int in [a, a + 1, a + AROUND + 1, a + 1, a + AROUND + 2, a + AROUND + 1]:
				tool.add_index(index)
	var first := half.size() * (AROUND + 1)
	# tail, back fin and the two fins at the chest: thin and seen from both sides (UV.y = 1)
	var fins: Array[Array] = [
		[Vector3(0, 0, -0.21), Vector3(0, 0.075, -0.36), Vector3(0, 0.01, -0.30)], [Vector3(0, 0, -0.21), Vector3(0, 0.01, -0.30), Vector3(0, -0.075, -0.36)],
		[Vector3(0, 0.070, 0.07), Vector3(0, 0.125, 0.0), Vector3(0, 0.055, -0.10)],
		[Vector3(0.05, -0.03, 0.14), Vector3(0.15, -0.05, 0.05), Vector3(0.055, -0.035, 0.07)], [Vector3(-0.05, -0.03, 0.14), Vector3(-0.055, -0.035, 0.07), Vector3(-0.15, -0.05, 0.05)]]
	for fin in fins:
		for corner: Vector3 in fin:
			tool.set_uv(Vector2(0, 1))
			tool.set_normal(Vector3.UP)
			tool.add_vertex(corner)
			tool.add_index(first)
			first += 1
	tool.set_material(material)
	return tool.commit()
