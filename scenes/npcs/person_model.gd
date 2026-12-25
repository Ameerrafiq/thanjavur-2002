class_name PersonModel
extends Node3D
## A person of the town: loads the body, gives the clothes their colours, and moves the skeleton.
## Standing, walking, running and jumping are mixed by speed. Sitting, lying and riding are poses.
## The angles are typical for children who walk and run, in degrees, at 8 moments of one stride.
## A stride is two steps and starts when the foot of that leg touches the ground.

signal stepped

const WALK_HIP: Array[float] = [26, 19, 7, -5, -11, 3, 23, 29]
const WALK_KNEE: Array[float] = [6, 17, 12, 7, 12, 42, 58, 24]
const WALK_FOOT: Array[float] = [2, -4, 5, 10, 2, -16, -4, 4]
const RUN_HIP: Array[float] = [36, 25, 5, -14, -19, 5, 37, 46]
const RUN_KNEE: Array[float] = [20, 38, 31, 18, 40, 90, 96, 50]
const RUN_FOOT: Array[float] = [4, 17, 14, -14, -24, -12, 0, 6]
const LEG_IN := 4.0  # the bodies stand with their feet apart; this brings them together

enum Pose { STAND, SIT, SIT_FLOOR, LIE, RIDE }
## What the hands do while somebody is busy.
enum Act { NONE, SELL, WORK, SWEEP, PRAY, POUR, READ, COMB, MILK }
## Hip forward, hip outward, knee, foot, and the lean of the back, in degrees.
const POSES := {
	Pose.SIT: [86.0, 4.0, 82.0, 2.0, 5.0], Pose.SIT_FLOOR: [94.0, 46.0, 128.0, -22.0, 8.0],
	Pose.LIE: [4.0, 5.0, 8.0, -28.0, 0.0], Pose.RIDE: [68.0, 13.0, 78.0, 4.0, 9.0]}

## The movements of the face, in the order of the files that tools/make_people.py writes.
const FACE: Array[String] = ["blink", "jaw", "pucker", "funnel", "wide", "smile", "frown", "press", "upper", "lower", "brow_up", "brow_down", "squint"]

const SILK := 0.55
## Colours per person: Top, Bottom and Pallu as [main, border, pattern colour, pattern, distance, shine], then hair, and how light the skin is.
const LOOKS := {
	"boy": {"Top": [Color(0.78, 0.75, 0.69), Color.WHITE, Color(0.36, 0.45, 0.62), 1, 0.034], "Bottom": [Color(0.20, 0.23, 0.34)], "skin": 0.8},
	"friend": {"Top": [Color(0.82, 0.42, 0.20), Color.WHITE, Color(0.95, 0.82, 0.52), 2, 0.05], "Bottom": [Color(0.40, 0.33, 0.24)], "skin": 0.74},
	"small_boy": {"Top": [Color(0.88, 0.74, 0.26), Color.WHITE, Color(0.76, 0.30, 0.22), 3, 0.05], "Bottom": [Color(0.24, 0.40, 0.44)], "skin": 0.86},
	"girl": {"Top": [Color(0.86, 0.68, 0.30), Color.WHITE, Color(0.70, 0.22, 0.30), 3, 0.04, 0.3], "Bottom": [Color(0.60, 0.13, 0.26), Color(0.86, 0.66, 0.24), Color(0.86, 0.60, 0.26), 3, 0.07, SILK], "skin": 0.84},
	"amma": {"Top": [Color(0.62, 0.15, 0.22), Color.WHITE, Color.WHITE, 0, 0.03, 0.3], "Bottom": [Color(0.10, 0.42, 0.36), Color(0.80, 0.55, 0.20), Color(0.74, 0.62, 0.26), 3, 0.06, SILK], "skin": 0.8},
	"paati": {"Top": [Color(0.40, 0.26, 0.20), Color.WHITE, Color.WHITE, 0, 0.03], "Bottom": [Color(0.80, 0.70, 0.54), Color(0.46, 0.20, 0.16), Color(0.62, 0.42, 0.30), 1, 0.05], "Hair": Color(0.62, 0.60, 0.57), "skin": 0.72},
	"appa": {"Top": [Color(0.62, 0.72, 0.80), Color.WHITE, Color(0.44, 0.55, 0.68), 2, 0.022], "Bottom": [Color(0.27, 0.24, 0.23)], "skin": 0.8},
	"annachi": {"Top": [Color(0.90, 0.88, 0.83)], "Bottom": [Color(0.90, 0.88, 0.82), Color(0.22, 0.46, 0.30)], "Hair": Color(0.16, 0.15, 0.15), "skin": 0.8},
	"thatha": {"Top": [Color(0.88, 0.85, 0.77)], "Bottom": [Color(0.90, 0.88, 0.81), Color(0.60, 0.42, 0.16)], "Hair": Color(0.74, 0.73, 0.70), "skin": 0.88},
	"bhai": {"Top": [Color(0.86, 0.86, 0.82)], "Bottom": [Color(0.40, 0.52, 0.66), Color(0.24, 0.32, 0.46), Color(0.20, 0.28, 0.42), 1, 0.055], "Hair": Color(0.13, 0.12, 0.11), "skin": 1.0},
}
const HAIR := Color(0.115, 0.10, 0.095)

