extends Node
## What Arjun has with him: money, food and the notebook. And his power: from the night of the star on he sees the past while he
## chews. Every food has its own length, clearness and noise. C chews, X takes the next food. Memory shows the past.

signal changed
signal chewing(food: String)  ## "" when his mouth is empty
signal noted(text: String)

## Name, seconds, how clear the past is (0 to 1), whether people hear it, price in rupees.
const FOODS := {
	"adhirasam": ["Adhirasam", 16.0, 0.95, false, 4],
	"mysore_pak": ["Mysore pak", 8.0, 1.0, false, 5],
	"kamarkat": ["Kamarkat", 36.0, 0.75, false, 1],
	"gum": ["Bubble gum", 60.0, 0.30, false, 2],
	"murukku": ["Murukku", 22.0, 1.0, true, 3]}
## More than this at once is too much, even for him. One is forgotten every so many seconds.
const TOO_MUCH := 5.0
const FORGETS := 28.0
const ACHE := 20.0

var awake := false  ## the star has fallen
var money := 0
var food: Dictionary = {}
var chosen := ""
var notes: Array[String] = []
var seen: Array[String] = []  ## the memories he has seen to the end
var now := ""  ## what he chews
var left := 0.0
var ache := 0.0
var full := 0.0
## The nearest memory he has not seen yet, for the hint on the screen.
var near: Node3D

var _bite := 0.0


func reset() -> void:
	awake = false
	money = 0
	food.clear()
	notes.clear()
	seen.clear()
	chosen = ""
	stop()
	full = 0.0
	ache = 0.0
	changed.emit()


func give(name: String, count := 1) -> void:
	food[name] = (food.get(name, 0) as int) + count
	if not chosen:
		chosen = name
	changed.emit()


func buy(name: String) -> bool:
	var price: int = FOODS[name][4]
	if money < price:
		EventBus.thought.emit("Only %d rupees left. That costs %d." % [money, price])
		return false
	money -= price
	EventBus.play("coins")
	give(name)
	return true


## The next food in the pocket.
func next() -> void:
	var have := food.keys()
	if not have.is_empty():
		chosen = have[(have.find(chosen) + 1) % have.size()]
		changed.emit()


func chew() -> void:
	if ache > 0.0:
		EventBus.thought.emit("My stomach! Not one more bite for a while.")
		return
	if left > 1.5 or not food.has(chosen):
		return
	food[chosen] -= 1
	now = chosen
	left = FOODS[now][1]
	if food[now] <= 0:
		food.erase(now)
		chosen = food.keys()[0] if not food.is_empty() else ""
	full += 1.0
	_bite = 0.0
	if full > TOO_MUCH:
		ache = ACHE
		EventBus.thought.emit("That was one sweet too many...")
	chewing.emit(now)
	changed.emit()


func stop() -> void:
	left = 0.0
	if now:
		now = ""
		chewing.emit("")


## 0 is nothing, 1 is as clear as today.
func clearness() -> float:
	return FOODS[now][2] if now else 0.0


func is_loud() -> bool:
	return now != "" and FOODS[now][3]


func note(text: String) -> void:
	if text in notes:
		return
	notes.append(text)
	noted.emit(text)


func _process(delta: float) -> void:
	full = maxf(0.0, full - delta / FORGETS)
	ache = maxf(0.0, ache - delta)
	if not now:
		return
	left -= delta
	_bite -= delta
	if _bite < 0.0:
		_bite = randf_range(0.55, 0.75) if is_loud() else randf_range(0.7, 1.0)
		EventBus.play("crunch" if is_loud() else "chew", Vector3.INF, 0.9 if is_loud() else 0.35)
	if left <= 0.0:
		stop()


func _unhandled_input(event: InputEvent) -> void:
	if not awake:
		return
	if event.is_action_pressed("chew"):
		chew()
	elif event.is_action_pressed("next_food"):
		next()
