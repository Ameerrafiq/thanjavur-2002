class_name PortraitWindow
extends Node3D
## The large portrait in front of Kalai Studio: a real photograph, taken of the person himself. The front is +Z.

const PIXELS := Vector2i(420, 540)
const SIZE := Vector2(0.84, 1.08)

## Who hangs there now, or "".
var shows := ""

var _view := SubViewport.new()
var _camera := Camera3D.new()
var _model: PersonModel
var _photo := MeshInstance3D.new()


func _ready() -> void:
	var kit := MeshKit.new()
	var gold := Color(0.80, 0.62, 0.30)
	var middle := 1.42
	for side: float in [-1.0, 1.0]:
		kit.box(Materials.wood(), Vector3(0.09, SIZE.y + 0.18, 0.06), Street.at(side * (SIZE.x / 2 + 0.045), middle, 0), gold, 0.02)
		kit.box(Materials.wood(), Vector3(SIZE.x + 0.18, 0.09, 0.06), Street.at(0, middle + side * (SIZE.y / 2 + 0.045), 0), gold, 0.02)
		kit.tube(Materials.wood(), PackedVector3Array([Vector3(side * 0.42, 0.0, 0.10), Vector3(side * 0.10, 2.10, -0.05)]), PackedFloat32Array([0.022]), TownHouse.DARK_TEAK, 7)
	kit.tube(Materials.wood(), PackedVector3Array([Vector3(0, 0.0, -0.50), Vector3(0, 2.05, -0.06)]), PackedFloat32Array([0.022]), TownHouse.DARK_TEAK, 7)
	kit.box(Materials.wood(), Vector3(1.0, 0.05, 0.12), Street.at(0, middle - SIZE.y / 2 - 0.115, 0.02), TownHouse.DARK_TEAK, 0.01)
	kit.box(Materials.wood(), Vector3(SIZE.x + 0.04, SIZE.y + 0.04, 0.02), Street.at(0, middle, -0.02), TownHouse.DARK_TEAK, 0.0)
	kit.commit(self)
	var pane := QuadMesh.new()
	pane.size = SIZE
	var paper := StandardMaterial3D.new()
	paper.roughness = 0.7
	paper.emission_enabled = true
	paper.emission_energy_multiplier = 0.10
	paper.albedo_texture = _view.get_texture()
	paper.emission_texture = _view.get_texture()
	pane.material = paper
	_photo.mesh = pane
	_photo.position = Vector3(0, middle, 0.012)
	add_child(_photo)
	_view.size = PIXELS
	_view.own_world_3d = true
	_view.msaa_3d = Viewport.MSAA_4X
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color(0.42, 0.50, 0.56)
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color(0.85, 0.80, 0.78)
	air.ambient_light_energy = 0.55
	_camera.environment = air
	_camera.fov = 24.0
	_view.add_child(_camera)
	var light := OmniLight3D.new()
	light.position = Vector3(0.9, 2.3, 1.5)
	light.light_energy = 2.4
	light.omni_range = 5.0
	light.light_color = Color(1.0, 0.92, 0.80)
	_view.add_child(light)


## Hangs up the portrait of somebody else. "colors" as in PersonModel.other_colors.
func show_person(who: String, person: String, colors: Dictionary) -> void:
	if who == shows:
		return
	shows = who
	if _model:
		_model.queue_free()
	_model = PersonModel.new()
	_model.person = person
	_model.other_colors = colors
	_model.mood = 0.75
	_model.rotation.y = 0.22
	_view.add_child(_model)
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(_model) or shows != who:
		return
	var head := _model.head()
	_camera.look_at_from_position(head + Vector3(0, 0.02, 1.75), head + Vector3(0, -0.07, 0))
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await get_tree().create_timer(0.5).timeout
	if is_instance_valid(_model) and shows == who:  # the photograph is taken
		_view.render_target_update_mode = SubViewport.UPDATE_ONCE
		_model.process_mode = Node.PROCESS_MODE_DISABLED
