class_name BoyModel
extends Node3D
## Moves the skeleton of boy.glb: standing, walking, running and jumping, mixed by speed.
## The angles are typical for children who walk and run, in degrees, at 8 moments of one stride.
## A stride is two steps and starts when the foot of that leg touches the ground.

const WALK_HIP: Array[float] = [26, 19, 7, -5, -11, 3, 23, 29]
const WALK_KNEE: Array[float] = [6, 17, 12, 7, 12, 42, 58, 24]
const WALK_FOOT: Array[float] = [2, -4, 5, 10, 2, -16, -4, 4]
const RUN_HIP: Array[float] = [36, 25, 5, -14, -19, 5, 37, 46]
const RUN_KNEE: Array[float] = [20, 38, 31, 18, 40, 90, 96, 50]
const RUN_FOOT: Array[float] = [4, 17, 14, -14, -24, -12, 0, 6]
const LEG_IN := 4.0  # the model stands with its feet apart; this brings them together
const ANKLE_HEIGHT := 0.054
const TOE_HEIGHT := 0.022

## How far the body is above its standing height, in metres. The camera takes over a part of it.
var step_height := 0.0

var _speed := 0.0
var _on_floor := true
var _phase := 0.0
var _time := 0.0
var _air := 0.0
var _landing := 0.0
var _bones: Dictionary = {}
var _skeleton: Skeleton3D


func _ready() -> void:
	_skeleton = find_children("*", "Skeleton3D", true, false)[0]
	for i in _skeleton.get_bone_count():
		_bones[_skeleton.get_bone_name(i)] = i
	_dress()


## Called by the player on every physics step.
func animate(speed: float, on_floor: bool) -> void:
	if on_floor and not _on_floor:
		_landing = 1.0
	_speed = speed
	_on_floor = on_floor


func _process(delta: float) -> void:
	_time += delta
	_landing = move_toward(_landing, 0.0, delta * 4.5)
	_air = move_toward(_air, 0.0 if _on_floor else 1.0, delta * 7.0)
	var moving := smoothstep(0.05, 1.2, _speed)
	var running := smoothstep(2.0, 3.6, _speed)
	var stride := 0.62 + 0.35 * _speed
	_phase = fposmod(_phase + _speed / stride * delta, 1.0)
	_pose_legs(moving, running)
	_pose_body(moving, running)
	_pose_arms(moving, running)
	_stand_on_ground(moving * running)


func _pose_legs(moving: float, running: float) -> void:
	var crouch := sin(_landing * PI) * 0.5 + _landing * 0.5
	for side: String in ["Left", "Right"]:
		var mirror := 1.0 if side == "Left" else -1.0
		var at := _phase if side == "Left" else fposmod(_phase + 0.5, 1.0)
		var hip := lerpf(_curve(WALK_HIP, at), _curve(RUN_HIP, at), running) * moving
		var knee := lerpf(_curve(WALK_KNEE, at), _curve(RUN_KNEE, at), running) * moving
		var foot := lerpf(_curve(WALK_FOOT, at), _curve(RUN_FOOT, at), running) * moving
		hip = lerpf(hip, 38.0 if side == "Left" else 12.0, _air) + 22.0 * crouch
		knee = lerpf(knee, 62.0 if side == "Left" else 40.0, _air) + 42.0 * crouch
		foot = lerpf(foot, -22.0, _air) + 20.0 * crouch
		_turn(side + "UpperLeg", Vector3(-hip, 0, -LEG_IN * mirror))
		_turn(side + "LowerLeg", Vector3(knee, 0, -LEG_IN * 0.7 * mirror))
		_turn(side + "Foot", Vector3(-foot, 0, LEG_IN * 1.7 * mirror))
		_turn(side + "Toes", Vector3(-28.0 * smoothstep(0.34, 0.5, at) * smoothstep(0.66, 0.55, at) * moving * (1.0 - _air), 0, 0))


func _pose_body(moving: float, running: float) -> void:
	var twist := cos(_phase * TAU) * lerpf(5.0, 9.0, running) * moving
	var lean := (lerpf(2.0, 9.0, running) + 4.0 * smoothstep(3.5, 5.4, _speed)) * moving + 10.0 * _landing
	var breath := sin(_time * 1.9)
	var shift := sin(_time * 0.55) * 1.6 * (1.0 - moving)
	var roll := sin(_phase * TAU) * 2.4 * moving
	_turn("Hips", Vector3(lean * 0.5, -twist, roll + shift))
	_turn("Spine", Vector3(lean * 0.3 + breath * 0.5, twist * 0.9, -roll * 0.8 - shift * 0.9))
	_turn("Chest", Vector3(lean * 0.2 + breath * 0.9, twist * 0.9, -roll * 0.4 - shift * 0.4))
	_turn("Neck", Vector3(-lean * 0.35, -twist * 0.4, 0))
	_turn("Head", Vector3(-lean * 0.45 + 1.5 * sin(_phase * TAU * 2.0) * moving, -twist * 0.4 + sin(_time * 0.37) * 7.0 * (1.0 - moving), shift * 0.5))


