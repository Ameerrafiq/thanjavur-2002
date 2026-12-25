class_name MeshKit
extends RefCounted
## Builds rounded shapes and joins everything with the same material into one mesh.
## Use: make one, add shapes, then call commit().

## Moves every point a little, so that a building looks made by hand. Takes and gives a Vector3.
var bend: Callable
## Makes the edges of all boxes rounder.
var soft := 1.0

var _tools: Dictionary = {}  # Material -> SurfaceTool


## A box with soft edges. The alpha of its colour is 0 there, so that a material can show wear. "cells" splits large faces, so that "wobble" can make them slightly uneven.
func box(material: Material, size: Vector3, at: Transform3D, color := Color.WHITE, bevel := 0.02,
		cells := 0.0, wobble := 0.0) -> void:
	var tool := _tool(material)
	var half := size / 2
	if bevel > 0.012:
		bevel *= soft
	if bend.is_valid() and cells == 0.0 and maxf(half.x, maxf(half.y, half.z)) > 0.55:
		cells = 0.8  # long pieces have to follow the bend
	bevel = minf(bevel, minf(half.x, minf(half.y, half.z)) * 0.98)
	if bevel <= 0.005 and cells == 0.0:
		_sharp_box(tool, half, at, color)
		return
	for axis in 3:
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		var us := _steps(half[u], bevel, cells)
		var vs := _steps(half[v], bevel, cells)
		var along_u := half[u] > half[v]
		for direction: float in [-1.0, 1.0]:
			for i in us.size() - 1:
				for j in vs.size() - 1:
					var corners: Array[Vector2] = [Vector2(us[i], vs[j]), Vector2(us[i + 1], vs[j]),
						Vector2(us[i + 1], vs[j + 1]), Vector2(us[i], vs[j + 1])]
					if direction < 0:
						corners.reverse()
					var points: Array[Vector3] = []
					var normals: Array[Vector3] = []
					var uvs: Array[Vector2] = []
					var worn: Array[float] = []
					for corner in corners:
						var point := Vector3.ZERO
						point[axis] = half[axis] * direction
						point[u] = corner.x
						point[v] = corner.y
						var inner := point.clamp(-half + Vector3.ONE * bevel, half - Vector3.ONE * bevel)
						var normal := (point - inner).normalized()
						if bevel == 0.0:  # a sharp box has no rounded edge to take it from
							normal[axis] = direction
						point = inner + normal * bevel
						if wobble > 0.0:
							point += normal * wobble * _uneven(at * point)
						points.append(at * point)
						normals.append((at.basis * normal).normalized())
						uvs.append(Vector2(corner.y, corner.x) if along_u else corner)
						worn.append(0.0 if absf(corner.x) > half[u] - 0.0001 or absf(corner.y) > half[v] - 0.0001 else 1.0)
					_quad(tool, points, normals, uvs, color, worn)


## A flat wall that faces +Z, with rectangular holes. Each hole gets sides that go "depth" inwards.
func wall(material: Material, area: Rect2, z: float, holes: Array[Rect2], depth: float, colors: Callable) -> void:
	var tool := _tool(material)
	var xs := _cuts(area.position.x, area.end.x, holes, 0)
	var ys := _cuts(area.position.y, area.end.y, holes, 1)
	for i in xs.size() - 1:
		for j in ys.size() - 1:
			var middle := Vector2(xs[i] + xs[i + 1], ys[j] + ys[j + 1]) / 2
			if holes.any(func(hole: Rect2) -> bool: return hole.has_point(middle)):
				continue
			var points: Array[Vector3] = []
			var uvs: Array[Vector2] = []
			for corner: Vector2 in [Vector2(xs[i], ys[j]), Vector2(xs[i + 1], ys[j]),
					Vector2(xs[i + 1], ys[j + 1]), Vector2(xs[i], ys[j + 1])]:
				points.append(Vector3(corner.x, corner.y, z + 0.012 * _uneven(Vector3(corner.x, corner.y, 0))))
				uvs.append(corner)
			var normals: Array[Vector3] = [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK]
			_quad(tool, points, normals, uvs, colors.call(middle.y))
	for hole in holes:
		var a := hole.position
		var b := hole.end
		var color: Color = colors.call(hole.get_center().y)
		_side(tool, Vector2(a.x, b.y), a, z, depth, color)
		_side(tool, a, Vector2(b.x, a.y), z, depth, color)
		_side(tool, Vector2(b.x, a.y), b, z, depth, color)
		_side(tool, b, Vector2(a.x, b.y), z, depth, color)


