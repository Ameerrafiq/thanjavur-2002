@tool
class_name ShapeGrammar
extends RefCounted
## Grows a building from a plain box with rules. A rule has a name and gets a box: its place (the middle of its foot, +Z is
## the front) and its size. It splits the box into smaller boxes with other names, or puts a part there.
## Parts that come many times, such as pillars and figures, are drawn as copies of one mesh (instancing).

var kit := MeshKit.new()
var random := RandomNumberGenerator.new()

var _rules: Dictionary = {}
var _copies: Dictionary = {}  # mesh -> [places, colours]


func rule(symbol: StringName, what: Callable) -> void:
	_rules[symbol] = what


## Uses the rule for this box. "data" is passed on to it.
func grow(symbol: StringName, at: Transform3D, size: Vector3, data: Variant = null) -> void:
	if _rules.has(symbol):
		(_rules[symbol] as Callable).call(at, size, data)
	else:
		push_error("No rule for " + symbol)


## Forgets the rules. A rule that uses its own grammar keeps it alive, with all the raw data of the building: 25 MB for each house.
func forget() -> void:
	_rules.clear()


## Splits a box from left to right. A part is [rule, width]; a negative width is a share of what is left.
func row(at: Transform3D, size: Vector3, parts: Array, data: Variant = null) -> void:
	var x := -size.x / 2
	for part: Array in _measured(parts, size.x):
		grow(part[0], at.translated_local(Vector3(x + part[1] / 2, 0, 0)), Vector3(part[1], size.y, size.z), part[2] if part.size() > 2 else data)
		x += part[1]


## Splits a box from bottom to top. A part is [rule, height].
func stack(at: Transform3D, size: Vector3, parts: Array, data: Variant = null) -> void:
	var y := 0.0
	for part: Array in _measured(parts, size.y):
		grow(part[0], at.translated_local(Vector3(0, y, 0)), Vector3(size.x, part[1], size.z), part[2] if part.size() > 2 else data)
		y += part[1]


## Fills the width with equal boxes of about this width. The rule gets [number, how many] as data.
func repeat(at: Transform3D, size: Vector3, symbol: StringName, about: float) -> void:
	var count := maxi(1, roundi(size.x / about))
	for i in count:
		grow(symbol, at.translated_local(Vector3((i + 0.5 - count / 2.0) * size.x / count, 0, 0)), Vector3(size.x / count, size.y, size.z), [i, count])


## The four sides of a box, each with +Z to the outside. The rule gets the number of the side: 0 is the front.
func sides(at: Transform3D, size: Vector3, symbol: StringName) -> void:
	for i in 4:
		var turn := Basis(Vector3.UP, i * PI / 2)
		var wide := size.x if i % 2 == 0 else size.z
		var out := size.z if i % 2 == 0 else size.x
		grow(symbol, at * Transform3D(turn, turn * Vector3(0, 0, out / 2)), Vector3(wide, size.y, 0.0), i)


## One more copy of a mesh.
func copy(mesh: Mesh, at: Transform3D, color := Color.WHITE) -> void:
	var rows: Array = _copies.get_or_add(mesh, [[] as Array[Transform3D], [] as Array[Color]])
	rows[0].append(at)
	rows[1].append(color)


## Puts everything under "parent": one mesh, and one group of copies per part. Copies vanish at "seen_until" metres.
func commit(parent: Node3D, seen_until := 0.0) -> MeshInstance3D:
	for mesh: Mesh in _copies:
		var places: Array[Transform3D] = _copies[mesh][0]
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_colors = true
		many.mesh = mesh
		many.instance_count = places.size()
		for i in places.size():
			many.set_instance_transform(i, places[i])
			many.set_instance_color(i, _copies[mesh][1][i])
		var part := MultiMeshInstance3D.new()
		part.multimesh = many
		part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		part.visibility_range_end = seen_until
		if seen_until > 0.0:  # small things: nobody misses their shadow
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(part)
	_copies.clear()
	forget()
	return kit.commit(parent)


static func _measured(parts: Array, whole: float) -> Array:
	var fixed := 0.0
	var shares := 0.0
	for part: Array in parts:
		if part[1] >= 0.0:
			fixed += part[1]
		else:
			shares -= part[1]
	return parts.map(func(part: Array) -> Array:
		var now := part.duplicate()
		now[1] = part[1] if part[1] >= 0.0 else maxf(whole - fixed, 0.0) * -part[1] / shares
		return now)