func _pose_arms(moving: float, running: float) -> void:
	for side: String in ["Left", "Right"]:
		var mirror := 1.0 if side == "Left" else -1.0
		var at := _phase if side == "Left" else fposmod(_phase + 0.5, 1.0)
		var swing := -cos(at * TAU) * lerpf(20.0, 40.0, running) * moving - lerpf(0.0, 8.0, running) * moving
		var elbow := lerpf(lerpf(16.0, 22.0 - 8.0 * cos(at * TAU), moving), 84.0 - 14.0 * cos(at * TAU), running)
		swing = lerpf(swing, 18.0, _air)
		elbow = lerpf(elbow, 46.0, _air)
		_turn(side + "Shoulder", Vector3(0, 0, -4.0 * mirror))
		var arm: Vector3 = _direction(side + "UpperArm", side + "LowerArm")
		var down := Vector3(lerpf(0.17, 0.60, _air) * mirror, -1.0, 0.02).normalized()
		_rotate_bone(side + "UpperArm", Quaternion(Vector3.RIGHT, deg_to_rad(-swing)) * Quaternion(arm, down))
		# the model has slightly bent elbows; turn from there to the wanted bend
		var forearm: Vector3 = _direction(side + "LowerArm", side + "Hand")
		_rotate_bone(side + "LowerArm", Quaternion(arm.cross(forearm).normalized(), deg_to_rad(elbow) - arm.angle_to(forearm)))


## Lower or lift the body so that the lowest foot is exactly on the ground. Running adds a short flight.
func _stand_on_ground(running: float) -> void:
	_skeleton.position.y = 0.0
	var lowest := INF
	for side: String in ["Left", "Right"]:
		lowest = minf(lowest, _skeleton.get_bone_global_pose(_bones[side + "Foot"]).origin.y - ANKLE_HEIGHT)
		lowest = minf(lowest, _skeleton.get_bone_global_pose(_bones[side + "Toes"]).origin.y - TOE_HEIGHT)
	var half := fposmod(_phase, 0.5)
	var flight := sin(clampf((half - 0.30) / 0.20, 0.0, 1.0) * PI) * 0.055 * running * (1.0 - _air)
	step_height = lerpf(-lowest + flight, 0.0, _air)
	_skeleton.position.y = step_height


## Materials that a .glb file cannot describe.
func _dress() -> void:
	var body: MeshInstance3D = find_children("*", "MeshInstance3D", true, false)[0]
	for i in body.mesh.get_surface_count():
		var material := body.mesh.surface_get_material(i) as StandardMaterial3D
		match material.resource_name:
			"Shirt":
				var checks := ShaderMaterial.new()
				checks.shader = load("res://assets/materials/checked_cloth.gdshader")
				body.set_surface_override_material(i, checks)
			"Skin":
				var skin: StandardMaterial3D = material.duplicate()
				skin.subsurf_scatter_enabled = true
				skin.subsurf_scatter_strength = 0.25
				skin.subsurf_scatter_skin_mode = true
				skin.rim_enabled = true
				skin.rim = 0.2
				skin.rim_tint = 0.6
				body.set_surface_override_material(i, skin)


func _direction(from: String, to: String) -> Vector3:
	return _skeleton.get_bone_rest(_bones[to]).origin.normalized() if from else Vector3.DOWN


func _turn(bone: String, degrees: Vector3) -> void:
	_rotate_bone(bone, Quaternion.from_euler(degrees * (PI / 180.0)))


func _rotate_bone(bone: String, rotation_now: Quaternion) -> void:
	_skeleton.set_bone_pose_rotation(_bones[bone], rotation_now)


## A smooth line through 8 values that repeats.
static func _curve(values: Array[float], at: float) -> float:
	var place := at * 8.0
	var i := int(place) % 8
	return cubic_interpolate(values[i], values[(i + 1) % 8], values[(i + 7) % 8], values[(i + 2) % 8], fposmod(place, 1.0))
