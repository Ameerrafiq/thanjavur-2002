@tool
class_name House
extends StaticBody3D
## Grey-box Thanjavur house with a flat terrace and a thinnai (raised porch).
## The front wall is at z = 0 and faces +Z. Change the values in the Inspector and it rebuilds.

const FLOOR_HEIGHT := 3.1
const PARAPET := 0.7
const THINNAI_DEPTH := 0.9
const THINNAI_HEIGHT := 0.45
const DOOR_WIDTH := 1.1
const WOOD := Color(0.36, 0.22, 0.14)
const TRIM := Color(0.93, 0.89, 0.8)
const STONE := Color(0.62, 0.55, 0.48)
const TILE := Color(0.66, 0.32, 0.21)

@export_range(4.0, 9.0, 0.1) var width := 6.0:
	set(value):
		width = value
		_rebuild()
@export_range(4.0, 10.0, 0.1) var depth := 7.0:
	set(value):
		depth = value
		_rebuild()
@export_range(1, 2) var floors := 1:
	set(value):
		floors = value
		_rebuild()
@export var tint := Color(0.8, 0.5, 0.38):
	set(value):
		tint = value
		_rebuild()
@export var tiled_porch := true:
	set(value):
		tiled_porch = value
		_rebuild()


func _enter_tree() -> void:
	add_to_group("houses")


func _ready() -> void:
	_rebuild()


func height() -> float:
	return floors * FLOOR_HEIGHT


func _rebuild() -> void:
	if not is_node_ready():
		return
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_build()


func _build() -> void:
	_build_walls()
	_build_thinnai()
	for level in floors:
		_build_openings(level)


func _build_walls() -> void:
	var top := height()
	_box(Vector3(width, top, depth), Vector3(0, top / 2, -depth / 2), tint, true)
	_box(Vector3(width + 0.2, 0.15, depth + 0.2), Vector3(0, top, -depth / 2), TRIM)
	var rail := top + PARAPET / 2
	for side: float in [-1.0, 1.0]:
		_box(Vector3(0.15, PARAPET, depth), Vector3(side * (width / 2 - 0.075), rail, -depth / 2), tint, true)
		_box(Vector3(width, PARAPET, 0.15), Vector3(0, rail, -depth / 2 + side * (depth / 2 - 0.075)), tint, true)


func _build_thinnai() -> void:
	# Two raised seats with the way to the door between them.
	var seat := (width - DOOR_WIDTH - 0.3) / 2
	for side: float in [-1.0, 1.0]:
		var x := side * (width - seat) / 2
		_box(Vector3(seat, THINNAI_HEIGHT, THINNAI_DEPTH), Vector3(x, THINNAI_HEIGHT / 2, THINNAI_DEPTH / 2), STONE, true)
		if tiled_porch:
			_box(Vector3(0.14, 2.0, 0.14), Vector3(side * (width / 2 - 0.2), 1.4, THINNAI_DEPTH - 0.12), WOOD)
			_box(Vector3(0.14, 2.0, 0.14), Vector3(side * (DOOR_WIDTH / 2 + 0.25), 1.4, THINNAI_DEPTH - 0.12), WOOD)
	if tiled_porch:
		var roof := _box(Vector3(width, 0.12, THINNAI_DEPTH + 0.35), Vector3(0, 2.5, 0.55), TILE)
		roof.rotation.x = deg_to_rad(18.0)


func _build_openings(level: int) -> void:
	var base := level * FLOOR_HEIGHT
	if level == 0:
		_box(Vector3(DOOR_WIDTH + 0.24, 2.17, 0.08), Vector3(0, 1.085, 0.02), TRIM)
		_box(Vector3(DOOR_WIDTH, 2.05, 0.1), Vector3(0, 1.025, 0.04), WOOD)
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * width * 0.32, base + 1.6, 0.02)
		_box(Vector3(1.0, 1.1, 0.08), at, TRIM)
		_box(Vector3(0.8, 0.9, 0.1), at + Vector3(0, 0, 0.02), WOOD)
		if level > 0:
			_box(Vector3(1.3, 0.08, 0.45), at + Vector3(0, 0.7, 0.2), TRIM)


func _box(size: Vector3, at: Vector3, color: Color, solid := false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	mesh.material = material
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	add_child(part)
	if solid:
		_solid(size, at)
	return part


func _solid(size: Vector3, at: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = at
	add_child(collision)
