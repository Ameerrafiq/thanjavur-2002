class_name Interactor
extends Area3D
## Finds the thing in front of the boy that [E] works on, and uses it.

signal target_changed(target: Interactable)

var target: Interactable

@onready var _player: Player = get_parent()


func _ready() -> void:
	collision_layer = 0
	collision_mask = Interactable.LAYER
	monitorable = false
	var ball := SphereShape3D.new()
	ball.radius = 0.3
	var shape := CollisionShape3D.new()
	shape.shape = ball
	shape.position.y = 0.8
	add_child(shape)


func _physics_process(_delta: float) -> void:
	var best: Interactable = null
	if not _player.locked:
		var least := INF
		for area in get_overlapping_areas():
			var thing := area as Interactable
			if not thing or not thing.enabled or not thing.is_visible_in_tree():
				continue
			var way := thing.global_position - _player.global_position
			way.y = 0.0
			var ahead := way.normalized().dot(_player.facing()) if way.length() > 0.25 else 1.0
			var score := way.length() - ahead * 0.9
			if score < least:
				least = score
				best = thing
	if best != target:
		target = best
		target_changed.emit(target)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and target and not _player.locked:
		get_viewport().set_input_as_handled()
		target.use(_player)
