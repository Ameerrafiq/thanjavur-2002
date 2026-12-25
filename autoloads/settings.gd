extends Node
## What the player chose in the settings menu. Remembered in a small file outside the project.

signal changed

const FILE := "user://settings.cfg"

var language := "ta"       ## the language people speak: "ta" or "en". Subtitles are always English.
var tamil_words := true    ## also show the Tamil words above the subtitle
var sound := 1.0
var music := 1.0
var mouse := 1.0
var full_screen := false

## Everything that has a key, and what it is called in the menu.
const KEYS := {"move_forward": "Walk forward", "move_back": "Walk back", "move_left": "Walk left", "move_right": "Walk right",
	"sprint": "Run", "walk": "Walk slowly", "jump": "Jump", "interact": "Talk, take, use",
	"chew": "Chew", "next_food": "Other food", "show_list": "Notebook, Amma's list", "show_map": "Map", "leave_game": "Leave a small game", "fast_time": "Faster time", "next_festival": "Next festival", "sound": "Sound on or off"}

var _first_keys: Dictionary = {}

var _quiet := DisplayServer.get_name() == "headless"  # tests neither read nor write the choices of the player


func _ready() -> void:
	AudioServer.add_bus()
	AudioServer.set_bus_name(1, "Music")
	AudioServer.add_bus()
	AudioServer.set_bus_name(2, "Past")  # voices from the past have an echo
	var echo := AudioEffectReverb.new()
	echo.room_size = 0.7
	echo.wet = 0.35
	AudioServer.add_bus_effect(2, echo)
	for action: String in KEYS:
		_first_keys[action] = key_of(action)
	full_screen = get_window().mode >= Window.MODE_FULLSCREEN
	var file := ConfigFile.new()
	if not _quiet and file.load(FILE) == OK:
		for key: String in ["language", "tamil_words", "sound", "music", "mouse"]:
			set(key, file.get_value("game", key, get(key)))
		for action: String in KEYS:
			_give(action, file.get_value("keys", action, key_of(action)))
	_apply()


func choose(key: String, value: Variant) -> void:
	set(key, value)
	_apply()
	if key == "full_screen":
		get_window().mode = Window.MODE_FULLSCREEN if value else Window.MODE_WINDOWED
	_write()
	changed.emit()


## Another key for an action. Whatever had this key before gets the old one, so nothing is ever without a key.
func bind(action: String, key: Key) -> void:
	for other: String in KEYS:
		if other != action and key_of(other) == key:
			_give(other, key_of(action))
	_give(action, key)
	_write()
	changed.emit()


func first_keys() -> void:
	for action: String in KEYS:
		_give(action, _first_keys[action])
	_write()
	changed.emit()


## The key by its place on the keyboard, so that it also works on other layouts.
func key_of(action: String) -> Key:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			return (event as InputEventKey).physical_keycode
	return KEY_NONE


## What is printed on that key.
func key_name(action: String) -> String:
	var key := key_of(action)
	if DisplayServer.get_name() != "headless" and key < KEY_SPECIAL and key != KEY_SPACE:
		key = DisplayServer.keyboard_get_keycode_from_physical(key)
	return OS.get_keycode_string(key)


func _give(action: String, key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_erase_events(action)
	InputMap.action_add_event(action, event)


func _write() -> void:
	if _quiet:
		return
	var file := ConfigFile.new()
	for each: String in ["language", "tamil_words", "sound", "music", "mouse"]:
		file.set_value("game", each, get(each))
	for action: String in KEYS:
		file.set_value("keys", action, key_of(action))
	file.save(FILE)


func _apply() -> void:
	AudioServer.set_bus_volume_linear(0, sound)
	AudioServer.set_bus_volume_linear(1, music)