## Name of the body in assets/characters/.
@export var person := "boy"
## Colours that replace those in LOOKS, so that one body can be several people.
@export var other_colors: Dictionary = {}
@export var pose := Pose.STAND
## Height of what he or she sits on.
@export var seat_height := 0.45

## How far the body is above its standing height, in metres. The camera takes over a part of it.
var step_height := 0.0
## Moves the lips, the head and one hand.
var talking := false
## The arm reaches forward to give or take something, 0 to 1.
var reach := 0.0
## Waves with the right hand, 0 to 1.
var wave := 0.0
## The jaw goes round.
var chewing := false
## Hands are in front of the body, holding something.
var carries := false
## Hands behind the back.
var behind := false
## What he or she is doing, and how much of it shows (it stops while talking).
var act := Act.NONE
## The head turns to this place, if it is not behind the back.
var looks_at: Node3D

## How the face moves at this moment, in the order of FACE. The dialogue fills it from the recorded line; empty is silent.
var speech := PackedFloat32Array()
## -1 is sad or angry, 0 is calm, 1 is a big smile.
var mood := 0.18

var _mouth := PackedFloat32Array()
var _speed := 0.0
var _on_floor := true
var _phase := 0.0
var _time := 0.0
var _air := 0.0
var _landing := 0.0
var _posed := 0.0
var _last_pose := Pose.STAND
var _carrying := 0.0
var _talk := 0.0
var _busy := 0.0
var _last_act := Act.NONE
var _holds_for := Act.NONE
var _held: Dictionary = {}  # Act -> what is in the hand
var _turned := Vector2.ZERO
var _next_blink := 1.5
var _ankle := 0.05
var _toe := 0.02
var _hip := 0.7
var _long_skirt := false
var _bones: Dictionary = {}
var _skeleton: Skeleton3D
var _skin: MeshInstance3D


func _ready() -> void:
	add_child((load("res://assets/characters/%s.glb" % person) as PackedScene).instantiate())
	_skeleton = find_children("*", "Skeleton3D", true, false)[0]
	for i in _skeleton.get_bone_count():
		_bones[_skeleton.get_bone_name(i)] = i
	_ankle = _skeleton.get_bone_global_rest(_bones.LeftFoot).origin.y
	_toe = _skeleton.get_bone_global_rest(_bones.LeftToes).origin.y
	_hip = _skeleton.get_bone_global_rest(_bones.LeftUpperLeg).origin.y
	_time = randf() * 20.0
	_mouth.resize(FACE.size())
	_posed = 0.0 if pose == Pose.STAND else 1.0
	_last_pose = pose
	_dress()


## The place of a hand in the world, to put something in it.
func hand(side := "Right") -> Vector3:
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(_bones[side + "Hand"]).origin


func head() -> Vector3:
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(_bones["Head"]).origin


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
	var before := _phase
	_phase = fposmod(_phase + _speed / stride * delta, 1.0)
	if _on_floor and moving > 0.4 and int(before * 2.0) != int(_phase * 2.0):
		stepped.emit()
	if pose != Pose.STAND:
		_last_pose = pose
	_posed = move_toward(_posed, 0.0 if pose == Pose.STAND else 1.0, delta * 2.2)
	_carrying = move_toward(_carrying, 1.0 if carries else 0.0, delta * 4.0)
	_talk = move_toward(_talk, 1.0 if talking else 0.0, delta * 3.0)
	if act != Act.NONE:
		_last_act = act
	_busy = move_toward(_busy, 0.0 if act == Act.NONE or talking or _speed > 0.3 else 1.0, delta * 1.6)
	if act != _holds_for:
		_take(act)
	_look(delta)
	_pose_legs(moving, running)
	_pose_body(moving, running)
	_pose_arms(moving, running)
	_stand_on_ground(moving * running)
	_face(delta)


