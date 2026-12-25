@tool
class_name Water
extends Node3D
## A surface of clear water. A second camera, mirrored at the water, draws what it mirrors (planar reflection); the shader
## bends what lies below. The mirror only works when somebody is near and looks. Loose things float, and splash.

signal splashed(at: Vector3)

const NEAR := 34.0
## Drawing layer of what only the mirror shows. Its camera skips layer 2.
const ONLY_MIRROR := 32
## The mirror has less than half as many pixels as the screen in each direction.
const SHARE := 0.42

## How far away the mirror still shows things, in metres.
var reach := 60.0
var size := Vector2(7.0, 4.6)
var deep := 0.42
## How many metres you can see down. Small is murky.
var clear := 3.0
var tint := Color(0.30, 0.62, 0.58)

var _view: SubViewport
var _camera: Camera3D
var _seen: VisibleOnScreenNotifier3D
var _inside: Area3D
var _water := ShaderMaterial.new()


func _ready() -> void:
	var surface := PlaneMesh.new()
	surface.size = size
	_water.shader = load("res://assets/materials/water.gdshader")
	_water.set_shader_parameter("tint", tint)
	_water.set_shader_parameter("clear", clear)
	surface.material = _water
	var part := MeshInstance3D.new()
	part.mesh = surface
	part.layers = 2
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(part)
	if Engine.is_editor_hint():
		return
	_view = SubViewport.new()
	_camera = Camera3D.new()
	_seen = VisibleOnScreenNotifier3D.new()
	_inside = Area3D.new()
	_seen.aabb = AABB(Vector3(-size.x / 2, -deep, -size.y / 2), Vector3(size.x, deep, size.y))
	add_child(_seen)
	_view.use_hdr_2d = true
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_view.positional_shadow_atlas_size = 0
	add_child(_view)
	_camera.cull_mask = 0xFFFFF & ~2  # without the ground, that would be in the way
	_view.add_child(_camera)
	_float_things()


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var eye := get_viewport().get_camera_3d()
	if not eye:
		return
	var height := global_position.y
	var away := (eye.global_position - global_position).abs() - Vector3(size.x, 0, size.y) / 2
	var wanted := _seen.is_on_screen() and maxf(away.x, away.z) < NEAR and eye.global_position.y > height
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if wanted else SubViewport.UPDATE_DISABLED
	_water.set_shader_parameter("mirrored", 1.0 if wanted else 0.0)
	if not wanted:
		return
	var pixels := Vector2i(get_viewport().get_visible_rect().size * SHARE)
	if _view.size != pixels:
		_view.size = pixels
		_water.set_shader_parameter("mirror", _view.get_texture())
	if not _camera.environment:
		_camera.environment = _plain_air()
	var here := eye.global_transform
	var over := func(way: Vector3) -> Vector3: return Vector3(way.x, -way.y, way.z)
	_camera.fov = eye.fov
	_camera.near = 0.1
	_camera.far = reach
	_camera.global_transform = Transform3D(Basis(over.call(here.basis.x), -over.call(here.basis.y), over.call(here.basis.z)),
		Vector3(here.origin.x, 2.0 * height - here.origin.y, here.origin.z))


func _physics_process(_delta: float) -> void:
	for body in _inside.get_overlapping_bodies() if _inside else []:
		if body is RigidBody3D:
			var under := clampf((global_position.y - body.global_position.y) / 0.15 + 0.5, 0.0, 1.0)
			body.apply_central_force(Vector3.UP * body.mass * 9.8 * 1.7 * under - body.linear_velocity * body.mass * 2.2)


## The same sky and light, without the slow parts, and in raw colours: the game's own camera finishes them.
func _plain_air() -> Environment:
	var air: Environment = get_world_3d().environment.duplicate()
	air.sky = get_world_3d().environment.sky
	air.sdfgi_enabled = false
	air.ssao_enabled = false
	air.volumetric_fog_enabled = false
	air.glow_enabled = false
	air.adjustment_enabled = false
	air.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	air.tonemap_exposure = 1.0
	return air


func _float_things() -> void:
	var shape := BoxShape3D.new()
	shape.size = Vector3(size.x, deep, size.y)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = -deep / 2
	_inside.collision_layer = 0
	_inside.collision_mask = 8
	_inside.add_child(collision)
	_inside.body_entered.connect(func(body: Node3D) -> void:
		EventBus.play("splash", body.global_position)
		splashed.emit(body.global_position))
	add_child(_inside)
