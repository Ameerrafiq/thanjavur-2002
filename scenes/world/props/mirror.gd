class_name Mirror
extends Node3D
## A real mirror that hangs on a wall and faces +Z. A second camera on the other side of the glass draws what it shows, only
## while somebody is near. The wall behind it must be on the drawing layer BEHIND, or that camera looks at bricks.

const BEHIND := 16
const NEAR := 12.0
const SHARE := 1.0

var size := Vector2(1.9, 2.7)
## 1 is blind with dust, 0 is clean.
var dust := 1.0:
	set(value):
		dust = value
		_glass.set_shader_parameter("dust", value)

var _view := SubViewport.new()
var _camera := Camera3D.new()
var _glass := ShaderMaterial.new()


func _init() -> void:
	_glass.shader = load("res://assets/materials/mirror.gdshader")


func _ready() -> void:
	var pane := QuadMesh.new()
	pane.size = size
	pane.material = _glass
	var part := MeshInstance3D.new()
	part.mesh = pane
	part.layers = BEHIND
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	_view.use_hdr_2d = true
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_view.msaa_3d = Viewport.MSAA_2X
	add_child(_view)
	_camera.cull_mask = 0xFFFFF & ~BEHIND
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color.BLACK
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color(0.40, 0.42, 0.55)
	air.ambient_light_energy = 0.05
	_camera.environment = air
	_view.add_child(_camera)


func _process(_delta: float) -> void:
	var eye := get_viewport().get_camera_3d()
	var wanted := eye != null and eye.global_position.distance_to(global_position) < NEAR and to_local(eye.global_position).z > 0.0
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if wanted else SubViewport.UPDATE_DISABLED
	if not wanted:
		return
	var pixels := Vector2i(get_viewport().get_visible_rect().size * SHARE)
	if _view.size != pixels:
		_view.size = pixels
	_glass.set_shader_parameter("mirror", _view.get_texture())
	var out := global_basis.z.normalized()
	var over := func(way: Vector3) -> Vector3: return way - 2.0 * out * way.dot(out)
	var here := eye.global_transform
	_camera.fov = eye.fov
	_camera.near = 0.1
	_camera.far = 40.0
	_camera.global_transform = Transform3D(Basis(-over.call(here.basis.x), over.call(here.basis.y), over.call(here.basis.z)),
		global_position + over.call(here.origin - global_position))