## A piece of wall with an arched opening. "at" is the middle of its foot; it faces +Z. size is width, height and depth.
## "lean" 0 gives a round arch, 1 a pointed one. rise is the height of the arch above "spring".
func arch(material: Material, at: Transform3D, size: Vector3, opening: float, spring: float, rise: float, lean: float, color := Color.WHITE) -> void:
	var pier := (size.x - opening) / 2
	if pier > 0.01:
		for side: float in [-1.0, 1.0]:
			box(material, Vector3(pier, size.y, size.z), at * Transform3D(Basis(), Vector3(side * (opening + pier) / 2, size.y / 2, 0)), color, 0.02)
	var tool := _tool(material)
	var outline := arch_line(opening, spring, rise, lean, 18)
	var z := size.z / 2
	var front := (at.basis * Vector3.BACK).normalized()
	for i in outline.size() - 1:
		var a := outline[i]
		var b := outline[i + 1]
		var uvs: Array[Vector2] = [a, b, Vector2(b.x, size.y), Vector2(a.x, size.y)]
		var face: Array[Vector3] = [at * Vector3(a.x, a.y, z), at * Vector3(b.x, b.y, z), at * Vector3(b.x, size.y, z), at * Vector3(a.x, size.y, z)]
		_quad(tool, face, [front, front, front, front], uvs, color)
		var back: Array[Vector3] = [at * Vector3(b.x, b.y, -z), at * Vector3(a.x, a.y, -z), at * Vector3(a.x, size.y, -z), at * Vector3(b.x, size.y, -z)]
		_quad(tool, back, [-front, -front, -front, -front], [b, a, Vector2(a.x, size.y), Vector2(b.x, size.y)], color)
		var under: Array[Vector3] = [at * Vector3(a.x, a.y, -z), at * Vector3(b.x, b.y, -z), at * Vector3(b.x, b.y, z), at * Vector3(a.x, a.y, z)]
		var normal := (under[1] - under[0]).cross(under[3] - under[0]).normalized()
		_quad(tool, under, [normal, normal, normal, normal], [Vector2(0, a.x), Vector2(0, b.x), Vector2(size.z, b.x), Vector2(size.z, a.x)], color)


## The line of an arch from left to right.
static func arch_line(opening: float, spring: float, rise: float, lean: float, steps: int) -> PackedVector2Array:
	var line := PackedVector2Array()
	var half := opening / 2
	var shift := half * lean
	var radius := half + shift
	var top := sqrt(radius * radius - shift * shift)
	for i in steps + 1:
		var x := -half * cos(PI * i / steps)
		var y := sqrt(maxf(radius * radius - pow(absf(x) + shift, 2.0), 0.0))
		line.append(Vector2(x, spring + rise * y / top))
	return line


## A turned shape, such as a pillar or a pot. The profile holds (radius, height), from bottom to top.
func lathe(material: Material, profile: PackedVector2Array, at: Transform3D, color := Color.WHITE, sides := 18) -> void:
	var tool := _tool(material)
	for i in profile.size() - 1:
		var low := _slope(profile, i)
		var high := _slope(profile, i + 1)
		for k in sides:
			var a := TAU * k / sides
			var b := TAU * (k + 1) / sides
			var points: Array[Vector3] = [at * _around(profile[i], a), at * _around(profile[i + 1], a),
				at * _around(profile[i + 1], b), at * _around(profile[i], b)]
			var normals: Array[Vector3] = [(at.basis * _around(low, a)).normalized(), (at.basis * _around(high, a)).normalized(),
				(at.basis * _around(high, b)).normalized(), (at.basis * _around(low, b)).normalized()]
			var uvs: Array[Vector2] = [Vector2(a * 0.1, profile[i].y), Vector2(a * 0.1, profile[i + 1].y),
				Vector2(b * 0.1, profile[i + 1].y), Vector2(b * 0.1, profile[i].y)]
			_quad(tool, points, normals, uvs, color)


