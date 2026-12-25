class_name Player
extends CharacterBody3D
## The boy: walking, jogging, sprinting and jumping, relative to where the camera looks.

const WALK_SPEED := 1.6
const JOG_SPEED := 3.2
const SPRINT_SPEED := 5.4
const ACCELERATION := 14.0
const AIR_ACCELERATION := 5.0
const TURN_SPEED := 10.0
const JUMP_HEIGHT := 0.75
const GRAVITY := 16.0
## Seconds after stepping off an edge in which a jump still counts.
const COYOTE_TIME := 0.1
## The heaviest thing, in kilograms, that he pushes at his own speed.
const STRENGTH := 3.0

## While he talks, plays or sits, the keys do not move him.
var locked := false

var _time_off_floor := 0.0
var _bag: Node3D
var _swing := 0.0

@onready var model: PersonModel = $Model
@onready var _camera_rig: CameraRig = $CameraRig


func _ready() -> void:
	model.stepped.connect(_on_step)


## Soft on the earth of the street, harder on stone and cement, and louder when he runs.
func _on_step() -> void:
	var stone := false
	for i in get_slide_collision_count():
		var under := get_slide_collision(i)
		if under.get_normal().y > 0.7 and under.get_collider() is Node:
			stone = (under.get_collider() as Node).name != &"Ground"
	EventBus.play("step_stone" if stone else "step", global_position, 0.6 + 0.12 * Vector2(velocity.x, velocity.z).length())


## The way he looks.
func facing() -> Vector3:
	return model.global_basis.z.normalized()


func face(point: Vector3) -> void:
	var way := point - global_position
	create_tween().tween_property(model, "rotation:y", model.rotation.y + angle_difference(model.rotation.y, atan2(way.x, way.z)), 0.35)


## The yellow cloth bag (manjappai) in his left hand.
func carry_bag(yes: bool) -> void:
	if yes and not _bag:
		_bag = Goods.bag()
		var hand := BoneAttachment3D.new()
		model.find_children("*", "Skeleton3D", true, false)[0].add_child(hand)
		hand.bone_name = "LeftHand"
		hand.add_child(_bag)
	if _bag:
		_bag.visible = yes


func _physics_process(delta: float) -> void:
	_move(delta)
	_jump_and_fall(delta)
	var wanted := velocity
	move_and_slide()
	_push(wanted)
	var ground_speed := Vector2(velocity.x, velocity.z).length()
	model.animate(ground_speed, is_on_floor())
	if _bag and _bag.visible:  # it hangs straight down, whatever the hand does
		_bag.global_basis = Basis(Vector3.UP, model.global_rotation.y + PI / 2 + 0.2 * sin(_swing)).scaled(Vector3.ONE * 0.85)
		_swing += delta * (1.0 + ground_speed * 1.8)
	_camera_rig.bounce(model.step_height)


func _move(delta: float) -> void:
	var input := Vector2.ZERO if locked else Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, _camera_rig.yaw)
	var target := direction * _wanted_speed()
	var rate := ACCELERATION if is_on_floor() else AIR_ACCELERATION
	velocity.x = move_toward(velocity.x, target.x, rate * delta)
	velocity.z = move_toward(velocity.z, target.z, rate * delta)
	if not direction.is_zero_approx():
		var facing := atan2(direction.x, direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, facing, 1.0 - exp(-TURN_SPEED * delta))


## Things that lie loose get a push. Light ones fly off and are lifted a little, like a kick; heavy ones only slide.
func _push(wanted: Vector3) -> void:
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		var thing := hit.get_collider() as RigidBody3D
		if not thing or hit.get_normal().y > 0.7:
			continue
		var way := -hit.get_normal()
		way.y = 0.0
		way = way.normalized()
		var faster := wanted.dot(way) - thing.linear_velocity.dot(way)
		if faster <= 0.0:
			continue
		var light := clampf(1.0 - thing.mass / 2.0, 0.0, 1.0)
		if thing is LooseThing and faster > 1.0:
			(thing as LooseThing).knock(faster)
		thing.apply_impulse((way * (1.0 + 0.7 * light) + Vector3.UP * 0.30 * light) * faster * minf(thing.mass, STRENGTH), hit.get_position() - thing.global_position)


func _wanted_speed() -> float:
	if Input.is_action_pressed("sprint"):
		return SPRINT_SPEED
	if Input.is_action_pressed("walk"):
		return WALK_SPEED
	return JOG_SPEED


func _jump_and_fall(delta: float) -> void:
	_time_off_floor = 0.0 if is_on_floor() else _time_off_floor + delta
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	if not locked and Input.is_action_just_pressed("jump") and _time_off_floor < COYOTE_TIME:
		velocity.y = sqrt(2.0 * GRAVITY * JUMP_HEIGHT)
		_time_off_floor = COYOTE_TIME
