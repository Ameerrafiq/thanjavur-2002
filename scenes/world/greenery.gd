class_name Greenery
extends RefCounted
## Plants that soften the town: creepers with flowers over walls and roofs, pots with plants, and banana trees.
## Leaves are drawn as many copies of one small twig, so a whole creeper is cheap.

const LEAF: Array[Color] = [Color(0.20, 0.36, 0.13), Color(0.32, 0.47, 0.17), Color(0.44, 0.53, 0.22)]
const MAGENTA := Color(0.80, 0.16, 0.42)
const ORANGE := Color(0.93, 0.46, 0.14)
const WHITE := Color(0.93, 0.88, 0.80)

static var _twigs: Dictionary = {}


## A creeper along a line of points in the space of "parent". "full" is the number of twigs per metre.
static func creeper(parent: Node3D, path: PackedVector3Array, flower: Color, random: RandomNumberGenerator, full := 46, thick := 0.24) -> void:
	var stems := MeshKit.new()
	var leaves: Array[Transform3D] = []
	var flowers: Array[Transform3D] = []
	var greens: Array[Color] = []
	var paints: Array[Color] = []
	for i in path.size() - 1:
		var a := path[i]
		var b := path[i + 1]
		stems.tube(Materials.bark(), PackedVector3Array([a, a.lerp(b, 0.5) + _any(random) * 0.07, b]), PackedFloat32Array([0.022, 0.018, 0.015]), Color(0.46, 0.38, 0.30), 5)
		for k in roundi(a.distance_to(b) * full):
			var out := _any(random) * thick * absf(random.randfn(0.5, 0.35))
			out.y = out.y * 0.8 - (0.55 * random.randf() * random.randf() if random.randf() < 0.45 else 0.0)  # some hang down
			var at := a.lerp(b, random.randf()) + out
			var turn := Basis(Vector3.UP, random.randf() * TAU) * Basis(Vector3.RIGHT, random.randf_range(-0.9, 0.9))
			if random.randf() < 0.36:
				flowers.append(Transform3D(turn * random.randf_range(0.8, 1.35), at + out.normalized() * 0.05))
				paints.append(flower.lerp(flower.lightened(0.35), random.randf()))
			else:
				leaves.append(Transform3D(turn * random.randf_range(0.8, 1.4), at))
				greens.append(LEAF[random.randi() % 3])
	stems.commit(parent)
	var middle := Vector3.ZERO
	for point in path:
		middle += point / path.size()
	_many(parent, _twig("leaf"), leaves, greens, middle)
	_many(parent, _twig("flower"), flowers, paints, middle)


## A clay or tin pot with a plant. "kind" 0 is a round bush, 1 has long leaves, 2 has flowers.
static func pot_plant(kit: MeshKit, parent: Node3D, at: Transform3D, kind: int, random: RandomNumberGenerator) -> void:
	var clay := Color(0.66, 0.32, 0.20).lerp(Color(0.52, 0.28, 0.20), random.randf())
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0, 0), Vector2(0.085, 0.0), Vector2(0.125, 0.20), Vector2(0.145, 0.205), Vector2(0.148, 0.245), Vector2(0.125, 0.25), Vector2(0.115, 0.21), Vector2(0, 0.205)]), at, clay, 16)
	if kind == 1:
		for i in 13:
			var a := i * 2.4
			var out := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-sin(a), 0, cos(a)) * 0.02
			var rise := random.randf_range(0.30, 0.55)
			var points: Array[Vector3] = [Vector3(0, 0.2, 0), out * 0.08 + Vector3.UP * (0.2 + rise * 0.6), out * 0.24 + Vector3.UP * (0.2 + rise)]
			_blade(kit, at, points, side, LEAF[i % 3])
		return
	var leaves: Array[Transform3D] = []
	var greens: Array[Color] = []
	var flowers: Array[Transform3D] = []
	var paints: Array[Color] = []
	var color: Color = [MAGENTA, ORANGE, WHITE][random.randi() % 3]
	for i in 44:
		var place := Vector3(0, 0.42, 0) + _any(random) * random.randf_range(0.05, 0.19)
		var turn := Basis(Vector3.UP, random.randf() * TAU) * Basis(Vector3.RIGHT, random.randf_range(-0.6, 0.9))
		if kind == 2 and i % 4 == 0:
			flowers.append(at * Transform3D(turn, place * Vector3(1.1, 1.05, 1.1)))
			paints.append(color)
		else:
			leaves.append(at * Transform3D(turn * random.randf_range(0.7, 1.1), place))
			greens.append(LEAF[random.randi() % 3])
	var middle := at * Vector3(0, 0.30, 0)
	_many(parent, _twig("leaf"), leaves, greens, middle)
	_many(parent, _twig("flower"), flowers, paints, middle)


