@tool
class_name CompoundWalls
extends StaticBody3D
## Gives every wall that is drawn here as a collision box its look: old lime with a coping on top,
## and red and white temple stripes with a lotus edge for a wall whose name begins with Temple.

const LIME := Color(0.88, 0.84, 0.73)
const COPING := Color(0.60, 0.42, 0.33)
const RED := Color(0.62, 0.17, 0.12)


var _top := 1.5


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
		kit.box(Materials.plaster(), size, place, LIME, 0.03, 0.6, 0.012)
		kit.box(Materials.plaster(), Vector3(size.x + (0.12 if size.x < 1.0 else 0.0), 0.10, size.z + (0.12 if size.z < 1.0 else 0.0)),
			place * Transform3D(Basis(), Vector3(0, size.y / 2 + 0.03, 0)), COPING, 0.035, 0.6, 0.01)
		if size.z > 2.0 and random.randf() < 0.5 and not _behind_house(place, size.z / 2):  # a creeper has climbed over
			var line := PackedVector3Array()
			for i in 4:
				line.append(place * Vector3(random.randf_range(-0.12, 0.12), size.y / 2 + 0.10 + 0.10 * (i % 2), (i / 3.0 - 0.5) * size.z * 1.1))
			Greenery.creeper(self, line, [Greenery.MAGENTA, Greenery.ORANGE, Greenery.WHITE][random.randi() % 3], random, 85, 0.34)
	var part := kit.commit(self)
	part.set_instance_shader_parameter("wall_top", _top)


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
