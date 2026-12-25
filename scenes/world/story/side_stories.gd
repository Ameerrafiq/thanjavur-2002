class_name SideStories
extends Node3D
## Memories that people hide, found by chewing next to them; and the shops where he buys something to chew.

@export var evening: Evening
@export var main_road: MainRoad
@export var neighbours: Neighbours

var shops: Array[Interactable] = []
var memories: Array[Memory] = []


func _ready() -> void:
	var shop := evening.shop.global_transform
	_sells(shop * Vector3(-2.3, 0.9, 1.1), "kamarkat")
	_sells(shop * Vector3(1.9, 0.9, 1.2), "gum")
	var sweets := main_road.sweets.global_transform
	_sells(sweets * Vector3(-2.2, 0.9, 1.0), "mysore_pak")
	_sells(sweets * Vector3(2.2, 0.9, 1.0), "murukku")
	const P := PersonModel.Pose
	const A := PersonModel.Act
	_memory("annachi/memory", shop * Street.at(0, 0, 1.4), [
		{"person": "small_boy", "voice": "ismail", "path": [[0.0, Vector3(-3.5, 0, 3.0), 2.0, P.STAND, A.NONE], [3.0, Vector3(-0.4, 0, 0.6), PI, P.STAND, A.NONE], [11.0, Vector3(-0.4, 0, 0.6), PI, P.STAND, A.NONE], [17.0, Vector3(-4.5, 0, 4.0), -0.6, P.STAND, A.NONE]]},
		{"person": "annachi", "voice": "annachi", "path": [[0.0, Vector3(0.6, 0, -0.2), -0.6, P.STAND, A.WORK], [16.0, Vector3(0.6, 0, -0.2), -0.6, P.STAND, A.NONE], [30.0, Vector3(0.6, 0, -0.2), -0.6, P.STAND, A.NONE]]}],
		[3.4, 7.6, 14.0], 21.0, "Annachi once sent a hungry boy away. That is why his lamp burns until the last person is home.")
	_memory("kamala/memory", neighbours.get_node("KamalaPaati").global_transform * Street.at(0.0, 0, 1.6), [
		{"person": "paati", "voice": "kamala", "path": [[0.0, Vector3(0.9, 0, -0.2), 0.0, P.SIT_FLOOR, A.WORK], [13.0, Vector3(0.9, 0, -0.2), 0.0, P.SIT_FLOOR, A.WORK]]}],
		[2.0], 12.0, "Kamala Paati writes letters to herself, so that the postman stops at her door.")
	_memory("kuppan/memory", neighbours.get_node("KuppanThatha").global_transform * Street.at(1.4, 0, 0.0), [
		{"person": "appa", "voice": "kuppan", "path": [[0.0, Vector3(5.0, 0, -4.0), 0.0, P.STAND, A.NONE], [4.5, Vector3(0.6, 0, 0.7), 0.0, P.STAND, A.NONE], [13.0, Vector3(0.6, 0, 0.7), 0.0, P.STAND, A.SELL]]}],
		[5.4], 13.0, "Kuppan threw the key of the haunted house into the tank. The red fish guards it.")
	_memory("ravi/memory", evening.street.spot(20.0, 2.6), [
		{"person": "friend", "voice": "ravi", "path": [[0.0, Vector3(-1.2, 0, 0.6), 0.4, P.STAND, A.NONE], [6.0, Vector3(-1.2, 0, 0.6), 0.4, P.STAND, A.NONE], [9.0, Vector3(-7.0, 0, 5.0), 0.4, P.STAND, A.NONE]]},
		{"person": "small_boy", "voice": "", "path": [[0.0, Vector3(0.2, 0, 1.6), PI, P.STAND, A.NONE], [6.2, Vector3(0.2, 0, 1.6), PI, P.STAND, A.NONE], [9.6, Vector3(-6.0, 0, 6.0), 0.4, P.STAND, A.NONE]]},
		{"person": "appa", "voice": "master", "path": [[0.0, Vector3(3.8, 0, -0.6), 0.0, P.STAND, A.READ], [6.0, Vector3(3.8, 0, -0.6), 0.0, P.STAND, A.READ], [8.0, Vector3(1.6, 0, 1.0), -0.8, P.STAND, A.NONE], [20.0, Vector3(1.6, 0, 1.0), -0.8, P.STAND, A.NONE]]}],
		[1.4, 8.4], 14.0, "It was Ravi Mama who broke Master's window, twenty-seven years ago. Master is still looking.")
	Pocket.changed.connect(_open)
	_open()


func _open() -> void:
	for place in shops:
		place.enabled = Pocket.awake


func _sells(at: Vector3, food: String) -> void:
	var row: Array = Pocket.FOODS[food]
	var place := Interactable.make(self, "Buy %s for %d ₹" % [(row[0] as String).to_lower(), row[4]], at, 0.9)
	place.used.connect(func(_who: Player) -> void: Pocket.buy(food))
	shops.append(place)


func _memory(key: String, at: Transform3D, figures: Array[Dictionary], times: Array[float], seconds: float, note: String) -> void:
	var past := Memory.new()
	past.name = key.get_slice("/", 0).capitalize()
	past.key = key
	past.transform = at
	past.near = 5.5
	past.figures = figures
	past.times = times
	past.seconds = seconds
	past.note = note
	past.reward = 5
	add_child(past)
	memories.append(past)
