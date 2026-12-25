@tool
class_name OldNeem
extends StaticBody3D
## A big neem tree with a round seat of brick and plaster around its foot. Another seed gives another tree.

const BARK := Color(0.56, 0.51, 0.45)

@export var tree_seed := 5:
	set(value):
		tree_seed = value
		if is_node_ready():
			_grow()
## A tree in the lane has a round seat. One in a yard has none, and its shadow, that nobody sees, is not drawn.
@export var seat := true
## With a colour, it is a flowering tree, such as a gulmohar: clouds of flowers on top of the crown.
@export var blossom := Color(0, 0, 0, 0)

var _random := RandomNumberGenerator.new()
var _leaves: Array[Transform3D] = []


func _ready() -> void:
	_grow()


func _grow() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_random.seed = tree_seed
	_leaves.clear()
	var kit := MeshKit.new()
	_trunk(kit)
	if seat:
		_seat(kit)
	kit.commit(self)
	_crown()
	_collide(0.24, 3.0)
	if seat:
		_collide(0.86, 0.46)


func _trunk(kit: MeshKit) -> void:
	var ground := 0.0 if not seat else 0.42
	for i in 7:  # roots that spread at the foot
		var a := TAU * i / 7 + _random.randf_range(-0.3, 0.3)
		var out := Vector3(cos(a), 0, sin(a))
		kit.tube(Materials.bark(), PackedVector3Array([Vector3.UP * 0.95 + out * 0.09, Vector3.UP * 0.62 + out * 0.20, Vector3.UP * ground + out * 0.46]),
			PackedFloat32Array([0.12, 0.10, 0.03]), BARK, 7)
	var path := PackedVector3Array([Vector3(0, minf(ground, 0.3), 0), Vector3(0.03, 1.0, 0.02), Vector3(0.12, 1.8, -0.05), Vector3(0.10, 2.6, 0.04)])
	kit.tube(Materials.bark(), path, PackedFloat32Array([0.27, 0.215, 0.19, 0.175]), BARK, 14)
	var top := path[path.size() - 1]
	for i in 5:
		var a := TAU * i / 5 + _random.randf_range(-0.35, 0.35)
		_branch(kit, top - Vector3.UP * 0.1, Vector3(cos(a) * 0.8, _random.randf_range(0.65, 1.2), sin(a) * 0.8).normalized(), _random.randf_range(1.5, 2.1), 0.105, 0)


func _branch(kit: MeshKit, from: Vector3, way: Vector3, length: float, thickness: float, depth: int) -> void:
	var path := PackedVector3Array([from])
	var radii := PackedFloat32Array([thickness])
	var at := from
	for i in 4:
		way = (way + _any_way() * 0.22 + Vector3.UP * 0.07).normalized()
		at += way * length / 4
		path.append(at)
		radii.append(thickness * lerpf(1.0, 0.55, (i + 1) / 4.0))
		if depth > 0:
			for k in depth * 2:
				_leaf(at + _any_way() * 0.22 * depth, way)
	kit.tube(Materials.bark(), path, radii, BARK, 8 if depth == 0 else 5)
	if depth == 3:
		return
	for i in 3 if depth < 2 else 2:
		var turned := (way + _any_way() * 0.95).normalized()
		_branch(kit, path[4 - (i % 2)], turned, length * _random.randf_range(0.58, 0.78), thickness * 0.52, depth + 1)


func _leaf(at: Vector3, way: Vector3) -> void:
	if at.y < 2.9:
		return
	var up := (way * 0.6 + _any_way() * 0.9 + Vector3.DOWN * 0.25).normalized()
	var side := up.cross(_any_way()).normalized()
	var size := _random.randf_range(0.55, 0.95)
	_leaves.append(Transform3D(Basis(side, up, side.cross(up)) * size, at))


func _crown() -> void:
	var middle := Vector3.ZERO
	for leaf in _leaves:
		middle += leaf.origin / _leaves.size()
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for turn: float in [0.0, PI / 2]:
		var side := Vector3(cos(turn), 0, sin(turn)) * 0.5
		var corners: Array[Vector3] = [-side, side, side + Vector3.UP, Vector3.UP - side]
		var uvs: Array[Vector2] = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for i: int in [0, 2, 1, 0, 3, 2]:
			tool.set_uv(uvs[i])
			tool.set_normal(side.cross(Vector3.UP).normalized())
			tool.add_vertex(corners[i])
	var card := tool.commit()
	var material: ShaderMaterial = Materials.leaves().duplicate()
	material.set_shader_parameter("middle", to_global(middle - Vector3.UP * 0.8) if is_inside_tree() else middle)
	card.surface_set_material(0, material)
	var crown := MultiMesh.new()
	crown.transform_format = MultiMesh.TRANSFORM_3D
	crown.use_colors = true
	crown.mesh = card
	crown.instance_count = _leaves.size()
	for i in _leaves.size():
		crown.set_instance_transform(i, _leaves[i])
		var light := clampf(0.80 + (_leaves[i].origin.y - middle.y) * 0.10, 0.6, 1.0) * _random.randf_range(0.85, 1.05)
		crown.set_instance_color(i, Color(light, light, light * 0.95))
	var part := MultiMeshInstance3D.new()
	part.multimesh = crown
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	if blossom.a > 0.0:
		_blossom(middle)
	if seat or blossom.a > 0.0:
		_shade()


## The shadow comes from a fifth of the leaves, drawn larger. It looks the same on the ground and costs much less.
func _shade() -> void:
	var few := MultiMesh.new()
	few.transform_format = MultiMesh.TRANSFORM_3D
	few.mesh = Greenery._twig("leaf")
	few.instance_count = _leaves.size() / 5
	for i in few.instance_count:
		few.set_instance_transform(i, _leaves[i * 5].scaled_local(Vector3.ONE * 9.0))
	var part := MultiMeshInstance3D.new()
	part.multimesh = few
	var plain := StandardMaterial3D.new()
	plain.cull_mode = BaseMaterial3D.CULL_DISABLED
	part.material_override = plain
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(part)


func _blossom(middle: Vector3) -> void:
	var hedge := Greenery.Hedge.new()
	for leaf in _leaves:
		var out := (leaf.origin - middle).normalized()
		if out.y < -0.1 or _random.randf() < 0.25:
			continue
		for i in 7:
			var turn := Basis(Quaternion(Vector3.UP, (out + _any_way() * 0.5).normalized())) * Basis(Vector3.UP, _random.randf() * TAU)
			hedge.flowers.append(Transform3D(turn * _random.randf_range(1.0, 1.8), leaf.origin + out * 0.25 + _any_way() * 0.34))
			hedge.paints.append(blossom.lerp(blossom.lightened(0.35), _random.randf()).darkened(_random.randf() * 0.15))
	hedge.commit(self, 90.0, false)


func _seat(kit: MeshKit) -> void:
	var profile := PackedVector2Array([Vector2(0.88, 0.0), Vector2(0.85, 0.05), Vector2(0.84, 0.36), Vector2(0.90, 0.38), Vector2(0.905, 0.43),
		Vector2(0.88, 0.46), Vector2(0.62, 0.465), Vector2(0.58, 0.42), Vector2(0.0, 0.43)])
	kit.lathe(Materials.plaster(), profile, Transform3D(), Color(0.86, 0.80, 0.70), 36)


func _collide(radius: float, high: float) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = high
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = high / 2
	add_child(collision)


func _any_way() -> Vector3:
	return Vector3(_random.randfn(), _random.randfn(), _random.randfn()).normalized()
