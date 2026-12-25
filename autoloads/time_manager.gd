extends Node
## The clock and the date. A day runs from four in the morning until half past nine at night; four hours are ten minutes.
## T makes it run faster. Everything that changes with the time listens to "changed" or reads "hour".

signal changed(hour: float)
## A new date. Festivals listens to it.
signal day_changed(day: int)

const DAWN := 4.0
const MORNING := 6.5
const START := 17.5  ## the evening of the first day begins here
const END := 21.5
## Hours that pass in one real second: four hours in ten minutes.
const PACE := 4.0 / 600.0
const FAST := 30.0
const WEEK: Array[String] = ["Friday", "Saturday", "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday"]

var hour := START
## Days since 1 November 2002: 3 is Sunday, the day before Deepavali.
var day := 3
var fast := false
var running := true
## After the story T goes on to the next morning. In the story only the story does.
var endless := false
## The power is cut: no lamp in the town burns.
var power := true:
	set(value):
		power = value
		changed.emit(hour)


func _process(delta: float) -> void:
	if running and hour < END:
		set_hour(hour + delta * PACE * (FAST if fast else 1.0))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("fast_time"):
		if hour >= END and endless:
			fast = false
			set_day(day + 1, MORNING)
		else:
			fast = not fast


func set_hour(value: float) -> void:
	hour = clampf(value, DAWN, END)
	changed.emit(hour)


func set_day(value: int, at: float) -> void:
	day = value
	day_changed.emit(day)
	set_hour(at)


## 0 in daylight, 1 when it is dark.
func night() -> float:
	return smoothstep(18.3, 19.1, hour) if hour > 12.0 else 1.0 - smoothstep(5.3, 6.1, hour)


## How much the lamps burn.
func lamps() -> float:
	return night() if power else 0.0


func clock() -> String:
	var minutes := int(hour * 60.0 + 0.01)
	return "%d:%02d %s" % [(minutes / 60 + 11) % 12 + 1, minutes % 60, "AM" if hour < 12.0 else "PM"]


## For example "Sunday, 3 November".
func date() -> String:
	var number := day
	for month: Array in [["November", 30], ["December", 31], ["January", 31]]:
		if number <= month[1]:
			return "%s, %d %s" % [WEEK[(day - 1) % 7], number, month[0]]
		number -= month[1]
	return WEEK[(day - 1) % 7]