func _look(delta: float) -> void:
	var wanted := Vector2.ZERO
	if looks_at and is_instance_valid(looks_at):
		var way := global_transform.basis.orthonormalized().inverse() * (looks_at.global_position + Vector3.UP * 1.45 - head())
		var angle := atan2(way.x, way.z)
		if absf(angle) < 1.9 and way.length() < 15.0:
			wanted = Vector2(clampf(angle, -1.15, 1.15), clampf(atan2(-way.y, Vector2(way.x, way.z).length()), -0.5, 0.6))
	_turned = _turned.lerp(wanted, 1.0 - exp(-5.0 * delta))


## Blinking, the mood, and lips that follow the voice.
func _face(delta: float) -> void:
	_next_blink -= delta
	if _next_blink < -0.16:
		_next_blink = randf_range(1.6, 5.0)
	var shut := clampf(1.0 - absf(_next_blink + 0.08) / 0.08, 0.0, 1.0)
	var calm := 1.0 - 0.5 * _talk
	for i in FACE.size():
		var wanted := 0.0
		if i < speech.size():
			wanted = speech[i]
		elif talking and FACE[i] == "jaw":  # a line without a voice
			wanted = maxf(0.0, sin(_time * 17.0) * 0.3 + sin(_time * 11.3) * 0.25 + 0.1)
		match FACE[i]:
			"smile": wanted += mood * calm if mood > 0.0 else 0.0
			"frown": wanted -= mood * calm if mood < 0.0 else 0.0
			"brow_up": wanted += 0.35 * _talk * maxf(0.0, sin(_time * 1.3) + sin(_time * 2.9) - 0.6)
			"brow_down": wanted -= mood * 0.7 if mood < 0.0 else 0.0
			"pucker": wanted += 0.45 * maxf(0.0, sin(_time * 8.5 + 1.2)) if chewing and speech.is_empty() else 0.0
			"jaw": wanted += 0.18 + 0.16 * sin(_time * 8.5) if chewing and speech.is_empty() else 0.0
			"squint": wanted += mood * 0.5 if mood > 0.0 else 0.0
			"blink": wanted = maxf(shut, wanted)
		_mouth[i] = wanted if FACE[i] == "blink" else lerpf(_mouth[i], wanted, 1.0 - exp(-30.0 * delta))
		_skin.set_blend_shape_value(i, clampf(_mouth[i], 0.0, 1.2))


