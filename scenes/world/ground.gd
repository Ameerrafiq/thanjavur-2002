@tool
class_name Ground
extends StaticBody3D
## The earth under the whole town, with a hole for the temple tank. It is on its own drawing layer, so that water can
## mirror the town without it.

const MIRROR_SKIPS := 2
const WIDE := 400.0
const THICK := 30.0
## The temple tank: x and z on the map.
const HOLE := Rect2(-31.0, -106.0, 20.0, 15.0)


func _ready() -> void:
	var half := WIDE / 2
	for area: Rect2 in [Rect2(-half, -half, WIDE, HOLE.position.y + half), Rect2(-half, HOLE.end.y, WIDE, half - HOLE.end.y),
			Rect2(-half, HOLE.position.y, HOLE.position.x + half, HOLE.size.y), Rect2(HOLE.end.x, HOLE.position.y, half - HOLE.end.x, HOLE.size.y)]:
		var middle := Vector3(area.get_center().x, 0, area.get_center().y)
		var plane := PlaneMesh.new()
		plane.size = area.size
		plane.material = Materials.fields()
		var part := MeshInstance3D.new()
		part.mesh = plane
		part.position = middle
		part.layers = MIRROR_SKIPS
		part.gi_mode = GeometryInstance3D.GI_MODE_STATIC
		add_child(part)
		var shape := BoxShape3D.new()
		shape.size = Vector3(area.size.x, THICK, area.size.y)
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position = middle + Vector3.DOWN * THICK / 2
		add_child(collision)
