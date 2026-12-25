@tool
class_name Vimana
extends Node3D
## The great stone tower of the temple, far behind its gate: thirteen storeys of honey-coloured granite with straight, steep
## sides, and a ribbed dome on a narrow neck. In the evening lamps shine up at it. Nobody comes near, or sees its back.

const WIDE := 28.0
const STOREYS := 13
const STONE := Color(1.0, 0.80, 0.55)
const SIDES: Array[int] = [0, 1, 3]  ## without the back


func _ready() -> void:
	var grammar := ShapeGrammar.new()
	grammar.rule(&"shrine", func(at: Transform3D, size: Vector3, data: Array) -> void:
		grammar.copy(TempleParts.stone_shrine(data[0] % 2 == 1), at * Transform3D(Basis().scaled(Vector3(size.x * 0.9, size.y, size.y)), Vector3.ZERO), STONE.darkened(0.10 * (data[0] % 3))))
	var kit := grammar.kit
	var stone := Materials.great_tower()
	kit.box(stone, Vector3(WIDE, 13.0, WIDE), _at(0, 6.5, 0), STONE, 0.05)
	for band: Array in [[1.0, 2.0, 1.2], [6.6, 0.6, 1.4], [12.6, 0.7, 1.8]]:
		kit.box(stone, Vector3(WIDE + band[2], band[1], WIDE + band[2]), _at(0, band[0], 0), STONE.darkened(0.06), 0.15)
	for i in SIDES:
		var turn := Basis(Vector3.UP, i * PI / 2)
		for k in 9:
			kit.box(stone, Vector3(0.9, 10.4, 0.5), Transform3D(turn, turn * Vector3((k - 4) * WIDE / 9.2, 7.0, WIDE / 2 + 0.15)), STONE.lightened(0.05), 0.06)
	var y := 13.0
	for storey in STOREYS:
		var wide := lerpf(WIDE - 2.2, 9.6, storey / float(STOREYS - 1))
		var high := 2.95 - storey * 0.07
		kit.box(stone, Vector3(wide, high, wide), _at(0, y + high / 2, 0), STONE.darkened(0.12 + 0.05 * (storey % 2)), 0.03)
		kit.box(stone, Vector3(wide + 0.9, 0.32, wide + 0.9), _at(0, y + high - 0.1, 0), STONE.lightened(0.08), 0.1)
		for i in SIDES:
			var turn := Basis(Vector3.UP, i * PI / 2)
			grammar.repeat(Transform3D(turn, turn * Vector3(0, y, wide / 2 + 0.45)), Vector3(wide + 0.6, high * 0.95, 0), &"shrine", 1.9)
			if storey % 3 == 0:  # a large horseshoe arch in the middle, and on the lowest storey two more
				for aside: float in ([-0.30, 0.0, 0.30] if storey == 0 else [0.0]):
					grammar.copy(TempleParts.stone_horseshoe(), Transform3D(turn.scaled(Vector3.ONE * high * 1.15), turn * Vector3(aside * wide, y, wide / 2 + 1.25)), STONE.lightened(0.12))
		y += high
	kit.box(stone, Vector3(9.8, 0.9, 9.8), _at(0, y + 0.45, 0), STONE, 0.1)
	kit.lathe(stone, PackedVector2Array([Vector2(3.5, y + 0.9), Vector2(3.5, y + 3.0)]), Transform3D(), STONE.darkened(0.2), 8)
	var dome := PackedVector2Array([Vector2(3.4, y + 2.9), Vector2(5.2, y + 3.3), Vector2(5.5, y + 4.6), Vector2(5.1, y + 6.4), Vector2(3.9, y + 8.1), Vector2(2.2, y + 9.2), Vector2(0.8, y + 9.6), Vector2(0, y + 9.6)])
	kit.lathe(stone, dome, Transform3D(), STONE, 24)
	for i in 16:  # ribs from the edge to the top
		var out := Vector3(cos(TAU * i / 16), 0, sin(TAU * i / 16))
		var rib := PackedVector3Array()
		for point in dome.slice(1, 7):
			rib.append(out * point.x + Vector3.UP * point.y)
		kit.tube(stone, rib, PackedFloat32Array([0.24, 0.22, 0.20, 0.17, 0.13, 0.08]), STONE.lightened(0.12), 5)
	for i in SIDES:
		var turn := Basis(Vector3.UP, i * PI / 2)
		grammar.copy(TempleParts.stone_horseshoe(), Transform3D(turn.scaled(Vector3.ONE * 4.6), turn * Vector3(0, y + 2.6, 5.4)), STONE.lightened(0.1))
	grammar.copy(TempleParts.kalasam(), Transform3D(Basis().scaled(Vector3(3.6, 4.4, 3.6)), Vector3(0, y + 9.4, 0)))
	kit.lathe(Materials.light("tower_top", 7.0, 0.0), PackedVector2Array([Vector2(0, y + 13.7), Vector2(0.30, y + 14.0), Vector2(0, y + 14.3)]), Transform3D(), Color(0.86, 0.95, 1.0), 10)
	var tower := grammar.commit(self)
	for part: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	tower.name = "Tower"


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