func _pose_legs(moving: float, running: float) -> void:
	var crouch := sin(_landing * PI) * 0.5 + _landing * 0.5
	for side: String in ["Left", "Right"]:
		var mirror := 1.0 if side == "Left" else -1.0
		var at := _phase if side == "Left" else fposmod(_phase + 0.5, 1.0)
		var hip := lerpf(_curve(WALK_HIP, at), _curve(RUN_HIP, at), running) * moving
		var knee := lerpf(_curve(WALK_KNEE, at), _curve(RUN_KNEE, at), running) * moving
		var foot := lerpf(_curve(WALK_FOOT, at), _curve(RUN_FOOT, at), running) * moving
		if _long_skirt:
			hip *= 0.72
			knee *= 0.8
		hip = lerpf(hip, 38.0 if side == "Left" else 12.0, _air) + 22.0 * crouch
		knee = lerpf(knee, 62.0 if side == "Left" else 40.0, _air) + 42.0 * crouch
		foot = lerpf(foot, -22.0, _air) + 20.0 * crouch
		var inward := LEG_IN
		var t := smoothstep(0.0, 1.0, _posed)
		if t > 0.0:
			var row: Array = POSES[_last_pose]
			hip = lerpf(hip, row[0], t)
			inward = lerpf(inward, -row[1], t)
			knee = lerpf(knee, row[2] + (6.0 * sin(_time * 1.3 + mirror) if _last_pose == Pose.SIT and _skeleton.position.y > -_hip + 0.5 else 0.0), t)
			foot = lerpf(foot, row[3], t)
		if _last_pose == Pose.SIT_FLOOR and t > 0.0:
			_rotate_bone(side + "UpperLeg", Quaternion.from_euler(Vector3(-deg_to_rad(hip), 0, 0)).slerp(Quaternion(Vector3.UP, deg_to_rad(-inward * mirror)) * Quaternion(Vector3.RIGHT, deg_to_rad(-hip)), t))
			_rotate_bone(side + "LowerLeg", Quaternion(Vector3.FORWARD, deg_to_rad(38.0 * mirror * t)) * Quaternion(Vector3.RIGHT, deg_to_rad(knee)))
			_turn(side + "Foot", Vector3(-foot, 0, 0))
			continue
		_turn(side + "UpperLeg", Vector3(-hip, 0, -inward * mirror))
		_turn(side + "LowerLeg", Vector3(knee, 0, -LEG_IN * 0.7 * mirror))
		_turn(side + "Foot", Vector3(-foot, 0, LEG_IN * 1.7 * mirror))
		_turn(side + "Toes", Vector3(-28.0 * smoothstep(0.34, 0.5, at) * smoothstep(0.66, 0.55, at) * moving * (1.0 - _air), 0, 0))


func _pose_body(moving: float, running: float) -> void:
	var twist := cos(_phase * TAU) * lerpf(5.0, 9.0, running) * moving
	var lean := (lerpf(2.0, 9.0, running) + 4.0 * smoothstep(3.5, 5.4, _speed)) * moving + 10.0 * _landing
	if _busy > 0.0:
		lean += _busy * ({Act.WORK: 14.0 + 3.0 * sin(_time * 1.1), Act.SWEEP: 44.0, Act.PRAY: 4.0, Act.READ: 6.0, Act.MILK: 16.0}.get(_last_act, 0.0) as float)
		twist += _busy * (10.0 * sin(_time * 2.6) if _last_act == Act.SWEEP else 0.0)
	var breath := sin(_time * 1.9)
	var shift := sin(_time * 0.55) * 1.6 * (1.0 - moving)
	var roll := sin(_phase * TAU) * 2.4 * moving
	if _posed > 0.0:
		lean = lerpf(lean, POSES[_last_pose][4], _posed)
		shift *= 1.0 - _posed
	_turn("Hips", Vector3(lean * 0.5, -twist, roll + shift))
	_turn("Spine", Vector3(lean * 0.3 + breath * 0.5, twist * 0.9, -roll * 0.8 - shift * 0.9))
	_turn("Chest", Vector3(lean * 0.2 + breath * 0.9, twist * 0.9, -roll * 0.4 - shift * 0.4))
	var side := rad_to_deg(_turned.x)
	var nod := rad_to_deg(_turned.y) + _talk * (sin(_time * 3.1) * 4.0 + sin(_time * 7.3) * 1.5)
	var idle := sin(_time * 0.37) * 7.0 * (1.0 - moving) * (1.0 - clampf(absf(_turned.x) * 4.0, 0.0, 1.0))
	_turn("Neck", Vector3(-lean * 0.35 + nod * 0.35, -twist * 0.4 + side * 0.4, 0))
	_turn("Head", Vector3(-lean * 0.45 + 1.5 * sin(_phase * TAU * 2.0) * moving + nod * 0.65, -twist * 0.4 + idle + side * 0.6, shift * 0.5 + _talk * sin(_time * 1.7) * 4.0))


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
		var out := lerpf(0.17, 0.60, _air)
		if _posed > 0.0:
			var resting: Array = {Pose.SIT: [34.0, 48.0], Pose.SIT_FLOOR: [36.0, 46.0], Pose.LIE: [-6.0, 24.0], Pose.RIDE: [58.0, 24.0]}[_last_pose]
			swing = lerpf(swing, resting[0], _posed)
			elbow = lerpf(elbow, resting[1], _posed)
			out = lerpf(out, 0.30 if _last_pose != Pose.LIE else 0.45, _posed)
		if _carrying > 0.0:
			swing = lerpf(swing, 22.0, _carrying)
			elbow = lerpf(elbow, 78.0, _carrying)
		if side == "Right" and (reach > 0.0 or _talk > 0.0 or wave > 0.0):
			var gesture := _talk * (1.0 - reach) * maxf(0.0, sin(_time * 0.9) + 0.35)
			swing = lerpf(swing + 14.0 * gesture, 52.0, reach)
			elbow = lerpf(elbow + 58.0 * gesture + 12.0 * gesture * sin(_time * 5.0), 34.0, reach)
			swing = lerpf(swing, 96.0, wave)
			elbow = lerpf(elbow, 88.0 + 16.0 * sin(_time * 11.0), wave)
			out = lerpf(out, 0.55, wave)
		if _busy > 0.0:
			var now := _doing(mirror)
			swing = lerpf(swing, now.x, _busy)
			elbow = lerpf(elbow, now.y, _busy)
			out = lerpf(out, now.z, _busy)
		if behind:
			swing = -40.0
			elbow = 34.0
			out = 0.06
		var down := Vector3(out * mirror, -1.0, 0.02).normalized()
		_rotate_bone(side + "UpperArm", Quaternion(Vector3.RIGHT, deg_to_rad(-swing)) * Quaternion(arm, down))
		# the model has slightly bent elbows; turn from there to the wanted bend
		var forearm: Vector3 = _direction(side + "LowerArm", side + "Hand")
		_rotate_bone(side + "LowerArm", Quaternion(arm.cross(forearm).normalized(), deg_to_rad(elbow) - arm.angle_to(forearm)))