## Collects the leaves of many bushes, so that all of them in a piece of the street are drawn at once.
class Hedge:
	var leaves: Array[Transform3D] = []
	var greens: Array[Color] = []
	var flowers: Array[Transform3D] = []
	var paints: Array[Color] = []

	func commit(parent: Node3D, seen_from := 46.0, shadow := true) -> void:
		for part: Array in [["leaf", leaves, greens], ["flower", flowers, paints]]:
			if (part[1] as Array).is_empty():
				continue
			var made := Greenery._copies(Greenery._twig(part[0]), part[1], part[2])
			made.material_override = Greenery.leaf_material()
			made.visibility_range_end = seen_from
			made.visibility_range_end_margin = 5.0
			if not shadow:
				made.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parent.add_child(made)


## A round bush of size "high". Kinds: 0 green, 1 croton with yellow and red leaves, 2 with flowers, 3 loose and tall.
static func bush(hedge: Hedge, at: Transform3D, high: float, kind: int, random: RandomNumberGenerator) -> void:
	var green := LEAF[random.randi() % 3].lerp(Color(0.18, 0.40, 0.20), random.randf() * 0.6)
	var flower: Color = [MAGENTA, ORANGE, WHITE, Color(0.86, 0.10, 0.12), Color(0.96, 0.78, 0.18)][random.randi() % 5]
	var wide := 0.62 if kind != 3 else 0.42
	for i in roundi(30 + 190 * high * high):
		var way := _any(random)
		way.y = absf(way.y) * 1.1 - 0.12
		var lumps := 0.82 + 0.20 * sin(way.x * 5.0 + high * 40.0) * sin(way.z * 4.0 + way.y * 3.0)
		var place := way * Vector3(wide, 0.92, wide) * high * lumps * (1.0 if i % 4 else 0.7)
		var turn := Basis(Quaternion(Vector3.UP, (way + _any(random) * 0.45).normalized())) * Basis(Vector3.UP, random.randf() * TAU)
		var size := random.randf_range(1.0, 1.7) * lerpf(0.9, 1.5, clampf(high, 0.0, 1.0))
		if kind == 2 and i % 6 == 0 and way.y > 0.0:
			hedge.flowers.append(at * Transform3D(turn * size * 1.15, place * 1.05))
			hedge.paints.append(flower.lerp(flower.lightened(0.3), random.randf()))
			continue
		hedge.leaves.append(at * Transform3D(turn * size, place + Vector3.UP * 0.02))
		var light := lerpf(0.55, 1.15, clampf(place.y / high, 0.0, 1.0))  # dark at the foot, bright on top
		var color := green
		if kind == 1:
			color = [Color(0.72, 0.62, 0.14), Color(0.62, 0.16, 0.12), Color(0.36, 0.44, 0.14), Color(0.80, 0.42, 0.12)][random.randi() % 4]
		hedge.greens.append(Color(color.r * light, color.g * light, color.b * light))


## Banana trees for a yard: big torn leaves that show above a wall.
static func banana(parent: Node3D, at: Transform3D, random: RandomNumberGenerator, high := 2.6) -> void:
	var kit := MeshKit.new()
	kit.tube(Materials.clay(), PackedVector3Array([at * Vector3.ZERO, at * Vector3(0.05, high * 0.6, 0), at * Vector3(0.02, high, 0.04)]), PackedFloat32Array([0.14, 0.11, 0.06]), Color(0.46, 0.50, 0.24), 10)
	for i in 8:
		var a := i * 2.4 + random.randf_range(-0.3, 0.3)
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a))
		var long := random.randf_range(1.5, 2.1)
		var rise := lerpf(1.25, 0.35, i / 7.0)
		var green := Color(0.30, 0.47, 0.16).lerp(Color(0.52, 0.58, 0.22), random.randf())
		var row := func(t: float) -> Vector3: return Vector3(0.02, high - 0.1, 0.04) + out * long * t * 0.85 + Vector3.UP * long * (rise * t - 0.95 * t * t)
		for k in 14:
			var t := k / 14.0
			var u := (k + 1) / 14.0
			var from: Vector3 = row.call(t)
			var to: Vector3 = row.call(u)
			var wide := 0.30 * sqrt(sin(PI * clampf(t * 0.93 + 0.05, 0.0, 1.0)))
			var wider := 0.30 * sqrt(sin(PI * clampf(u * 0.93 + 0.05, 0.0, 1.0)))
			var torn := 0.86 if random.randf() < 0.4 else 1.0
			for way: float in [-1.0, 1.0]:
				var droop := Vector3.DOWN * 0.10
				var corners: Array[Vector3] = [at * from, at * (from + side * way * wide + droop), at * (from.lerp(to, torn) + side * way * wider + droop), at * to]
				kit.quad(leaf_material(), corners, green.lightened(0.05 * (k % 2)))
	kit.commit(parent).gi_mode = GeometryInstance3D.GI_MODE_DISABLED


