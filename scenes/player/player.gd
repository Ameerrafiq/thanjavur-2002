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

var _time_off_floor := 0.0

@onready var _model: BoyModel = $Model
@onready var _camera_rig: CameraRig = $CameraRig


func _physics_process(delta: float) -> void:
	_move(delta)
	_jump_and_fall(delta)
	move_and_slide()
	var ground_speed := Vector2(velocity.x, velocity.z).length()
	_model.animate(ground_speed if is_on_floor() else 0.0, delta)
	_camera_rig.bounce(_model.position.y)


func _move(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, _camera_rig.yaw)
	var target := direction * _wanted_speed()
	var rate := ACCELERATION if is_on_floor() else AIR_ACCELERATION
	velocity.x = move_toward(velocity.x, target.x, rate * delta)
	velocity.z = move_toward(velocity.z, target.z, rate * delta)
	if not direction.is_zero_approx():
		var facing := atan2(direction.x, direction.z)
		_model.rotation.y = lerp_angle(_model.rotation.y, facing, 1.0 - exp(-TURN_SPEED * delta))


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
	if Input.is_action_just_pressed("jump") and _time_off_floor < COYOTE_TIME:
		velocity.y = sqrt(2.0 * GRAVITY * JUMP_HEIGHT)
		_time_off_floor = COYOTE_TIME
