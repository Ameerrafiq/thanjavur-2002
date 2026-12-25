class_name Crater
extends Node3D
## Where the star fell: a ring of burnt earth in the rice, a glowing stone in the middle, and thin smoke.

const RADIUS := 3.4

var _light := OmniLight3D.new()
var _time := 0.0


func _ready() -> void:
	var kit := MeshKit.new()
	var random := RandomNumberGenerator.new()
	random.seed = 430
	kit.bend = func(at: Vector3) -> Vector3: return at + Vector3(0, 0.10 * sin(at.x * 3.1) * sin(at.z * 2.7), 0) * smoothstep(0.1, 0.6, at.y)
	kit.lathe(Materials.clay(), PackedVector2Array([Vector2(RADIUS + 1.6, 0.0), Vector2(RADIUS + 0.5, 0.18), Vector2(RADIUS - 0.3, 0.78), Vector2(RADIUS - 0.9, 0.62), Vector2(1.6, 0.16), Vector2(0.0, 0.10)]), Transform3D(), Color(0.17, 0.12, 0.09), 40)
	kit.bend = Callable()
	for i in 70:
		var a := random.randf() * TAU
		var far := RADIUS * random.randf_range(0.75, 1.9)
		var size := random.randf_range(0.06, 0.30)
		kit.box(Materials.clay(), Vector3(size, size * 0.8, size * 1.2), Transform3D(Basis.from_euler(Vector3(random.randf(), random.randf(), random.randf()) * TAU), Vector3(cos(a) * far, 0.06 + (0.55 if far < RADIUS else 0.0), sin(a) * far)), Color(0.15, 0.11, 0.09).lightened(random.randf() * 0.12), 0.03)
	kit.lathe(Materials.polished(), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.62, 0.16), Vector2(0.74, 0.46), Vector2(0.42, 0.86), Vector2(0.0, 0.98)]), Transform3D(Basis(Vector3.RIGHT, 0.35), Vector3.ZERO), Color(0.10, 0.09, 0.12), 7)
	for i in 9:  # cracks that glow
		var a := i * 2.4
		var line := PackedVector3Array()
		for k in 6:
			line.append(Vector3(cos(a + k * 0.16) * (0.30 + k * 0.42), 0.90 if k == 0 else 0.14 + 0.03 * k, sin(a + k * 0.16) * (0.30 + k * 0.42)))
		kit.tube(Materials.light("star", 3.2, 0.55, 0.35), line, PackedFloat32Array([0.035, 0.020, 0.012, 0.006]), Color(1.0, 0.72, 0.34) if i % 2 else Color(0.46, 0.92, 0.80), 5)
	kit.commit(self)
	_light.position = Vector3(0, 1.3, 0)
	_light.light_color = Color(1.0, 0.70, 0.40)
	_light.omni_range = 11.0
	_light.light_volumetric_fog_energy = 2.0
	add_child(_light)
	var smoke := FogVolume.new()
	smoke.shape = RenderingServer.FOG_VOLUME_SHAPE_CONE
	smoke.size = Vector3(5.0, 13.0, 5.0)
	smoke.position = Vector3(0, 6.4, 0)
	smoke.rotation = Vector3(0.12, 0, PI + 0.10)
	var air := FogMaterial.new()
	air.density = 0.22
	air.albedo = Color(0.62, 0.58, 0.56)
	air.edge_fade = 0.6
	smoke.material = air
	add_child(smoke)
	for i in 10:  # nobody climbs in
		var body := StaticBody3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.6, 1.0, 1.6)
		var collision := CollisionShape3D.new()
		collision.shape = shape
		collision.position.y = 0.4
		body.add_child(collision)
		body.position = Vector3(cos(TAU * i / 10), 0, sin(TAU * i / 10)) * (RADIUS - 0.6)
		add_child(body)


func _process(delta: float) -> void:
	_time += delta
	_light.light_energy = (1.0 + 3.2 * TimeManager.night()) * (0.85 + 0.15 * sin(_time * 1.9) * sin(_time * 3.1))
