extends Node
## Which festival the town celebrates. In 2002 Deepavali was on 4 November, Ramadan began two days later and Christmas followed.
## The date decides; F goes to the next one just to look. Decorations listen to "changed".

signal changed(festival: Festival)

enum Festival { EVERYDAY, DEEPAVALI, RAMADAN, CHRISTMAS }

const NAMES: Array[String] = ["An ordinary day", "Deepavali", "Ramadan", "Christmas"]

var current := Festival.DEEPAVALI


func _ready() -> void:
	TimeManager.day_changed.connect(func(day: int) -> void: choose(on(day)))


## The festival of a date, in days since 1 November 2002.
static func on(day: int) -> Festival:
	if day in [3, 4]:
		return Festival.DEEPAVALI
	if day >= 6 and day <= 35:
		return Festival.RAMADAN
	return Festival.CHRISTMAS if day >= 53 and day <= 56 else Festival.EVERYDAY


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("next_festival"):
		choose((current + 1) % Festival.size())


func choose(festival: Festival) -> void:
	current = festival
	changed.emit(current)


func title() -> String:
	return NAMES[current]
