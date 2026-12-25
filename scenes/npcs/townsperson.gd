class_name Townsperson
extends StaticBody3D
## Somebody who lives here: stands, sits or walks up and down a street, looks at the boy, and talks when he presses [E].

const FAR := 48.0

@export var person := "amma"
@export var who := "Amma"
@export var pose := PersonModel.Pose.STAND
@export var seat_height := 0.45
@export var colors: Dictionary = {}
## Lines per festival (Festivals.Festival); the key -1 is for every day that has none of its own.
@export var lines: Dictionary = {}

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
	var words: Array = lines.get(Festivals.current, lines.get(-1, ["Vanakkam, thambi!"]))
	await dialogue.talk(player, model, who, words)


func _physics_process(delta: float) -> void:
	if not _player:
		_player = get_tree().get_first_node_in_group("player") as Player
		if not _player:
			return
	var far := _player.global_position.distance_to(global_position)
	model.set_process(far < FAR)
	model.looks_at = _player if far < 4.5 else null
	if _curve:
		_walk(delta, far)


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
