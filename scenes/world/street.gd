@tool
class_name Street
extends Node3D
## What every new street needs: a curved road, walls, lamps, paving, and places given in metres along the road and
## sideways from its middle. Positive sideways is to the right when you walk from the start to the end.

var route := Path3D.new()
var details: StreetDetails
var random := RandomNumberGenerator.new()


## The road through these points, with soft bends.
func lay(points: PackedVector3Array, half_width: float, beyond := Vector2.ZERO, asphalt := false) -> void:
	var curve := Curve3D.new()
	for i in points.size():
		var way := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]) / 6.0
		curve.add_point(points[i], -way, way)
	route.curve = curve
	route.name = "Route"
	add_child(route)
	var road := Road.new()
	road.name = "Road"
	road.route = route
	road.half_width = half_width
	road.beyond = beyond
	road.asphalt = asphalt
	road.position.y = 0.004
	add_child(road)


## Grass, stones, leaves and dust along both sides.
func grow_details(from: float, to: float, edge: float) -> void:
	details = StreetDetails.new()
	details.name = "StreetDetails"
	details.route = route
	details.home = false
	details.edge = edge
	details.from = from
	details.to = to
	add_child(details)


func length() -> float:
	return route.curve.get_baked_length()


## Place on the street. -Z points along it, X to the right hand of somebody who walks there.
func spot(along: float, aside: float, turn := 0.0) -> Transform3D:
	var here := route.curve.sample_baked(along)
	var way := (route.curve.sample_baked(along + 0.2) - route.curve.sample_baked(along - 0.2)).normalized()
	var side := way.cross(Vector3.UP)
	return Transform3D(Basis(side, Vector3.UP, -way) * Basis(Vector3.UP, turn), here + side * aside)


## The front of a building on this side: +Z points to the middle of the street.
func front(along: float, side: float, aside: float) -> Transform3D:
	var out := spot(along, 0).basis.x * -signf(side)
	return Transform3D(Basis(Vector3.UP.cross(out), Vector3.UP, out), spot(along, side * aside).origin)


func lamp(along: float, aside: float) -> StreetLamp:
	var made: StreetLamp = (load("res://scenes/world/props/street_lamp.tscn") as PackedScene).instantiate()
	made.transform = front(along, aside, absf(aside))
	add_child(made)
	return made


## Walls through these points. "striped" makes them red and white, as around a temple.
func wall(points: PackedVector3Array, high := 1.5, striped := false) -> CompoundWalls:
	var walls := CompoundWalls.new()
	for i in points.size() - 1:
		var from := points[i]
		var to := points[i + 1]
		var way := (to - from).normalized()
		var shape := BoxShape3D.new()
		var collision := CollisionShape3D.new()
		collision.shape = shape
		var middle := (from + to) / 2 + Vector3.UP * high / 2
		if striped:
			shape.size = Vector3(from.distance_to(to), high, 0.34)
			collision.name = "Temple%d" % i
			collision.transform = Transform3D(Basis(way, Vector3.UP, way.cross(Vector3.UP)), middle)
		else:
			shape.size = Vector3(0.22, high, from.distance_to(to) + 0.16)
			collision.transform = Transform3D(Basis(Vector3.UP.cross(way), Vector3.UP, way), middle)
		walls.add_child(collision)
	add_child(walls)
	return walls


## The iron gates in the garden walls of this street.
func garden_gates() -> Array[Vector3]:
	var all: Array[Vector3] = []
	for walls: CompoundWalls in find_children("*", "CompoundWalls", false, false):
		all.append_array(walls.gates)
	return all


## Stone slabs, each with its own colour.
func pave(area: Rect2, color: Color, slab := 0.95, height := 0.0) -> void:
	var kit := MeshKit.new()
	var columns := roundi(area.size.x / slab)
	var rows := roundi(area.size.y / slab)
	var size := Vector2(area.size.x / columns, area.size.y / rows)
	for i in columns:
		for j in rows:
			var middle := area.position + Vector2((i + 0.5) * size.x, (j + 0.5) * size.y)
			var shade := color.lerp(Color(0.50, 0.48, 0.45), random.randf() * 0.5).darkened(random.randf() * 0.12)
			kit.box(Materials.paving(), Vector3(size.x - 0.012, 0.08, size.y - 0.012), Transform3D(Basis(Vector3.UP, random.randf_range(-0.004, 0.004)), Vector3(middle.x, height + 0.004 + random.randf() * 0.006, middle.y)), shade, 0.012)
	kit.commit(self).layers = 2


## Something solid that nobody sees. Layer 1 stops the camera too, layer 4 only people.
func block(size: Vector3, at: Transform3D, layer := 1) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = layer
	body.collision_mask = 0
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	body.transform = at
	add_child(body)


## Electricity: concrete poles with two arms, and between them bare wires, and a thick bundle for the houses.
static func power_line(parent: Node3D, poles: Array[Transform3D], high := 7.3) -> void:
	var kit := MeshKit.new()
	var body := StaticBody3D.new()
	body.collision_layer = 4
	body.collision_mask = 0
	var ends: Array[Vector3] = []  # where the wires are tied, seen from the foot of a pole
	for x: float in [-0.62, -0.22, 0.62]:
		ends.append(Vector3(x, high - 0.18, 0))
	for x: float in [-0.42, 0.42]:
		ends.append(Vector3(x, high - 0.88, 0))
	for pole in poles:
		kit.tube(Materials.clay(), PackedVector3Array([pole.origin, pole * Vector3(0, high, 0)]), PackedFloat32Array([0.13, 0.08]), Color(0.62, 0.60, 0.55), 8)
		for arm: Array in [[1.45, high - 0.30], [1.05, high - 1.0]]:
			kit.box(Materials.iron(), Vector3(arm[0], 0.08, 0.08), pole * at(0, arm[1], 0.09), Color(0.30, 0.27, 0.25), 0.0)
		for end in ends:
			kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.03, -0.10), Vector2(0.05, -0.04), Vector2(0.03, 0.0), Vector2(0.0, 0.02)]), pole * Transform3D(Basis(), end), Color(0.42, 0.22, 0.16), 7)
		kit.box(Materials.iron(), Vector3(0.26, 0.36, 0.16), pole * at(0, high - 1.62, 0.16), Color(0.36, 0.38, 0.36), 0.01)
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.24, 3.0, 0.24)
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.transform = pole * at(0, 1.5, 0)
		body.add_child(collision)
	for i in poles.size() - 1:
		for k in ends.size() + 3:
			var bundle := k - ends.size()  # three thick cables below the others, that hang into each other
			var foot := Vector3(0.05 * bundle, high - 1.50 - 0.07 * bundle, 0.12) if bundle >= 0 else ends[k]
			var from := poles[i] * foot
			var to := poles[i + 1] * foot
			var line := PackedVector3Array()
			for s in 11:
				line.append(from.lerp(to, s / 10.0) + Vector3.DOWN * sin(PI * s / 10.0) * (0.62 + bundle * 0.14 if bundle >= 0 else 0.40 + 0.07 * k))
			kit.tube(Materials.clay(), line, PackedFloat32Array([0.024 if bundle >= 0 else 0.010]), Color(0.07, 0.07, 0.07), 4)
	kit.commit(parent).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(body)


## A small light that comes on in the evening.
func glow(at: Vector3, color: Color, reach: float, power := 1.6) -> void:
	if Engine.is_editor_hint():
		return
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = color
	light.omni_range = reach
	light.set_script(preload("res://scenes/world/evening_light.gd"))
	light.set("power", power)
	add_child(light)


static func at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