static func _blade(kit: MeshKit, at: Transform3D, points: Array[Vector3], side: Vector3, color: Color) -> void:
	kit.quad(leaf_material(), [at * (points[0] - side), at * (points[0] + side), at * (points[1] + side), at * (points[1] - side)], color)
	kit.quad(leaf_material(), [at * (points[1] - side), at * (points[1] + side), at * (points[2] + side * 0.1), at * (points[2] - side * 0.1)], color.lightened(0.1))


static func leaf_material() -> ShaderMaterial:
	if not _twigs.has("material"):
		var material: ShaderMaterial = Materials.plants().duplicate()
		material.set_shader_parameter("roundness", 0.0)
		material.set_shader_parameter("sway", 0.03)
		_twigs["material"] = material
	return _twigs["material"]


## One twig: five folded leaves, or three papery bracts around a small white flower. White, because every copy gets its own colour.
static func _twig(kind: String) -> ArrayMesh:
	if _twigs.has(kind):
		return _twigs[kind]
	if kind in ["bloom", "petal"]:
		_twigs[kind] = _bloom(5 if kind == "bloom" else 1)
		return _twigs[kind]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 5 if kind == "leaf" else 3
	for i in count:
		var a := TAU * i / count + (0.3 if i % 2 else 0.0)
		var out := (Vector3(cos(a), 0.35 + 0.25 * (i % 2), sin(a))).normalized()
		var side := Vector3(-sin(a), 0, cos(a))
		var long := 0.085 if kind == "leaf" else 0.055
		var wide := 0.026 if kind == "leaf" else 0.030
		var foot := out * 0.008
		var tip := out * long + Vector3.DOWN * long * 0.26
		for half: float in [-1.0, 1.0]:  # each half is round: narrow at the stalk, wide below the middle, then a point
			var near := out * long * 0.30 + side * half * wide * 0.86 + Vector3.UP * (0.006 + wide * 0.32)
			var beyond := out * long * 0.66 + side * half * wide * 0.80 + Vector3.UP * wide * 0.16
			var normal := (near - foot).cross(tip - foot).normalized()
			normal = normal if normal.y > 0 else -normal
			for corner: Array in [[foot, 0.0], [near, 0.35], [beyond, 0.75], [foot, 0.0], [beyond, 0.75], [tip, 1.0]]:
				tool.set_uv(Vector2(0, corner[1]))
				tool.set_normal((normal + side * half * 0.25).normalized())
				tool.set_color(Color.WHITE)
				tool.add_vertex(corner[0])
	_twigs[kind] = tool.commit()
	return _twigs[kind]


## An open flower: round petals like a cup, lighter at the heart. One petal alone is what falls from the tree.
static func _bloom(petals: int) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in petals:
		var a := TAU * i / petals
		var out := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a)) * 0.026
		var heart := out * 0.003
		var left := out * 0.036 + Vector3.UP * 0.024 - side
		var right := out * 0.036 + Vector3.UP * 0.024 + side
		var tip := out * 0.062 + Vector3.UP * 0.021
		for corner: Array in [[heart, 0.1], [left, 0.7], [right, 0.7], [left, 0.7], [tip, 1.0], [right, 0.7]]:
			tool.set_uv(Vector2(0, corner[1]))
			tool.set_normal((Vector3.UP - out * 0.5 + (corner[0] as Vector3) * 9.0).normalized())
			tool.set_color(Color(1.0, 1.0, 0.92) if corner[1] > 0.5 else Color(1.0, 0.80, 0.62))
			tool.add_vertex(corner[0])
	return tool.commit()


static func _many(parent: Node3D, twig: ArrayMesh, spots: Array[Transform3D], colors: Array[Color], middle: Vector3) -> void:
	if spots.is_empty():
		return
	var part := _copies(twig, spots, colors)
	var material: ShaderMaterial = leaf_material().duplicate()
	material.set_shader_parameter("roundness", 0.55)
	material.set_shader_parameter("middle", parent.to_global(middle - Vector3.UP * 0.4) if parent.is_inside_tree() else middle)
	part.material_override = material
	part.visibility_range_end = 60.0
	part.visibility_range_end_margin = 5.0
	parent.add_child(part)


static func _copies(twig: ArrayMesh, spots: Array[Transform3D], colors: Array[Color]) -> MultiMeshInstance3D:
	var copies := MultiMesh.new()
	copies.transform_format = MultiMesh.TRANSFORM_3D
	copies.use_colors = true
	copies.mesh = twig
	copies.instance_count = spots.size()
	for i in spots.size():
		copies.set_instance_transform(i, spots[i])
		copies.set_instance_color(i, colors[i])
	var part := MultiMeshInstance3D.new()
	part.multimesh = copies
	part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return part


static func _any(random: RandomNumberGenerator) -> Vector3:
	return Vector3(random.randfn(), random.randfn(), random.randfn()).normalized()
