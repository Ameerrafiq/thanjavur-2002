@tool
class_name StreetTree
extends StaticBody3D
## A big tree with real branches (TreeGrowth), leaves on its twigs, and blossom. It grows around the houses, not through them.
## In the lane it has a round seat of brick and plaster around its foot. Another seed gives another tree.

enum Kind { NEEM, GULMOHAR, COPPERPOD, PINK_TRUMPET }

const BARK := Color(0.56, 0.51, 0.45)
## middle and size of the crown, height of the stem, radius of the foot, points of light, leaf cards, flowers and how many in a bunch, size of a flower, colour.
const KINDS := {
	Kind.NEEM: {"middle": 5.3, "size": Vector3(3.1, 2.3, 3.1), "stem": 2.5, "foot": 0.25, "light": 560, "leaves": 2000, "flowers": 1400, "bunch": 5, "large": 0.55, "color": Color(0.94, 0.90, 0.72)},
	Kind.GULMOHAR: {"middle": 5.0, "size": Vector3(3.9, 1.35, 3.9), "stem": 2.4, "foot": 0.24, "light": 520, "leaves": 800, "flowers": 5400, "bunch": 18, "large": 1.55, "color": Color(0.90, 0.17, 0.06)},
	Kind.COPPERPOD: {"middle": 5.5, "size": Vector3(2.8, 2.2, 2.8), "stem": 2.6, "foot": 0.22, "light": 480, "leaves": 900, "flowers": 5200, "bunch": 20, "large": 1.15, "color": Color(0.98, 0.72, 0.08)},
	Kind.PINK_TRUMPET: {"middle": 5.4, "size": Vector3(2.8, 2.3, 2.8), "stem": 2.4, "foot": 0.21, "light": 480, "leaves": 130, "flowers": 4000, "bunch": 22, "large": 1.20, "color": Color(0.93, 0.44, 0.62)},
}

@export var kind := Kind.NEEM:
	set(value):
		kind = value
		if is_node_ready():
			_grow()
@export var tree_seed := 5:
	set(value):
		tree_seed = value
		if is_node_ready():
			_grow()
## A tree in the lane has a round seat. One in a yard has none, and its shadow, that nobody sees, is not drawn.
@export var seat := true

## The skeleton, for the tests.
var growth: TreeGrowth

var _random := RandomNumberGenerator.new()
var _leaves: Array[Transform3D] = []
var _houses: Array[House] = []


func _ready() -> void:
	_grow()


func _grow() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_random.seed = tree_seed
	_leaves.clear()
	_houses.clear()
	for house: House in get_tree().get_nodes_in_group("houses"):
		if house.global_position.distance_to(global_position) < 14.0:
			_houses.append(house)
	var nature: Dictionary = KINDS[kind]
	var middle := Vector3(0, nature.middle, 0)
	growth = TreeGrowth.new(_stem(nature.stem), _light(middle, nature.size, nature.light), nature.foot, 0.05 if kind == Kind.GULMOHAR else 0.14, _random)
	var kit := MeshKit.new()
	_wood(kit)
	if seat:
		_seat(kit)
	kit.commit(self)
	_crown(middle, nature.leaves)
	_blossom(middle, nature)
	if seat or kind != Kind.NEEM:
		_shade()
	_collide(0.24, 3.0)
	if seat:
		_collide(0.86, 0.46)


func _stem(high: float) -> PackedVector3Array:
	var lean := Vector3(_random.randf_range(-0.16, 0.16), 0, _random.randf_range(-0.16, 0.16))
	var path := PackedVector3Array()
	for i in 9:
		var t := i / 8.0
		path.append(Vector3.UP * lerpf(0.05, high, t) + lean * sin(t * PI * 0.8) + Vector3(sin(t * 7.0), 0, cos(t * 6.0) - 1.0) * 0.025)
	return path


## Points that fill the crown, more of them near its skin, and none where a house stands.
func _light(middle: Vector3, size: Vector3, count: int) -> PackedVector3Array:
	var points := PackedVector3Array()
	for i in count * 3:
		if points.size() == count:
			break
		var way := _any_way()
		if way.y < 0.0:
			way.y *= 0.72
		var lumps := 0.86 + 0.18 * sin(way.x * 4.3 + tree_seed) * sin(way.z * 3.7 + way.y * 2.0 + tree_seed)
		var point := middle + way * size * lumps * pow(_random.randf(), 0.42)
		if not _in_house(point):
			points.append(point)
	return points


