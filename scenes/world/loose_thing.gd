class_name LooseThing
extends RigidBody3D
## A thing that the boy can push, kick, tip over and throw into the pool. Each kind has its own weight, grip and bounce.

enum Kind { RUBBER_BALL, FOOTBALL, COCONUT, CLAY_POT, TIN, CRATE, BASKET, TYRE }

## Weight in kilograms, grip (friction), bounce, and how fast rolling and moving die out.
const NATURE: Dictionary = {
	Kind.RUBBER_BALL: {"weight": 0.15, "grip": 0.7, "bounce": 0.92, "spin_loss": 0.5, "air": 0.12},
	Kind.FOOTBALL: {"weight": 0.43, "grip": 0.6, "bounce": 0.60, "spin_loss": 0.8, "air": 0.15},
	Kind.COCONUT: {"weight": 1.4, "grip": 0.8, "bounce": 0.15, "spin_loss": 1.5, "air": 0.05},
	Kind.CLAY_POT: {"weight": 1.8, "grip": 0.7, "bounce": 0.05, "spin_loss": 1.0, "air": 0.05},
	Kind.TIN: {"weight": 0.5, "grip": 0.4, "bounce": 0.25, "spin_loss": 0.6, "air": 0.05},
	Kind.CRATE: {"weight": 5.0, "grip": 0.75, "bounce": 0.05, "spin_loss": 0.6, "air": 0.05},
	Kind.BASKET: {"weight": 0.7, "grip": 0.8, "bounce": 0.10, "spin_loss": 1.2, "air": 0.2},
	Kind.TYRE: {"weight": 1.1, "grip": 0.9, "bounce": 0.45, "spin_loss": 0.15, "air": 0.05},
}

static var _meshes: Dictionary = {}

var kind := Kind.RUBBER_BALL

var _before := Vector3.ZERO
var _knocked := 0


static func make(of: Kind, at: Transform3D) -> LooseThing:
	var thing := LooseThing.new()
	thing.kind = of
	thing.transform = at
	return thing


func _ready() -> void:
	var nature: Dictionary = NATURE[kind]
	mass = nature.weight
	var surface := PhysicsMaterial.new()
	surface.friction = nature.grip
	surface.bounce = nature.bounce
	physics_material_override = surface
	angular_damp = nature.spin_loss
	linear_damp = nature.air
	collision_layer = 8
	collision_mask = 1 | 2 | 4 | 8
	contact_monitor = true
	max_contacts_reported = 2
	body_entered.connect(func(_body: Node) -> void: knock((linear_velocity - _before).length()))
	continuous_cd = kind == Kind.RUBBER_BALL
	var part := MeshInstance3D.new()
	part.mesh = _mesh(kind)
	part.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	add_child(part)
	var collision := CollisionShape3D.new()
	collision.shape = _shape(kind)
	add_child(collision)


func _physics_process(_delta: float) -> void:
	if not sleeping:
		_before = linear_velocity


## The sound of a hit; "speed" is how suddenly it changed, in metres per second.
func knock(speed: float) -> void:
	var now := Time.get_ticks_msec()
	if speed < 0.9 or now - _knocked < 120:
		return
	_knocked = now
	var sound: String = {Kind.TIN: "clank", Kind.CRATE: "wood", Kind.COCONUT: "wood", Kind.CLAY_POT: "clank"}.get(kind, "thud")
	EventBus.play(sound, global_position, clampf(speed / 5.0, 0.1, 1.0), 0.75 if kind == Kind.CLAY_POT else 1.0)


