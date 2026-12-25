@tool
class_name Pool
extends StaticBody3D
## The washing pool of the mosque: a stone rim with stools around it, blue tiles, and water (see Water).

const SIZE := Vector2(7.0, 4.6)
const RIM := 0.45
const WATER := 0.42
const STONE := Color(0.70, 0.66, 0.58)

var water := Water.new()


func _ready() -> void:
	_stone()
	water.size = SIZE
	water.deep = WATER
	water.position.y = WATER
	add_child(water)
	var plane := PlaneMesh.new()
	plane.size = SIZE
	var tiles := ShaderMaterial.new()
	tiles.shader = load("res://assets/materials/pool_floor.gdshader")
	plane.material = tiles
	var bottom := MeshInstance3D.new()
	bottom.mesh = plane
	bottom.position.y = 0.05
	bottom.layers = 2
	bottom.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(bottom)


func _stone() -> void:
	var kit := MeshKit.new()
	for side: float in [-1.0, 1.0]:
		_wall(kit, Vector3(SIZE.x + RIM * 2, 0.56, RIM), Vector3(0, 0.28, side * (SIZE.y + RIM) / 2))
		_wall(kit, Vector3(RIM, 0.56, SIZE.y), Vector3(side * (SIZE.x + RIM) / 2, 0.28, 0))
		for i in 6:  # low stools to sit on while washing
			kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.15, 0), Vector2(0.17, 0.04), Vector2(0.13, 0.10), Vector2(0.13, 0.24), Vector2(0.18, 0.28), Vector2(0.18, 0.32), Vector2(0, 0.33)]),
				Transform3D(Basis(), Vector3((i - 2.5) * 1.15, 0.03, side * (SIZE.y / 2 + RIM + 0.42))), STONE.lightened(0.12), 14)
	var part := kit.commit(self)
	part.layers = 2


func _wall(kit: MeshKit, size: Vector3, at: Vector3) -> void:
	kit.box(Materials.plaster(), size - Vector3(0.08, 0.08, 0.08), Transform3D(Basis(), at - Vector3.UP * 0.04), STONE, 0.03, 0.6, 0.006)
	kit.box(Materials.polished(), Vector3(size.x + 0.04, 0.09, size.z + 0.04), Transform3D(Basis(), at + Vector3.UP * (size.y / 2 - 0.045)), STONE.lightened(0.10), 0.03, 0.6, 0.004)
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	add_child(collision)

