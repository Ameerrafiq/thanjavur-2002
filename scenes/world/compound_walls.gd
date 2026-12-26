@tool
class_name CompoundWalls
extends StaticBody3D
## Gives every wall that is drawn here as a collision box its look: a garden wall in the colours of the house beside it, with
## panels, diamonds, balusters or only paint, and here and there an iron gate. A wall whose name begins with Yard is white and has
## no gate. A high wall is plain lime. One whose name begins with Temple has red and white stripes with a lotus edge.

const LIME := Color(0.88, 0.84, 0.73)
const COPING := Color(0.60, 0.42, 0.33)
const RED := Color(0.62, 0.17, 0.12)
const IRON := Color(0.07, 0.07, 0.08)
const GARDEN := 1.9  ## a higher wall stands behind shops or around the dark house
const BAY := 1.45
const POST := 0.20
## Paint of a wall with no house near it, and its second colour.
const PAINTS: Array[Array] = [[Color(0.90, 0.87, 0.80), Color(0.62, 0.30, 0.26)], [Color(0.86, 0.74, 0.90), Color(0.50, 0.18, 0.34)], [Color(0.42, 0.65, 0.88), Color(0.20, 0.36, 0.62)], [Color(0.95, 0.80, 0.78), Color(0.66, 0.34, 0.46)]]

enum Look { PANELS, BALUSTERS, DIAMONDS, PAINT }

## Where the gates are, seen from the street. Nothing should grow in front of them.
var gates: Array[Vector3] = []

var _top := 1.5
var _bays := 0


func _ready() -> void:
	var kit := MeshKit.new()
	var random := RandomNumberGenerator.new()
	random.seed = 90
	for child in find_children("*", "CollisionShape3D", false, false):
		var place := (child as CollisionShape3D).transform
		var size := ((child as CollisionShape3D).shape as BoxShape3D).size
		_top = maxf(_top, size.y)
		if child.name.begins_with("Temple"):
			_temple_wall(kit, place, size, child.name == &"TempleStumps")
			continue
		if size.x < 0.3 and size.y < GARDEN:
			_garden_wall(kit, place, size, child.name.begins_with("Yard"))
			_climber(place, size, random)
			continue
		kit.box(Materials.plaster(), size, place, LIME, 0.03, 0.6, 0.012)
		kit.box(Materials.plaster(), Vector3(size.x + (0.12 if size.x < 1.0 else 0.0), 0.10, size.z + (0.12 if size.z < 1.0 else 0.0)),
			place * Transform3D(Basis(), Vector3(0, size.y / 2 + 0.03, 0)), COPING, 0.035, 0.6, 0.01)
		_climber(place, size, random)
	var part := kit.commit(self)
	part.set_instance_shader_parameter("wall_top", _top)


## A creeper has climbed over some of the walls.
func _climber(place: Transform3D, size: Vector3, random: RandomNumberGenerator) -> void:
	if size.z > 2.0 and random.randf() < 0.5 and not _behind_house(place, size.z / 2):
		var line := PackedVector3Array()
		for i in 4:
			line.append(place * Vector3(random.randf_range(-0.12, 0.12), size.y / 2 + 0.10 + 0.10 * (i % 2), (i / 3.0 - 0.5) * size.z * 1.1))
		Greenery.creeper(self, line, [Greenery.MAGENTA, Greenery.ORANGE, Greenery.WHITE][random.randi() % 3], random, 85, 0.34)


## A wall is a row of bays, each with a post at its beginning. A bay behind a house is only painted.
func _garden_wall(kit: MeshKit, place: Transform3D, size: Vector3, yard: bool) -> void:
	var count := maxi(1, roundi(size.z / BAY))
	var wide := size.z / count
	var house := _beside(place.origin)
	var garden := house.get_index() if house else int(floorf((place.origin.x + place.origin.z) / 9.0)) + 100
	var paint: Color = PAINTS[0][0] if yard else house.tint.lightened(0.25) if house else PAINTS[garden % PAINTS.size()][0]
	var second: Color = PAINTS[0][1] if yard else house.tint.darkened(0.38) if house else PAINTS[garden % PAINTS.size()][1]
	for i in count:
		var along := (i + 0.5 - count / 2.0) * wide
		# from here +X goes along the wall and +Z out of it
		var bay := place * Transform3D(Basis(Vector3.UP, PI / 2), Vector3(0, -size.y / 2, along))
		if _behind_house(place * Transform3D(Basis(), Vector3(0, 0, along)), wide * 0.4):
			kit.box(Materials.plaster(), Vector3(wide, size.y, size.x), bay * _at(0, size.y / 2, 0), paint, 0.0)
			kit.box(Materials.plaster(), Vector3(wide, 0.10, size.x + 0.12), bay * _at(0, size.y + 0.03, 0), second, 0.0)
			_bays = 0
			continue
		_bays += 1
		if not yard and _bays % 6 == 3 and wide > 1.2:
			gates.append(bay.origin)
			_gate(kit, bay, Vector3(wide, size.y, size.x), paint, second)
		else:
			_bay(kit, bay, Vector3(wide, size.y, size.x), paint, second, Look.BALUSTERS if yard else (garden % 4) as Look)