## Inside a house, on its porch, or where people walk on its terrace.
func _in_house(point: Vector3) -> bool:
	for house in _houses:
		var here := house.global_transform.affine_inverse() * (global_transform * point)
		if absf(here.x) < house.width / 2 + 0.3 and here.z < 0.35 and here.z > -house.depth - 0.3 and here.y < house.height() + (2.3 if house.floors == 1 else 1.0):
			return true
		if absf(here.x) < house.width / 2 + 0.2 and here.z > 0.0 and here.z < 1.7 and here.y < 3.1:
			return true
	return false


func _wood(kit: MeshKit) -> void:
	var bark := Materials.bark()
	var ground := 0.42 if seat else 0.0
	for i in 7:  # roots that spread at the foot
		var a := TAU * i / 7 + _random.randf_range(-0.3, 0.3)
		var out := Vector3(cos(a), 0, sin(a))
		kit.tube(bark, PackedVector3Array([Vector3.UP * 0.95 + out * 0.08, Vector3.UP * 0.62 + out * 0.19, Vector3.UP * ground + out * 0.46]),
			PackedFloat32Array([0.11, 0.10, 0.03]), BARK, 7)
	for line in growth.branches():
		var path := PackedVector3Array()
		var radii := PackedFloat32Array()
		var own := growth.thick[line[1]]
		for i in line:
			path.append(growth.at[i])
			radii.append(minf(growth.thick[i], own * 1.25))  # a side branch starts as a collar on the thicker one
		radii[radii.size() - 1] *= 0.4
		kit.tube(bark, path, radii, BARK, 14 if own > 0.15 else 8 if own > 0.06 else 5 if own > 0.025 else 3)


## Leaves only grow on thin twigs, so the branches stay in sight.
func _crown(middle: Vector3, count: int) -> void:
	var twigs: Array[int] = []
	for i in growth.at.size():
		if growth.twigs[i] <= 4 and growth.at[i].y > 2.7:
			twigs.append(i)
	for n in count:
		var i := twigs[n % twigs.size()]
		var place := growth.at[i] + _any_way() * _random.randf_range(0.02, 0.20)
		# few leaves low and deep in the crown: from the street you look up into the branches
		var depth := ((place - middle) / (KINDS[kind].size as Vector3))
		if _random.randf() > smoothstep(-0.75, 0.15, depth.y) + smoothstep(0.75, 1.0, depth.length()) * 0.5 or _in_house(place):
			continue
		var up := (growth.outward[i] * 0.7 + _any_way() * 0.75 + Vector3.DOWN * 0.25).normalized()
		var side := up.cross(_any_way()).normalized()
		_leaves.append(Transform3D(Basis(side, up, side.cross(up)) * _random.randf_range(0.42, 0.78), place))
	var material: ShaderMaterial = Materials.leaves().duplicate()
	material.set_shader_parameter("middle", to_global(middle - Vector3.UP * 0.8))
	var card := _card()
	card.surface_set_material(0, material)
	var greens: Array[Color] = []
	for leaf in _leaves:
		var light := clampf(0.80 + (leaf.origin.y - middle.y) * 0.10, 0.6, 1.0) * _random.randf_range(0.85, 1.05)
		greens.append(Color(light, light, light * 0.95))
	var part := Greenery._copies(card, _leaves, greens)
	part.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)


## Two crossed squares with a picture of a twig.
static func _card() -> ArrayMesh:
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
	return tool.commit()