## Every mesh has its middle at the origin, so that it turns around its own weight.
static func _mesh(of: Kind) -> ArrayMesh:
	if _meshes.has(of):
		return _meshes[of]
	var kit := MeshKit.new()
	var clay := Materials.moving(Materials.clay())
	var plastic := Materials.moving(Materials.plastic())
	var wood := Materials.moving(Materials.wood())
	var iron := Materials.moving(Materials.iron())
	match of:
		Kind.RUBBER_BALL:
			kit.lathe(plastic, _ball(0.055), Transform3D(), Color(0.80, 0.18, 0.14), 20)
			kit.lathe(plastic, PackedVector2Array([Vector2(0.0552, -0.009), Vector2(0.0565, 0.0), Vector2(0.0552, 0.009)]), Transform3D(), Color(0.95, 0.90, 0.80), 20)
		Kind.FOOTBALL:
			kit.lathe(plastic, _ball(0.11), Transform3D(), Color(0.90, 0.87, 0.78), 24)
			for spot: Vector3 in [Vector3(0, 1, 0), Vector3(0, -1, 0), Vector3(0.89, 0.45, 0), Vector3(0.28, 0.45, 0.85), Vector3(-0.72, 0.45, 0.53), Vector3(-0.72, 0.45, -0.53), Vector3(0.28, 0.45, -0.85),
					Vector3(-0.89, -0.45, 0), Vector3(-0.28, -0.45, 0.85), Vector3(0.72, -0.45, 0.53), Vector3(0.72, -0.45, -0.53), Vector3(-0.28, -0.45, -0.85)]:
				var turn := Basis(Quaternion(Vector3.UP, spot.normalized()))
				kit.lathe(plastic, PackedVector2Array([Vector2(0.040, 0.1015), Vector2(0.036, 0.1075), Vector2(0.0, 0.1120)]), Transform3D(turn, Vector3.ZERO), Color(0.10, 0.10, 0.11), 5)
		Kind.COCONUT:
			kit.lathe(clay, PackedVector2Array([Vector2(0, -0.12), Vector2(0.06, -0.10), Vector2(0.095, -0.03), Vector2(0.095, 0.03), Vector2(0.06, 0.09), Vector2(0.02, 0.12), Vector2(0, 0.125)]), Transform3D(), Color(0.45, 0.33, 0.20), 14)
		Kind.CLAY_POT:
			kit.lathe(clay, PackedVector2Array([Vector2(0.0, -0.17), Vector2(0.08, -0.165), Vector2(0.155, -0.09), Vector2(0.17, 0.0), Vector2(0.14, 0.08), Vector2(0.08, 0.12), Vector2(0.075, 0.145), Vector2(0.11, 0.17), Vector2(0.10, 0.172), Vector2(0.06, 0.14), Vector2(0.05, 0.08), Vector2(0, -0.10)]), Transform3D(), Color(0.64, 0.31, 0.19), 22)
		Kind.TIN:
			kit.lathe(iron, PackedVector2Array([Vector2(0, -0.115), Vector2(0.078, -0.115), Vector2(0.082, -0.108), Vector2(0.078, -0.10), Vector2(0.078, 0.10), Vector2(0.082, 0.108), Vector2(0.078, 0.115), Vector2(0.0, 0.112)]), Transform3D(), Color(0.62, 0.60, 0.56), 20)
			kit.lathe(iron, PackedVector2Array([Vector2(0.0787, -0.07), Vector2(0.0790, 0.0), Vector2(0.0787, 0.07)]), Transform3D(), Color(0.82, 0.60, 0.16), 20)
		Kind.CRATE:
			for y: float in [-0.13, 0.0, 0.13]:
				for side: float in [-1.0, 1.0]:
					kit.box(wood, Vector3(0.52, 0.10, 0.018), Transform3D(Basis(), Vector3(0, y, side * 0.17)), Color(0.62, 0.46, 0.30), 0.006)
					kit.box(wood, Vector3(0.018, 0.10, 0.34), Transform3D(Basis(), Vector3(side * 0.25, y, 0)), Color(0.58, 0.42, 0.27), 0.006)
			for x: float in [-0.23, 0.23]:
				for z: float in [-0.15, 0.15]:
					kit.box(wood, Vector3(0.035, 0.36, 0.035), Transform3D(Basis(), Vector3(x, 0, z)), Color(0.48, 0.34, 0.22), 0.006)
			for i in 5:
				kit.box(wood, Vector3(0.09, 0.014, 0.34), Transform3D(Basis(), Vector3((i - 2) * 0.10, -0.172, 0)), Color(0.55, 0.40, 0.26), 0.004)
		Kind.BASKET:
			for i in 9:
				var y := -0.12 + i * 0.03
				var wide := lerpf(0.15, 0.23, i / 8.0)
				var ring := PackedVector3Array()
				for k in 25:
					ring.append(Vector3(cos(TAU * k / 24) * wide, y + 0.005 * (1 if (k + i) % 2 else -1), sin(TAU * k / 24) * wide))
				kit.tube(clay, ring, PackedFloat32Array([0.017]), Color(0.72, 0.55, 0.32).darkened(0.08 * (i % 2)), 5)
			kit.lathe(clay, PackedVector2Array([Vector2(0, -0.13), Vector2(0.15, -0.13), Vector2(0.15, -0.115), Vector2(0, -0.115)]), Transform3D(), Color(0.60, 0.45, 0.26), 20)
		Kind.TYRE:
			var ring := PackedVector3Array()
			for k in 41:
				ring.append(Vector3(0, cos(TAU * k / 40) * 0.30, sin(TAU * k / 40) * 0.30))
			kit.tube(Materials.moving(Materials.clay()), ring, PackedFloat32Array([0.026]), Color(0.10, 0.10, 0.10), 9)
	_meshes[of] = kit.mesh()
	return _meshes[of]


static func _shape(of: Kind) -> Shape3D:
	match of:
		Kind.RUBBER_BALL, Kind.FOOTBALL, Kind.COCONUT:
			var ball := SphereShape3D.new()
			ball.radius = {Kind.RUBBER_BALL: 0.055, Kind.FOOTBALL: 0.11, Kind.COCONUT: 0.10}[of]
			return ball
		Kind.CRATE:
			var box := BoxShape3D.new()
			box.size = Vector3(0.54, 0.36, 0.36)
			return box
	var hull := ConvexPolygonShape3D.new()
	var outline: Array[Vector2] = [Vector2(0.09, -0.17), Vector2(0.17, -0.03), Vector2(0.12, 0.10), Vector2(0.11, 0.17)]
	match of:
		Kind.TIN:
			outline = [Vector2(0.08, -0.115), Vector2(0.08, 0.115)]
		Kind.BASKET:
			outline = [Vector2(0.15, -0.14), Vector2(0.245, 0.14)]
		Kind.TYRE:
			outline = [Vector2(0.31, -0.022), Vector2(0.326, 0.0), Vector2(0.31, 0.022)]
	var points := PackedVector3Array()
	for point in outline:
		for k in 20:
			var a := TAU * k / 20
			points.append(Vector3(point.y, cos(a) * point.x, sin(a) * point.x) if of == Kind.TYRE else Vector3(cos(a) * point.x, point.y, sin(a) * point.x))
	hull.points = points
	return hull


static func _ball(radius: float) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in 13:
		var a := lerpf(-PI / 2, PI / 2, i / 12.0)
		line.append(Vector2(cos(a), sin(a)) * radius)
	return line