## Upper arm forward, elbow (in degrees) and how far the arm is from the body, for one arm. mirror is 1 for the left one.
func _doing(mirror: float) -> Vector3:
	var beat := sin(_time * 2.6)
	match _last_act:
		Act.SELL:  # shows something with one hand, now and then
			var shows := smoothstep(0.2, 0.7, sin(_time * 0.7 + mirror))
			return Vector3(12.0 + 40.0 * shows, 40.0 + 20.0 * shows + 6.0 * beat * shows, 0.22)
		Act.WORK:
			return Vector3(30.0 + 7.0 * sin(_time * 3.4 + mirror * 1.2), 62.0 + 9.0 * sin(_time * 4.1 + mirror), 0.12)
		Act.SWEEP:
			return Vector3(34.0 + 10.0 * beat, 22.0, 0.16) if mirror < 0.0 else Vector3(-12.0, 78.0, 0.3)
		Act.PRAY:
			return Vector3(46.0, 110.0, -0.55)
		Act.POUR:  # the glass high above the other one, and down again
			var high := smoothstep(-0.5, 0.6, sin(_time * 1.3))
			return Vector3(38.0 + 96.0 * high, 62.0 - 34.0 * high, 0.10) if mirror < 0.0 else Vector3(26.0, 48.0, 0.02)
		Act.READ:
			return Vector3(30.0, 88.0, 0.02)
		Act.COMB:
			return Vector3(78.0 + 6.0 * beat, 128.0 - 8.0 * beat, 0.14) if mirror < 0.0 else Vector3(48.0, 84.0, 0.05)
		Act.MILK:
			return Vector3(52.0 + 6.0 * sin(_time * 7.0 + mirror * PI / 2), 34.0 + 10.0 * sin(_time * 7.0 + mirror * PI / 2), 0.08)
	return Vector3(16.0, 16.0, 0.17)


## What somebody needs for his work: a broom, something to read, a comb.
func _take(what: Act) -> void:
	_holds_for = what
	if not _held.has(what) and what in [Act.SWEEP, Act.READ, Act.COMB]:
		var hold := BoneAttachment3D.new()
		_skeleton.add_child(hold)
		hold.bone_name = "RightHand"
		_held[what] = hold
		var kit := MeshKit.new()
		match what:
			Act.SWEEP: _broom(kit)
			Act.READ:  # a newspaper, folded in the middle
				var at := Transform3D(Basis(Vector3.UP, 0.25) * Basis(Vector3.RIGHT, -0.5), Vector3(0.16, 0.06, 0.05))
				for side: float in [-1.0, 1.0]:
					kit.box(Materials.paper(), Vector3(0.20, 0.30, 0.004), at * Transform3D(Basis(Vector3.UP, side * 0.22), Vector3(side * 0.10, 0, 0)), Color(0.84, 0.82, 0.74), 0.0)
					for line in 9:
						kit.box(Materials.paper(), Vector3(0.15 if line % 4 else 0.11, 0.008 if line else 0.022, 0.006), at * Transform3D(Basis(Vector3.UP, side * 0.22), Vector3(side * 0.10, 0.12 - line * 0.028, 0)), Color(0.24, 0.23, 0.22), 0.0)
			Act.COMB:
				kit.box(Materials.polished(), Vector3(0.020, 0.13, 0.006), Transform3D(Basis(Vector3.BACK, 0.4), Vector3(0, -0.08, 0.03)), Color(0.16, 0.09, 0.06), 0.002)
		kit.commit(hold)
	for other: Act in _held:
		(_held[other] as Node3D).visible = other == what


