@tool
extends StaticBody3D
## The earth under the whole town. It is on its own drawing layer, so that water can mirror the town without it.

const MIRROR_SKIPS := 2


func _ready() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)
	plane.material = Materials.fields()
	var part := MeshInstance3D.new()
	part.mesh = plane
	part.layers = MIRROR_SKIPS
	part.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	add_child(part)
