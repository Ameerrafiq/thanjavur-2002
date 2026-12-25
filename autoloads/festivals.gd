extends Node
## Which festival the town celebrates. In 2002 Deepavali was on 4 November, Ramadan began two days later and Christmas followed.
## F goes to the next one. Decorations listen to "changed".

signal changed(festival: Festival)

enum Festival { EVERYDAY, DEEPAVALI, RAMADAN, CHRISTMAS }

const NAMES: Array[String] = ["An ordinary evening", "Deepavali", "Ramadan", "Christmas"]

var current := Festival.DEEPAVALI


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("next_festival"):
		choose((current + 1) % Festival.size())


func choose(festival: Festival) -> void:
	current = festival
	changed.emit(current)


func title() -> String:
	return NAMES[current]