## A round rod along a path, such as a branch, a wire or a bar. One radius per point.
func tube(material: Material, path: PackedVector3Array, radii: PackedFloat32Array, color := Color.WHITE, sides := 8) -> void:
	var tool := _tool(material)
	var rings: Array[PackedVector3Array] = []
	var directions: Array[PackedVector3Array] = []
	var way := (path[1] - path[0]).normalized()
	var across := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
	var length := 0.0
	var lengths := PackedFloat32Array()
	for i in path.size():
		if i > 0:
			length += path[i].distance_to(path[i - 1])
		lengths.append(length)
		way = (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		across = (across - way * across.dot(way)).normalized()
		var other := way.cross(across)
		var ring := PackedVector3Array()
		var outward := PackedVector3Array()
		for k in sides + 1:
			var direction := across * cos(TAU * k / sides) + other * sin(TAU * k / sides)
			outward.append(direction)
			ring.append(path[i] + direction * radii[mini(i, radii.size() - 1)])
		rings.append(ring)
		directions.append(outward)
	for i in path.size() - 1:
		for k in sides:
			var points: Array[Vector3] = [rings[i][k], rings[i][k + 1], rings[i + 1][k + 1], rings[i + 1][k]]
			var normals: Array[Vector3] = [directions[i][k], directions[i][k + 1], directions[i + 1][k + 1], directions[i + 1][k]]
			var uvs: Array[Vector2] = []
			for corner: Vector2i in [Vector2i(k, i), Vector2i(k + 1, i), Vector2i(k + 1, i + 1), Vector2i(k, i + 1)]:
				uvs.append(Vector2(float(corner.x) / sides, lengths[corner.y]))
			_quad(tool, points, normals, uvs, color)


## A flat four-sided shape, corners counter-clockwise when you look at its front.
func quad(material: Material, points: Array[Vector3], color := Color.WHITE) -> void:
	var normal := (points[1] - points[0]).cross(points[3] - points[0]).normalized()
	var normals: Array[Vector3] = [normal, normal, normal, normal]
	var uvs: Array[Vector2] = [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	_quad(_tool(material), points, normals, uvs, color)


## Everything so far as one mesh.
func mesh() -> ArrayMesh:
	var result := ArrayMesh.new()
	for material: Material in _tools:
		var tool: SurfaceTool = _tools[material]
		tool.index()
		tool.generate_tangents()
		tool.commit(result)
		result.surface_set_material(result.get_surface_count() - 1, material)
	return result


## Everything so far as one child of "parent".
func commit(parent: Node3D) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh()
	part.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	parent.add_child(part)
	return part


## For small parts whose edges nobody can see: 12 triangles.
func _sharp_box(tool: SurfaceTool, half: Vector3, at: Transform3D, color: Color) -> void:
	for axis in 3:
		var u := (axis + 1) % 3
		var v := (axis + 2) % 3
		for direction: float in [-1.0, 1.0]:
			var normal := Vector3.ZERO
			normal[axis] = direction
			normal = (at.basis * normal).normalized()
			var points: Array[Vector3] = []
			var uvs: Array[Vector2] = []
			for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var point := Vector3.ZERO
				point[axis] = half[axis] * direction
				point[u] = half[u] * corner.x
				point[v] = half[v] * corner.y
				points.append(at * point)
				uvs.append(Vector2(point[v], point[u]) if half[u] > half[v] else Vector2(point[u], point[v]))
			if direction < 0:
				points.reverse()
				uvs.reverse()
			_quad(tool, points, [normal, normal, normal, normal], uvs, color)


func _tool(material: Material) -> SurfaceTool:
	if not _tools.has(material):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		_tools[material] = tool
	return _tools[material]


func _quad(tool: SurfaceTool, points: Array[Vector3], normals: Array[Vector3], uvs: Array[Vector2], color: Color,
		inside: Array[float] = []) -> void:
	for i: int in [0, 2, 1, 0, 3, 2]:  # Godot wants the front of a triangle clockwise
		tool.set_color(Color(color, inside[i]) if inside else color)
		tool.set_normal(normals[i])
		tool.set_uv(uvs[i])
		tool.add_vertex(bend.call(points[i]) if bend.is_valid() else points[i])


func _side(tool: SurfaceTool, from: Vector2, to: Vector2, z: float, depth: float, color: Color) -> void:
	var points: Array[Vector3] = [Vector3(from.x, from.y, z), Vector3(to.x, to.y, z),
		Vector3(to.x, to.y, z - depth), Vector3(from.x, from.y, z - depth)]
	points.reverse()
	var normal := (points[1] - points[0]).cross(points[3] - points[0]).normalized()
	var normals: Array[Vector3] = [normal, normal, normal, normal]
	var uvs: Array[Vector2] = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	_quad(tool, points, normals, uvs, color)


static func _steps(half: float, bevel: float, cells: float) -> PackedFloat32Array:
	var steps := PackedFloat32Array([-half])
	var inner := half - bevel
	var count := maxi(1, roundi(inner * 2 / cells)) if cells > 0.0 else 1
	for i in count + 1:
		steps.append(-inner + inner * 2 * i / count)
	steps.append(half)
	return steps


static func _cuts(from: float, to: float, holes: Array[Rect2], axis: int) -> PackedFloat32Array:
	var cuts := PackedFloat32Array([from, to])
	for hole in holes:
		for cut: float in [hole.position[axis], hole.end[axis]]:
			if cut > from and cut < to:
				cuts.append(cut)
	cuts.sort()
	var result := PackedFloat32Array([from])
	for i in cuts.size() - 1:
		var gap := cuts[i + 1] - cuts[i]
		if gap < 0.001:
			continue
		var count := maxi(1, ceili(gap / 0.45))
		for k in range(1, count + 1):
			result.append(cuts[i] + gap * k / count)
	return result


## Between -1 and 1, the same for the same place, so that neighbouring pieces fit.
static func _uneven(at: Vector3) -> float:
	return (sin(at.x * 2.1 + at.y * 1.3) + sin(at.y * 2.9 - at.z * 1.7 + 1.0) + sin(at.z * 2.3 + at.x * 3.7)) / 3.0


static func _around(point: Vector2, angle: float) -> Vector3:
	return Vector3(cos(angle) * point.x, point.y, sin(angle) * point.x)


static func _slope(profile: PackedVector2Array, i: int) -> Vector2:
	var way := profile[mini(i + 1, profile.size() - 1)] - profile[maxi(i - 1, 0)]
	var normal := Vector2(way.y, -way.x).normalized()
	# Undersides catch false light from below the ground, so let them look a little less down.
	return Vector2(normal.x, maxf(normal.y, -0.05)).normalized() if normal.x > 0.0 else normal
