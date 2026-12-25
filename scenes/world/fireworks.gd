class_name Fireworks
extends Node3D
## Deepavali fire: fountains ("flower pots") on the ground in turns, and rockets that burst above the roofs after dark.

const COLORS: Array[Color] = [Color(1.0, 0.72, 0.30), Color(1.0, 0.30, 0.24), Color(0.36, 1.0, 0.48), Color(0.45, 0.62, 1.0), Color(1.0, 0.45, 0.85)]
const BURSTS := 4

var street: FestivalStreet
var lane: Path3D

var _fountains: Array[GPUParticles3D] = []
var _bursts: Array[GPUParticles3D] = []
var _flashes: Array[OmniLight3D] = []
var _glows: Array[OmniLight3D] = []
var _next_burst := 1.0
var _next_fountain := 0.5
var _turn := 0
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	var places: Array[Vector3] = [street.spot(20.0, 1.6).origin, street.spot(31.0, 0.4).origin, street.spot(52.0, -1.4).origin, lane.curve.sample_baked(16.0) + Vector3(1.2, 0, 0), lane.curve.sample_baked(40.0) + Vector3(-1.2, 0, 0)]
	for at in places:
		_fountains.append(_fountain(at))
		_glows.append(_flash(at + Vector3.UP * 0.9, 7.5))
	for i in BURSTS:
		_bursts.append(_burst(COLORS[i]))
		_flashes.append(_flash(Vector3.ZERO, 38.0))


func _process(delta: float) -> void:
	for i in _glows.size():
		var burning := _fountains[i].emitting
		_glows[i].light_energy = move_toward(_glows[i].light_energy, _random.randf_range(1.6, 3.0) if burning else 0.0, delta * 14.0)
		_glows[i].visible = _glows[i].light_energy > 0.01
	for flash in _flashes:
		flash.light_energy = move_toward(flash.light_energy, 0.0, delta * 3.2)
		flash.visible = flash.light_energy > 0.01
	_next_fountain -= delta
	if _next_fountain < 0.0 and (TimeManager.hour > 18.0 or TimeManager.hour < 7.5):
		_next_fountain = _random.randf_range(1.5, 3.0)
		var fountain := _fountains[_turn % _fountains.size()]
		fountain.emitting = true
		EventBus.play("fountain", fountain.global_position)
		(fountain.get_child(0) as Timer).start()
		_turn += 1
	_next_burst -= delta
	if _next_burst < 0.0 and TimeManager.night() > 0.5:
		_next_burst = _random.randf_range(0.7, 2.2)
		shoot(_random.randi() % BURSTS)


func shoot(number: int) -> void:
	var here := get_viewport().get_camera_3d()
	var middle := here.global_position if here else Vector3.ZERO
	var a := _random.randf() * TAU
	var at := Vector3(middle.x + cos(a) * _random.randf_range(28, 55), _random.randf_range(22, 34), middle.z + sin(a) * _random.randf_range(28, 55))
	_bursts[number].global_position = at
	_bursts[number].restart()
	_flashes[number].global_position = at + Vector3.DOWN * 8.0
	_flashes[number].light_color = COLORS[number].lerp(Color.WHITE, 0.3)
	_flashes[number].light_energy = 2.2
	await get_tree().create_timer(at.distance_to(middle) / 340.0).timeout  # sound is slower than light
	EventBus.play("burst", at)


func _fountain(at: Vector3) -> GPUParticles3D:
	var kit := MeshKit.new()
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.055, 0.0), Vector2(0.075, 0.04), Vector2(0.05, 0.10), Vector2(0.018, 0.15), Vector2(0.0, 0.15)]), Transform3D(Basis(), at), Color(0.62, 0.24, 0.18), 12)
	kit.commit(self)
	var move := ParticleProcessMaterial.new()
	move.direction = Vector3.UP
	move.spread = 13.0
	move.initial_velocity_min = 3.4
	move.initial_velocity_max = 6.4
	move.gravity = Vector3(0, -7.0, 0)
	move.scale_min = 0.4
	move.scale_max = 1.2
	move.color_ramp = _fade(Color(1.0, 0.72, 0.30), Color(1.0, 0.34, 0.08))
	var fire := GPUParticles3D.new()
	fire.amount = 650
	fire.lifetime = 1.5
	fire.emitting = false
	fire.speed_scale = 0.9
	fire.process_material = move
	fire.draw_pass_1 = soft_dot(0.045, true)
	fire.position = at + Vector3.UP * 0.15
	fire.visibility_aabb = AABB(Vector3(-2, -0.2, -2), Vector3(4, 4, 4))
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var stop := Timer.new()
	stop.wait_time = 6.0
	stop.one_shot = true
	stop.timeout.connect(func() -> void: fire.emitting = false)
	fire.add_child(stop)
	add_child(fire)
	return fire


func _burst(color: Color) -> GPUParticles3D:
	var move := ParticleProcessMaterial.new()
	move.direction = Vector3.UP
	move.spread = 180.0
	move.initial_velocity_min = 8.0
	move.initial_velocity_max = 11.0
	move.damping_min = 4.0
	move.damping_max = 5.0
	move.gravity = Vector3(0, -2.2, 0)
	move.color_ramp = _fade(color.lerp(Color.WHITE, 0.45), color)
	var fire := GPUParticles3D.new()
	fire.amount = 260
	fire.lifetime = 2.3
	fire.one_shot = true
	fire.explosiveness = 1.0
	fire.emitting = false
	fire.process_material = move
	fire.draw_pass_1 = soft_dot(0.34, true)
	fire.visibility_aabb = AABB(Vector3.ONE * -22, Vector3.ONE * 44)
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(fire)
	return fire


func _flash(at: Vector3, reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = Color(1.0, 0.74, 0.40)
	light.omni_range = reach
	light.light_energy = 0.0
	light.visible = false
	light.light_bake_mode = Light3D.BAKE_DISABLED
	add_child(light)
	return light


static func _fade(from: Color, to: Color) -> GradientTexture1D:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	fade.colors = PackedColorArray([from, to, Color(to, 0.0)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	return ramp


## A round dot that always faces the camera. Fire adds its light to what is behind it; steam does not.
static func soft_dot(size: float, fire: bool) -> QuadMesh:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if fire else BaseMaterial3D.BLEND_MODE_MIX
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(1.25, 1.05, 0.9) if fire else Color.WHITE
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	var disc := GradientTexture2D.new()
	disc.gradient = fade
	disc.fill = GradientTexture2D.FILL_RADIAL
	disc.fill_from = Vector2(0.5, 0.5)
	disc.fill_to = Vector2(0.5, 0.0)
	disc.width = 32
	disc.height = 32
	material.albedo_texture = disc
	var dot := QuadMesh.new()
	dot.size = Vector2(size, size)
	dot.material = material
	return dot
