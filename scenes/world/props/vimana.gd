@tool
class_name Vimana
extends Node3D
## The great stone tower of the temple, far behind its gate: twelve storeys of granite up to a round dome. Only seen from a distance.

const WIDE := 24.0
const STOREYS := 12
const STONE := Color(1.0, 0.86, 0.66)


func _ready() -> void:
	var grammar := ShapeGrammar.new()
	grammar.rule(&"shrine", func(at: Transform3D, size: Vector3, data: Array) -> void:
		grammar.copy(TempleParts.shrine(data[0] % 2 == 1), at * Transform3D(Basis().scaled(Vector3(size.x * 0.9, size.y, size.y)), Vector3.ZERO), STONE.darkened(0.08 * (data[0] % 3))))
	var kit := grammar.kit
	var stone := Materials.stone()
	kit.box(stone, Vector3(WIDE, 11.0, WIDE), _at(0, 5.5, 0), STONE, 0.05)
	for band: Array in [[1.0, 2.0, 1.2], [5.2, 0.5, 1.0], [10.6, 0.7, 1.8]]:
		kit.box(stone, Vector3(WIDE + band[2], band[1], WIDE + band[2]), _at(0, band[0], 0), STONE.darkened(0.06), 0.15)
	for i in 4:
		var turn := Basis(Vector3.UP, i * PI / 2)
		for k in 9:
			kit.box(stone, Vector3(0.9, 8.4, 0.5), Transform3D(turn, turn * Vector3((k - 4) * WIDE / 9.2, 6.0, WIDE / 2 + 0.15)), STONE.lightened(0.05), 0.06)
	var y := 11.0
	for storey in STOREYS:
		var wide := lerpf(WIDE - 2.6, 8.4, pow(storey / float(STOREYS - 1), 0.92))
		var high := 2.35 - storey * 0.05
		kit.box(stone, Vector3(wide, high, wide), _at(0, y + high / 2, 0), STONE.darkened(0.05 * (storey % 2)), 0.03)
		kit.box(stone, Vector3(wide + 0.9, 0.32, wide + 0.9), _at(0, y + high - 0.1, 0), STONE.lightened(0.08), 0.1)
		for i in 4:
			var turn := Basis(Vector3.UP, i * PI / 2)
			grammar.repeat(Transform3D(turn, turn * Vector3(0, y, wide / 2 + 0.45)), Vector3(wide + 0.6, high * 0.95, 0), &"shrine", 1.9)
		y += high
	kit.box(stone, Vector3(8.8, 1.0, 8.8), _at(0, y + 0.5, 0), STONE, 0.1)
	kit.lathe(stone, PackedVector2Array([Vector2(3.4, y + 1.0), Vector2(3.4, y + 2.4), Vector2(4.6, y + 2.8), Vector2(4.8, y + 3.8), Vector2(4.2, y + 5.4), Vector2(2.6, y + 6.8), Vector2(0.6, y + 7.4), Vector2(0, y + 7.4)]), Transform3D(), STONE.lightened(0.05), 24)
	for i in 4:
		var turn := Basis(Vector3.UP, i * PI / 2)
		grammar.copy(TempleParts.horseshoe(), Transform3D(turn.scaled(Vector3.ONE * 3.4), turn * Vector3(0, y + 2.8, 4.7)), STONE.lightened(0.1))
	grammar.copy(TempleParts.kalasam(), Transform3D(Basis().scaled(Vector3(3.4, 4.4, 3.4)), Vector3(0, y + 7.2, 0)))
	var tower := grammar.commit(self)
	for part: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	tower.name = "Tower"


static func _at(x: float, y: float, z: float) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))
