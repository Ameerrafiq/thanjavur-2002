@tool
class_name Road
extends MeshInstance3D
## The surface of a street: a slightly uneven strip along a Path3D, with a low middle. Trodden earth, or asphalt.

const ACROSS := 12
const STEP := 0.5

@export var route: Path3D
@export var half_width := 3.75
## How far it goes on before the start and after the end of the route.
@export var beyond := Vector2(4.0, 4.0)
@export var asphalt := false


func _ready() -> void:
	if not route:
		return
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var length := route.curve.get_baked_length()
	var rows := ceili((length + beyond.x + beyond.y) / STEP)
	for row in rows + 1:
		var along := row * STEP - beyond.x
		var frame := _frame(along, length)
		for i in ACROSS + 1:
			var x := lerpf(-half_width, half_width, float(i) / ACROSS)
			var height := 0.026 + 0.030 * smoothstep(half_width * 0.42, half_width * 0.96, absf(x)) + 0.010 * sin(along * 1.9 + x * 2.3) * sin(along * 0.7 - x)
			tool.set_uv(Vector2(x if asphalt else x * 3.75 / half_width, along))
			tool.add_vertex(frame * Vector3(x, height, 0))
	for row in rows:
		for i in ACROSS:
			var a := row * (ACROSS + 1) + i
			var b := a + ACROSS + 1
			for index: int in [a, b, a + 1, a + 1, b, b + 1]:
				tool.add_index(index)
	tool.generate_normals()
	tool.generate_tangents()
	mesh = tool.commit()
	material_override = Materials.asphalt() if asphalt else Materials.road()
	gi_mode = GeometryInstance3D.GI_MODE_STATIC
	layers = 2  # not in the mirror of the water, which looks up from below


## Place and direction on the route. Before the start and after the end it goes straight on.
func _frame(along: float, length: float) -> Transform3D:
	var inside := clampf(along, 0.05, length - 0.05)
	var here := route.curve.sample_baked(inside)
	var way := (route.curve.sample_baked(inside + 0.05) - route.curve.sample_baked(inside - 0.05)).normalized()
	here += way * (along - inside)
	return Transform3D(Basis(way.cross(Vector3.UP), Vector3.UP, -way), here)
