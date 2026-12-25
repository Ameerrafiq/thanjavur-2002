class_name Townsperson
extends StaticBody3D
## Somebody who lives here: stands, sits or walks up and down a street, looks at the boy, and talks when he presses [E].

const FAR := 48.0
const AFRAID := 20.5  ## after the first murder the streets are empty from this hour on
const CALL_NEAR := 16.0  ## within so many metres you hear a seller call

@export var person := "amma"
@export var who := "Amma"
@export var pose := PersonModel.Pose.STAND
@export var seat_height := 0.45
@export var colors: Dictionary = {}
## The name of this person in lines.json.
@export var voice := ""

## Where this person is during the day: [from hour, to hour, place or null for the usual one, pose, act]. Outside these hours he
## or she is at home. Empty: always here. Nobody comes or goes while you look.
var day: Array[Array] = []

## Not in the town, whatever the hour.
var gone := false:
	set(value):
		gone = value
		if is_node_ready():
			_go(_place_at(TimeManager.hour))

## Somebody to chat with, when nobody else is there.
var friend: Townsperson

## When set, this is called instead of saying the lines.
var on_talk: Callable
var model := PersonModel.new()
var talk_place: Interactable

var _curve: Curve3D
var _from := 0.0
var _to := 0.0
var _aside := 0.0
var _along := 0.0
var _way := 1.0
var _speed := 0.0
var _pause := 0.0
var _player: Player
var _usual: Transform3D
var _now := -2
var _next_look := 0.0
var _next_call := 6.0
var _mouth: AudioStreamPlayer3D


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	model.person = person
	model.other_colors = colors
	model.pose = pose
	model.seat_height = seat_height
	add_child(model)
	for part: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
		part.visibility_range_end = FAR
	var shape := CapsuleShape3D.new()
	shape.radius = 0.26
	shape.height = 1.4 if pose != PersonModel.Pose.SIT_FLOOR else 0.9
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = shape.height / 2 + (seat_height * 0.5 if pose == PersonModel.Pose.SIT else 0.0)
	add_child(collision)
	talk_place = Interactable.make(self, "Talk to " + who, Vector3(0, 0.8, 0.2), 1.5)
	talk_place.used.connect(_on_used)
	_usual = transform
	_next_call = randf_range(4.0, 24.0)
	if gone or not day.is_empty():
		_go(_place_at(TimeManager.hour))


## Which row of the day counts now, or -1 for "at home".
func _place_at(hour: float) -> int:
	if gone:
		return -1
	if day.is_empty():
		return 0
	if hour > AFRAID and QuestManager.step >= QuestManager.Step.POLICE and QuestManager.step < QuestManager.Step.DONE:
		return -1
	for i in day.size():
		if hour >= day[i][0] and hour < day[i][1]:
			return i
	return -1


func _go(row: int) -> void:
	_now = row
	visible = row >= 0
	talk_place.enabled = visible
	collision_layer = 4 if visible else 0
	model.act = PersonModel.Act.NONE
	if visible and row < day.size():
		if not _curve:
			transform = day[row][2] if day[row][2] else _usual
			reset_physics_interpolation()
		model.pose = day[row][3]
		model.act = day[row][4]


## Can the player see this place at this moment? Walls do not count: better too careful.
func _seen(at: Vector3) -> bool:
	var camera := get_viewport().get_camera_3d()
	return camera != null and camera.global_position.distance_to(at) < FAR and camera.is_position_in_frustum(at + Vector3.UP)


## "Tea! Hot tea!", now and then, to whoever is near.
func _call_out(far: float) -> void:
	_next_call = randf_range(14.0, 32.0)
	var words := Lines.of(voice + "/call")
	if words.is_empty() or not visible or far > CALL_NEAR or _player.locked:
		return
	var spoken := Lines.spoken(voice, words[0])
	if not spoken:
		return
	if not _mouth:
		_mouth = AudioStreamPlayer3D.new()
		_mouth.position.y = 1.4
		_mouth.unit_size = 4.0
		_mouth.volume_db = -3.0
		add_child(_mouth)
	_mouth.stream = spoken.sound
	_mouth.play()
	EventBus.overheard.emit(who, words[0][1])


## Walks between two places of a street, "aside" metres from its middle.
func stroll(curve: Curve3D, from: float, to: float, aside: float, speed := 1.05) -> void:
	_curve = curve
	_from = from
	_to = to
	_aside = aside
	_along = lerpf(from, to, randf())
	_speed = speed


func _on_used(player: Player) -> void:
	if on_talk.is_valid():
		on_talk.call(player)
		return
	var dialogue := get_tree().get_first_node_in_group("dialogue") as Dialogue
	await dialogue.talk(player, model, who, Lines.today(voice))


func _physics_process(delta: float) -> void:
	if not _player:
		_player = get_tree().get_first_node_in_group("player") as Player
		if not _player:
			return
	var far := _player.global_position.distance_to(global_position)
	_next_look -= delta
	if _next_look < 0.0 and not day.is_empty():
		_next_look = randf_range(0.5, 1.0)
		var row := _place_at(TimeManager.hour)
		if row != _now and not model.talking and not (visible and _seen(global_position)) and not (row >= 0 and _seen((get_parent() as Node3D).global_transform * ((day[row][2] if day[row][2] else _usual) as Transform3D).origin)):
			_go(row)
	if not visible:
		return
	_next_call -= delta
	if _next_call < 0.0 and voice:
		_call_out(far)
	var camera := get_viewport().get_camera_3d()
	model.set_process(not camera or camera.global_position.distance_to(global_position) < FAR + 2.0)
	model.looks_at = _player if far < (14.0 if Pocket.is_loud() else 4.5) else friend if friend and friend.visible else null  # murukku can be heard far away
	if friend and not _player.locked:
		model.talking = far > 2.2 and friend.visible and _my_turn()
	if _curve:
		_walk(delta, far)


## Every few seconds it is his turn, or the friend's, or nobody's.
func _my_turn(beat := Time.get_ticks_msec() / 3100) -> bool:
	var first := name < friend.name
	return hash(beat + hash(name if first else friend.name) % 97) % 5 in ([0, 1] if first else [2, 3])


func _walk(delta: float, far: float) -> void:
	_pause -= delta
	var stops := _pause > 0.0 or far < 1.5 or model.talking or _blocked()
	if not stops:
		_along += _way * _speed * delta
		if _along > _to or _along < _from:
			_along = clampf(_along, _from, _to)
			_way = -_way
			_pause = randf_range(2.0, 6.0)
	var here := _curve.sample_baked(_along)
	var ahead := (_curve.sample_baked(_along + 0.3) - _curve.sample_baked(_along - 0.3)).normalized() * _way
	var side := ahead.cross(Vector3.UP) * _way * _aside
	global_position = global_position.lerp(here + side, 1.0 - exp(-6.0 * delta)) if global_position.distance_to(here + side) < 3.0 else here + side
	rotation.y = lerp_angle(rotation.y, atan2(ahead.x, ahead.z), 1.0 - exp(-4.0 * delta))
	model.animate(0.0 if stops else _speed, true)


## The boy or the motorbike is right in front.
func _blocked() -> bool:
	for thing: Node3D in get_tree().get_nodes_in_group("in_the_way"):
		var way := thing.global_position - global_position
		if way.length() < 2.6 and way.normalized().dot(global_basis.z) > 0.3:
			return true
	return false
