extends Node
## The clock of the evening: from 5:30 PM to 9:30 PM in ten minutes. T makes it run faster; at the end T starts again.
## Everything that changes with the time listens to "changed" or reads "hour".

signal changed(hour: float)

const START := 17.5
const END := 21.5
## Hours that pass in one real second: four hours in ten minutes.
const PACE := 4.0 / 600.0
const FAST := 30.0

var hour := START
var fast := false
var running := true


func _process(delta: float) -> void:
	if running and hour < END:
		set_hour(hour + delta * PACE * (FAST if fast else 1.0))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("fast_time"):
		if hour >= END:
			fast = false
			set_hour(START)
		else:
			fast = not fast


func set_hour(value: float) -> void:
	hour = clampf(value, START, END)
	changed.emit(hour)


## 0 in daylight, 1 when it is dark.
func night() -> float:
	return smoothstep(18.3, 19.1, hour)


func clock() -> String:
	var minutes := int(hour * 60.0)
	return "%d:%02d PM" % [minutes / 60 - 12, minutes % 60]