func _bay(kit: MeshKit, bay: Transform3D, size: Vector3, paint: Color, second: Color, look: Look) -> void:
	var lime := Materials.plaster()
	var thick := size.z + 0.05
	if look == Look.PAINT:
		kit.box(lime, size, bay * _at(0, size.y / 2, 0), paint, 0.01, 0.6, 0.008)
		kit.box(lime, Vector3(POST, size.y, size.z + 0.10), bay * _at(-size.x / 2, size.y / 2, 0), paint, 0.02)
		kit.box(lime, Vector3(size.x, 0.09, size.z + 0.10), bay * _at(0, size.y + 0.03, 0), paint.darkened(0.12), 0.02)
		return
	var foot := 0.40 if look == Look.BALUSTERS else 0.17
	kit.box(lime, Vector3(size.x, foot, thick), bay * _at(0, foot / 2, 0), paint, 0.015)
	kit.box(lime, Vector3(size.x, 0.14, thick), bay * _at(0, size.y - 0.07, 0), paint, 0.015)
	kit.box(lime, Vector3(size.x + 0.02, 0.09, thick + 0.09), bay * _at(0, size.y + 0.03, 0), second if look != Look.BALUSTERS else paint, 0.02)
	kit.box(lime, Vector3(POST, size.y, thick + 0.02), bay * _at(-size.x / 2, size.y / 2, 0), paint, 0.02)
	var high := size.y - foot - 0.14
	if look == Look.BALUSTERS:
		var vase := PackedVector2Array()
		for point: Vector2 in [Vector2(0.050, 0), Vector2(0.050, 0.08), Vector2(0.030, 0.13), Vector2(0.066, 0.34), Vector2(0.050, 0.52), Vector2(0.028, 0.72), Vector2(0.048, 0.86), Vector2(0.048, 1.0)]:
			vase.append(Vector2(point.x, point.y * high))
		var free := size.x - POST
		var count := roundi(free / 0.165)
		for i in count:
			kit.lathe(lime, vase, bay * _at((i + 0.5 - count / 2.0) * free / count, foot, 0), paint, 7)
		return
	kit.box(lime, Vector3(size.x, high + 0.04, size.z - 0.02), bay * _at(0, foot + high / 2, 0), second if look == Look.PANELS else paint.lightened(0.15), 0.0, 0.6, 0.012)
	if look == Look.DIAMONDS:
		for face: float in [0.0, PI]:
			TownHouse.diamond(kit, bay * Transform3D(Basis(Vector3.UP, face), Basis(Vector3.UP, face) * Vector3(0, foot + high / 2, size.z / 2 - 0.008)), 0.24, second)


