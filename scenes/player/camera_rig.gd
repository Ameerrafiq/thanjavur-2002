class_name CameraRig
extends Node3D
## Third-person camera. Follows its parent with a soft lag and turns with the mouse.
## The SpringArm3D below it pulls the camera in when a wall is in the way.

const MOUSE_SENSITIVITY := 0.0025
const MIN_PITCH := deg_to_rad(-55.0)
const MAX_PITCH := deg_to_rad(20.0)
const HEIGHT := 1.25
const FOLLOW_SPEED := 9.0
const TURN_SPEED := 18.0
## Part of the boy's step bounce that the camera takes over. More than this makes people seasick.
const BOUNCE_SHARE := 0.35

## Where the camera looks, in radians. Movement uses this too.
var yaw := 0.0
var pitch := deg_to_rad(-8.0)

@onready var _target: Node3D = get_parent()
@onready var _arm: SpringArm3D = $SpringArm3D


func _ready() -> void:
	top_level = true
	yaw = _target.global_rotation.y
	global_position = _target.global_position + Vector3.UP * HEIGHT
	rotation = Vector3(pitch, yaw, 0.0)
	reset_physics_interpolation()


func _unhandled_input(event: InputEvent) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and captured:
		turn((event as InputEventMouseMotion).screen_relative)
	elif event is InputEventMouseButton and event.is_pressed() and not captured:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _physics_process(delta: float) -> void:
	var goal := _target.global_position + Vector3.UP * HEIGHT
	global_position = global_position.lerp(goal, 1.0 - exp(-FOLLOW_SPEED * delta))
	var turn_weight := 1.0 - exp(-TURN_SPEED * delta)
	rotation = Vector3(
		lerp_angle(rotation.x, pitch, turn_weight), lerp_angle(rotation.y, yaw, turn_weight), 0.0)


## Follow the step bounce of the boy, in metres.
func bounce(step_height: float) -> void:
	_arm.position.y = step_height * BOUNCE_SHARE


## Turn by a mouse movement in pixels.
func turn(pixels: Vector2) -> void:
	yaw = wrapf(yaw - pixels.x * MOUSE_SENSITIVITY, -PI, PI)
	pitch = clampf(pitch - pixels.y * MOUSE_SENSITIVITY, MIN_PITCH, MAX_PITCH)
