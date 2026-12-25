class_name Interactable
extends Area3D
## A place where [E] does something: a person, a thing to take, a door, a seat.

signal used(player: Player)

const LAYER := 16

@export var prompt := "Look"
@export var enabled := true
## How near the boy must be, in metres.
@export var reach := 1.9


static func make(parent: Node3D, text: String, at := Vector3.ZERO, how_near := 1.9) -> Interactable:
	var made := Interactable.new()
	made.prompt = text
	made.reach = how_near
	made.position = at
	parent.add_child(made)
	return made


func _ready() -> void:
	collision_layer = LAYER
	collision_mask = 0
	monitoring = false
	var ball := SphereShape3D.new()
	ball.radius = reach
	var shape := CollisionShape3D.new()
	shape.shape = ball
	add_child(shape)


func use(player: Player) -> void:
	EventBus.used.emit(prompt, global_position)
	used.emit(player)
