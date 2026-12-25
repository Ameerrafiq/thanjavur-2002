class_name BoyModel
extends Node3D
## Grey-box boy. Swings arms and legs and bounces a little with every step.

const STEPS_PER_METRE := 1.5
const BOUNCE := 0.045
const FULL_SWING_SPEED := 5.4

var _phase := 0.0
var _swing := 0.0

@onready var _left_leg: Node3D = $LeftLeg
@onready var _right_leg: Node3D = $RightLeg
@onready var _left_arm: Node3D = $LeftArm
@onready var _right_arm: Node3D = $RightArm


func animate(speed: float, delta: float) -> void:
	_phase = fmod(_phase + speed * delta * STEPS_PER_METRE * PI, TAU)
	var wanted := sqrt(clampf(speed / FULL_SWING_SPEED, 0.0, 1.0))
	_swing = lerpf(_swing, wanted, 1.0 - exp(-10.0 * delta))
	var angle := sin(_phase) * 0.75 * _swing
	_left_leg.rotation.x = angle
	_right_leg.rotation.x = -angle
	_left_arm.rotation.x = -angle * 0.8
	_right_arm.rotation.x = angle * 0.8
	position.y = absf(cos(_phase)) * BOUNCE * _swing