## Flowers sit at the ends of the twigs, each kind in its own way.
func _blossom(middle: Vector3, nature: Dictionary) -> void:
	var color: Color = nature.color
	var spots: Array[Transform3D] = []
	var paints: Array[Color] = []
	var ends := growth.tips.filter(func(tip: int) -> bool:
		var up := (growth.at[tip] - middle).normalized().y
		return up > (-0.25 if kind == Kind.GULMOHAR else -0.6 if kind == Kind.COPPERPOD else -1.0) and not _in_house(growth.at[tip]))
	var bunches := mini(int(nature.flowers) / int(nature.bunch), ends.size())
	for k in bunches:
		var tip: int = ends[k * ends.size() / bunches]
		var end := growth.at[tip]
		var out := (end - middle).normalized()
		var tone := _random.randf_range(0.0, 0.30)
		for n in int(nature.bunch):
			var t := float(n) / float(nature.bunch)
			var way := _any_way()
			var place := end
			match kind:
				Kind.NEEM:  # a fine spray that hangs a little
					place += growth.outward[tip] * 0.24 * t + way * 0.07 + Vector3.DOWN * 0.10 * t
				Kind.GULMOHAR:  # a wide loose cushion around the end
					way = (way + Vector3.UP * 0.5 + out * 0.3).normalized()
					place += way * Vector3(0.34, 0.20, 0.34) * _random.randf_range(0.6, 1.0)
				Kind.COPPERPOD:  # candles that stand up, in groups of two
					var foot := Vector3(0.10 if n % 2 else -0.10, 0, 0.06 if n % 2 else -0.05)
					way = (way * Vector3(1, 0.3, 1) + Vector3.UP * 0.5)
					place += foot + Vector3.UP * (0.04 + 0.42 * t) + way * 0.055 * (1.15 - t)
				Kind.PINK_TRUMPET:  # a pompom
					way = (way + out * 0.45).normalized()
					place += out * 0.07 + way * _random.randf_range(0.05, 0.16)
			spots.append(Transform3D(Basis(Quaternion(Vector3.UP, way.normalized())) * Basis(Vector3.UP, _random.randf() * TAU) * _random.randf_range(0.8, 1.2) * nature.large, place))
			paints.append(color.lerp(color.lightened(0.45), tone + _random.randf_range(0.0, 0.15)).darkened(_random.randf() * 0.12))
	var part := Greenery._copies(Greenery._twig("bloom"), spots, paints)
	part.material_override = Greenery.leaf_material()
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.visibility_range_end = 30.0 if kind == Kind.NEEM else 95.0
	part.visibility_range_end_margin = 5.0
	add_child(part)
	if kind != Kind.NEEM:
		_falling(middle, nature.size, color)


## A few petals that let go and turn in the wind.
func _falling(middle: Vector3, size: Vector3, color: Color) -> void:
	var move := ParticleProcessMaterial.new()
	move.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	move.emission_box_extents = size * Vector3(0.8, 0.4, 0.8)
	move.direction = Vector3(1, -0.2, 0.4)
	move.spread = 50.0
	move.initial_velocity_min = 0.1
	move.initial_velocity_max = 0.5
	move.gravity = Vector3(0.10, -0.42, 0.05)
	move.damping_min = 0.1
	move.damping_max = 0.3
	move.particle_flag_rotate_y = true
	move.angle_max = 360.0
	move.angular_velocity_min = -160.0
	move.angular_velocity_max = 160.0
	move.turbulence_enabled = true
	move.turbulence_noise_strength = 0.5
	move.turbulence_noise_scale = 3.0
	move.scale_min = 0.8
	move.scale_max = 1.4
	move.color = color.lightened(0.12)
	var petals := GPUParticles3D.new()
	petals.amount = 26
	petals.lifetime = 5.5
	petals.preprocess = 5.0
	petals.process_material = move
	petals.draw_pass_1 = Greenery._twig("petal")
	petals.material_override = Greenery.leaf_material()
	petals.position = middle
	petals.visibility_aabb = AABB(Vector3(-6, -6, -6), Vector3(12, 9, 12))
	petals.visibility_range_end = 38.0
	petals.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(petals)


## The shadow comes from a few of the leaves, drawn larger. It looks the same on the ground and costs much less.
func _shade() -> void:
	var few: Array[Transform3D] = []
	var plain_colors: Array[Color] = []
	var every := maxi(1, growth.at.size() / 420)
	for i in range(0, growth.at.size(), every):
		if growth.twigs[i] <= 4 and growth.at[i].y > 2.7:
			few.append(Transform3D(Basis(Quaternion(Vector3.UP, _any_way())) * _random.randf_range(4.0, 7.0), growth.at[i]))
			plain_colors.append(Color.WHITE)
	var part := Greenery._copies(Greenery._twig("leaf"), few, plain_colors)
	var plain := StandardMaterial3D.new()
	plain.cull_mode = BaseMaterial3D.CULL_DISABLED
	part.material_override = plain
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	add_child(part)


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