## A short broom of palm ribs.
func _broom(kit: MeshKit) -> void:
	for i in 16:
		var a := i * 2.4
		var tip := Vector3(cos(a), 0, sin(a)) * 0.035 * sqrt(float(i)) * 0.5
		kit.tube(Materials.clay(), PackedVector3Array([Vector3(0, 0.10, 0) + tip * 0.2, Vector3(0, -0.62, 0) + tip * 1.6]), PackedFloat32Array([0.006]), Color(0.72, 0.60, 0.36).darkened(0.02 * (i % 5)), 4)
	kit.tube(Materials.cloth(), PackedVector3Array([Vector3(0, 0.06, 0), Vector3(0, -0.06, 0)]), PackedFloat32Array([0.024]), Color(0.62, 0.16, 0.14), 8)


## Lower or lift the body so that the lowest foot is exactly on the ground. Running adds a short flight.
func _stand_on_ground(running: float) -> void:
	_skeleton.position.y = 0.0
	var lowest := INF
	for side: String in ["Left", "Right"]:
		lowest = minf(lowest, _skeleton.get_bone_global_pose(_bones[side + "Foot"]).origin.y - _ankle)
		lowest = minf(lowest, _skeleton.get_bone_global_pose(_bones[side + "Toes"]).origin.y - _toe)
	var half := fposmod(_phase, 0.5)
	var flight := sin(clampf((half - 0.30) / 0.20, 0.0, 1.0) * PI) * 0.055 * running * (1.0 - _air)
	step_height = lerpf(-lowest + flight, 0.0, _air)
	if _posed > 0.0:
		var low := {Pose.SIT: seat_height - _hip + 0.085, Pose.SIT_FLOOR: 0.095 - _hip, Pose.LIE: 0.0, Pose.RIDE: seat_height - _hip + 0.07}
		step_height = lerpf(step_height, low[_last_pose], smoothstep(0.0, 1.0, _posed))
	_skeleton.position.y = step_height


## Other clothes.
func wear(colors: Dictionary) -> void:
	other_colors = colors
	_dress()


## Clothes, hair and skin get the materials of the game, with the colours of this person.
func _dress() -> void:
	var look: Dictionary = (LOOKS[person] as Dictionary).duplicate()
	look.merge(other_colors, true)
	for body: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		body.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
		body.lod_bias = 0.8
		for i in body.mesh.get_surface_count():
			var name := body.mesh.surface_get_material(i).resource_name
			match name:
				"Skin":
					_skin = body
					body.set_surface_override_material(i, _skin_material(look.skin))
				"Hair", "Beard":
					body.set_surface_override_material(i, _garment([look.get("Hair", HAIR), HAIR, HAIR, 0, 0.03, 0.8]))
				"Top", "Bottom":
					body.set_surface_override_material(i, _garment(look[name]))
				"Pallu":
					body.set_surface_override_material(i, _garment(look.get("Pallu", look.Bottom)))
	_long_skirt = person in ["amma", "paati", "girl", "annachi", "thatha", "bhai"]


static func _garment(row: Array) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://assets/materials/garment.gdshader")
	var names := ["main_color", "border_color", "pattern_color", "pattern", "every", "shine"]
	for i in row.size():
		material.set_shader_parameter(names[i], row[i])
	return material


static func _skin_material(light: float) -> ShaderMaterial:
	var skin := ShaderMaterial.new()
	skin.shader = load("res://assets/materials/skin.gdshader")
	skin.set_shader_parameter("light", light)
	return skin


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
