@tool
class_name Pool
extends StaticBody3D
## The washing pool of the mosque. A second camera, mirrored at the water, draws what the water shows (planar reflection).
## It only works when somebody is near and looks at the pool. Loose things float in it.

const SIZE := Vector2(7.0, 4.6)
const RIM := 0.45
const WATER := 0.42
const NEAR := 32.0
## The mirror has half as many pixels as the screen in each direction.
const SHARE := 0.5
const STONE := Color(0.70, 0.66, 0.58)

var _view: SubViewport
var _camera: Camera3D
var _seen: VisibleOnScreenNotifier3D
var _inside: Area3D
var _water := ShaderMaterial.new()


func _ready() -> void:
	_stone()
	var surface := PlaneMesh.new()
	surface.size = SIZE
	_water.shader = load("res://assets/materials/water.gdshader")
	surface.material = _water
	_show(surface, WATER)
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = SIZE
	var tiles := ShaderMaterial.new()
	tiles.shader = load("res://assets/materials/pool_floor.gdshader")
	floor_mesh.material = tiles
	_show(floor_mesh, 0.05)
	if Engine.is_editor_hint():
		return
	_view = SubViewport.new()
	_camera = Camera3D.new()
	_seen = VisibleOnScreenNotifier3D.new()
	_inside = Area3D.new()
	_seen.aabb = AABB(Vector3(-SIZE.x / 2, 0, -SIZE.y / 2), Vector3(SIZE.x, WATER, SIZE.y))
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
	var height := global_position.y + WATER
	var wanted := _seen.is_on_screen() and eye.global_position.distance_to(global_position) < NEAR and eye.global_position.y > height
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if wanted else SubViewport.UPDATE_DISABLED
	_water.set_shader_parameter("mirrored", 1.0 if wanted else 0.0)
	if not wanted:
		return
	var size := Vector2i(get_viewport().get_visible_rect().size * SHARE)
	if _view.size != size:
		_view.size = size
		_water.set_shader_parameter("mirror", _view.get_texture())
	if not _camera.environment:
		_camera.environment = _plain_air()
	var here := eye.global_transform
	var over := func(way: Vector3) -> Vector3: return Vector3(way.x, -way.y, way.z)
	_camera.fov = eye.fov
	_camera.near = 0.1
	_camera.far = 120.0
	_camera.global_transform = Transform3D(Basis(over.call(here.basis.x), -over.call(here.basis.y), over.call(here.basis.z)),
		Vector3(here.origin.x, 2.0 * height - here.origin.y, here.origin.z))


func _physics_process(_delta: float) -> void:
	for body in _inside.get_overlapping_bodies() if _inside else []:
		if body is RigidBody3D:
			var deep := clampf((global_position.y + WATER - body.global_position.y) / 0.15 + 0.5, 0.0, 1.0)
			body.apply_central_force(Vector3.UP * body.mass * 9.8 * 1.7 * deep - body.linear_velocity * body.mass * 2.2)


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
	shape.size = Vector3(SIZE.x, WATER, SIZE.y)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = WATER / 2
	_inside.collision_layer = 0
	_inside.collision_mask = 8
	_inside.add_child(collision)
	_inside.body_entered.connect(func(body: Node3D) -> void: EventBus.play("splash", body.global_position))
	add_child(_inside)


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


func _show(mesh: Mesh, height: float) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position.y = height
	part.layers = 2
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(part)