## Two high posts with an arched panel in each, and between them a gate of iron bars with rings.
func _gate(kit: MeshKit, bay: Transform3D, size: Vector3, paint: Color, second: Color) -> void:
	var lime := Materials.plaster()
	var iron := Materials.iron()
	var post := 0.36
	var open := size.x - 2 * post
	var high := size.y + 0.22
	for side: float in [-1.0, 1.0]:
		var here := bay * _at(side * (size.x - post) / 2, 0, 0)
		kit.box(lime, Vector3(post, high, size.z + 0.10), here * _at(0, high / 2, 0), paint, 0.02, 0.6, 0.006)
		kit.box(lime, Vector3(post + 0.10, 0.09, size.z + 0.20), here * _at(0, high + 0.03, 0), second, 0.02)
		kit.lathe(lime, PackedVector2Array([Vector2(0.10, 0), Vector2(0.05, 0.05), Vector2(0.11, 0.14), Vector2(0.08, 0.23), Vector2(0.0, 0.27)]), here * _at(0, high + 0.07, 0), paint, 10)
		for face: float in [0.0, PI]:
			var panel := here * Transform3D(Basis(Vector3.UP, face), Basis(Vector3.UP, face) * Vector3(0, 0.20, size.z / 2 + 0.054))
			var line := MeshKit.arch_line(post - 0.14, high - 0.52, 0.12, 0.0, 8)
			for i in line.size() - 1:
				kit.quad(lime, [panel * Vector3(line[i].x, 0, 0), panel * Vector3(line[i + 1].x, 0, 0), panel * Vector3(line[i + 1].x, line[i + 1].y, 0), panel * Vector3(line[i].x, line[i].y, 0)], second)
	kit.box(lime, Vector3(open, 0.06, size.z + 0.10), bay * _at(0, 0.03, 0), TownHouse.GRANITE, 0.01)
	var top := size.y - 0.04
	for y: float in [0.13, 0.52, top]:
		kit.box(iron, Vector3(open - 0.03, 0.035, 0.03), bay * _at(0, y, 0), IRON, 0.005)
	for i in 8:
		var x := lerpf(-open / 2 + 0.03, open / 2 - 0.03, i / 7.0)
		kit.box(iron, Vector3(0.018 if i % 7 else 0.035, top - 0.10, 0.018 if i % 7 else 0.03), bay * _at(x, top / 2 + 0.06, 0), IRON, 0.0)
	for row: Vector2 in [Vector2(0.32, 0.12), Vector2(0.86, 0.15), Vector2(1.18, 0.12)]:
		for side: float in [-1.0, 1.0]:
			var ring := PackedVector3Array()
			for k in 15:
				ring.append(bay * Vector3(side * open * 0.24 + cos(TAU * k / 14) * row.y, row.x + sin(TAU * k / 14) * row.y, 0.018))
			kit.tube(iron, ring, PackedFloat32Array([0.011]), Color(0.72, 0.62, 0.36), 5)


## The house whose garden this is, or null. A house across the road looks at the wall, so the wall is far in front of it.
func _beside(place: Vector3) -> TownHouse:
	var best: TownHouse = null
	var near := 7.0
	for house: TownHouse in get_parent().find_children("*", "TownHouse", true, false):
		var far := house.position.distance_to(place) - house.width / 2
		if far < near and (house.transform.affine_inverse() * place).z < 1.0:
			near = far
			best = house
	return best


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))


## Houses stand in front of most of the wall, and a creeper there would come out of their windows.
func _behind_house(place: Transform3D, half: float) -> bool:
	for house: TownHouse in get_parent().find_children("*", "TownHouse", true, false):
		for end: float in [-half, 0.0, half]:
			var at := house.transform.affine_inverse() * (place * Vector3(0, 0, end))
			if absf(at.x) < house.width / 2 + 0.2 and at.z < 1.2 and at.z > -house.depth:
				return true
	return false


func _temple_wall(kit: MeshKit, place: Transform3D, size: Vector3, stumps: bool) -> void:
	var stripes := maxi(3, roundi(size.x / 0.5))
	var wide := size.x / stripes
	for i in stripes:
		kit.box(Materials.plaster(), Vector3(wide + 0.004, size.y, size.z), place * Transform3D(Basis(), Vector3((i + 0.5 - stripes / 2.0) * wide, 0, 0)),
			RED if i % 2 else LIME, 0.012, 0.5, 0.008)
	kit.box(Materials.plaster(), Vector3(size.x, 0.14, size.z + 0.16), place * Transform3D(Basis(), Vector3(0, size.y / 2 + 0.04, 0)), LIME, 0.04, 0.6, 0.008)
	var buds := maxi(4, roundi(size.x / 0.3))
	for i in buds:
		kit.lathe(Materials.plaster(), PackedVector2Array([Vector2(0.10, 0.0), Vector2(0.13, 0.08), Vector2(0.07, 0.20), Vector2(0.0, 0.27)]),
			place * Transform3D(Basis(), Vector3((i + 0.5 - buds / 2.0) * size.x / buds, size.y / 2 + 0.10, 0)), RED if i % 2 else LIME, 10)
	if not stumps:
		return
	# three stumps for street cricket, drawn with a piece of brick
	for i in 3:
		for side: float in [-1.0, 1.0]:
			kit.box(Materials.clay(), Vector3(0.022, 0.72, 0.004), place * Transform3D(Basis(Vector3.BACK, 0.02 * (i - 1)), Vector3(0.2 + (i - 1) * 0.10, -size.y / 2 + 0.38, side * (size.z / 2 + 0.010))), Color(0.23, 0.12, 0.09), 0.001)
